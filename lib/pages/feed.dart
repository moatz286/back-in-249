import 'package:back_in_249/helpers/post_provider.dart';
import 'package:back_in_249/widgets/loading.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../widgets/Post Card/post_card.dart';

class Feed extends StatefulWidget {
  final String currentUserId;

  const Feed({super.key, required this.currentUserId});

  @override
  State<Feed> createState() => _FeedState();
}

class _FeedState extends State<Feed> {
  List posts = [];

  @override
  Widget build(BuildContext context) {
    final postProvider = Provider.of<PostProvider>(context);
    // final userProvider = Provider.of<UserProvider>(context);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // postProvider.fetchPosts();
      postProvider.fetchPostsForFollowing();
      // UserProvider.
      posts = postProvider.postsFromFollowers;
      // posts += userProvider.userPosts;
    });
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Feed'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Stack(
          children: [

         ListView.builder(
          itemCount: postProvider.postsFromFollowers.length,
          addAutomaticKeepAlives: true,
          shrinkWrap: true,
          itemBuilder: (context, index) {
            final post = postProvider.postsFromFollowers[index];
            // print(post.caption);
            return PostCard(  myHeight: height, myWidth: width, feedPost: post,);
          },
        ),
        posts.isEmpty ? const Center(child: LoadingIndicator()) : const SizedBox()
          ],
        )
      ),
    );
  }

  }
