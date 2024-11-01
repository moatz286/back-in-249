import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:connectivity/connectivity.dart';
import '../models/post.dart';
import '../helpers/database_helper.dart';

class PostProvider with ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<PostModel> _postsFromFollowers = [];
  List<PostModel> get postsFromFollowers => _postsFromFollowers;
  bool _isLoading = false;
  String _errorMessage = '';

  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;

  PostProvider() {
    fetchPosts();
  }

  Future<void> fetchPosts() async {
    _isLoading = true;
    _errorMessage = ''; // Reset error message
    notifyListeners();

    try {
      User? firebaseUser = _auth.currentUser;
      if (firebaseUser != null) {
        DocumentSnapshot<Map<String, dynamic>> userDoc =
            await _firestore.collection('users').doc(firebaseUser.uid).get();

        if (userDoc.exists) {
          List<dynamic> following =
              List.from(userDoc.data()?['following'] ?? []);
          following.add(firebaseUser.uid);
          QuerySnapshot snapshot = await _firestore
              .collection('posts')
              .where('userId', whereIn: following)
              .orderBy('timestamp', descending: true)
              .get();

          _postsFromFollowers.clear(); // Clear existing before adding new ones
          _postsFromFollowers =
              snapshot.docs.map((doc) => PostModel.fromFirestore(doc)).toList();
          await DatabaseHelper().insertPosts(_postsFromFollowers);
        }
      }
    } catch (error) {
      _errorMessage = error.toString(); // Set error message instead of printing
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> bookmarkPost(String userId, String postId) async {
    _errorMessage = ''; // Reset error message
    DocumentReference userRef = _firestore.collection('users').doc(userId);

    try {
      DocumentSnapshot userSnapshot = await userRef.get();
      final data = userSnapshot.data() as Map<String, dynamic>?;
      final List bookmarks = data?['bookmarks'] ?? [];

      if (bookmarks.contains(postId)) {
        await userRef.update({
          'bookmarks': FieldValue.arrayRemove([postId])
        });
        await DatabaseHelper().removeBookmark(userId, postId);
      } else {
        await userRef.update({
          'bookmarks': FieldValue.arrayUnion([postId])
        });
        await DatabaseHelper().addBookmark(userId, postId);
      }
    } catch (error) {
      _errorMessage = error.toString(); // Set error message
    } finally {
      notifyListeners();
    }
  }

  Future<void> addPost(PostModel post) async {
    _isLoading = true;
    _errorMessage = ''; // Reset error message
    notifyListeners();

    try {
      var connectivityResult = await Connectivity().checkConnectivity();
      if (connectivityResult != ConnectivityResult.none) {
        // Add post to Firestore
        // DocumentReference docRef =
        await _firestore.collection('posts').add(post.toJson());
        await _firestore.collection('users').doc(post.userId).update({
          'posts': FieldValue.arrayUnion([post.id])
        });
        // PostModel newPost = post.copyWith(id: docRef.id);

        // Save post in local database
        await DatabaseHelper().createPost(post);
        _postsFromFollowers.add(post);

        // Add the new post ID to user's posts list
        // await addPostToUserPosts(userId, post.id as String);
      } else {
        // Handle offline scenario
        await DatabaseHelper().createPost(post);
        _postsFromFollowers.add(post);
        // In offline mode, consider handling adding to user posts differently if necessary
      }

      notifyListeners();
    } catch (error) {
      _errorMessage =
          "Error adding post: ${error.toString()}"; // Set error message
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> editPost(PostModel post) async {
    _isLoading = true;
    _errorMessage = ''; // Reset error message
    notifyListeners();

    try {
      var connectivityResult = await Connectivity().checkConnectivity();
      if (connectivityResult != ConnectivityResult.none) {
        await _firestore.collection('posts').doc(post.id).update(post.toJson());
      }

      await DatabaseHelper().updatePost(post);
    } catch (error) {
      _errorMessage =
          "Error editing post: ${error.toString()}"; // Set error message
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> deletePost(PostModel post) async {
    _isLoading = true;
    _errorMessage = ''; // Reset error message
    notifyListeners();

    try {
      var connectivityResult = await Connectivity().checkConnectivity();
      if (connectivityResult != ConnectivityResult.none) {
        // Delete post from Firestore
        await _firestore.collection('posts').doc(post.id).delete();

        // Remove post ID from user's posts list
        await _firestore.collection('users').doc(post.userId).update({
          'posts': FieldValue.arrayRemove([post.id]),
        });

        // Delete post from local database
        await DatabaseHelper().deletePost(post);

        // Remove the post from the in-memory list
        _postsFromFollowers
            .removeWhere((p) => p.id == post.id); // Use clear and filter
      }
      notifyListeners(); // Notify to update the UI
    } catch (error) {
      _errorMessage =
          "Error deleting post: ${error.toString()}"; // Set error message
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> syncWithFirebase() async {
    var connectivityResult = await Connectivity().checkConnectivity();

    if (connectivityResult == ConnectivityResult.none) {
      _errorMessage =
          "No internet connection. Syncing is not possible."; // Set error message
      notifyListeners();
      return;
    }

    List<PostModel> localPosts = await DatabaseHelper().readPosts();

    try {
      for (PostModel localPost in localPosts) {
        DocumentSnapshot snapshot =
            await _firestore.collection('posts').doc(localPost.id).get();

        if (!snapshot.exists) {
          await _firestore.collection('posts').add(localPost.toJson());
        } else {
          await _firestore
              .collection('posts')
              .doc(localPost.id)
              .update(localPost.toJson());
        }
      }

      await fetchPosts(); // Refresh local posts after sync
    } catch (error) {
      _errorMessage =
          "Error syncing with Firebase: ${error.toString()}"; // Set error message
    }
  }

  Future<void> reportPost(String postId, String report) async {
    String currentUserId = _auth.currentUser!.uid;
    try {
      await _firestore.collection('reported_posts').add({
        'postId': postId,
        'reportedBy': currentUserId,
        'report': report,
        'timestamp': FieldValue.serverTimestamp(),
      });
      notifyListeners(); // Notify listeners if needed
    } catch (error) {
      debugPrint("Error reporting post: ${error.toString()}");
      // Optionally handle or log this error
    }
  }
}
