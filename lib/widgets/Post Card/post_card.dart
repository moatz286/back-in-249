import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/post.dart';
import 'card_container.dart';

class PostCard extends StatelessWidget {
  final PostModel post;
  final double myHeight;
  final double myWidth;

  const PostCard({
    super.key,
    required this.post,
    required this.myHeight,
    required this.myWidth,
  });

  @override
  Widget build(BuildContext context) {
    final firestore = FirebaseFirestore.instance;

    return CardContainer(
      post: post,
      firestore: firestore,
      width: myWidth,
      height: myHeight,
    );
  }
}