import 'package:flutter/material.dart';

import 'firestore_service.dart';

class EmojisProvider with ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  Map<String, String> _postEmojis = {};
  
  Map<String, String> get postEmojis => _postEmojis;

  Future<void> reactToPost(String userId, String postId, String emoji) async {
    await _firestoreService.reactToPost(userId, postId, emoji);
    await fetchPostReactions(postId); // Refresh reactions after adding
  }

  Future<void> removeReaction(String userId, String postId) async {
    await _firestoreService.removeReaction(userId, postId);
    await fetchPostReactions(postId); // Refresh reactions after removing
  }

  Future<void> fetchPostReactions(String postId) async {
    _postEmojis = await _firestoreService.getPostReactions(postId);
    notifyListeners();
  }
}