import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'package:back_in_249/core/config/hive_config.dart';
import 'package:back_in_249/models/post.dart';
import 'package:back_in_249/data/local/database_helper.dart';

/// Wraps the Firestore + Hive dual-write logic that used to live inline in
/// [PostNotifier] (features/feed/providers/post_provider.dart), where every
/// create/update/delete/list operation manually kept both stores in sync.
/// This is pure data access -- it never touches Riverpod state; the notifier
/// still owns state transitions and calls these methods to get data or
/// perform writes.
class PostRepository {
  /// Posts per feed page (the first page and each "load more").
  static const feedPageSize = 30;

  /// Whether older posts exist beyond the page [fetchFollowingPosts] last returned.
  bool feedHasMore = false;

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
  ///
  /// Reads one page, newest first: [feedPageSize] posts, or the next
  /// [feedPageSize] older than [before] when paging. Each group of 30 followed
  /// accounts is asked for its newest page and the groups are merged, which
  /// gives the same result as one big query. [feedHasMore] says whether older
  /// posts remain. Needs the (userId, timestamp desc) composite index in
  /// firestore.indexes.json.
  Future<List<PostModel>?> fetchFollowingPosts(String currentUserId,
      {DateTime? before}) async {
    // We're online here, so first replay anything queued while offline;
    // otherwise a post deleted offline would reappear in this very fetch.
    if (before == null) {
      try {
        await flushPendingOps(currentUserId);
      } catch (e) {
        debugPrint('Could not flush pending post operations: $e');
      }
    }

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
      Query query = _firestore.collection('posts').where('userId', whereIn: chunk);
      if (before != null) {
        // Inclusive: posts sharing the boundary timestamp are not skipped;
        // the caller drops the ones it already has.
        query = query.where('timestamp',
            isLessThanOrEqualTo: Timestamp.fromDate(before));
      }
      // One extra post tells us whether another page exists.
      final QuerySnapshot snapshot = await query
          .orderBy('timestamp', descending: true)
          .limit(feedPageSize + 1)
          .get();
      remotePosts.addAll(snapshot.docs.map((doc) =>
          PostModel.fromDoc(doc.id, doc.data() as Map<String, dynamic>)));
    }
    // Defensive: never return the same post twice, and never show a post
    // whose delete is queued but couldn't be sent yet.
    final pendingDeletes = await _pendingIdsFor('delete');
    final seenIds = <String>{};
    remotePosts.retainWhere(
        (p) => !pendingDeletes.contains(p.id) && seenIds.add(p.id));
    remotePosts.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    feedHasMore = remotePosts.length > feedPageSize;
    if (feedHasMore) {
      remotePosts.removeRange(feedPageSize, remotePosts.length);
    }

    return await _cleanImagelessPosts(remotePosts);
  }

  /// Writes one post back to the local cache (e.g. after its reactions change).
  Future<void> updateCachedPost(PostModel post) => _dbHelper.updatePost(post);

  /// Makes the local cache mirror [posts] (the latest full server result):
  /// cached posts no longer on the server -- deleted, or from someone since
  /// unfollowed -- are dropped, except posts created offline that haven't been
  /// pushed yet. This replaces the old sync step that read the *entire* posts
  /// collection just to learn which ids still exist.
  Future<void> replaceCachedPosts(List<PostModel> posts) async {
    final keep = <String>{
      ...posts.map((p) => p.id),
      ...await _pendingIdsFor('create'),
    };
    await _dbHelper.cleanUpPosts(keep.toList());
    await _dbHelper.insertPosts(posts);
  }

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

  // ---- Offline operation queue -------------------------------------------
  //
  // Creates, edits and deletes done while offline used to touch only the local
  // cache: an offline delete was silently undone by the next fetch, and the
  // old sync pushed whole cached posts back up (clobbering other users'
  // reactions with stale counts). Now each offline change is recorded as a
  // small op keyed by post id and replayed, field-limited, on reconnect.

  Future<Box> _ops() async => Hive.isBoxOpen(HiveConfig.pendingPostOpsBox)
      ? Hive.box(HiveConfig.pendingPostOpsBox)
      : await Hive.openBox(HiveConfig.pendingPostOpsBox);

  Future<Set<String>> _pendingIdsFor(String op) async {
    try {
      final ops = await _ops();
      return {
        for (final key in ops.keys)
          if (ops.get(key) is Map && (ops.get(key) as Map)['op'] == op)
            key.toString()
      };
    } catch (_) {
      return {};
    }
  }

  /// Creates [post] in Firestore (when online) and always caches it locally.
  /// The document id is [post].id, so the stored `id` field, the document id,
  /// the local cache key and the user's `posts` list all agree. (It used to
  /// call `.add()`, which assigned a different id and left every layer with a
  /// different one -- the source of duplicate posts and failing deletes.)
  /// Offline, the post is cached and queued for [flushPendingOps].
  Future<PostModel> createPost(PostModel post, {required bool hasInternet}) async {
    if (hasInternet) {
      await _firestore.collection('posts').doc(post.id).set(post.toMap());
      await _firestore.collection('users').doc(post.userId).update({
        'posts': FieldValue.arrayUnion([post.id])
      });
    } else {
      await (await _ops()).put(post.id, {'op': 'create', 'userId': post.userId});
    }
    await _dbHelper.createPost(post);
    return post;
  }

  /// Saves an edited post. Only the user-editable fields (caption, location)
  /// are written: sending the whole post would overwrite `emojis` and
  /// `totalReactions` with whatever (possibly stale) copy this device holds.
  Future<void> editPost(PostModel post, {required bool hasInternet}) async {
    if (hasInternet) {
      await _firestore.collection('posts').doc(post.id).update({
        'caption': post.caption,
        'location': post.location,
      });
    } else {
      final ops = await _ops();
      final existing = ops.get(post.id);
      // A post created offline is pushed whole from the cache when it syncs,
      // so its edit needs no op of its own.
      if (!(existing is Map && existing['op'] == 'create')) {
        await ops.put(post.id, {'op': 'edit', 'userId': post.userId});
      }
    }
    await _dbHelper.updatePost(post);
  }

  Future<void> deletePost(PostModel post, {required bool hasInternet}) async {
    final ops = await _ops();
    if (hasInternet) {
      await _deleteRemote(post.id, post.userId, post.image);
      await ops.delete(post.id); // drop any queued op for this post
    } else {
      final existing = ops.get(post.id);
      if (existing is Map && existing['op'] == 'create') {
        // Created and deleted without ever reaching the server.
        await ops.delete(post.id);
      } else {
        await ops.put(post.id, {
          'op': 'delete',
          'userId': post.userId,
          'images': List<String>.from(post.image),
        });
      }
    }
    await _deleteFromLocalDatabase(post);
  }

  Future<void> deleteFromFirestore(PostModel post) =>
      _deleteRemote(post.id, post.userId, post.image);

  /// Deletes a post from Firestore and Storage.
  ///
  /// Order matters: the document goes FIRST. It used to be images first, so a
  /// failed document delete (permissions, network) left a post that still
  /// existed but whose images were already gone. The document delete is the
  /// step whose failure must be reported; the rest is cleanup that must not
  /// turn a successful delete into an error.
  Future<void> _deleteRemote(
      String postId, String userId, List<String> images) async {
    final docRef = _firestore.collection('posts').doc(postId);
    // Deleting a non-existent doc is denied by the rules (they read the
    // stored owner), so an already-deleted post must not be attempted again.
    if ((await docRef.get()).exists) {
      await docRef.delete();
    }

    try {
      await _firestore.collection('users').doc(userId).update({
        'posts': FieldValue.arrayRemove([postId]),
      });
    } catch (e) {
      debugPrint('Could not remove $postId from the user post list: $e');
    }

    await _deleteStorageFiles(postId, images);
  }

  /// Best-effort removal of a post's images; never throws.
  Future<void> _deleteStorageFiles(String postId, List<String> images) async {
    if (images.isNotEmpty) {
      for (final imageUrl in images) {
        if (imageUrl.isEmpty) continue;
        try {
          Reference fileRef;
          try {
            fileRef = _storage.refFromURL(imageUrl);
          } catch (_) {
            // Fallback: extract filename from URL and build a ref (legacy behavior)
            final uri = Uri.parse(imageUrl);
            final decodedPath = Uri.decodeFull(uri.path);
            final fileName =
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
      return;
    }

    // No image URLs on the post: clear anything under its conventional folder.
    try {
      final listResult =
          await _storage.ref().child('images/posts/$postId').listAll();
      for (final itemRef in listResult.items) {
        try {
          await itemRef.delete();
        } catch (e) {
          debugPrint('Error deleting item ${itemRef.fullPath}: $e');
        }
      }
    } catch (e) {
      debugPrint('No storage cleanup for post $postId: $e');
    }
  }

  /// Replays the offline operations recorded for [userId]. Each op is
  /// field-limited and independent: one that fails stays queued for the next
  /// sync, and ops for other signed-in users are left alone.
  Future<void> flushPendingOps(String userId) async {
    final ops = await _ops();
    for (final key in ops.keys.toList()) {
      final raw = ops.get(key);
      if (raw is! Map) {
        await ops.delete(key);
        continue;
      }
      final op = Map<String, dynamic>.from(raw);
      if (op['userId'] != userId) continue;
      final postId = key.toString();

      try {
        switch (op['op']) {
          case 'delete':
            await _deleteRemote(
                postId, userId, List<String>.from(op['images'] ?? const []));
            break;
          case 'create':
            final local = _dbHelper.getCachedPost(postId);
            if (local != null) {
              await _firestore
                  .collection('posts')
                  .doc(postId)
                  .set(local.toMap());
              await _firestore.collection('users').doc(userId).update({
                'posts': FieldValue.arrayUnion([postId]),
              });
            }
            break;
          case 'edit':
            final local = _dbHelper.getCachedPost(postId);
            if (local != null) {
              try {
                await _firestore.collection('posts').doc(postId).update({
                  'caption': local.caption,
                  'location': local.location,
                });
              } on FirebaseException catch (e) {
                // Deleted elsewhere in the meantime: nothing left to edit.
                if (e.code != 'not-found') rethrow;
              }
            }
            break;
        }
        await ops.delete(key);
      } catch (e) {
        debugPrint('Pending $postId ${op['op']} failed, will retry: $e');
      }
    }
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

  /// Pushes offline changes made by [userId] to Firestore. Cache cleanup now
  /// happens in [replaceCachedPosts] from the regular feed fetch, so there is
  /// no longer a read of the whole `posts` collection here.
  Future<void> syncWithFirebase(String userId) => flushPendingOps(userId);

  Future<void> reportPost(String postId, String reportedBy, String report) {
    return _firestore.collection('reported_posts').add({
      'postId': postId,
      'reportedBy': reportedBy,
      'report': report,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }
}
