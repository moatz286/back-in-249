import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';

import '../pages/image_preview.dart';
import '../widgets/loading.dart';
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
    final currentUser = _auth.currentUser?.uid;
    DocumentSnapshot userDoc =
        await _firestore.collection('users').doc(widget.userId).get();
    userDetails = userDoc.data() as Map<String, dynamic>?;
    if (currentUser != widget.userId) {
      isFollowing = userDetails?['followers']!.contains(currentUser);
    }
  }

  @override
  void dispose() {
    super.dispose();
    userDetails?.clear();
    userPosts.clear();
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await fetchUserDetails();
      userProvider.fetchUserPosts(widget.userId);
      if (userDetails != null) {
        userPosts = userProvider.userPosts;
      }
    });
    final currentUserId = _auth.currentUser?.uid;
    final name = userDetails?['name'];
    final height = MediaQuery.of(context).size.height;
    return Scaffold(
      appBar: AppBar(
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
                                    await userProvider.signOut().then(
                                        (onValue) =>
                                            Navigator.of(context).pop()),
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
              child: LoadingIndicator(),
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
                              onPressed: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) => FollowPreview(
                                      title: 'Followers',
                                      followers: userDetails?['followers']),
                                ),
                              ),
                              child: Text(
                                "${userDetails?['followers'].length} followers",
                                style: kTextStyle,
                              ),
                            ),
                            const SizedBox(width: 15),
                            TextButton(
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (ctx) => FollowPreview(
                                      title: 'Followers',
                                      followers: userDetails?['following'],
                                    ),
                                  ),
                                );
                              },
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
                            userProvider.toggleFollow(
                                currentUserId, widget.userId, isFollowing);
                          },
                          child: Text(isFollowing ? 'Unfollow' : 'Follow'),
                        ),
                    ],
                  ),
                ),
                const Divider(),
                SizedBox(
                  height: height / 2,
                  child: GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: userPosts.length,
                    itemBuilder: (context, index) {
                      var postData = userPosts[index];
                      final id = postData['id'];

                      return InkWell(
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => ImagePreview(
                              postId: id,
                              id: widget.userId,
                            ),
                          ),
                        ),
                        child: SizedBox(
                          height: height / 2,
                          child: CachedNetworkImage(
                            imageUrl: postData["image"][0],
                            placeholder: (context, url) => Container(
                              height: CachedNetworkImage(
                                imageUrl: postData['image'][0],
                              ).height,
                              width: CachedNetworkImage(
                                imageUrl: postData['image'][0],
                              ).width,
                              color: Theme.of(context).primaryColor,
                            ),
                            fit: BoxFit.fitHeight,
                            errorWidget: (context, url, error) =>
                                const Icon(Icons.error),
                          ),
                        ),
                      );
                    },
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: 3,
                      mainAxisSpacing: 3,
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
