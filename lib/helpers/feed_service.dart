import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/post.dart';
import '../models/user.dart';

class FeedService {
  final FirebaseFirestore firestore;

  FeedService(this.firestore);

  Future<List<PostModel>> getFollowedPosts(String currentUserId) async {
    // Fetch the current user to get the list of followed users
    DocumentSnapshot currentUserDoc = await firestore.collection('users').doc(currentUserId).get();
    UserModel currentUser = UserModel.fromFirestore(currentUserDoc.data() as Map<String, dynamic>);

    // Fetch posts from followed users
    QuerySnapshot postsSnapshot = await firestore.collection('posts')
        .where('userId', whereIn: currentUser.followers)
        .orderBy('timestamp', descending: true)
        .get();

    List<PostModel> posts = postsSnapshot.docs
        .map((doc) => PostModel.fromFirestore(doc.data() as Map<String, dynamic>))
        .toList();

    return posts;
  }
}