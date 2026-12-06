import 'dart:math' show min;

import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:back_in_249/models/post.dart';

class FirestoreService {
  FirebaseFirestore? _dbOverride;
  FirebaseFirestore get _db => _dbOverride ??= FirebaseFirestore.instance;

  Future<List<String>> getUserBookmarkedPosts(String userId) async {
    final snapshot = await _db.collection('users').doc(userId).get();
    final data = snapshot.data() ?? {};
    return List<String>.from(data['bookmarks'] ?? []);
  }

  Future<DocumentSnapshot> getPostById(String postId) async {
    return await _db.collection('posts').doc(postId).get();
  }

  /// Fetches multiple posts in a single batch using Firestore's whereIn.
  /// Handles chunking automatically when there are more than 30 IDs.
  Future<List<PostModel>> getPostsByIds(List<String> postIds) async {
    if (postIds.isEmpty) return [];
    final results = <PostModel>[];
    for (var i = 0; i < postIds.length; i += 30) {
      final chunk = postIds.sublist(i, min(i + 30, postIds.length));
      final snapshot = await _db
          .collection('posts')
          .where(FieldPath.documentId, whereIn: chunk)
          .get();
      results.addAll(
        snapshot.docs
            .map((doc) => PostModel.fromDoc(doc.id, doc.data()))
            .where((p) => p.image.isNotEmpty),
      );
    }
    return results;
  }
}
