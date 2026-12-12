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
  // First screen shows up to 100 posts; later pages are smaller.
  static const int _initialSize = 100;
  static const int _pageSize = 50;
  // Firestore whereIn supports at most 30 values, so public users are split
  // into chunks that are queried in parallel, each with its own cursor.
  static const int _chunkSize = 30;
  final Map<int, DocumentSnapshot> _cursors = {};
  final Set<int> _exhausted = {};
  List<String>? _cachedPublicUserIds;

  Future<List<String>> _getPublicUserIds() async {
    if (_cachedPublicUserIds != null) return _cachedPublicUserIds!;
    final currentUserId = _auth.currentUser?.uid;
    final snapshot = await _firestore
        .collection('users')
        .where('isPrivate', isEqualTo: false)
        .limit(120)
        .get();
    _cachedPublicUserIds = snapshot.docs
        .map((doc) => doc.id)
        .where((id) => id != currentUserId)
        .toList();
    return _cachedPublicUserIds!;
  }

  Future<void> loadInitial() async {
    if (!mounted) return;
    state = state.copyWith(isLoading: true, posts: [], error: null);
    _cursors.clear();
    _exhausted.clear();
    try {
      final posts = await _fetchPage();
      if (!mounted) return;
      state = state.copyWith(
        posts: posts,
        isLoading: false,
        hasMore: _exhausted.length < _chunkCount,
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
        hasMore: posts.isNotEmpty && _exhausted.length < _chunkCount,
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
    _cachedPublicUserIds = null;
    loadInitial();
  }

  int get _chunkCount {
    final n = _cachedPublicUserIds?.length ?? 0;
    return (n / _chunkSize).ceil();
  }

  List<PostModel> _merge(List<PostModel> a, List<PostModel> b) {
    final seen = a.map((p) => p.id).toSet();
    return [...a, ...b.where((p) => seen.add(p.id))];
  }

  Future<List<PostModel>> _fetchPage() async {
    if (_auth.currentUser == null) return [];
    final publicUserIds = await _getPublicUserIds();
    if (publicUserIds.isEmpty) return [];

    final isInitial = _cursors.isEmpty && _exhausted.isEmpty;
    final total = isInitial ? _initialSize : _pageSize;
    final chunks = <List<String>>[];
    for (var i = 0; i < publicUserIds.length; i += _chunkSize) {
      chunks.add(publicUserIds.sublist(
          i, (i + _chunkSize).clamp(0, publicUserIds.length)));
    }
    final trending = state.sortMode == PostSortMode.trending;
    final orderField = trending ? 'totalReactions' : 'timestamp';

    final results = await Future.wait([
      for (var i = 0; i < chunks.length; i++)
        if (!_exhausted.contains(i)) _fetchChunk(i, chunks[i], orderField, total),
    ]);

    final all = results.expand((r) => r).toList();
    all.sort((a, b) => trending
        ? b.totalReactions.compareTo(a.totalReactions)
        : b.timestamp.compareTo(a.timestamp));
    return all.where((p) => p.image.isNotEmpty).toList();
  }

  Future<List<PostModel>> _fetchChunk(
      int index, List<String> ids, String orderField, int limit) async {
    try {
      Query<Map<String, dynamic>> query = _firestore
          .collection('posts')
          .where('userId', whereIn: ids)
          .orderBy(orderField, descending: true)
          .limit(limit);
      final cursor = _cursors[index];
      if (cursor != null) query = query.startAfterDocument(cursor);
      final snapshot = await query.get();
      if (snapshot.docs.isNotEmpty) _cursors[index] = snapshot.docs.last;
      if (snapshot.docs.length < limit) _exhausted.add(index);
      return snapshot.docs
          .map((doc) => PostModel.fromDoc(doc.id, doc.data()))
          .toList();
    } catch (_) {
      // One failing chunk shouldn't blank the whole grid.
      _exhausted.add(index);
      return [];
    }
  }
}

final suggestedPostsProvider =
    StateNotifierProvider<SuggestedPostsNotifier, SuggestedPostsState>(
  (ref) => SuggestedPostsNotifier(),
);
