import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../models/post.dart';
import '../helpers/database_helper.dart';
import 'internet_connection_provider.dart';

final publicPostsProvider =
    StreamProvider.autoDispose<List<PostModel>>((ref) async* {
  final firestore = FirebaseFirestore.instance;
  final FirebaseAuth auth = FirebaseAuth.instance;

  final cacheNotifier = ref.read(publicPostsCacheProvider.notifier);
  int page = 0;
  const pageSize = 50;
  // Listen to public users
  if (auth.currentUser == null) {
    yield [];
    return;
  } else {
    await for (final usersSnapshot in firestore
        .collection('users')
        .where('isPrivate', isEqualTo: false)
        .snapshots()) {
      // Filter users with posts count > 0
      final publicUserDocs = usersSnapshot.docs.where((doc) {
        final posts = doc.data()['posts'];
        return posts is List && posts.isNotEmpty;
      }).toList();

      if (publicUserDocs.isEmpty) {
        yield [];
        continue;
      }

      final publicUserIds = publicUserDocs.map((doc) => doc.id).toList();

      List<PostModel> result = [];

      final startIndex = page * pageSize;
      final endIndex = (page + 1) * pageSize;
      final batchUserIds = publicUserIds.sublist(
        startIndex,
        endIndex > publicUserIds.length ? publicUserIds.length : endIndex,
      );

      for (final userId in batchUserIds) {
        final postsSnapshot = await firestore
            .collection('posts')
            .where('userId', isEqualTo: userId)
            .orderBy('totalReactions', descending: true)
            .limit(1)
            .get();

        if (postsSnapshot.docs.isNotEmpty) {
          final firstDoc = postsSnapshot.docs.first.data();
          result.add(PostModel.fromMap(firstDoc));
        }
      }

      cacheNotifier.updateCache(result);
      yield [...result];
      page++;
    }
  }
});

// Define the state for PostProvider
class PostState {
  final List<PostModel> postsFromFollowers;
  final List<PostModel> publicPosts; // Add this line
  final bool isLoading;
  final bool isBookmarked;
  final String errorMessage;

  PostState({
    required this.postsFromFollowers,
    this.publicPosts = const [], // Initialize empty list
    this.isLoading = false,
    this.isBookmarked = false,
    this.errorMessage = '',
  });

  PostState copyWith({
    List<PostModel>? postsFromFollowers,
    List<PostModel>? publicPosts, // Add this
    bool? isLoading,
    bool? isBookmarked,
    String? errorMessage,
  }) {
    return PostState(
      postsFromFollowers: postsFromFollowers ?? this.postsFromFollowers,
      publicPosts: publicPosts ?? this.publicPosts, // Add this
      isLoading: isLoading ?? this.isLoading,
      isBookmarked: isBookmarked ?? this.isBookmarked,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

// Create a StateNotifier for PostProvider
class PostNotifier extends StateNotifier<PostState> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final Ref _ref;
  PostNotifier(this._ref) : super(PostState(postsFromFollowers: [])) {
    fetchPosts();
    _listenForConnectionChanges();
  }

  void _listenForConnectionChanges() {
    _ref.listen<bool>(internetConnectionProvider, (previous, next) {
      if (next && !(previous ?? false)) {
        // Connection restored, sync data with Firebase
        syncWithFirebase();
      }
    });
  }

  void reset() {
    state = PostState(
        postsFromFollowers: []); // Reset theprofile state to its initial value
  }

  Stream<List<PostModel>> watchPublicPosts() {
    return _firestore
        .collection('posts')
        .where('isPrivate', isEqualTo: false)
        .orderBy('timestamp', descending: true)
        .limit(30)
        .snapshots()
        .asyncMap((snapshot) async {
      return snapshot.docs.map((doc) => PostModel.fromMap(doc.data())).toList();
    });
  }

  Future<void> fetchPosts() async {
    state = state.copyWith(isLoading: true, errorMessage: '');
    try {
      final User? firebaseUser = _auth.currentUser;
      if (firebaseUser == null) {
        state = state.copyWith(isLoading: false);
        return;
      }

      // Optimistic: show valid local posts immediately while the network loads.
      // The feed only shows the full loading spinner when postsFromFollowers is
      // empty, so existing cached content stays visible during the refresh.
      final cachedPosts = await DatabaseHelper().readPosts();
      final validCached =
          cachedPosts.where((p) => p.image.isNotEmpty).toList();
      if (validCached.isNotEmpty) {
        state = state.copyWith(postsFromFollowers: validCached);
      }

      final bool hasInternet = _ref.read(internetConnectionProvider);

      if (hasInternet) {
        final userDoc = await _firestore
            .collection('users')
            .doc(firebaseUser.uid)
            .get();

        if (userDoc.exists) {
          final List<dynamic> following =
              List.from(userDoc.data()?['following'] ?? []);
          following.add(firebaseUser.uid);

          final QuerySnapshot snapshot = await _firestore
              .collection('posts')
              .where('userId', whereIn: following)
              .orderBy('timestamp', descending: true)
              .get();

          final remotePosts = snapshot.docs
              .map((doc) =>
                  PostModel.fromMap(doc.data() as Map<String, dynamic>))
              .toList();

          // Purge imageless posts from Firestore + local DB, keep only valid.
          final validPosts = await _cleanImagelessPosts(remotePosts);

          if (validPosts.isNotEmpty) {
            await DatabaseHelper().insertPosts(validPosts);
          }

          state = state.copyWith(
              postsFromFollowers: validPosts, isLoading: false);
        } else {
          state = state.copyWith(isLoading: false);
        }
      } else {
        // Offline: already showing cached data, just clear the loading flag.
        state = state.copyWith(isLoading: false);
      }
    } catch (error) {
      state = state.copyWith(
        errorMessage: "Error fetching posts: ${error.toString()}",
        isLoading: false,
      );
    }
  }

  /// Deletes every imageless post in [posts] from both Firestore and the local
  /// Hive database, then returns only the posts that have at least one image.
  Future<List<PostModel>> _cleanImagelessPosts(List<PostModel> posts) async {
    final imageless = posts.where((p) => p.image.isEmpty).toList();
    if (imageless.isEmpty) {
      return posts.where((p) => p.image.isNotEmpty).toList();
    }

    for (final post in imageless) {
      try {
        await _deletePostFromFirestore(post);
      } catch (e) {
        debugPrint(
            'Cleanup: failed to delete imageless post ${post.id} from Firestore: $e');
      }
      try {
        await DatabaseHelper().deletePostById(post.id);
      } catch (_) {
        // Post was not in local DB – nothing to do.
      }
    }

    debugPrint('Cleaned ${imageless.length} imageless post(s)');
    return posts.where((p) => p.image.isNotEmpty).toList();
  }

  Future<void> addPost(PostModel post) async {
    state = state.copyWith(isLoading: true, errorMessage: '');
    try {
      bool hasInternet = _ref.read(internetConnectionProvider);

      if (hasInternet) {
        // Add post to Firestore when online
        DocumentReference docRef =
            await _firestore.collection('posts').add(post.toMap());
        await _firestore.collection('users').doc(post.userId).update({
          'posts': FieldValue.arrayUnion([docRef.id])
        });
        post = post.copyWith(id: docRef.id);

        // Save post to the local database
        await DatabaseHelper().createPost(post);
      } else {
        // Save post to the local database when offline
        await DatabaseHelper().createPost(post);
      }

      // Update the state with the new post
      state = state
          .copyWith(postsFromFollowers: [...state.postsFromFollowers, post]);
    } catch (error) {
      state = state.copyWith(
          errorMessage: "Error adding post: ${error.toString()}");
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> editPost(PostModel post) async {
    state = state.copyWith(isLoading: true, errorMessage: '');
    try {
      bool hasInternet = _ref.read(internetConnectionProvider);

      if (hasInternet) {
        // Update post in Firestore when online
        await _firestore.collection('posts').doc(post.id).update(post.toMap());
      }

      // Save edited post to the local database
      await DatabaseHelper().updatePost(post);
    } catch (error) {
      state = state.copyWith(
          errorMessage: "Error editing post: ${error.toString()}");
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> deletePost(PostModel post) async {
    state = state.copyWith(isLoading: true, errorMessage: '');
    try {
      bool hasInternet = _ref.read(internetConnectionProvider);

      if (hasInternet) {
        await _deletePostFromFirestore(post);
      }

      await _deletePostFromLocalDatabase(post);

      // Update the state by removing the deleted post
      state = state.copyWith(
        postsFromFollowers:
            state.postsFromFollowers.where((p) => p.id != post.id).toList(),
        isLoading: false,
      );
    } catch (error) {
      state = state.copyWith(
        errorMessage: "Error deleting post: ${error.toString()}",
        isLoading: false,
      );
    }
  }

  Future<void> _deletePostFromFirestore(PostModel post) async {
    try {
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
    } catch (e) {
      rethrow;
    }
  }

  Future<void> _deletePostFromLocalDatabase(PostModel post) async {
    try {
      final dbHelper = DatabaseHelper();

      // Delete the post itself
      await dbHelper.deletePost(post);

      // Clean up related data
      await dbHelper
          .cleanUpPostRelations(post.id); // You'll need to implement this

      debugPrint('Successfully deleted post ${post.id} from local database');
    } catch (e) {
      debugPrint('Error deleting from local database: $e');
      // Consider adding a retry mechanism here
      rethrow;
    }
  }

  Future<void> syncWithFirebase() async {
    bool hasInternet = _ref.read(internetConnectionProvider);
    if (!hasInternet) {
      state = state.copyWith(
          errorMessage: "No internet connection. Syncing is not possible.");
      return;
    }
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw Exception('User not authenticated');
      }

      // Call the cleanup method from UserNotifier
      // Get all post IDs from Firestore
      final firestorePosts = await _firestore.collection('posts').get();
      final firestorePostIds =
          firestorePosts.docs.map((doc) => doc.id).toList();

      // Clean up local posts that don't exist in Firestore
      await DatabaseHelper().cleanUpPosts(firestorePostIds);

      // Rest of your existing syncWithFirebase code
      List<PostModel> localPosts = await DatabaseHelper().readPosts();

      final batch = _firestore.batch();
      for (PostModel localPost in localPosts) {
        if (localPost.userId != user.uid) continue;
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

      await fetchPosts();
    } catch (error) {
      state = state.copyWith(
          errorMessage: "Error syncing with Firebase: ${error.toString()}");
    }
  }

  Future<void> reportPost(String postId, String report) async {
    String currentUserId = _auth.currentUser!.uid;
    try {
      await _firestore.collection('reported_posts').add({
        'postId': postId,
        'reportedBy': currentUserId,
        'report': report,
        'timestamp': FieldValue.serverTimestamp(),
      });
    } catch (error) {
      state = state.copyWith(
          errorMessage: "Error reporting post: ${error.toString()}");
    }
  }
}

// Create a StateNotifier for post caching
class PostCacheNotifier extends StateNotifier<List<PostModel>> {
  PostCacheNotifier() : super([]);

  // Public method to update the cache
  void updateCache(List<PostModel> posts) {
    state = posts;
  }

  // Public method to clear the cache
  void clearCache() {
    state = [];
  }

  // Public method to add a single post
  void addPost(PostModel post) {
    state = [...state, post];
  }

  // Public method to remove a post
  void removePost(String postId) {
    state = state.where((post) => post.id != postId).toList();
  }
}

// Update your provider
final publicPostsCacheProvider =
    StateNotifierProvider<PostCacheNotifier, List<PostModel>>((ref) {
  return PostCacheNotifier();
});
//  a Riverpod provider for PostNotifier
final postProvider = StateNotifierProvider<PostNotifier, PostState>((ref) {
  return PostNotifier(ref);
});

// New provider for public posts (used in SearchPage)
final publicPosts = StreamProvider.autoDispose<List<PostModel>>((ref) {
  return ref.read(postProvider.notifier).watchPublicPosts();
});
