import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../helpers/post_provider.dart';
import '../models/user.dart';

class UserProvider with ChangeNotifier {
  UserModel? _userModel;
  UserModel? get userModel => _userModel;

  List<Map<String, dynamic>> _userPosts = [];
  List<Map<String, dynamic>> get userPosts => _userPosts;

  List<UserModel> _searchResults = [];

  List<UserModel> get searchResults => _searchResults;

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  UserProvider() {
    fetchUserDetails(_auth.currentUser!.uid);
    fetchUserPosts(_auth.currentUser!.uid);
  }
  Future<void> fetchUserDetails(String uid) async {
    if (uid.isEmpty) {
      DocumentSnapshot<Map<String, dynamic>> userDoc =
          await _firestore.collection('users').doc(uid).get();

      if (userDoc.exists) {
        _userModel = UserModel.fromFirestore(userDoc.data()!);
        fetchUserPosts(uid);

        notifyListeners();
      }
    }
  }

  Future<void> fetchUserPosts(String id) async {
    QuerySnapshot postsSnapshot = await _firestore
        .collection('posts')
        .where('userId', isEqualTo: id)
        .get();
    _userPosts = postsSnapshot.docs.map((doc) {
      return {
        'id': doc.id,
        'userId': doc['userId'],
        'image': doc['image'],
        'location': doc['location'],
        'caption': doc['caption'],
        'likes': doc['likes'],
        'timestamp': doc['timestamp'],
      };
    }).toList();
    notifyListeners();
  }

  Future<void> searchUsers(String query) async {
    QuerySnapshot<Map<String, dynamic>> usersSnapshot = await _firestore
        .collection('users')
        .where('name', isGreaterThanOrEqualTo: query)
        .limit(10)
        .get();

    _searchResults = usersSnapshot.docs.map((doc) {
      return UserModel.fromFirestore(
        doc.data(),
      );
    }).toList();

    notifyListeners();
  }

  Future<void> signIn(String email, String password) async {
    var credential = await _auth.signInWithEmailAndPassword(
        email: email, password: password);
    await fetchUserDetails(credential.user!.uid);
    await fetchUserPosts(credential.user!.uid);
    notifyListeners();
  }

  Future<void> signOut() async {
    await _auth.signOut();
    _userModel = null; // Clear user model on sign out
    notifyListeners();
  }

  Future<void> signUp(
      String email, String password, String name, String handler) async {
    // Create User in Firebase Auth
    UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    // Create a new user document in Firestore
    User? firebaseUser = userCredential.user;
    if (firebaseUser != null) {
      UserModel userModel = UserModel(
        id: firebaseUser.uid,
        email: email,
        name: name,
        handler: handler,
        profilePicUrl: '',
        password: '',
        posts: [],
        followers: [],
        following: [],
      );

      await _firestore.collection('users').doc(firebaseUser.uid).set({
        'id': userModel.id,
        'name': userModel.name.toLowerCase(),
        'handler': userModel.handler,
        'profilePicUrl': userModel.profilePicUrl,
        'email': userModel.email,
        'posts': userModel.posts,
        'followers': userModel.followers,
        'following': userModel.following,
      });
      _userModel = userModel;
      notifyListeners();
    }
  }

  Future<void> toggleFollow(
      String currentUserId, String profileUserId, bool isFollowing) async {
    final userRef =
        FirebaseFirestore.instance.collection('users').doc(currentUserId);
    final seconUserRef =
        FirebaseFirestore.instance.collection('users').doc(profileUserId);

    if (isFollowing) {
      // Unfollow user
      await userRef.update({
        'following': FieldValue.arrayRemove([profileUserId]),
      });
      await seconUserRef.update({
        'followers': FieldValue.arrayRemove([currentUserId]),
      });
      // isFollowing = false;
    } else {
      // Follow user
      await userRef.update({
        'following': FieldValue.arrayUnion([profileUserId]),
      });
      await seconUserRef.update({
        'followers': FieldValue.arrayUnion([currentUserId]),
      });
      // isFollowing = true;
    }
    PostProvider().fetchPostsForFollowing;
    notifyListeners();
  }
}
