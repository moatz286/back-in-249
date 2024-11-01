import 'package:flutter/material.dart';
import 'package:back_in_249/providers/user_provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';

import '../providers/theme_provider.dart';

class FollowRequestsPage extends StatefulWidget {
  final String userId;

  const FollowRequestsPage({super.key, required this.userId});

  @override
  State<FollowRequestsPage> createState() => _FollowRequestsPageState();
}

class _FollowRequestsPageState extends State<FollowRequestsPage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  List<Map<String, dynamic>> followRequests = [];
  List<Map<String, dynamic>> usersDetails = []; // List to hold user details

  @override
  void initState() {
    super.initState();
    fetchFollowRequests();
  }

  Future<void> fetchFollowRequests() async {
    final currentUserId = _auth.currentUser!.uid;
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

    // After fetching follow requests, fetch user details
    await fetchUserDetails();
  }

  Future<void> fetchUserDetails() async {
    List<Map<String, dynamic>> fetchedUsers = [];
    for (var request in followRequests) {
      final followerId = request['followerId'];
      DocumentSnapshot userDoc = await _firestore.collection('users').doc(followerId).get();
      if (userDoc.exists) {
        fetchedUsers.add({
          'followerId': followerId,
          'name': userDoc['name'] ?? '',
          'pictureUrl': userDoc['profilePicUrl'] ?? '',
          'handler':userDoc['handler'] ?? ''
        });
      }
    }

    if (!mounted) return;

    setState(() {
      usersDetails = fetchedUsers;
    });
  }
    String capitalizeName(String name) {
      return name.split(' ').map((word) {
        return word.isEmpty
            ? ''
            : word[0].toUpperCase() + word.substring(1).toLowerCase();
      }).join(' ');
    }
  
  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final userProvider = Provider.of<UserProvider>(context);
    final themeProvider = Provider.of<ThemeProvider>(context);
    final theme = Theme.of(context);
    final kMyTextStyle = TextStyle(
        fontSize: 18,
        color: themeProvider.isDarkMode ? Colors.white : theme.primaryColor);

    return Scaffold(
      backgroundColor: themeProvider.isDarkMode
          ? theme.appBarTheme.backgroundColor
          : theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title:  Text(localizations!.followRequestsTitle),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            Text(AppLocalizations.of(context)!.followRequests(followRequests.length), style: kMyTextStyle),
            Expanded(
              child: ListView.builder(
                itemCount: usersDetails.length,
                itemBuilder: (context, index) {
                  final user = usersDetails[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 8.0),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        children: [
                          CircleAvatar(
                              backgroundColor: theme.primaryColor,
                              backgroundImage: user['pictureUrl'].isNotEmpty
                                  ? CachedNetworkImageProvider(
                                      user['pictureUrl'])
                                  : null,
                              child: user['pictureUrl'].isEmpty
                                  ? Text(
                                      user['name'].isNotEmpty
                                          ? user['name']
                                              .substring(0, 1)
                                              .toUpperCase()
                                          : "?",
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    )
                                  : null,
                            ),
                          const SizedBox(width: 16.0),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  capitalizeName(user['name']),
                              style: theme
                                  .textTheme
                                  .bodyLarge
                                  ?.copyWith(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600),
                                ),
                                Text(
                                  "@: ${user['handler']}",
                                  style: theme
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 16.0),
                          Column(
                            children: [
                              ElevatedButton(
                                onPressed: () async{
                                await  userProvider.acceptFollowRequest(widget.userId,user['followerId']);
                                
                                },
                                child:  Text(localizations.accept),
                              ),
                              const SizedBox(height: 8.0),
                              ElevatedButton(
                                onPressed: () async{
                                  await userProvider.rejectFollowRequest(widget.userId,user['followerId']);
                                  
                                },
                                child:  Text(localizations.decline),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}