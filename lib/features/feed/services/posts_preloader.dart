import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:back_in_249/models/post.dart';

class PostPreloader {
  static Future<List<PostModel>> loadPublicPosts() async {
    try {
      final firestore = FirebaseFirestore.instance;
      
      final usersSnapshot = await firestore
          .collection('users')
          .where('isPrivate', isEqualTo: false)
          .limit(20) // Limit the number of users to process
          .get();

      final publicUserDocs = usersSnapshot.docs.where((doc) {
        final posts = doc.data()['posts'];
        return posts is List && posts.isNotEmpty;
      }).toList();

      if (publicUserDocs.isEmpty) {
        return [];
      }

      final publicUserIds = publicUserDocs.map((doc) => doc.id).toList();
      List<PostModel> result = [];

      // Use parallel processing with limits
      final batchSize = 5;
      for (var i = 0; i < publicUserIds.length; i += batchSize) {
        final batch = publicUserIds.sublist(i, i + batchSize > publicUserIds.length ? publicUserIds.length : i + batchSize);
        
        final batchResults = await Future.wait(
          batch.map((userId) => _loadUserTopPost(userId)),
        );
        
        result.addAll(batchResults.where((post) => post != null).cast<PostModel>());
      }

      return result;
    } catch (e) {
      return [];
    }
  }

  static Future<PostModel?> _loadUserTopPost(String userId) async {
    try {
      final firestore = FirebaseFirestore.instance;
      final postsSnapshot = await firestore
          .collection('posts')
          .where('userId', isEqualTo: userId)
          .orderBy('totalReactions', descending: true)
          .limit(1)
          .get();

      if (postsSnapshot.docs.isNotEmpty) {
        final doc = postsSnapshot.docs.first;
        return PostModel.fromDoc(doc.id, doc.data());
      }
    } catch (e) {
      return null;
    }
    return null;
  }
}