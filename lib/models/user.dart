import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String _id;
  final String _email;
  final String _password;
  final List<String> _followers;
  final List<String> _following;

  UserModel({
    required String id,
    required String email,
    required String password,
    List<String> followers = const [],
    List<String> following = const [],
  })  : _id = id,
        _email = email,
        _password = password,
        _followers = followers,
        _following = following;

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      email: json['email'],
      password: json['password'],
      followers: List<String>.from(json['followers']),
      following: List<String>.from(json['following']),
    );
  }

  Future<void> signUp() async {
    try {
      await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: _email,
        password: _password,
      );
      await FirebaseFirestore.instance.collection('users').doc(_id).set({
        'id': _id,
        'email': _email,
        'followers': [],
        'following': [],
      });
    } catch (e) {
      print('Error signing up: $e');
    }
  }

  Future<void> followUser(String userId) async {
    await FirebaseFirestore.instance.collection('users').doc(_id).update({
      'followers': FieldValue.arrayUnion([userId]),
    });
    await FirebaseFirestore.instance.collection('users').doc(userId).update({
      'followers': FieldValue.arrayUnion([_id]),
    });
  }

  Future<void> unfollowUser(String userId) async {
    await FirebaseFirestore.instance.collection('users').doc(_id).update({
      'followers': FieldValue.arrayRemove([userId]),
    });
    await FirebaseFirestore.instance.collection('users').doc(userId).update({
      'followers': FieldValue.arrayRemove([_id]),
    });
  }

  Stream<QuerySnapshot> get followerStream {
    return FirebaseFirestore.instance
        .collection('users')
        .doc(_id)
        .collection('followers')
        .snapshots();
  }

  Stream<QuerySnapshot> get followingStream {
    return FirebaseFirestore.instance
        .collection('users')
        .doc(_id)
        .collection('following')
        .snapshots();
  }

  Map<String, dynamic> toJson() {
    return {
      'id': _id,
      'email': _email,
      'password': _password,
      'followers': _followers,
      'following': _following,
    };
  }
}
