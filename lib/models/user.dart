import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UserModel {
  final String id;
  final String name;
  final String handler;
  final String profilePicUrl;
  final String email;
  final String password;
  final List<String> posts;
  final List<String> followers;
  final List<String> following;

  UserModel({
    required this.id,
    required this.name,
    required this.handler,
    required this.profilePicUrl,
    required this.email,
    required this.password,
    required this.posts,
    required this.followers,
    required this.following,
  });

  // Factory constructor to create a UserModel from a map (for Firebase)
  factory UserModel.fromFirestore(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      handler: map['handler'] ?? '',
      profilePicUrl: map['profilePicUrl'] ?? '',
      email: map['email'] ?? '',
      password: map['password'] ?? '',
      posts: List<String>.from(map['posts'] ?? []),
      followers: List<String>.from(map['followers'] ?? []),
      following: List<String>.from(map['following'] ?? []),
    );
    
  }

  // Method to convert UserModel to a map (for Firebase)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'handler': handler,
      'profilePicUrl': profilePicUrl,
      'email': email,
      'password': password,
      'posts': posts,
      'followers': followers,
      'following': following,
    };
  }

  }
  Future<void> updateUserProfile(
      String name, String handler, String imageUrl) async {
    User? user = FirebaseAuth.instance.currentUser;
    FirebaseFirestore fireinstance = FirebaseFirestore.instance;
    try {
      if (name.isNotEmpty) {
        await user!.updateDisplayName(name);
        await fireinstance.collection('users').doc(user.uid).set({
          'name': name,
        });
      } else if (handler.isNotEmpty) {
        // fireinstance.collection('users')
        await fireinstance.collection('users').doc(user!.uid).set({
          'handler': handler,
        });
      } else if (imageUrl.isNotEmpty) {
        await user!.updatePhotoURL(imageUrl);
        await fireinstance.collection('users').doc(user.uid).set({
          'profilePicUrl': imageUrl,
        });
      }
    } catch (e) {
      return;
    }
  }
