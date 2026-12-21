import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/legacy.dart';

import 'package:back_in_249/models/post.dart';

enum PostSortMode { trending, recent }

class SuggestedPostsState {
  final List<PostModel> posts;
  final bool isLoading;
  final bool isLoadingMore;
  final bool hasMore;
  final PostSortMode sortMode;
  final String? error;

  const SuggestedPostsState({
    this.posts = const [],
    this.isLoading = false,
    this.isLoadingMore = false,
    this.hasMore = true,
    this.sortMode = PostSortMode.trending,
    this.error,
  });

  SuggestedPostsState copyWith({
    List<PostModel>? posts,
    bool? isLoading,
    bool? isLoadingMore,
    bool? hasMore,
    PostSortMode? sortMode,
    String? error,
  }) {
    return SuggestedPostsState(
      posts: posts ?? this.posts,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasMore: hasMore ?? this.hasMore,
      sortMode: sortMode ?? this.sortMode,
      error: error,
    );
  }
}

class SuggestedPostsNotifier extends StateNotifier<SuggestedPostsState> {
  SuggestedPostsNotifier({FirebaseFirestore? firestore, FirebaseAuth? auth})
      : _firestoreOverride = firestore,
        _authOverride = auth,
        super(const SuggestedPostsState()) {
    loadInitial();
  }

  FirebaseFirestore? _firestoreOverride;
  FirebaseAuth? _authOverride;
  FirebaseFirestore get _firestore =>
      _firestoreOverride ??= FirebaseFirestore.instance;
  FirebaseAuth get _auth => _authOverride ??= FirebaseAuth.instance;
  // First screen asks for up to 100 posts; later pages are smaller.
  static const int _initialSize = 100;
  static const int _pageSize = 50;
  // Posts are read straight from the collection (newest or most reacted
  // first) with one cursor. Posts of private accounts and your own are
  // dropped on the client, so a page can come back shorter than asked for;
  // "no more" is decided by the raw page, not the filtered one.
  DocumentSnapshot? _cursor;
  bool _exhausted = false;
  Set<String>? _privateUserIds;

  Future<Set<String>> _getPrivateUserIds() async {
    if (_privateUserIds != null) return _privateUserIds!;
    final snapshot = await _firestore
        .collection('users')
        .where('isPrivate', isEqualTo: true)
        .get();
    return _privateUserIds = snapshot.docs.map((d) => d.id).toSet();
  }

  Future<void> loadInitial() async {
    if (!mounted) return;
    state = state.copyWith(isLoading: true, posts: [], error: null);
    _cursor = null;
    _exhausted = false;
    try {
      final posts = await _fetchPage();
      if (!mounted) return;
      state = state.copyWith(
        posts: posts,
        isLoading: false,
        hasMore: !_exhausted,
      );
    } catch (e) {
      if (!mounted) return;
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> loadMore() async {
    if (!mounted) return;
    if (state.isLoadingMore || !state.hasMore || state.isLoading) return;
    state = state.copyWith(isLoadingMore: true);
    try {
      final posts = await _fetchPage();
      if (!mounted) return;
      state = state.copyWith(
        posts: _merge(state.posts, posts),
        isLoadingMore: false,
        hasMore: !_exhausted,
      );
    } catch (e) {
      if (!mounted) return;
      state = state.copyWith(isLoadingMore: false, error: e.toString());
    }
  }

  Future<void> setSortMode(PostSortMode mode) async {
    if (state.sortMode == mode) return;
    state = state.copyWith(sortMode: mode);
    await loadInitial();
  }

  // Called at app startup to show cached preloaded posts before the first
  // Firestore query completes (only applies when the provider is still empty).
  void seedPosts(List<PostModel> preloaded) {
    if (!mounted || !state.isLoading || state.posts.isNotEmpty) return;
    final valid = preloaded.where((p) => p.image.isNotEmpty).toList();
    if (valid.isNotEmpty) state = state.copyWith(posts: valid);
  }

  void refresh() {
    _privateUserIds = null;
    loadInitial();
  }

  List<PostModel> _merge(List<PostModel> a, List<PostModel> b) {
    final seen = a.map((p) => p.id).toSet();
    return [...a, ...b.where((p) => seen.add(p.id))];
  }

  Future<List<PostModel>> _fetchPage() async {
    final me = _auth.currentUser?.uid;
    if (me == null) return [];
    final isInitial = _cursor == null;
    final limit = isInitial ? _initialSize : _pageSize;
    final trending = state.sortMode == PostSortMode.trending;

    final privateIds = await _getPrivateUserIds();
    Query<Map<String, dynamic>> query = _firestore
        .collection('posts')
        .orderBy(trending ? 'totalReactions' : 'timestamp', descending: true)
        .limit(limit);
    if (_cursor != null) query = query.startAfterDocument(_cursor!);
    final snapshot = await query.get();
    if (snapshot.docs.isNotEmpty) _cursor = snapshot.docs.last;
    if (snapshot.docs.length < limit) _exhausted = true;

    return snapshot.docs
        .map((doc) => PostModel.fromDoc(doc.id, doc.data()))
        .where((p) =>
            p.image.isNotEmpty &&
            p.userId != me &&
            !privateIds.contains(p.userId))
        .toList();
  }
}

final suggestedPostsProvider =
    StateNotifierProvider<SuggestedPostsNotifier, SuggestedPostsState>(
  (ref) => SuggestedPostsNotifier(),
);
