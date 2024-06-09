import 'package:cloud_firestore/cloud_firestore.dart';

class Post {
  final String _id;
  final String _userId;
  final String _image;
  final String _caption;
  final String _location;
  final List<String> _likes;

  Post({
    required String id,
    required String userId,
    required String image,
    required String caption,
    required String location,
    List<String> likes = const [],
  })  : _id = id,
        _userId = userId,
        _image = image,
        _caption = caption,
        _location = location,
        _likes = likes;

  factory Post.fromJson(Map<String, dynamic> json) {
    return Post(
      id: json['id'],
      userId: json['userId'],
      image: json['image'],
      caption: json['caption'],
      location: json['location'],
      likes: List<String>.from(json['likes']),
    );
  }

  Future<void> createPost() async {
    await FirebaseFirestore.instance.collection('posts').add({
      'id': _id,
      'userId': _userId,
      'image': _image,
      'caption': _caption,
      'location': _location,
      'likes': [],
    });
  }

  Future<void> updatePost() async {
    await FirebaseFirestore.instance.collection('posts').doc(_id).update({
      'image': _image,
      'caption': _caption,
      'location': _location,
    });
  }

  Future<void> deletePost() async {
    await FirebaseFirestore.instance.collection('posts').doc(_id).delete();
  }

  Future<void> likePost() async {
    await FirebaseFirestore.instance.collection('posts').doc(_id).update({
      'likes': FieldValue.arrayUnion([_userId]),
    });
  }

  Future<void> unlikePost() async {
    await FirebaseFirestore.instance.collection('posts').doc(_id).update({
      'likes': FieldValue.arrayRemove([_userId]),
    });
  }

  Stream<QuerySnapshot> get postStream {
    return FirebaseFirestore.instance.collection('posts').where('userId', isEqualTo: _userId).snapshots();
  }

  Map<String, dynamic> toJson() {
    return {
      'id': _id,
      'userId': _userId,
      'image': _image,
      'caption': _caption,
      'location': _location,
      'likes': _likes,
    };
  }
}