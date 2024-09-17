// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';

// class PostModel {
//   final String id;
//   final String userId;
//   final List<String> image;
//   final String caption;
//   final String location;
//   final List<String> likes;
//   final DateTime timestamp;

//   PostModel({
//     required this.id,
//     required this.userId,
//     required this.image,
//     required this.location,
//     required this.likes,
//     required this.timestamp,
//     required this.caption,
//   });
//   factory PostModel.fromFirestore(Map<String, dynamic> data) {
//     return PostModel(
//       userId: data['userId'],
//       timestamp: (data['timestamp'] as Timestamp).toDate(),
//       id: data['id'],
//       image: data['image'],
//       location: data['location'],
//       likes: data['likes'],
//       caption: data['caption'],
//     );
//   }
//   factory PostModel.fromJson(Map<String, dynamic> json) {
//     return PostModel(
//       id: json['id'],
//       userId: json['userId'],
//       image: List<String>.from(json['image']),
//       caption: json['caption'],
//       location: json['location'],
//       likes: List<String>.from(json['likes']),
//       timestamp: (json['timestamp'] as Timestamp).toDate(),
//     );
//   }

//   Future<void> createPost() async {
//     await FirebaseFirestore.instance.collection('posts').add({
//       'id': id,
//       'userId': userId,
//       'image': image,
//       'caption': caption,
//       'location': location,
//       'likes': [],
//       'timestamp': timestamp,
//     });
//     await FirebaseFirestore.instance
//         .collection('users')
//         .doc(FirebaseAuth.instance.currentUser!.uid)
//         .update({
//       'posts': FieldValue.arrayUnion([id]),
//     });
//   }

//   Future<void> updatePost() async {
//     await FirebaseFirestore.instance.collection('posts').doc(id).update({
//       'image': image,
//       'caption': caption,
//       'location': location,
//     });
//   }

//   Future<void> deletePost() async {
//     await FirebaseFirestore.instance.collection('posts').doc(id).delete();
//     await FirebaseFirestore.instance
//         .collection('users')
//         .doc(FirebaseAuth.instance.currentUser!.uid)
//         .update({
//       'posts': FieldValue.arrayRemove([id]),
//     });
//   }

//   Future<void> likePost() async {
//     await FirebaseFirestore.instance.collection('posts').doc(id).update({
//       'likes': FieldValue.arrayUnion([userId]),
//     });
//   }

//   Future<void> unlikePost() async {
//     await FirebaseFirestore.instance.collection('posts').doc(id).update({
//       'likes': FieldValue.arrayRemove([userId]),
//     });
//   }

//   Stream<QuerySnapshot> get postStream {
//     return FirebaseFirestore.instance
//         .collection('posts')
//         .where('userId', isEqualTo: userId)
//         .snapshots();
//   }

//   Map<String, dynamic> toJson() {
//     return {
//       'id': id,
//       'userId': userId,
//       'image': image,
//       'caption': caption,
//       'location': location,
//       'likes': likes,
//       'timestamp': timestamp,
//     };
//   }
// }

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class PostModel {
  final String id;
  final String userId;
  final DateTime timestamp;
  final List<String> image;
  final String location;
  final List<String> likes;
  final String caption;

  PostModel({
    required this.id,
    required this.userId,
    required this.timestamp,
    required this.image,
    required this.location,
    required this.likes,
    required this.caption,
  });

  factory PostModel.fromFirestore(DocumentSnapshot doc) {
    var data = doc.data() as Map<String, dynamic>;
    return PostModel(
      id: doc.id,
      userId: data['userId'],
      timestamp: (data['timestamp'] as Timestamp).toDate(),
      image: List<String>.from(data['image'] ?? []),
      location: data['location'],
      likes: List<String>.from(data['likes']),
      caption: data['caption'],
    );
  }
  factory PostModel.fromMap(Map<String, dynamic> map){
    return PostModel(
      id: map['postId'],
      userId: map['userId'],
      image: map['image'],
      location: map['location'],
      caption: map['caption'],  timestamp: map['timestamp'], likes: map['likes'],
    );
  }
  // factory PostModel

  factory PostModel.toPostModel(Map<String, dynamic> data) {
    
    return PostModel(
        id: data['id'],
        userId: data['userId'],
        timestamp: data['timestamp'],
        image: data['image'],
        location: data['location'],
        likes: data['likes'],
        caption: data['caption']);
    //   'id': id,
    //   'userId': userId,
    //   'image': image,
    //   'caption': caption,
    //   'location': location,
    //   'likes': likes,
    //   'timestamp': timestamp,
    // };
  }

  Future<void> createPost() async {
    await FirebaseFirestore.instance.collection('posts').add({
      'id': id,
      'userId': userId,
      'image': image,
      'caption': caption,
      'location': location,
      'likes': [],
      'timestamp': timestamp,
    });
    await FirebaseFirestore.instance
        .collection('users')
        .doc(FirebaseAuth.instance.currentUser!.uid)
        .update({
      'posts': FieldValue.arrayUnion([id]),
    });
  }

  Future<void> updatePost() async {
    await FirebaseFirestore.instance.collection('posts').doc(id).update({
      'image': image,
      'caption': caption,
      'location': location,
    });
  }

  Future<void> deletePost() async {
    await FirebaseFirestore.instance.collection('posts').doc(id).delete();
    await FirebaseFirestore.instance
        .collection('users')
        .doc(FirebaseAuth.instance.currentUser!.uid)
        .update({
      'posts': FieldValue.arrayRemove([id]),
    });
  }

  Future<void> likePost() async {
    await FirebaseFirestore.instance.collection('posts').doc(id).update({
      'likes': FieldValue.arrayUnion([userId]),
    });
  }

  Future<void> unlikePost() async {
    await FirebaseFirestore.instance.collection('posts').doc(id).update({
      'likes': FieldValue.arrayRemove([userId]),
    });
  }
}
