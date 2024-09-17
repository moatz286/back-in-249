import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';

import '../../helpers/post_provider.dart';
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



  // final String? postId = feedPost.id;
  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    // final postProvider = Provider.of<PostProvider>(context);
    final post = feedPost;
    return CardContainer(context:context, post:post, userProvider:userProvider, firestore:_firestore, width:myWidth, height:myHeight,name:userName, showEmojiPicker:_showEmojiPicker);
  }
}

const  String userName = '';
final FirebaseFirestore _firestore = FirebaseFirestore.instance;
final FirebaseAuth _auth = FirebaseAuth.instance;
bool isAnimating = false;
const String postId = ""; // Replace with the actual post ID
String userId = ""; // Replace with the actual user ID
String _selectedEmoji = ''; // To store the selected emoji
  List<Widget> reactionWidgets = [];

// Define the emojis you want to show
List<String> emojis = ['😊', '😎', '🥳', '❤️'];

void _showEmojiPicker(BuildContext context) {
  showModalBottomSheet(
    context: context,
    builder: (BuildContext context) {
      final postProvider = Provider.of<PostProvider>(context);
      return Container(
        padding: const EdgeInsets.all(20),
        height: 200,
        child: GridView.builder(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
          ),
          itemCount: emojis.length,
          itemBuilder: (context, index) {
            return GestureDetector(
              onTap: () {
                _selectedEmoji = emojis[index];
                Navigator.pop(context); // Close the picker
                postProvider.toggleReaction(
                    '', _auth.currentUser!.uid, _selectedEmoji);
              },
              child: Center(
                  child: Text(emojis[index],
                      style: const TextStyle(fontSize: 32))),
            );
          },
        ),
      );
    },
  );
}

// void main() {
//   runApp(MyApp());
// }

// class MyApp extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       home: PostCardDemo(),
//     );
//   }
// }

// class PostCardDemo extends StatefulWidget {
//   @override
//   _PostCardDemoState createState() => _PostCardDemoState();
// }

// class _PostCardDemoState extends State<PostCardDemo> {
//   final String postId = "your_post_id"; // Replace with the actual post ID
//   final String userId = "user_id"; // Replace with the actual user ID
//   String _selectedEmoji = ''; // To store the selected emoji

//   // Define the emojis you want to show
//   List<String> emojis = ['😊', '😎', '🥳', '❤️'];

//   void _showEmojiPicker(BuildContext context) {
//     showModalBottomSheet(
//       context: context,
//       builder: (BuildContext context) {
//         return Container(
//           padding: const EdgeInsets.all(20),
//           height: 200,
//           child: GridView.builder(
//             gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//               crossAxisCount: 4,
//               crossAxisSpacing: 10,
//               mainAxisSpacing: 10,
//             ),
//             itemCount: emojis.length,
//             itemBuilder: (context, index) {
//               return GestureDetector(
//                 onTap: () {
//                   Navigator.pop(context); // Close the picker
//                   _toggleReaction(postId, userId, emojis[index]);
//                 },
//                 child: Center(child: Text(emojis[index], style: TextStyle(fontSize: 32))),
//               );
//             },
//           ),
//         );
//       },
//     );
//   }

//   Future<void> _toggleReaction(String postId, String userId, String emoji) async {
//     DocumentReference postRef = FirebaseFirestore.instance.collection('posts').doc(postId);

//     // Fetch the current likes
//     DocumentSnapshot postSnapshot = await postRef.get();
//     Map<String, dynamic>? likes = postSnapshot.data()?['likes'] ?? {};

//     // Check if the user already reacted with this emoji
//     if (likes.containsKey(emoji) && likes[emoji]['userIds'].contains(userId)) {
//       // User already reacted, remove their reaction
//       await postRef.update({
//         'likes.${emoji}.userIds': FieldValue.arrayRemove([userId]),
//       });
//       print("Reaction removed!");
//     } else {
//       // User did not react yet, add their reaction
//       await postRef.set({
//         'likes': {
//           emoji: {'userIds': FieldValue.arrayUnion([userId])}
//         },
//         // To ensure likes keeps existing likes intact
//       }, SetOptions(merge: true));
//       print("Reaction added!");
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text('Post Card with Emoji likes'),
//       ),
//       body: Center(
//         child: Column(
//           children: [
//             // Example post card
//             Card(
//               elevation: 4.0,
//               child: Column(
//                 children: [
//                   Image.network("http://example.com/image.jpg"), // Your post image
//                   Padding(
//                     padding: const EdgeInsets.all(8.0),
//                     child: Text("Post Title"), // Add post title or content
//                   ),
//                   ElevatedButton(
//                     onPressed: () => _showEmojiPicker(context), // Show emoji picker
//                     child: Text('Pick an Emoji'),
//                   ),
//                   StreamBuilder<DocumentSnapshot>(
//                     stream: FirebaseFirestore.instance.collection('posts').doc(postId).snapshots(),
//                     builder: (context, snapshot) {
//                       if (snapshot.connectionState == ConnectionState.waiting) {
//                         return CircularProgressIndicator();
//                       }

//                       if (!snapshot.hasData) return Text("No likes yet!");

//                       Map<String, dynamic> postData = snapshot.data!.data() as Map<String, dynamic>;
//                       Map<String, dynamic> likes = postData['likes'] ?? {};

//                       List<Widget> reactionWidgets = [];
//                       likes.forEach((emoji, data) {
//                         int count = (data['userIds'] as List).length;
//                         reactionWidgets.add(Text('$emoji: $count'));
//                       });

//                       return Column(
//                         children: reactionWidgets,
//                       );
//                     },
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// // import 'package:cloud_firestore/cloud_firestore.dart';
// // import 'package:expandable_text/expandable_text.dart';
// // import 'package:flutter/cupertino.dart';
// // import 'package:flutter/material.dart';
// // import 'package:intl/intl.dart';
// // import 'package:provider/provider.dart';
// // import 'package:zoom_pinch_overlay/zoom_pinch_overlay.dart';

// // import '../helpers/user_provider.dart';
// // import 'like_animtion.dart';

// // class PostCard extends StatefulWidget {
// //   final DocumentSnapshot snap;
// //   const PostCard({super.key, required this.snap});

// //   @override
// //   State<PostCard> createState() => _PostCardState();
// // }

// // class _PostCardState extends State<PostCard> {
// //   bool isAnimating = false;
// //   int numberOfComments = 0;

// //   // @override
// //   // void initState() {
// //   //   super.initState();
// //   //   getComments();
// //   // }

// //   // void getComments() async {
// //     // StreamBuilder(
// //     //   stream: FirebaseFirestore.instance
// //     //       .collection('posts')
// //     //       .doc(widget.snap['postId'])
// //     //       .collection('comments')
// //     //       .snapshots(),
// //     //   builder: (context, snapshot) {
// //     //     if (snapshot.hasData) {
// //     //       numberOfComments = snapshot.data!.docs.length;
// //     //       print(numberOfComments);
// //     //     }
// //     //     return const CircularProgressIndicator();
// //     //   },
// //     // );

// //   //   final QuerySnapshot snap = await FirebaseFirestore.instance
// //   //       .collection('posts')
// //   //       .doc(widget.snap['postId'])
// //   //       .collection('comments')
// //   //       .get();

// //   //   numberOfComments = snap.docs.length;
// //   //   // print(numberOfComments);
// //   // }

// //   @override
// //   Widget build(BuildContext context) {
// //     final  userProvider = Provider.of<UserProvider>(context);

// //     return Container(
// //       color: Colors.white,
// //       padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 1),
// //       child: Column(children: [
// //         Container(
// //           padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 16)
// //               .copyWith(right: 0),
// //           color: Colors.white,
// //           //headerbar
// //           child: Row(
// //             children: [
// //               CircleAvatar(
// //                 radius: 20,
// //                 backgroundImage: NetworkImage(widget.snap['profilePicUrl']),
// //               ),
// //               Expanded(
// //                 child: Padding(
// //                   padding: const EdgeInsets.only(left: 8),
// //                   child: Column(
// //                     mainAxisSize: MainAxisSize.min,
// //                     crossAxisAlignment: CrossAxisAlignment.start,
// //                     children: [
// //                       Text(
// //                         widget.snap['name'],
// //                         style: const TextStyle(fontSize: 15),
// //                       ),
// //                     ],
// //                   ),
// //                 ),
// //               ),
// //               IconButton(
// //                   onPressed: () {
// //                     showDialog(
// //                         context: context,
// //                         builder: (context) => Dialog(
// //                               // backgroundColor: Colors.white10,
// //                               shape: RoundedRectangleBorder(
// //                                   borderRadius: BorderRadius.circular(16)),
// //                               elevation: 0,
// //                               child: ListView(
// //                                 padding:
// //                                     const EdgeInsets.symmetric(vertical: 16),
// //                                 shrinkWrap: true,
// //                                 children: ["Delete", "edit"]
// //                                     .map((e) => InkWell(
// //                                           onTap: () async {
// //                                             // String res =
// //                                             //     await FireStoreMethods()
// //                                             //         .deletePost(
// //                                             //             widget.snap['postId']);
// //                                             // showSnackBar(res, context);
// //                                             // Navigator.pop(context);
// //                                           },
// //                                           child: Container(
// //                                             padding: const EdgeInsets.symmetric(
// //                                                 vertical: 12, horizontal: 16),
// //                                             child: Center(child: Text(e)),
// //                                           ),
// //                                         ))
// //                                     .toList(),
// //                               ),
// //                             ));
// //                   },
// //                   icon: const Icon(
// //                     Icons.more_vert,
// //                   ))
// //             ],
// //           ),
// //         ),
// //         GestureDetector(
// //           onDoubleTap: () async {
// //             // FireStoreMethods().likePost(widget.snap['postId'],
// //             //     user.uid, widget.snap['likes']);
// //             // setState(() {
// //             //   isAnimating = true;
// //             // });
// //           },
// //           child: ZoomOverlay(
// //             modalBarrierColor: Colors.black12, // optional
// //             minScale: 0.5, // optional
// //             maxScale: 3.0, // optional
// //             twoTouchOnly: true,
// //             animationDuration: const Duration(milliseconds: 300),
// //             animationCurve: Curves.fastOutSlowIn,
// //             child: Stack(
// //               alignment: Alignment.center,
// //               children: [
// //                 SizedBox(
// //                   height: MediaQuery.of(context).size.height * 0.45,
// //                   child: Image(
// //                     image: NetworkImage(widget.snap['image'][0]),
// //                     fit: BoxFit.cover,
// //                   ),
// //                 ),
// //                 AnimatedOpacity(
// //                   duration: const Duration(milliseconds: 200),
// //                   opacity: isAnimating ? 1 : 0,
// //                   child: LikeAnimation(
// //                     isAnimating: isAnimating,
// //                     duration: const Duration(
// //                       milliseconds: 400,
// //                     ),
// //                     onEnd: () {
// //                       setState(() {
// //                         isAnimating = false;
// //                       });
// //                     },
// //                     child: const Icon(
// //                       Icons.favorite,
// //                       color: Color.fromRGBO(255, 255, 255, 1),
// //                       size: 130,
// //                     ),
// //                   ),
// //                 )
// //               ],
// //             ),
// //           ),
// //         ),

// //         //like comment save section
// //         Row(
// //           children: [
// //             //like
// //             LikeAnimation(
// //               isAnimating: widget.snap['likes'].contains(userProvider.userModel?.id),
// //               smallLike: true,
// //               child: IconButton(
// //                   onPressed: () async {
// //                     // await FireStoreMethods().likePost(widget.snap['postId'],
// //                     //    user.uid, widget.snap['likes']);
// //                     // setState(() {
// //                     //   isAnimating = true;
// //                     // });
// //                   },
// //                   icon: widget.snap['likes'].contains(userProvider.userModel?.id)
// //                       ? const Icon(
// //                           Icons.favorite,
// //                           color: Colors.red,
// //                           size: 32,
// //                         )
// //                       : const Icon(
// //                           CupertinoIcons.heart,
// //                           size: 32,
// //                         )),
// //             ),

// //             //comment
// //             IconButton(
// //                 onPressed: () {
// //                   // Navigator.of(context).push(MaterialPageRoute(
// //                   //     builder: (context) => CommentScreen(snap: widget.snap)));
// //                 },
// //                 icon: const Icon(
// //                   CupertinoIcons.chat_bubble,
// //                   size: 30,
// //                 )),

// //             //share
// //             IconButton(
// //                 onPressed: () {},
// //                 icon: const Icon(
// //                   CupertinoIcons.paperplane,
// //                   size: 30,
// //                 )),

// //             const Spacer(),
// //             //bookmark
// //             IconButton(
// //                 onPressed: () {},
// //                 icon: const Icon(
// //                   CupertinoIcons.bookmark,
// //                   size: 30,
// //                 ))
// //           ],
// //         ),

// //         //number of likes , description and number of comments
// //         Container(
// //           width: double.infinity,
// //           padding: const EdgeInsets.symmetric(horizontal: 10),
// //           child:
// //               Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
// //             //number of likes
// //             Row(
// //               children: [
// //                 DefaultTextStyle(
// //                   style: Theme.of(context).textTheme.titleSmall!.copyWith(
// //                         fontWeight: FontWeight.bold,
// //                       ),
// //                   child: Text(
// //                     '${widget.snap['likes'].length} likes',
// //                   ),
// //                 ),

// //                 const Spacer(),

// //                 //published date
// //                 Text(
// //                   DateFormat.yMMMd().format(
// //                     widget.snap['datePublished'].toDate(),
// //                   ),
// //                   style: const TextStyle(fontSize: 12),
// //                 ),
// //               ],
// //             ),

// //             const SizedBox(
// //               height: 8,
// //             ),

// //             Column(
// //               children: <Widget>[
// //                 ExpandableText(
// //                   widget.snap['discription'],
// //                   prefixText: widget.snap['username'],
// //                   prefixStyle: const TextStyle(fontWeight: FontWeight.bold),
// //                   expandText: 'show more',
// //                   collapseText: 'show less',
// //                   maxLines: 3,
// //                   linkColor: Colors.blue,
// //                 ),
// //               ],
// //             ),

// //             //number of comments
// //             InkWell(
// //               onTap: () {
// //                 // Navigator.of(context).push(MaterialPageRoute(
// //                 //     builder: (context) => CommentScreen(snap: widget.snap)));
// //               },
// //               child: Container(
// //                   padding: const EdgeInsets.symmetric(vertical: 5),
// //                   child: Text(
// //                     'View all $numberOfComments comments..',
// //                     style: TextStyle(color: Colors.grey.shade700, fontSize: 15),
// //                   )),
// //             )
// //           ]),
// //         )
// //       ]),
// //     );
// //   }
// // }
