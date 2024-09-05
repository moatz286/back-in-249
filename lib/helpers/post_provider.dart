import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/post.dart';

class PostProvider with ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<PostModel> _posts = [];
  List<PostModel> _postsFromFollowers = [];
  List<PostModel> get posts => _posts;
  List<PostModel> get postsFromFollowers => _postsFromFollowers;
  bool _isLoading = true;
  bool get isLoading => _isLoading;

  PostProvider() {
    fetchPosts();
    fetchPostsForFollowing();
  }

  void fetchPosts() async {
    try {
      QuerySnapshot snapshot =
          await FirebaseFirestore.instance.collection('posts').get();
      _posts =
          snapshot.docs.map((doc) => PostModel.fromFirestore(doc)).toList();
    } catch (error) {
      // Handle errors
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchPostsForFollowing() async {
    User? firebaseUser = _auth.currentUser;

    if (firebaseUser != null) {
      DocumentSnapshot<Map<String, dynamic>> userDoc =
          await _firestore.collection('users').doc(firebaseUser.uid).get();

      if (userDoc.exists) {
        List<dynamic> following = userDoc.data()!['following'] ?? [];

        // Fetch posts from users being followed
        if (following.isNotEmpty) {
          QuerySnapshot<Map<String, dynamic>> postsSnapshot;
          postsSnapshot = await _firestore
              .collection('posts')
              .where('userId', whereIn: following)
              // Order by timestamp if needed
              .orderBy('timestamp', descending: true)
              .get();
          _postsFromFollowers = postsSnapshot.docs.map((
            doc,
          ) {
            var post = doc.data();
            // print(post);
            return PostModel(
              id: doc.id,
              userId: doc.data()['userId'],
              // content: doc.data()['content'],
              timestamp: (post['timestamp'] as Timestamp).toDate(),
              image: List<String>.from(post['image']),
              location: post['location'],
              likes: List<String>.from(post['likes']),
              caption: post['caption'],
            );
          }).toList();
        }

        notifyListeners();
      }
    }
  }

  Stream<List<PostModel>> get postsStream =>
      Stream.periodic(const Duration(seconds: 1), (_) => posts);
}