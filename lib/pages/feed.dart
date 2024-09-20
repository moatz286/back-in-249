import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:provider/provider.dart';
import '../helpers/post_provider.dart';
import '../widgets/banner_ad_widget.dart';
import '../widgets/loading.dart';
import '../widgets/Post Card/post_card.dart';


class Feed extends StatefulWidget {
  final String currentUserId;

  const Feed({super.key, required this.currentUserId});

  @override
  State<Feed> createState() => _FeedState();
}

class _FeedState extends State<Feed> {
  List posts = [];

  bool noPosts = false;

  @override
  void initState() {
    super.initState();
    PostProvider().fetchPostsForFollowing();
  }

  @override
  Widget build(BuildContext context) {
    final postProvider = Provider.of<PostProvider>(context);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      postProvider.fetchPostsForFollowing();
      posts = postProvider.postsFromFollowers;
      noPosts = posts.isEmpty;
    });
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Feed'),
        centerTitle: true,
      ),
      body: SafeArea(
        // child: noPosts ? Container(decoration: BoxDecoration(color: Theme.of(context).dialogBackgroundColor),) : 
        child: 
        Stack(
          children: [
            ListView.builder(
              itemCount: postProvider.postsFromFollowers.length,
              addAutomaticKeepAlives: true,
              shrinkWrap: true,
              itemBuilder: (context, index) {
                final post = postProvider.postsFromFollowers[index];
                return PostCard(
                  myHeight: height,
                  myWidth: width,
                  feedPost: post,
                );
              },
            ),
             Align(
    alignment: Alignment.bottomCenter,
    child: MyBannerAdWidget(adSize: AdSize(width: MediaQuery.of(context).size.width.toInt(), height: 60),),
    ),
  
            noPosts
                ? Scaffold(
                      // appBar: AppBar(),
                      body: SafeArea(
                        child: Container(
                          decoration: BoxDecoration(
                            color: Theme.of(context).cardColor,
                          ),
                          // child: PostCard(feedPost: PostProvider().posts[0], myHeight: MediaQuery.of(context).size.height, myWidth: MediaQuery.of(context).size.width),
                        ),
                      ),
                    )
                : posts.isEmpty
                    ? const Center(
                        child: LoadingIndicator(),
                      )
                    : const SizedBox(),
          ],
        ),
      ),
    );
  }
}