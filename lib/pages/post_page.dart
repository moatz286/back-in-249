import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';


import '../models/post.dart';
import '../widgets/Post Card/post_card.dart';
import '../widgets/loading.dart';

class PostScreen extends StatefulWidget {
  final String userId;
  final String postId;

  const PostScreen({super.key, required this.userId, required this.postId});

  @override
  State<PostScreen> createState() => _PostScreenState();
}

class _PostScreenState extends State<PostScreen> {
  final ScrollController _scrollController = ScrollController();
 double _scrollPosition = 0; // To store the scroll position

  @override
  void initState() {
    super.initState();
    // Listen to the scroll events to update the scroll position
    _scrollController.addListener(() {
      _scrollPosition = _scrollController.position.pixels;
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    final postsRef = FirebaseFirestore.instance.collection('posts');
    final localizations = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title:  Text(localizations!.post)),
      body: StreamBuilder<DocumentSnapshot>(
        stream: postsRef.doc(widget.postId).snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const LoadingIndicator();
          }

          if (!snapshot.data!.exists) {
            return  Center(child: Text(AppLocalizations.of(context)!.postNotFound));
          }

          final userPost = snapshot.data!;

            // Ensure the scroll position is set after the updates
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _scrollController.jumpTo(_scrollPosition);
          });

          return Column(
            children: [
              Expanded(
                child: ListView(
                  controller: _scrollController,
                  shrinkWrap: true,
                  children: <Widget>[
                    PostCard(
                      post: PostModel.fromFirestore(userPost),
                      myHeight: MediaQuery.of(context).size.height,
                      myWidth: MediaQuery.of(context).size.width,
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}