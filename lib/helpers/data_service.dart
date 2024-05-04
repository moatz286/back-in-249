import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/post.dart';

class DataService {
  final db = FirebaseFirestore.instance;

   Future<List<Post>> getPosts() async {
    QuerySnapshot querySnapshot = await db.collection('posts').get();
    List<Post> posts = querySnapshot.docs.map((doc) {
      return Post(
        imageUrl: doc['imageUrl'],
        caption: doc['caption'],
        location: doc['location'],
        userId: doc['userId'],
        like: doc['like']
      );
    }).toList();
    return posts;
  }

   Future<void> addPost(Post post) async {
    await db.collection('posts').add({
      'imageUrl': post.imageUrl,
      'caption': post.caption,
      'location': post.location,
      'userId': post.userId,
    });
  }
   
}