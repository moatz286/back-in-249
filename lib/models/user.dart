// // import 'package:cloud_firestore/cloud_firestore.dart';

// // class UserModel {
// //   final String email;
// //   final String uid;
// //   final String fullName;
// //   final String username;
// //   final String password;
// //   final List followers;
// //   final List followings;
// //   final String photoURL;

// //   UserModel({
// //     required this.email,
// //     required this.uid,
// //     required this.fullName,
// //     required this.username,
// //     required this.password,
// //     required this.followers,
// //     required this.followings,
// //     required this.photoURL, 
// //   });


// // static UserModel fromSnap(DocumentSnapshot snap) {
// //     var snapshot = snap.data() as Map<String, dynamic>;

// //     return UserModel(
// //       username: snapshot["username"],
// //       password: snapshot["password"],
// //       uid: snapshot["uid"],
// //       email: snapshot["email"],
// //       photoURL: snapshot["photoURL"],
// //       fullName: snapshot["fullName"],
// //       followers: snapshot["followers"],
// //       followings: snapshot["followings"],
// //     );
// //   }

// //   Map<String, dynamic> toJason() => {
// //         'email': email,
// //         'uid': uid,
// //         'fullName': fullName,
// //         'username': username,
// //         'password': password,
// //         'followers': followers,
// //         'followings': followings,
// //         'photoURL': photoURL,
// //       };
// // }



// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// class UserModel {
//  final String id;                   // Public fields
//   final String name;
//   final String handler;
//   final String profilePicUrl;
//   final String email;
//   final String password;              // You should handle passwords securely
//   final List<String> posts;
//   final List<String> followers;
//   final List<String> following;

//   // Constructor using named parameters
//   UserModel({
//     required this.id,
//     required this.name,
//     required this.handler,
//     required this.profilePicUrl,
//     required this.email,
//     required this.password,
//     this.posts = const [],            // Default to an empty list
//     this.followers = const [],        // Default to an empty list
//     this.following = const [],        // Default to an empty list
//   });
//         User? user = FirebaseAuth.instance.currentUser;
//         static UserModel fromFirestore(DocumentSnapshot snap) {
//     var snapshot = snap.data() as Map<String, dynamic>;
//           return UserModel(
//         id: snapshot['id'],
//         name: snapshot['name'],
//         handler: snapshot['handler'],
//         profilePicUrl: snapshot['profilePicUrl'],
//         email: snapshot['email'],
//         password: snapshot['password']);
//         }
//     factory UserModel.fromJson(Map<String, dynamic> json) {
//     return UserModel(
//       id: json['id'],
//       name: json['name'],
//       handler: json['handler'],
//       profilePicUrl: json['profilePicUrl'],
//       email: json['email'],
//       password: json['password'],
//       posts: List<String>.from(json['posts']),
//       followers: List<String>.from(json['followers']),
//       following: List<String>.from(json['following']),
//     );
//   }
//   // factory UserModel.fromFirestore(DocumentSnapshot snap) {
//   //   // if(snap = null)
//   //   var snapshot = snap.data() as Map<String, dynamic>;
//   //   return UserModel(
//   //       id: snapshot['id'],
//   //       name: snapshot['name'],
//   //       handler: snapshot['handler'],
//   //       profilePicUrl: snapshot['profilePicUrl'],
//   //       email: snapshot['email'],
//   //       password: snapshot['password']);
//   // }
 

//   Future<void> updateUserProfile(
//       String name, String handler, String imageUrl) async {
//     User? user = FirebaseAuth.instance.currentUser;
//     FirebaseFirestore fireinstance = FirebaseFirestore.instance;
//     try {
//       if (name.isNotEmpty) {
//         await user!.updateDisplayName(name);
//         await fireinstance.collection('users').doc(user.uid).set({
//           'name': name,
//         });
//       } else if (handler.isNotEmpty) {
//         // fireinstance.collection('users')
//         await fireinstance.collection('users').doc(user!.uid).set({
//           'handler': handler,
//         });
//       } else if (imageUrl.isNotEmpty) {
//         await user!.updatePhotoURL(imageUrl);
//         await fireinstance.collection('users').doc(user.uid).set({
//           'profilePicUrl': imageUrl,
//         });
//       }
//     } catch (e) {
//       return;
//     }
//   }

//   Future<void> followUser(String userId) async {
//     await FirebaseFirestore.instance.collection('users').doc(id).update({
//       'followers': FieldValue.arrayUnion([userId]),
//     });
//     await FirebaseFirestore.instance.collection('users').doc(userId).update({
//       'followers': FieldValue.arrayUnion([id]),
//     });
//   }

//   Future<void> unfollowUser(String userId) async {
//     await FirebaseFirestore.instance.collection('users').doc(id).update({
//       'followers': FieldValue.arrayRemove([userId]),
//     });
//     await FirebaseFirestore.instance.collection('users').doc(userId).update({
//       'followers': FieldValue.arrayRemove([id]),
//     });
//   }

//   Stream<QuerySnapshot> get followerStream {
//     return FirebaseFirestore.instance
//         .collection('users')
//         .doc()
//         .collection('followers')
//         .snapshots();
//   }

//   Stream<QuerySnapshot> get followingStream {
//     return FirebaseFirestore.instance
//         .collection('users')
//         .doc(id)
//         .collection('following')
//         .snapshots();
//   }

//   Stream<QuerySnapshot> get postsStream {
//     return FirebaseFirestore.instance
//         .collection('posts')
//         .doc(id)
//         .collection('following')
//         .snapshots();
//   }

//   Map<String, dynamic> toJson() {
//     return {
//       'id': id,
//       'name': name,
//       'handler': handler,
//       'profilePicUrl': profilePicUrl,
//       'email': email,
//       'password': password,
//       'posts': posts,
//       'followers': followers,
//       'following': following,
//     };
//   }
// }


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
