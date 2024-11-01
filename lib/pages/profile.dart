import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:back_in_249/pages/bookmarks.dart';
import 'package:back_in_249/providers/theme_provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';

import '../widgets/Profile/options_menu.dart';
import '../widgets/Profile/profile_header.dart';
import '../widgets/Profile/user_post_grid.dart';
import '../widgets/loading.dart';
import '../providers/user_provider.dart';
import '../widgets/report.dart';
import 'follow_request.dart';

class ProfilePage extends StatefulWidget {
  final String userId;
  final bool isDarkMode;

  const ProfilePage({super.key, required this.userId, this.isDarkMode = false});

  @override
  State<ProfilePage> createState() => _ProfileState();
}

class _ProfileState extends State<ProfilePage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  String currentUserId = FirebaseAuth.instance.currentUser!.uid;
  Map<String, dynamic>? userDetails;
  List<Map<String, dynamic>> userPosts = [];
  List<Map<String, dynamic>> followRequests = [];

  late int followRequestsCount = 0;
  bool isFollowing = false;
  bool isLoading = true;

  Future<void> fetchUserDetails() async {
    // final currentUser = _auth.currentUser?.uid;
    DocumentSnapshot userDoc =
        await _firestore.collection('users').doc(widget.userId).get();

    if (userDoc.exists) {
      userDetails = userDoc.data() as Map<String, dynamic>?;

      if (currentUserId != widget.userId) {
        isFollowing =
            userDetails?['followers']?.contains(currentUserId) ?? false;

        // Check if a follow request was sent
        QuerySnapshot followRequestsSnapshot = await _firestore
            .collection('users')
            .doc(widget.userId) // Check requests where this user is the target
            .collection('follow_requests')
            .where('followerId', isEqualTo: currentUserId)
            .get();

        bool hasSentRequest = followRequestsSnapshot.docs.isNotEmpty;

        if (!mounted) return;
        setState(() {
          userDetails!['hasSentRequest'] = hasSentRequest;
        });
      }
    }
  }

  Future<void> fetchFollowRequests() async {
    // final currentUserId = _auth.currentUser!.uid;
    QuerySnapshot followRequestsSnapshot = await _firestore
        .collection('users')
        .doc(currentUserId)
        .collection('follow_requests')
        .get();
    if (!mounted) return;
    setState(() {
      followRequests = followRequestsSnapshot.docs
          .map((doc) => {
                'followerId': doc['followerId'],
                'timestamp': doc['timestamp'],
              })
          .toList();
    });
  }

  Future<void> fetchUserPosts() async {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    await userProvider.fetchUserPosts(widget.userId);
    userPosts = userProvider.userPosts;
  }

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  Future<void> loadProfile() async {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    await userProvider.checkBlockStatus(
        currentUserId, widget.userId); // Check block status

    // If the user is blocked, do not load posts, just show the blocked info
    if (userProvider.isBlocked) {
      if(!mounted) return;
      setState(() {
        isLoading = false; // Stop loading
      });
      return; // Stop further execution
    }

    if (!mounted) return;
    await fetchUserDetails();
    await fetchUserPosts();
    await fetchFollowRequests();
    if(!mounted) return;
    setState(() {
      isLoading = false;
    });
  }

  Future<void> _sendFollowRequest() async {
    // final currentUser = _auth.currentUser?.uid;
    await _firestore
        .collection('users')
        .doc(widget.userId)
        .collection('follow_requests')
        .add({
      'followerId': currentUserId,
      'timestamp': FieldValue.serverTimestamp(),
    });

    // Re-fetch user details to update the follow request state
    await fetchUserDetails();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final userProvider = Provider.of<UserProvider>(context);
    final themeProvider = Provider.of<ThemeProvider>(context);
    final theme = Theme.of(context);
    // final currentUserId = _auth.currentUser?.uid;
    final name = userDetails?['name'] ?? localizations!.user;
    final height = MediaQuery.of(context).size.height;
    final isBlocked = userProvider.isBlocked;

    final isPrivate = userDetails?['isPrivate'] ?? false;
    final hasSentRequest = userDetails?['hasSentRequest'] ?? false;

    if (isLoading) {
      return const Center(child: LoadingIndicator());
    }

    return Scaffold(
      backgroundColor: themeProvider.isDarkMode
          ? theme.appBarTheme.backgroundColor
          : theme.scaffoldBackgroundColor,
      appBar: AppBar(
        leading: currentUserId == widget.userId
            ? IconButton(
                icon: followRequests.isNotEmpty
                    ? Badge(
                        label: Text(
                          followRequests.length.toString(),
                          style: const TextStyle(color: Colors.white),
                        ),
                        child: const Icon(Icons.notifications),
                      )
                    : const Icon(Icons.notifications),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) =>
                          FollowRequestsPage(userId: currentUserId),
                    ),
                  );
                },
              )
            : null,
        actions: [
          if (currentUserId == widget.userId)
            Row(
              children: [
                IconButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (ctx) => Bookmarks(userId: currentUserId),
                      ),
                    );
                  },
                  icon: const Icon(Icons.bookmark_border),
                ),
                IconButton(
                  onPressed: () => showOptionsMenu(context, userProvider),
                  icon: const Icon(Icons.more_vert_outlined),
                ),
              ],
            )
          else ...[
            IconButton(
              icon: const Icon(Icons.more_vert_outlined),
              onPressed: () {
                showOptionsMenu2(context, userProvider);
              },
            ),
          ],
        ],
        title: Text(
          userDetails != null
              ? "@${userDetails?['handler']}"
              : localizations!.profile,
          style: theme.textTheme.titleLarge?.copyWith(color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: 
         isBlocked ? blockWidget(localizations, theme, context, userProvider): 
           profileBody(height, name, userProvider, isPrivate, hasSentRequest,
              localizations, context),
    );
  }

  Stack profileBody(double height, name, UserProvider userProvider, isPrivate,
      hasSentRequest, AppLocalizations? localizations, BuildContext context) {
    return Stack(
      children: [
        ListView(
          children: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: ProfileHeader(
                height: height,
                name: name,
                currentUserId: currentUserId,
                userProvider: userProvider,
                userDetails: userDetails,
                uid: widget.userId,
                isFollowing: isFollowing,
                fetchDetails: fetchUserDetails(),
              ),
            ),
            const Divider(),
            if (isPrivate && currentUserId != widget.userId) ...[
              if (isFollowing)
                UserPostsGrid(
                  userPosts: userPosts,
                  height: height,
                  userId: currentUserId,
                )
              else if (hasSentRequest)
                ElevatedButton(
                  onPressed: () {},
                  child: Text(
                    localizations!.requested,
                    style: TextStyle(
                      color: Theme.of(context).primaryColor,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                )
              else
                ElevatedButton(
                  onPressed: _sendFollowRequest,
                  child: Text(
                    localizations!.follow,
                    style: TextStyle(
                      color: Theme.of(context).primaryColor,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
            ] else ...[
              UserPostsGrid(
                userPosts: userPosts,
                height: height,
                userId: currentUserId,
              ),
            ],
          ],
        ),
      ],
    );
  }

  Center blockWidget(AppLocalizations? localizations, ThemeData theme,
      BuildContext context, UserProvider userProvider) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            userProvider.isBlockedByProfileUser
                ? localizations!
                    .youAreBlocked // e.g., "You are blocked by this user."
                : localizations!
                    .you_have_blocked_this_user, //localizations.blockedByYouMessage, // e.g., "You have blocked this user."
            style: TextStyle(fontSize: 20, color: theme.primaryColor),
          ),
          if (userProvider.hasBlockedProfileUser)
            ElevatedButton(
              onPressed: () async {
                // Functionality to unblock the user
                await userProvider.unblockUser(widget.userId);
                // Update the local state after unblocking

                loadProfile();
              },
              child: Text(localizations.label_unblock), // e.g., "Unblock"
            ),
        ],
      ),
    );
  }

  void showOptionsMenu2(BuildContext context, UserProvider userProvider) {
    final localizations = AppLocalizations.of(context);

    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Wrap(
          children: [
            ListTile(
                  leading: const Icon(Icons.block),
                        title: Text(userProvider.hasBlockedProfileUser
                            ? localizations!.label_unblock
                            : localizations!.label_block),
                        onTap: () async {
                            Navigator.of(context).pop(); // Close the bottom sheet

                            if (!context.mounted) return;

                            if (userProvider.hasBlockedProfileUser) {
                                await userProvider.unblockUser(widget.userId);
                                if(!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                                    content: Text(localizations.user_unblocked)));

                                // Directly call the checkBlockStatus instead of loadProfile
                                await userProvider.checkBlockStatus(currentUserId, widget.userId);
                            } else {
                                await userProvider.blockUser(widget.userId);
                                if(!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                                    content: Text(localizations.user_blocked)));

                                // Again, directly update the block status
                                await userProvider.checkBlockStatus(currentUserId, widget.userId);
                            }

                            // Optionally, call setState if needed
                            if(!mounted) return;
                            setState(() {});
                        },
                    ),
            ListTile(
              title: Text(localizations.label_report),
              onTap: () {
                Navigator.of(context).pop(); // Close the context menu

                // Show the Report widget in a bottom sheet
                showModalBottomSheet(
                  context: context,
                  builder: (context) {
                    return Report(
                      id: widget.userId, // Pass the postId for the report
                      type: localizations
                          .report_user, // Specify the type as needed
                      reportFunction: (String id, String reason) async {
                        // Call your provider to report the post
                        await context
                            .read<UserProvider>()
                            .reportUser(id, reason);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                                content: Text(
                                    "${localizations.user_reported_for} $reason")),
                          );
                        }
                      },
                    );
                  },
                );
              },
            ),
          ],
        );
      },
    );
  }
}
