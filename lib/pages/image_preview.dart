import 'package:back_in_249/models/post.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../helpers/post_provider.dart';
import '../widgets/Post Card/post_card.dart';

class ImagePreview extends StatefulWidget {
  final String postId;

  final String id;

  const ImagePreview({
    super.key,
    required this.postId,
    required this.id,
  });

  @override
  State<ImagePreview> createState() => _ImagePreviewState();
}

List<PostModel> posts = [];

class _ImagePreviewState extends State<ImagePreview> {
  @override
  void initState() {
    super.initState();

    PostProvider().fetchPosts();
  }

  @override
  Widget build(BuildContext context) {
    final postProvider = Provider.of<PostProvider>(context);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      postProvider.fetchPosts();
      posts = postProvider.posts;
    });
    var height = MediaQuery.of(context).size.height;
    var width = MediaQuery.of(context).size.width;
    return Scaffold(
      appBar: AppBar(
        title: const Text("Post"),
        centerTitle: true,
      ),
      body: SafeArea(
          child: Stack(
        children: [
          ListView.builder(
            itemCount: postProvider.posts.length,
            shrinkWrap: true,
            itemBuilder: (context, index) {
              final post = postProvider.posts[index];
              return PostCard(
                myHeight: height,
                myWidth: width,
                feedPost: post,
              );
            },
          ),
        ],
      )),
    );
  }
}
