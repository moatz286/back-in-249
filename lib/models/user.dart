import 'dart:convert';

class UserModel {
  final String id;
  final bool isPrivate;
  final String email;
  final String name;
  final String handler;
  final String bio;
  final String profilePicUrl;
  final String password;
  final List<String> bookmarks;
  final List<String> posts;
  final List<String> followers;
  final List<String> following;

  UserModel({
    required this.id,
    required this.isPrivate,
    required this.email,
    required this.name,
    required this.handler,
    required this.bio,
    required this.profilePicUrl,
    required this.password,
    required this.bookmarks,
    required this.posts,
    required this.followers,
    required this.following,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': jsonEncode(id),
      'isPrivate': isPrivate ? 1 : 0,
      'email': jsonEncode(email),
      'name': name,
      'handler': jsonEncode(handler),
      'bio': (bio),
      'profilePicUrl': (profilePicUrl),
      'password': jsonEncode(password),
      'bookmarks': jsonEncode(bookmarks),
      'posts': jsonEncode(posts),
      'followers': jsonEncode(followers),
      'following': jsonEncode(following),
    };
  }

  factory UserModel.fromFirestore(Map<String, dynamic> data) {
    return UserModel(
      id: data['id'],
      isPrivate: data['isPrivate'],
      email: data['email'] ?? '',
      name: data['name'] ?? '',
      handler: data['handler'] ?? '',
      bio: data['bio'] ?? '',
      profilePicUrl: data['profilePicUrl'] ?? '',
      password: data['password'] ?? '',
      bookmarks: List<String>.from(data['bookmarks'] ?? []),
      posts: List<String>.from(data['posts'] ?? []),
      followers: List<String>.from(data['followers'] ?? []),
      following: List<String>.from(data['following'] ?? []),
    );
  }

  factory UserModel.fromMap(Map<String, dynamic> data) {
    return UserModel(
      id: data['id'],
      isPrivate: data['isPrivate'] == 1,
      email: data['email'],
      name: data['name'],
      handler: data['handler'],
      bio: data['bio'],
      profilePicUrl: data['profilePicUrl'],
      password: data['password'],
      bookmarks: List<String>.from(jsonDecode(data['bookmarks'])),
      posts: List<String>.from(jsonDecode(data['posts'])),
      followers: List<String>.from(jsonDecode(data['followers'])),
      following: List<String>.from(jsonDecode(data['following'])),
    );
  }
}