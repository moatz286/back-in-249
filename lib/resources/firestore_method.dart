// import 'package:back_in_249/models/post.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/foundation.dart';
// import 'package:uuid/uuid.dart';


// class FireStoreMethods {
//   final FirebaseFirestore firebaseFirestore = FirebaseFirestore.instance;

//   Future<String> uploadPost(
//     String discription,
//     String uid,
//     Uint8List? file,
//     String username,
//     String profileImage,
//   ) async {
//     String res = "some error occured";
//     try {
//       //storing post image in firebasestorage

//       //generating unique postid using uuid
//       String postId = const Uuid().v1();

//       PostModel post = PostModel(
//           id: postId,
//           userId: uid,
//           timestamp: DateTime.now(),
//           likes: [],
//           image: [],
//           location: '',
//           caption: '');

//       //storing to firebasefirestore
//       // firebaseFirestore.collection('posts').doc(postId).set(
//       //       post.toJson(),
//       //     );
//       res = 'success';
//     } catch (err) {
//       res = err.toString();
//     }
//     return res;
//   }

//   Future<void> likePost(String postId, String uid, List likes) async {
//     try {
//       if (likes.contains(uid)) {
//         await firebaseFirestore.collection('posts').doc(postId).update({
//           'likes': FieldValue.arrayRemove([uid])
//         });
//       } else {
//         await firebaseFirestore.collection('posts').doc(postId).update({
//           'likes': FieldValue.arrayUnion([uid])
//         });
//       }
//     } catch (e) {
//       return;
//     }
//   }

//   Future<String> postComment(String postId, String comment, String uid,
//       String username, String profileImage) async {
//     String res = 'some error occured';
//     try {
//       if (comment.isNotEmpty) {
//         String commentId = const Uuid().v1();
//         await firebaseFirestore
//             .collection('posts')
//             .doc(postId)
//             .collection('comments')
//             .doc(commentId)
//             .set({
//           'postId': postId,
//           'commentId': commentId,
//           'profileImage': profileImage,
//           'username': username,
//           'uid': uid,
//           'date': DateTime.now(),
//           'comment': comment,
//           'likes': [],
//         });
//         res = 'posted!';
//       } else {
//         res = "please enter your comment";
//       }
//     } catch (e) {
//       res = e.toString();
//     }
//     return res;
//   }

// //like comment

//   Future<void> likeComment(
//       String postId, String commentId, String uid, List likes) async {
//     try {
//       if (likes.contains(uid)) {
//         await firebaseFirestore
//             .collection('posts')
//             .doc(postId)
//             .collection('comments')
//             .doc(commentId)
//             .update({
//           'likes': FieldValue.arrayRemove([uid])
//         });
//       } else {
//         await firebaseFirestore
//             .collection('posts')
//             .doc(postId)
//             .collection('comments')
//             .doc(commentId)
//             .update({
//           'likes': FieldValue.arrayUnion([uid])
//         });
//       }
//     } catch (e) {
//       // String res = e.toString();
//       // ScaffoldMessenger.showSnackBar(snackBar)
//       return;
//     }
//   }

//   //delete post

//   Future<String> deletePost(String postId) async {
//     String res = 'some error occured';
//     try {
//       await firebaseFirestore.collection('posts').doc(postId).delete();
//       res = 'deleted';
//     } catch (e) {
//       res = e.toString();
//     }
//     return res;
//   }
// }
