import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';

import 'package:back_in_249/models/post.dart';
import 'package:back_in_249/data/local/database_helper.dart';

/// Wraps the Firestore + Hive dual-write logic that used to live inline in
/// [PostNotifier] (features/feed/providers/post_provider.dart), where every
/// create/update/delete/list operation manually kept both stores in sync.
/// This is pure data access -- it never touches Riverpod state; the notifier
/// still owns state transitions and calls these methods to get data or
/// perform writes.
class PostRepository {
  FirebaseFirestore? _firestoreOverride;
  FirebaseStorage? _storageOverride;
  DatabaseHelper? _dbHelperOverride;
  FirebaseFirestore get _firestore =>
      _firestoreOverride ??= FirebaseFirestore.instance;
  FirebaseStorage get _storage => _storageOverride ??= FirebaseStorage.instance;
  DatabaseHelper get _dbHelper => _dbHelperOverride ??= DatabaseHelper();

  PostRepository({
    FirebaseFirestore? firestore,
    FirebaseStorage? storage,
    DatabaseHelper? dbHelper,
  })  : _firestoreOverride = firestore,
        _storageOverride = storage,
        _dbHelperOverride = dbHelper;

  Future<List<PostModel>> readCachedPosts() => _dbHelper.readPosts();

  Stream<List<PostModel>> watchPublicPosts() {
    return _firestore
        .collection('posts')
        .where('isPrivate', isEqualTo: false)
        .orderBy('timestamp', descending: true)
        .limit(30)
        .snapshots()
        .asyncMap((snapshot) async {
      return snapshot.docs.map((doc) => PostModel.fromDoc(doc.id, doc.data())).toList();
    });
  }

  /// Fetches the current user's own posts plus everyone they follow,
  /// chunking the `following` list into groups of 30 (Firestore's `whereIn`
  /// limit), merging the results, and purging any imageless posts along the
  /// way. Returns null if the user's own Firestore doc doesn't exist.
  Future<List<PostModel>?> fetchFollowingPosts(String currentUserId) async {
    final userDoc = await _firestore.collection('users').doc(currentUserId).get();
    if (!userDoc.exists) return null;

    // A set: if the user's own uid is already in `following` (or listed
    // twice), a plain list would fetch those posts again in another chunk.
    final List<dynamic> following = <dynamic>{
      ...List.from(userDoc.data()?['following'] ?? []),
      currentUserId,
    }.toList();

    const whereInChunkSize = 30;
    final remotePosts = <PostModel>[];
    for (var i = 0; i < following.length; i += whereInChunkSize) {
      final chunk = following.sublist(
        i,
        (i + whereInChunkSize > following.length)
            ? following.length
            : i + whereInChunkSize,
      );
      final QuerySnapshot snapshot = await _firestore
          .collection('posts')
          .where('userId', whereIn: chunk)
          .get();
      remotePosts.addAll(snapshot.docs.map((doc) =>
          PostModel.fromDoc(doc.id, doc.data() as Map<String, dynamic>)));
    }
    // Defensive: never return the same post twice.
    final seenIds = <String>{};
    remotePosts.retainWhere((p) => seenIds.add(p.id));
    remotePosts.sort((a, b) => b.timestamp.compareTo(a.timestamp));

    return await _cleanImagelessPosts(remotePosts);
  }

  Future<void> cachePosts(List<PostModel> posts) => _dbHelper.insertPosts(posts);

  /// Deletes every imageless post in [posts] from both Firestore and the
  /// local Hive database, then returns only the posts that have at least one
  /// image.
  Future<List<PostModel>> _cleanImagelessPosts(List<PostModel> posts) async {
    final imageless = posts.where((p) => p.image.isEmpty).toList();
    if (imageless.isEmpty) {
      return posts.where((p) => p.image.isNotEmpty).toList();
    }

    for (final post in imageless) {
      try {
        await deleteFromFirestore(post);
      } catch (e) {
        debugPrint(
            'Cleanup: failed to delete imageless post ${post.id} from Firestore: $e');
      }
      try {
        await _dbHelper.deletePostById(post.id);
      } catch (_) {
        // Post was not in local DB – nothing to do.
      }
    }

    debugPrint('Cleaned ${imageless.length} imageless post(s)');
    return posts.where((p) => p.image.isNotEmpty).toList();
  }

  /// Creates [post] in Firestore (when online) and always caches it locally.
  /// The document id is [post].id, so the stored `id` field, the document id,
  /// the local cache key and the user's `posts` list all agree. (It used to
  /// call `.add()`, which assigned a different id and left every layer with a
  /// different one -- the source of duplicate posts and failing deletes.)
  Future<PostModel> createPost(PostModel post, {required bool hasInternet}) async {
    if (hasInternet) {
      await _firestore.collection('posts').doc(post.id).set(post.toMap());
      await _firestore.collection('users').doc(post.userId).update({
        'posts': FieldValue.arrayUnion([post.id])
      });
    }
    await _dbHelper.createPost(post);
    return post;
  }

  Future<void> editPost(PostModel post, {required bool hasInternet}) async {
    if (hasInternet) {
      await _firestore.collection('posts').doc(post.id).update(post.toMap());
    }
    await _dbHelper.updatePost(post);
  }

  Future<void> deletePost(PostModel post, {required bool hasInternet}) async {
    if (hasInternet) {
      await deleteFromFirestore(post);
    }
    await _deleteFromLocalDatabase(post);
  }

  Future<void> deleteFromFirestore(PostModel post) async {
    // Ensure image list is non-null
    final images = post.image;

    if (images.isNotEmpty) {
      // Delete images referenced by URLs
      for (String imageUrl in images) {
        if (imageUrl.isEmpty) continue;

        try {
          Reference fileRef;
          try {
            fileRef = _storage.refFromURL(imageUrl);
          } catch (_) {
            // Fallback: extract filename from URL and build a ref (legacy behavior)
            Uri uri = Uri.parse(imageUrl);
            String decodedPath = Uri.decodeFull(uri.path);
            String fileName =
                decodedPath.substring(decodedPath.lastIndexOf('/') + 1);
            fileRef = _storage.ref().child('images/posts/$fileName');
          }

          await fileRef.delete();
        } on FirebaseException catch (e) {
          if (e.code == 'object-not-found' ||
              e.code == 'storage/object-not-found') {
            debugPrint('File not found during deletion: $imageUrl');
          } else {
            debugPrint('FirebaseException deleting image $imageUrl: $e');
          }
        } catch (e) {
          debugPrint('Error deleting image reference for url $imageUrl: $e');
        }
      }
    } else {
      // No image URLs provided on the post.
      // Attempt to delete any files stored under a conventional folder for this post:
      // e.g. images/posts/{post.id} — this helps when post.image is empty but files exist.
      try {
        final folderRef = _storage.ref().child('images/posts/${post.id}');
        final listResult = await folderRef.listAll();
        for (final itemRef in listResult.items) {
          try {
            await itemRef.delete();
          } on FirebaseException catch (e) {
            if (e.code == 'object-not-found' ||
                e.code == 'storage/object-not-found') {
              debugPrint(
                  'File not found during folder cleanup: ${itemRef.fullPath}');
            } else {
              debugPrint(
                  'FirebaseException deleting item ${itemRef.fullPath}: $e');
            }
          } catch (e) {
            debugPrint('Error deleting item ${itemRef.fullPath}: $e');
          }
        }
      } on FirebaseException catch (e) {
        if (e.code == 'object-not-found' ||
            e.code == 'storage/object-not-found') {
          debugPrint('No storage folder found for post ${post.id}');
        } else {
          debugPrint(
              'FirebaseException listing folder for post ${post.id}: $e');
        }
      } catch (e) {
        debugPrint('Error during folder cleanup for post ${post.id}: $e');
      }
    }

    // Delete post document and remove its id from the user's posts list
    await _firestore.collection('posts').doc(post.id).delete();
    await _firestore.collection('users').doc(post.userId).update({
      'posts': FieldValue.arrayRemove([post.id]),
    });
  }

  Future<void> _deleteFromLocalDatabase(PostModel post) async {
    try {
      await _dbHelper.deletePost(post);
      await _dbHelper.cleanUpPostRelations(post.id);
      debugPrint('Successfully deleted post ${post.id} from local database');
    } catch (e) {
      debugPrint('Error deleting from local database: $e');
      rethrow;
    }
  }

  /// Reconciles the local Hive cache with Firestore for [userId]: drops
  /// local posts no longer on Firestore, cleans up any local imageless
  /// posts, and pushes the user's own remaining local posts up.
  Future<void> syncWithFirebase(String userId) async {
    final firestorePosts = await _firestore.collection('posts').get();
    final firestorePostIds =
        firestorePosts.docs.map((doc) => doc.id).toList();

    await _dbHelper.cleanUpPosts(firestorePostIds);

    List<PostModel> localPosts = await _dbHelper.readPosts();

    final batch = _firestore.batch();
    for (PostModel localPost in localPosts) {
      if (localPost.userId != userId) continue;
      // Never upload imageless posts – clean them up instead.
      if (localPost.image.isEmpty) {
        await _cleanImagelessPosts([localPost]);
        continue;
      }
      final docRef = _firestore.collection('posts').doc(localPost.id);
      if (!(await docRef.get()).exists) {
        batch.set(docRef, localPost.toMap());
      } else {
        batch.update(docRef, localPost.toMap());
      }
    }
    await batch.commit();
  }

  Future<void> reportPost(String postId, String reportedBy, String report) {
    return _firestore.collection('reported_posts').add({
      'postId': postId,
      'reportedBy': reportedBy,
      'report': report,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }
}
