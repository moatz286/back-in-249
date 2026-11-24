import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/legacy.dart';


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
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  BookmarkNotifier(this.postId) : super(BookmarkState(isBookmarked: false)) {
    checkIfBookmarked();
  }

  // Check if a post is bookmarked
  Future<void> checkIfBookmarked() async {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId != null) {
      DocumentSnapshot userSnapshot =
          await _firestore.collection('users').doc(userId).get();
      if (userSnapshot.exists) {
        final userData = userSnapshot.data() as Map<String, dynamic>;
        final List bookmarks = userData['bookmarks'] ?? [];
        state = state.copyWith(isBookmarked: bookmarks.contains(postId));
      }
    }
  }

  // Toggle bookmark for a post
  Future<void> toggleBookmark(String userId) async {
    final isBookmarked = state.isBookmarked;
    state = state.copyWith(isBookmarked: !isBookmarked);

    await _firestore.collection('users').doc(userId).update({
      'bookmarks': isBookmarked
          ? FieldValue.arrayRemove([postId])
          : FieldValue.arrayUnion([postId]),
    });
  }
}

final bookmarkProvider = StateNotifierProvider.family<BookmarkNotifier, BookmarkState, String>(
  (ref, postId) => BookmarkNotifier(postId),
);