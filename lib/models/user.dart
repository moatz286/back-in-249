import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
class UserModel{
 final String id;                   // Public fields
  final String name;
  final String handler;
  final String profilePicUrl;
  final String email;
  final String password;              // You should handle passwords securely
  final List<String> posts;
  final List<String> followers;
  final List<String> following;

  // Constructor using named parameters
  UserModel({
    required this.id,
    required this.name,
    required this.handler,
    required this.profilePicUrl,
    required this.email,
    required this.password,
    this.posts = const [],            // Default to an empty list
    this.followers = const [],        // Default to an empty list
    this.following = const [],        // Default to an empty list
  });
    factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      name: json['name'],
      handler: json['handler'],
      profilePicUrl: json['profilePicUrl'],
      email: json['email'],
      password: json['password'],
      posts: List<String>.from(json['posts']),
      followers: List<String>.from(json['followers']),
      following: List<String>.from(json['following']),
    );
  }
  factory UserModel.fromFirestore(Map<String, dynamic> data) {
    return UserModel(
        id: data['id'],
        name: data['name'],
        handler: data['handler'],
        profilePicUrl: data['profilePicUrl'],
        email: data['email'],
        password: '');
  }
  Future<void> signUp() async {
    try {
      await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
        email: email,
        password: password,
      )
          .whenComplete(() async {
        User? user = FirebaseAuth.instance.currentUser;
        if (user != null) {
          user.updateDisplayName(name);
          user.updatePhotoURL(
              'https://firebasestorage.googleapis.com/v0/b/back-in-249.appspot.com/o/user-placeholder.png?alt=media&token=48619f3b-a335-4866-a156-7a0edcf6d8bc');
          await FirebaseFirestore.instance
              .collection('users')
              .doc(user.uid)
              .set({
            'id': user.uid,
            'name': name,
            'handler': handler,
            'profilePicUrl': profilePicUrl,
            'email': email,
            'posts': [],
            'followers': [],
            'following': [],
          });
        }
      });
    } catch (e) {
      return;
      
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

  Future<void> followUser(String userId) async {
    await FirebaseFirestore.instance.collection('users').doc(id).update({
      'followers': FieldValue.arrayUnion([userId]),
    });
    await FirebaseFirestore.instance.collection('users').doc(userId).update({
      'followers': FieldValue.arrayUnion([id]),
    });
  }

  Future<void> unfollowUser(String userId) async {
    await FirebaseFirestore.instance.collection('users').doc(id).update({
      'followers': FieldValue.arrayRemove([userId]),
    });
    await FirebaseFirestore.instance.collection('users').doc(userId).update({
      'followers': FieldValue.arrayRemove([id]),
    });
  }

  Stream<QuerySnapshot> get followerStream {
    return FirebaseFirestore.instance
        .collection('users')
        .doc(id)
        .collection('followers')
        .snapshots();
  }

  Stream<QuerySnapshot> get followingStream {
    return FirebaseFirestore.instance
        .collection('users')
        .doc(id)
        .collection('following')
        .snapshots();
  }

  Stream<QuerySnapshot> get postsStream {
    return FirebaseFirestore.instance
        .collection('posts')
        .doc(id)
        .collection('following')
        .snapshots();
  }

  Map<String, dynamic> toJson() {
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
