import 'package:back_in_249/pages/image_preview.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';

import '../helpers/user_provider.dart';
import 'follow_preview.dart';

class ProfilePage extends StatefulWidget {
  final String userId;
  const ProfilePage({super.key, required this.userId});

  @override
  State<ProfilePage> createState() => _ProfileState();
}

class _ProfileState extends State<ProfilePage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  Map<String, dynamic>? userDetails;
  List<Map<String, dynamic>> userPosts = [];
  TextStyle kTextStyle = const TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w500,
      color: Colors.deepPurpleAccent);

  bool isFollowing = false;
  _ProfileState();

  Future<void> fetchUserDetails() async {
    DocumentSnapshot userDoc =
        await _firestore.collection('users').doc(widget.userId).get();
    // setState(() {
    userDetails = userDoc.data() as Map<String, dynamic>?;
    // });
  }


  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    WidgetsBinding.instance.addPostFrameCallback((_) async{
      await fetchUserDetails();
      // await userProvider.fetchUserDetails(_auth.currentUser!.uid);
      userProvider.fetchUserPosts(widget.userId);
      // print(userDetails);
      if (userDetails != null) {
        // setState(() {
        // userDetails = userProvider.userModel?.toMap();
        userPosts = userProvider.userPosts;
        // print(userDetails);
        // isFollowing = userDetails?['following']!.contains();
        // print(isFollowing);
        // });
      }
    });
    final currentUserId = _auth.currentUser?.uid;
    // var isFollowing1 =
    //     userProvider.userModel!.following.contains(widget.userId);
    var name = userDetails?['name'];
    // List<dynamic> posts = userDetails?['posts'];
    var height = MediaQuery.of(context).size.height;
      // isFollowing = userDetails?['following'] != null &&
      //     (userDetails?['following'] as List).contains(widget.userId);
    return Scaffold(
      appBar: AppBar(
        // title: Text(_name),
        actions: [
          IconButton(
            onPressed: () => showModalBottomSheet(
                context: context,
                builder: (BuildContext context) {
                  return currentUserId == widget.userId
                      ? SizedBox(
                          height: 200,
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: <Widget>[
                                InkWell(
                                  onTap: () async => {
                                   await userProvider.signOut(),
                                    // if (context.mounted)
                                    //   {
                                    //     Navigator.of(context).pushReplacement(
                                    //       MaterialPageRoute(
                                    //         builder: (ctx) => const AuthPage(),
                                    //       ),
                                    //     ),
                                    //   },
                                  },
                                  child: const ListTile(
                                    leading: IconButton(
                                      onPressed: null,
                                      icon: Icon(Icons.exit_to_app_outlined),
                                    ),
                                    trailing: Text('تسجيل الخروج'),
                                  ),
                                )
                              ],
                            ),
                          ),
                        )
                      : const SizedBox();
                }),
            icon: const Icon(Icons.more_vert_outlined),
          )
        ],
        title: Text(
          userDetails != null ? "@${userDetails?['handler']}" : "Profile",
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900),
        ),
        centerTitle: true,
      ),
      body: userDetails == null
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : ListView(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      CircleAvatar(
                        radius: 50,
                        backgroundImage: userDetails!['profilePicUrl'] == ''
                            ? null
                            : CachedNetworkImageProvider(
                                userDetails!['profilePicUrl'],
                              ),
                        child: userDetails?['profilePicUrl'] == ''
                            ? Text(
                                '$name'.substring(0, 1).toUpperCase(),
                                style: const TextStyle(
                                    fontSize: 34, fontWeight: FontWeight.w600),
                              )
                            : null,
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(
                          name,
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w500),
                        ),
                      ),
                      const SizedBox(width: 15),
                      Padding(
                        padding: const EdgeInsets.only(left: 8.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            TextButton(
                              onPressed: () {},
                              child: Text(
                                "${userDetails?['posts'].length} posts",
                                style: kTextStyle,
                              ),
                            ),
                            const SizedBox(width: 15),
                            TextButton(
                              onPressed: () => MaterialPageRoute(
                                builder: (context) => FollowPreview(
                                    title: '',
                                    followers:
                                        userProvider.userModel!.followers),
                              ),
                              child: Text(
                                "${userDetails?['followers'].length} followers",
                                style: kTextStyle,
                              ),
                            ),
                            const SizedBox(width: 15),
                            TextButton(
                              onPressed: () {},
                              child: Text(
                                "${userDetails?['following'].length} following",
                                style: kTextStyle,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Follow button
                      if (currentUserId != null &&
                          widget.userId != currentUserId)
                        ElevatedButton(
                          onPressed: () {
                            userProvider
                                .toggleFollow(
                                    currentUserId, widget.userId, isFollowing)
                                .then((_) {
                              setState(() {
                                //   // Update isFollowing state
                                // fetchUserDetails();
                                isFollowing = !isFollowing; // Toggle the state
                              });
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(isFollowing
                                      ? "Followed $name"
                                      : "Unfollowed $name"),
                                ),
                              );
                            });
                          },
                          child: Text(isFollowing ? 'Unfollow' : 'Follow'),
                        ),
                    ],
                  ),
                ),
                const Divider(),
                // posts.isEmpty ? const Center(child: Text('No Posts')) :
                SizedBox(
                  height: height,
                  child: GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: userPosts.length,
                    itemBuilder: (context, index) {
                      // var postData = userPosts ;

                      var postData = userPosts[index];
                      List<String> postImages =
                          List<String>.from(postData["image"]);
                      return InkWell(
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => ImagePreview(
                              imageSrc: postImages,
                              postCaption: postData['caption'],
                              postLocation: postData['location'],
                            ),
                          ),
                        ),
                        child: postData.isEmpty ? Container(color: Colors.grey,): CachedNetworkImage(
                          imageUrl: postData["image"][0],
                          progressIndicatorBuilder:
                              (context, url, downloadProgress) => Center(
                            child: Container(
                              // color:  Colors.grey.withOpacity(downloadProgress!.progress)
                                  
                            ),
                          ),
                          errorWidget: (context, url, error) =>
                              const Icon(Icons.error),
                        ),
                      );
                    },
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3, crossAxisSpacing: 3, mainAxisSpacing: 3,),
                  ),
                ),
              ],
            ),
    );
  }
}



// FutureBuilder<DocumentSnapshot>(
//             future: _firestore
//                 .collection('users')
//                 .doc(_auth.currentUser!.uid)
//                 .get(),
//             builder: (context, snapshot) {
//               if (snapshot.connectionState == ConnectionState.waiting) {
//                 return const Center(child: CircularProgressIndicator());
//               }
//               if (snapshot.hasData) {
//                 var userData = snapshot.data!.data() as Map<String, dynamic>;
//                 // String name = userData!.name as String;
//                 // print(userData['name']);
//                 var followers = userData['followers'].length;
//                 var following = userData['following'].length;
//                 var posts = userData['posts'].length;
//                 var name = userData['name'];
//                 return ListView(
//                   children: [
//                     // Profile picture and followers/following
//                     Column(
//                       children: [
//                         Padding(
//                           padding: const EdgeInsets.symmetric(horizontal: 8),
//                           child: Row(
//                             mainAxisAlignment: MainAxisAlignment.spaceAround,
//                             children: [
//                               Column(
//                                 mainAxisAlignment:
//                                     MainAxisAlignment.spaceAround,
//                                 children: [
//                                   CircleAvatar(
//                                     radius: 50,
//                                     backgroundImage: NetworkImage(
//                                       userData['profilePicUrl'],
//                                     ),
//                                   ),
//                                   Padding(
//                                     padding: const EdgeInsets.all(8.0),
//                                     child: Text(
//                                       '$name',
//                                       style: const TextStyle(
//                                           fontSize: 18,
//                                           fontWeight: FontWeight.w500),
//                                     ),
//                                   )
//                                 ],
//                               ),
//                               const SizedBox(width: 15),
//                               Text(
//                                 '$followers followers',
//                                 style: kTextStyle,
//                               ),
//                               const SizedBox(width: 15),
//                               Text(
//                                 '$following following',
//                                 style: kTextStyle,
//                               ),
//                               const SizedBox(width: 15),
//                               Text(
//                                 '$posts posts',
//                                 style: kTextStyle,
//                               ),
//                             ],
//                           ),
//                         ),
//                         const SizedBox(height: 20),
//                         // Posts
//                         StreamBuilder(
//                             stream: _firestore
//                                 .collection('posts')
//                                 .where('userId',
//                                     isEqualTo: _auth.currentUser!.uid)
//                                 .snapshots(),
//                             builder: (context, snapshot) {
//                               if (snapshot.hasData) {
//                                 return SizedBox(
//                                   width: double.infinity,
//                                   height: 300,
//                                   child: GridView.builder(
//                                     itemCount: snapshot.data!.docs.length,
//                                     itemBuilder: (context, index) {
//                                       return const Column(
//                                         children: [s],
//                                       );
//                                     },
//                                     gridDelegate:
//                                         const SliverGridDelegateWithFixedCrossAxisCount(
//                                             crossAxisCount: 3),
//                                   ),
//                                 );
//                               } else {
//                                 return const Center(
//                                     child: CircularProgressIndicator());
//                               }
//                             }),
//                       ],
//                     ),
//                   ],
//                 );
//               }
//               return Center(
//                   child: TextButton(
//                 onPressed: () {},
//                 child: const Text(
//                   'Retry',
//                   style: TextStyle(fontSize: 18),
//                 ),
//               ));
//             })