import 'package:hive/hive.dart';

part 'user.g.dart';

@HiveType(typeId: 3)
class UserModel {
  @HiveField(0)
  final String id;
  
  @HiveField(1)
  final bool isPrivate;
  
  @HiveField(2)
  final String email;
  
  @HiveField(3)
  final String name;
  
  @HiveField(4)
  final String handler;
  
  @HiveField(5)
  final String bio;
  
  @HiveField(6)
  final String profilePicUrl;
  
  @HiveField(7)
  final String password;
  
  @HiveField(8)
  final List<String> bookmarks;
  
  @HiveField(9)
  final List<String> posts;
  
  @HiveField(10)
  final List<String> followers;
  
  @HiveField(11)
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
      'id': id,
      'isPrivate': isPrivate,
      // `email` and `password` are deliberately NOT written: user documents are
      // readable by every signed-in user, and the address/credentials already
      // live in Firebase Auth (the password is never stored in plain text).
      'name': name,
      'handler': handler,
      'bio': bio,
      'profilePicUrl': profilePicUrl,
      'bookmarks': bookmarks,
      'posts': posts,
      'followers': followers,
      'following': following,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'],
      isPrivate: map['isPrivate'],
      email: map['email'] ?? '',
      name: map['name'],
      handler: map['handler'],
      bio: map['bio'],
      profilePicUrl: map['profilePicUrl'],
      password: map['password'] ?? '',
      bookmarks: List<String>.from(map['bookmarks'] ?? []),
      posts: List<String>.from(map['posts'] ?? []),
      followers: List<String>.from(map['followers'] ?? []),
      following: List<String>.from(map['following'] ?? []),
    );
  }
}