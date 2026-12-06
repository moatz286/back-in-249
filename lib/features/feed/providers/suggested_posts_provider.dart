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
  static const int _pageSize = 20;
  DocumentSnapshot? _lastDoc;
  List<String>? _cachedPublicUserIds;

  Future<List<String>> _getPublicUserIds() async {
    if (_cachedPublicUserIds != null) return _cachedPublicUserIds!;
    final currentUserId = _auth.currentUser?.uid;
    final snapshot = await _firestore
        .collection('users')
        .where('isPrivate', isEqualTo: false)
        .limit(100)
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
    _lastDoc = null;
    try {
      final posts = await _fetchPage();
      if (!mounted) return;
      state = state.copyWith(
        posts: posts,
        isLoading: false,
        hasMore: posts.length >= _pageSize,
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
        posts: [...state.posts, ...posts],
        isLoadingMore: false,
        hasMore: posts.length >= _pageSize,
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

  Future<List<PostModel>> _fetchPage() async {
    if (_auth.currentUser == null) return [];
    final publicUserIds = await _getPublicUserIds();
    if (publicUserIds.isEmpty) return [];

    // Firestore whereIn supports a maximum of 30 items per query
    final queryIds = publicUserIds.take(30).toList();
    final orderField =
        state.sortMode == PostSortMode.trending ? 'totalReactions' : 'timestamp';

    Query<Map<String, dynamic>> query = _firestore
        .collection('posts')
        .where('userId', whereIn: queryIds)
        .orderBy(orderField, descending: true)
        .limit(_pageSize);

    if (_lastDoc != null) {
      query = query.startAfterDocument(_lastDoc!);
    }

    final snapshot = await query.get();
    if (snapshot.docs.isNotEmpty) _lastDoc = snapshot.docs.last;

    return snapshot.docs
        .map((doc) => PostModel.fromDoc(doc.id, doc.data()))
        .where((p) => p.image.isNotEmpty)
        .toList();
  }
}

final suggestedPostsProvider =
    StateNotifierProvider<SuggestedPostsNotifier, SuggestedPostsState>(
  (ref) => SuggestedPostsNotifier(),
);
