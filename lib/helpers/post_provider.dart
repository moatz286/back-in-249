import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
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
        following.add(firebaseUser.uid);

        if (following.isNotEmpty) {
          _firestore
              .collection('posts')
              .where('userId', whereIn: following)
              // Order by timestamp if needed
              .orderBy('timestamp', descending: true)
              .snapshots()
              .listen((snapshot) {
            _postsFromFollowers = snapshot.docs.map((doc) {
              var post = doc.data();
              return PostModel(
                id: doc.id,
                userId: doc.data()['userId'],
                timestamp: (post['timestamp'] as Timestamp).toDate(),
                image: List<String>.from(post['image']),
                location: post['location'],
                emojis: post['emojis'] ?? {},
                caption: post['caption'],
              );
            }).toList();
          });
        }

        notifyListeners();
      }
    }
  }

  Future<void> toggleReaction(
      String postId, String userId, String emoji) async {
    DocumentReference postRef =
        FirebaseFirestore.instance.collection('posts').doc(postId);
    DocumentReference userRef =
        FirebaseFirestore.instance.collection('users').doc(userId);

    // Fetch the current emojis
    DocumentSnapshot postSnapshot = await postRef.get();
    final data = postSnapshot.data() as Map<String, dynamic>?;
    final emojis = data?['emojis'] ?? {};

    // Check if the user has an existing reaction
    String? currentEmoji; // To keep track of the current emoji reacted by user
    emojis.forEach((key, value) {
      if (value['userIds'].contains(userId)) {
        currentEmoji = key; // Found the emoji this user reacted with
      }
    });

    if (currentEmoji != null) {
      if (currentEmoji == emoji) {
        // If the user clicked the same emoji, remove their reaction
        await postRef.update({
          'emojis.$currentEmoji.userIds': FieldValue.arrayRemove([userId]),
        });

        // Update user likes if it was a heart reaction
        if (currentEmoji == "❤️") {
          await userRef.update({
            'likes': FieldValue.arrayRemove([postId]),
          });
        }
      } else {
        // User already reacted with a different emoji, remove that reaction
        await postRef.update({
          'emojis.$currentEmoji.userIds': FieldValue.arrayRemove([userId]),
        });

        // Add the new reaction
        await postRef.set({
          'emojis': {
            emoji: {
              'userIds': FieldValue.arrayUnion([userId])
            }
          },
        }, SetOptions(merge: true));

        // Update user likes if the new emoji is a heart
        if (emoji == "❤️") {
          await userRef.update({
            'likes': FieldValue.arrayUnion([postId]),
          });
        }
      }
    } else {
      // User did not react yet, add their reaction
      await postRef.set({
        'emojis': {
          emoji: {
            'userIds': FieldValue.arrayUnion([userId])
          }
        },
      }, SetOptions(merge: true));

      // Update user likes if the new emoji is a heart
      if (emoji == "❤️") {
        await userRef.update({
          'likes': FieldValue.arrayUnion([postId]),
        });
      }
    }

    notifyListeners(); // Notify listeners about the update
  }

  Stream<List<PostModel>> get postsStream =>
      Stream.periodic(const Duration(seconds: 1), (_) => postsFromFollowers);
}
