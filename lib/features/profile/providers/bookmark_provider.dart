import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/legacy.dart';

import 'package:back_in_249/data/repositories/user_repository.dart';


class BookmarkState {
  final bool isBookmarked;
  final bool isLoading;
  final String errorMessage;

  BookmarkState({
    this.isBookmarked = false,
    this.isLoading = false,
    this.errorMessage = '',
  });

  BookmarkState copyWith({
    bool? isBookmarked,
    bool? isLoading,
    String? errorMessage,
  }) {
    return BookmarkState(
      isBookmarked: isBookmarked ?? this.isBookmarked,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

class BookmarkNotifier extends StateNotifier<BookmarkState> {
    final String postId;
  final FirebaseFirestore? _firestoreOverride;
  FirebaseAuth? _authOverride;
  FirebaseAuth get _auth => _authOverride ??= FirebaseAuth.instance;
  UserRepository? _userRepoOverride;
  UserRepository get _userRepo =>
      _userRepoOverride ??= UserRepository(firestore: _firestoreOverride);

  BookmarkNotifier(this.postId,
      {FirebaseFirestore? firestore, FirebaseAuth? auth, UserRepository? userRepository})
      : _firestoreOverride = firestore,
        _authOverride = auth,
        _userRepoOverride = userRepository,
        super(BookmarkState(isBookmarked: false)) {
    checkIfBookmarked();
  }

  // Check if a post is bookmarked
  Future<void> checkIfBookmarked() async {
    final userId = _auth.currentUser?.uid;
    if (userId != null) {
      final isBookmarked = await _userRepo.isPostBookmarked(userId, postId);
      state = state.copyWith(isBookmarked: isBookmarked);
    }
  }

  // Toggle bookmark for a post
  Future<void> toggleBookmark(String userId) async {
    final isBookmarked = state.isBookmarked;
    state = state.copyWith(isBookmarked: !isBookmarked);

    await _userRepo.setPostBookmarked(
        userId: userId, postId: postId, bookmarked: !isBookmarked);
  }
}

final bookmarkProvider = StateNotifierProvider.family<BookmarkNotifier, BookmarkState, String>(
  (ref, postId) => BookmarkNotifier(postId),
);