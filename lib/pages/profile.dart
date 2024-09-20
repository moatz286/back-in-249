import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';

import '../widgets/Profile/log_out_menu.dart';
import '../widgets/Profile/profile_header.dart';
import '../widgets/Profile/user_post_grid.dart';
import '../widgets/loading.dart';
import '../helpers/user_provider.dart';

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
  bool isFollowing = false;

  Future<void> fetchUserDetails() async {
    final currentUser = _auth.currentUser?.uid;
    DocumentSnapshot userDoc =
        await _firestore.collection('users').doc(widget.userId).get();
    userDetails = userDoc.data() as Map<String, dynamic>?;

    if (currentUser != widget.userId) {
      isFollowing = userDetails?['followers']?.contains(currentUser) ?? false;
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
    final name = userDetails?['name'] ?? "User";
    final height = MediaQuery.of(context).size.height;

    return Scaffold(
      appBar: AppBar(
        actions: [
          currentUserId == widget.userId
              ? IconButton(
                  onPressed: () => showLogoutMenu(context, userProvider),
                  icon: const Icon(Icons.more_vert_outlined),
                )
              : const SizedBox(),
        ],
        title: Text(
          userDetails != null ? "@${userDetails?['handler']}" : "Profile",
          style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.white),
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
                  padding: const EdgeInsets.all(8.0),
                  child: buildProfileHeader(height, name, currentUserId, userProvider, context, userDetails, widget.userId, isFollowing),
                ),
                const Divider(),
                buildUserPostsGrid(height, widget.userId, userPosts),
              ],
            ),
    );
  }
}
