import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';

import '../../helpers/user_provider.dart';
import '../../models/post.dart';
import 'card_container.dart';

class PostCard extends StatelessWidget {
  final PostModel feedPost;
  final double myHeight;
  final double myWidth;

  const PostCard(
      {super.key,
      required this.feedPost,
      required this.myHeight,
      required this.myWidth});

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final post = feedPost;
    return CardContainer(
      context: context,
      post: post,
      userProvider: userProvider,
      firestore: _firestore,
      width: myWidth,
      height: myHeight,
      name: userName,
    );
  }
}
const String userName = '';
final FirebaseFirestore _firestore = FirebaseFirestore.instance;
bool isAnimating = false;
const String postId = ""; 
String userId = "";

