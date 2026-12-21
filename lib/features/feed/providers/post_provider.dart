import 'dart:async';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:back_in_249/models/post.dart';
import 'package:back_in_249/data/repositories/post_repository.dart';
import 'package:back_in_249/core/connectivity/internet_connection_provider.dart';

// Define the state for PostProvider
class PostState {
  final List<PostModel> postsFromFollowers;
  final List<PostModel> publicPosts; // Add this line
  final bool isLoading;
  final bool isBookmarked;
  final String errorMessage;

  /// False until the first fetch has finished, so the feed can show its
  /// loading skeleton instead of flashing the "no posts yet" message.
  final bool hasLoaded;

  /// Older posts exist beyond what is loaded; the feed shows a footer that
  /// loads the next page.
  final bool hasMore;

  PostState({
    required this.postsFromFollowers,
    this.publicPosts = const [], // Initialize empty list
    this.isLoading = false,
    this.isBookmarked = false,
    this.errorMessage = '',
    this.hasLoaded = false,
    this.hasMore = false,
  });

  PostState copyWith({
    List<PostModel>? postsFromFollowers,
    List<PostModel>? publicPosts, // Add this
    bool? isLoading,
    bool? isBookmarked,
    String? errorMessage,
    bool? hasLoaded,
    bool? hasMore,
  }) {
    return PostState(
      postsFromFollowers: postsFromFollowers ?? this.postsFromFollowers,
      publicPosts: publicPosts ?? this.publicPosts, // Add this
      isLoading: isLoading ?? this.isLoading,
      isBookmarked: isBookmarked ?? this.isBookmarked,
      errorMessage: errorMessage ?? this.errorMessage,
      hasLoaded: hasLoaded ?? this.hasLoaded,
      hasMore: hasMore ?? this.hasMore,
    );
  }
}

// Create a StateNotifier for PostProvider
class PostNotifier extends StateNotifier<PostState> {
  // Resolved lazily (rather than as eager field initializers) so tests can
  // inject fakes via the constructor without ever touching the real
  // Firebase singletons.
  FirebaseAuth? _authOverride;
  final FirebaseFirestore? _firestoreOverride;
  final FirebaseStorage? _storageOverride;
  PostRepository? _repositoryOverride;
  FirebaseAuth get _auth => _authOverride ??= FirebaseAuth.instance;
  // Owns the Firestore + Hive dual-write logic; passed this notifier's raw
  // (possibly test-injected, possibly null) overrides so a test that
  // overrides firestore/storage on the notifier keeps working without also
  // having to inject a repository, and constructing the repository never
  // forces the real Firebase singletons to resolve.
  PostRepository get _repository => _repositoryOverride ??=
      PostRepository(firestore: _firestoreOverride, storage: _storageOverride);
  final Ref _ref;
  PostNotifier(
    this._ref, {
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
    FirebaseStorage? storage,
    PostRepository? postRepository,
    // Tests can disable this to avoid spinning up the real
    // internetConnectionProvider, which performs an actual network check.
    bool listenForConnectivity = true,
  })  : _authOverride = auth,
        _firestoreOverride = firestore,
        _storageOverride = storage,
        _repositoryOverride = postRepository,
        super(PostState(postsFromFollowers: [])) {
    fetchPosts();
    if (listenForConnectivity) {
      _listenForConnectionChanges();
    }
  }

  DateTime? _lastConnectivitySync;

  void _listenForConnectionChanges() {
    _ref.listen<bool>(internetConnectionProvider, (previous, next) {
      if (next && !(previous ?? false)) {
        // Connection restored, sync data with Firebase -- but only if we
        // haven't just done so. The underlying connectivity checker polls
        // and can flap (false->true->false->true) in quick succession on a
        // weak connection, and without this guard every flap re-ran
        // fetchPosts() and rebuilt the whole feed.
        final now = DateTime.now();
        if (_lastConnectivitySync != null &&
            now.difference(_lastConnectivitySync!) <
                const Duration(seconds: 30)) {
          return;
        }
        _lastConnectivitySync = now;
        syncWithFirebase();
      }
    });
  }

  void reset() {
    state = PostState(
        postsFromFollowers: []); // Reset theprofile state to its initial value
  }

  Stream<List<PostModel>> watchPublicPosts() => _repository.watchPublicPosts();

  Future<void>? _inFlight;

  /// Loads the feed. Concurrent callers (the notifier's own start-up fetch and
  /// the Feed page's initState, a refresh, a reconnect sync...) share one
  /// in-flight request instead of racing and re-rendering the feed twice.
  Future<void> fetchPosts() =>
      _inFlight ??= _fetchPosts().whenComplete(() => _inFlight = null);

  Future<void> _fetchPosts() async {
    state = state.copyWith(isLoading: true, errorMessage: '');
    try {
      final User? firebaseUser = _auth.currentUser;
      if (firebaseUser == null) {
        state = state.copyWith(isLoading: false, hasLoaded: true);
        return;
      }

      // Optimistic: show valid local posts immediately while the network
      // loads, but only on a cold start (state currently empty). Doing this
      // unconditionally on every call -- including the periodic refetches
      // triggered by connectivity flapping below -- clobbered posts already
      // on screen with a possibly-stale cached copy for a frame before the
      // network response corrected it, which is what caused every card's
      // name/bio to flicker repeatedly.
      if (state.postsFromFollowers.isEmpty) {
        final cachedPosts = await _repository.readCachedPosts();
        // Same newest-first order as the network result, so the feed doesn't
        // visibly reshuffle when the fresh data arrives.
        final validCached =
            cachedPosts.where((p) => p.image.isNotEmpty).toList()
              ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
        if (validCached.isNotEmpty) {
          state = state.copyWith(postsFromFollowers: validCached);
        }
      }

      final bool hasInternet = _ref.read(internetConnectionProvider);

      if (hasInternet) {
        final validPosts = await _repository.fetchFollowingPosts(firebaseUser.uid);

        if (validPosts != null) {
          await _repository.replaceCachedPosts(validPosts);
          state = state.copyWith(
              postsFromFollowers: validPosts,
              isLoading: false,
              hasLoaded: true,
              hasMore: _repository.feedHasMore);
        } else {
          state = state.copyWith(isLoading: false, hasLoaded: true);
        }
      } else {
        // Offline: already showing cached data, just clear the loading flag.
        state = state.copyWith(isLoading: false, hasLoaded: true);
      }
    } catch (error) {
      state = state.copyWith(
        errorMessage: "Error fetching posts: ${error.toString()}",
        isLoading: false,
        hasLoaded: true,
      );
    }
  }

  bool _loadingMore = false;

  /// Loads the next page of older posts and appends it. On a failure paging
  /// stops (pull to refresh starts over), so a broken connection can't loop.
  Future<void> loadMore() async {
    if (_loadingMore || !state.hasMore || state.isLoading) return;
    final user = _auth.currentUser;
    if (user == null || !_ref.read(internetConnectionProvider)) return;
    final loaded = state.postsFromFollowers;
    if (loaded.isEmpty) return;
    _loadingMore = true;
    try {
      final oldest = loaded
          .map((p) => p.timestamp)
          .reduce((a, b) => a.isBefore(b) ? a : b);
      final older =
          await _repository.fetchFollowingPosts(user.uid, before: oldest);
      if (older == null) {
        state = state.copyWith(hasMore: false);
        return;
      }
      final known = state.postsFromFollowers.map((p) => p.id).toSet();
      final fresh = older.where((p) => !known.contains(p.id)).toList();
      state = state.copyWith(
        postsFromFollowers: [...state.postsFromFollowers, ...fresh],
        // A page with nothing new means we are at the end (or stuck on one
        // shared timestamp): stop rather than ask again.
        hasMore: fresh.isNotEmpty && _repository.feedHasMore,
      );
    } catch (e) {
      debugPrint('Could not load more posts: $e');
      state = state.copyWith(hasMore: false);
    } finally {
      _loadingMore = false;
    }
  }

  /// Applies a reaction change to the matching post in place (feed state and
  /// local cache). Replaces refetching the whole feed after every reaction.
  /// A no-op if the post isn't in the feed (e.g. opened from a link).
  void applyReaction(
      String postId, Map<String, dynamic> emojis, int totalReactions) {
    final index = state.postsFromFollowers.indexWhere((p) => p.id == postId);
    if (index == -1) return;

    final updated = state.postsFromFollowers[index]
        .copyWith(emojis: emojis, totalReactions: totalReactions);
    final posts = [...state.postsFromFollowers]..[index] = updated;
    state = state.copyWith(postsFromFollowers: posts);
    unawaited(_repository.updateCachedPost(updated).catchError(
        (Object e) => debugPrint('Could not cache reaction update: $e')));
  }

  /// Message from the last failed operation ('' if none).
  String get lastError => state.errorMessage;

  /// Creates [post]. Returns true on success; on failure, [PostState.errorMessage]
  /// is set and false is returned so callers don't report a false success.
  Future<bool> addPost(PostModel post) async {
    state = state.copyWith(isLoading: true, errorMessage: '');
    try {
      final hasInternet = _ref.read(internetConnectionProvider);
      final created =
          await _repository.createPost(post, hasInternet: hasInternet);

      // Newest first, and never twice: drop any entry with the same id (e.g.
      // a refetch that landed while the upload was finishing).
      state = state.copyWith(postsFromFollowers: [
        created,
        ...state.postsFromFollowers.where((p) => p.id != created.id),
      ]);
      return true;
    } catch (error) {
      state = state.copyWith(
          errorMessage: "Error adding post: ${error.toString()}");
      return false;
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  /// Saves an edited post and updates it in place in the feed. Returns true
  /// on success.
  Future<bool> editPost(PostModel post) async {
    state = state.copyWith(isLoading: true, errorMessage: '');
    try {
      final hasInternet = _ref.read(internetConnectionProvider);
      await _repository.editPost(post, hasInternet: hasInternet);
      state = state.copyWith(
        postsFromFollowers: [
          for (final p in state.postsFromFollowers) p.id == post.id
              ? p.copyWith(caption: post.caption, location: post.location)
              : p
        ],
      );
      return true;
    } catch (error) {
      state = state.copyWith(
          errorMessage: "Error editing post: ${error.toString()}");
      return false;
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  /// Deletes [post]. Returns true only if it was actually deleted; on failure
  /// the post stays in the feed and [PostState.errorMessage] is set.
  Future<bool> deletePost(PostModel post) async {
    state = state.copyWith(isLoading: true, errorMessage: '');
    try {
      final hasInternet = _ref.read(internetConnectionProvider);
      await _repository.deletePost(post, hasInternet: hasInternet);

      state = state.copyWith(
        postsFromFollowers:
            state.postsFromFollowers.where((p) => p.id != post.id).toList(),
        isLoading: false,
      );
      return true;
    } catch (error) {
      state = state.copyWith(
        errorMessage: "Error deleting post: ${error.toString()}",
        isLoading: false,
      );
      return false;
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

      await _repository.syncWithFirebase(user.uid);
      await fetchPosts();
    } catch (error) {
      state = state.copyWith(
          errorMessage: "Error syncing with Firebase: ${error.toString()}");
    }
  }

  Future<void> reportPost(String postId, String report) async {
    final currentUserId = _auth.currentUser?.uid;
    if (currentUserId == null) return;
    try {
      await _repository.reportPost(postId, currentUserId, report);
    } catch (error) {
      state = state.copyWith(
          errorMessage: "Error reporting post: ${error.toString()}");
    }
  }
}

//  a Riverpod provider for PostNotifier
final postProvider = StateNotifierProvider<PostNotifier, PostState>((ref) {
  return PostNotifier(ref);
});

// New provider for public posts (used in SearchPage)
final publicPosts = StreamProvider.autoDispose<List<PostModel>>((ref) {
  return ref.read(postProvider.notifier).watchPublicPosts();
});
