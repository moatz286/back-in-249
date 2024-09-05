import 'package:back_in_249/helpers/post_provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:zoom_pinch_overlay/zoom_pinch_overlay.dart';

import '../widgets/like_animtion.dart';

class Feed extends StatefulWidget {
  final String currentUserId;

  const Feed({super.key, required this.currentUserId});

  @override
  State<Feed> createState() => _FeedState();
}

class _FeedState extends State<Feed> {
  //  final FirebaseAuth _auth =FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  List posts = [];

  bool isAnimating = false;
  
  final ScrollController _scrollController = ScrollController();

// Future<void> fetchUserDetails() async {
//     DocumentSnapshot userDoc =
//         await _firestore.collection('users').doc(widget.userId).get();
//     // setState(() {
//     userDetails = userDoc.data() as Map<String, dynamic>?;
//     // });
//   }
// @override
//   void initState() {
//     super.initState();
//     PostProvider().fetchPostsForFollowing();
//   }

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
      body: StreamBuilder(
        stream: postProvider.postsStream,
        builder: (context, snapshot) {
          if (postProvider.isLoading == true) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return Center(
                child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('No posts available.'),
                TextButton(
                    onPressed: () {
                      setState(() {
                        // postProvider.postsStream
                      });
                    },
                    child: const Text('Retry !'))
              ],
            ));
          }

          // final posts = ;
          return ListView.builder(
            itemCount: postProvider.postsFromFollowers.length,
            itemBuilder: (context, index) {
              final post = postProvider.postsFromFollowers[index] ;
              // print(post.caption);
              return Container(
                color: Colors.white,
                // padding:
                //     const EdgeInsets.symmetric(vertical: 10, horizontal: 1),
                child: Column(
                  children: [
                    FutureBuilder(
                        future: _firestore
                            .collection('users')
                            .doc(post.userId)
                            .get(),
                        builder: (context, snapshot) {
                          if (snapshot.hasData) {
                            var userData =
                                snapshot.data!.data() as Map<String, dynamic>;

                            return Container(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 16)
                                      .copyWith(right: 0),
                              color: Colors.white,
                              //headerbar
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    radius: 20,
                                    backgroundImage:
                                        userData['profilePicUrl'] == ''
                                            ? null
                                            : CachedNetworkImageProvider(
                                                userData['profilePicUrl'],
                                              ),
                                    child: userData['profilePicUrl'] == ''
                                        ? Text(
                                            '${userData['name']}'
                                                .substring(0, 1)
                                                .toUpperCase(),
                                            style: const TextStyle(
                                              fontSize: 15,
                                            ),
                                          )
                                        : null,
                                  ),
                                  Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.only(left: 8),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            userData['name'],
                                            style:
                                                const TextStyle(fontSize: 15),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                      onPressed: () {
                                        showDialog(
                                            context: context,
                                            builder: (context) => Dialog(
                                                  // backgroundColor: Colors.white10,
                                                  shape: RoundedRectangleBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              16)),
                                                  elevation: 0,
                                                  child: ListView(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                        vertical: 16),
                                                    shrinkWrap: true,
                                                    children: ["Delete", "edit"]
                                                        .map((e) => InkWell(
                                                              onTap: () async {
                                                                // String res =
                                                                //     await FireStoreMethods()
                                                                //         .deletePost(
                                                                //             widget.snap['postId']);
                                                                // showSnackBar(res, context);
                                                                // Navigator.pop(context);
                                                              },
                                                              child: Container(
                                                                padding: const EdgeInsets
                                                                    .symmetric(
                                                                    vertical:
                                                                        12,
                                                                    horizontal:
                                                                        16),
                                                                child: Center(
                                                                    child: Text(
                                                                        e)),
                                                              ),
                                                            ))
                                                        .toList(),
                                                  ),
                                                ));
                                      },
                                      icon: const Icon(
                                        Icons.more_vert,
                                      ))
                                ],
                              ),
                            );
                          }
                          return const SizedBox();
                        }),
                    GestureDetector(
                      onDoubleTap: () async {
                        // FireStoreMethods().likePost(widget.snap['postId'],
                        //     user.uid, widget.snap['likes']);
                        // setState(() {
                        //   isAnimating = true;
                        // });
                      },
                      child: ZoomOverlay(
                        modalBarrierColor: Colors.black12, // optional
                        minScale: 0.5, // optional
                        maxScale: 3.0, // optional
                        twoTouchOnly: true,
                        animationDuration: const Duration(milliseconds: 300),
                        animationCurve: Curves.fastOutSlowIn,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            SizedBox(
                              height: height * 0.60,
                              width: width,
                              child: post.image.length == 1
                                  ? Column(
                                      children: [
                                        Expanded(
                                          child: Image(
                                            width: width,
                                            height: 350,
                                            image: CachedNetworkImageProvider(
                                                post.image[0]),
                                          ),
                                        ),
                                      ],
                                    )
                                  : GridView.builder(
                                    controller: _scrollController,
                                      scrollDirection: Axis.horizontal,
                                      itemCount: post.image.length,
                                      gridDelegate:
                                          const SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: 1,
                                        childAspectRatio: 1.15,
                                        mainAxisSpacing: 1,
                                      ),
                                      itemBuilder:
                                          (BuildContext context, int index) {
                                        return Image(
                                          image: CachedNetworkImageProvider(
                                              post.image[index]),
                                          width: width,
                                          height: 350,
                                          fit: BoxFit.cover,
                                        );
                                      },
                                    ),
                            ),
                            AnimatedOpacity(
                              duration: const Duration(milliseconds: 200),
                              opacity: isAnimating ? 1 : 0,
                              child: LikeAnimation(
                                isAnimating: isAnimating,
                                duration: const Duration(
                                  milliseconds: 400,
                                ),
                                onEnd: () {
                                  setState(() {
                                    isAnimating = false;
                                  });
                                },
                                child: const Icon(
                                  Icons.favorite,
                                  color: Color.fromRGBO(255, 255, 255, 1),
                                  size: 130,
                                ),
                              ),
                            )
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(post.location),
                          Text(post.caption),
                        ],
                      ),
                    ),
                    const Divider(),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
