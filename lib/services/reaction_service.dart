import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/reaction.dart';

class ReactionService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  // Add reaction to a post
  Future<void> addReaction(String postId, String emoji, String userId) async {
    await _firestore.collection('posts').doc(postId).collection('reactions').add({
      'userId': userId,
      'emoji': emoji,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }
  
  // Remove reaction
  Future<void> removeReaction(String postId, String reactionId) async {
    await _firestore.collection('posts').doc(postId).collection('reactions').doc(reactionId).delete();
  }
  
  // Stream of reactions for a post
  Stream<List<Reaction>> getReactionsStream(String postId) {
    return _firestore
        .collection('posts')
        .doc(postId)
        .collection('reactions')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => Reaction.fromMap(doc.data())).toList());
  }
}