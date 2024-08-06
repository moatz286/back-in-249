import 'package:back_in_249/pages/image_preview.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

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
  @override
  void initState() {
    super.initState();
    fetchUserDetails();
    fetchUserPosts();
    isFollowing = userDetails?['following'] != null && (userDetails?['following'] as List).contains(widget.userId);
  }

  Future<void> fetchUserDetails() async {
    DocumentSnapshot userDoc =
        await _firestore.collection('users').doc(widget.userId).get();
    setState(() {
      userDetails = userDoc.data() as Map<String, dynamic>?;
    });
  }

  Future<void> fetchUserPosts() async {
    QuerySnapshot postsSnapshot = await _firestore
        .collection('posts')
        .where('userId', isEqualTo: widget.userId)
        .get();
    setState(() {
      userPosts = postsSnapshot.docs.map((doc) {
        return {
          'image':
              doc['image'], // Assume imageUrl is the field name in Firestore
          'location':
              doc['location'], // Assume location is the field name in Firestore
          'caption':
              doc['caption'], // Assume comment is the field name in Firestore
        };
      }).toList();
    });
  }

  Future<void> toggleFollow(
      String currentUserId, String profileUserId, bool isFollowing) async {
    final userRef =
        FirebaseFirestore.instance.collection('users').doc(currentUserId);
    final seconUserRef =
        FirebaseFirestore.instance.collection('users').doc(profileUserId);

    if (isFollowing) {
      // Unfollow user
      await userRef.update({
        'following': FieldValue.arrayRemove([profileUserId]),
      });
      await seconUserRef.update({
        'followers': FieldValue.arrayRemove([currentUserId]),
      });
    } else {
      // Follow user
      await userRef.update({
        'following': FieldValue.arrayUnion([profileUserId]),
      });
      await seconUserRef.update({
        'followers': FieldValue.arrayUnion([currentUserId]),
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUserId = _auth.currentUser?.uid;
    return Scaffold(
      appBar: AppBar(
        // title: Text(_name),
        actions: [
          IconButton(
              onPressed: () => showModalBottomSheet(
                  context: context,
                  builder: (BuildContext context) {
                    return SizedBox(
                      height: 200,
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            InkWell(
                              onTap: () async => {
                                await FirebaseAuth.instance.signOut(),
                                if (context.mounted)
                                  {
                                    Navigator.of(context).pop(),
                                  },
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
                    );
                  }),
              icon: const Icon(Icons.more_vert_outlined))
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
                        backgroundImage: CachedNetworkImageProvider(
                          userDetails!['profilePicUrl'],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(
                          userDetails?['name'],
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
                            Text(
                              "${userDetails?['posts'].length} posts",
                              style: kTextStyle,
                            ),
                            const SizedBox(width: 15),
                            Text(
                              "${userDetails?['followers'].length} followers",
                              style: kTextStyle,
                            ),
                            const SizedBox(width: 15),
                            Text(
                              "${userDetails?['following'].length} following",
                              style: kTextStyle,
                            ),
                          ],
                        ),
                      ),
                      // Follow button
                      if (currentUserId != null &&
                          widget.userId != currentUserId)
                        ElevatedButton(
                          onPressed: () {
                            toggleFollow(
                                    currentUserId, widget.userId, isFollowing)
                                .then((_) {
                              setState(() {
                                // Update isFollowing state
                                isFollowing = !isFollowing; // Toggle the state
                              });
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(isFollowing
                                      ? "Unfollowed ${userDetails?['name']}"
                                      : "Followed ${userDetails?['name']}"),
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
                SizedBox(
                  height: 300,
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
                        child: CachedNetworkImage(
                          imageUrl: postData["image"][0],
                          progressIndicatorBuilder:
                              (context, url, downloadProgress) => Center(
                                  child: CircularProgressIndicator(
                                      value: downloadProgress.progress)),
                          errorWidget: (context, url, error) =>
                              const Icon(Icons.error),
                        ),
                      );
                    },
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3, childAspectRatio: 1),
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