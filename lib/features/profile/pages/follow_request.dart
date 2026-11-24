import 'package:back_in_249/pages/profile.dart';
import 'package:flutter/material.dart';
import 'package:back_in_249/providers/user_provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../l10n/app_localizations.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:back_in_249/providers/theme_provider.dart';

class FollowRequestsPage extends ConsumerStatefulWidget {
  final String userId;

  const FollowRequestsPage({super.key, required this.userId});

  @override
  ConsumerState<FollowRequestsPage> createState() => _FollowRequestsPageState();
}

class _FollowRequestsPageState extends ConsumerState<FollowRequestsPage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  List<Map<String, dynamic>> followRequests = [];
  List<Map<String, dynamic>> usersDetails = [];
  bool _isLoading = true;
  String _errorMessage = '';
  int _retryCount = 0;
  final int _maxRetries = 3;

  Future<void> fetchFollowRequests() async {
    if (!mounted) return;
    
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final currentUserId = _auth.currentUser!.uid;
      QuerySnapshot followRequestsSnapshot;

      // Try cache first
      try {
        followRequestsSnapshot = await _firestore
            .collection('users')
            .doc(currentUserId)
            .collection('follow_requests')
            .limit(30)
            .get(const GetOptions(source: Source.cache))
            .timeout(const Duration(seconds: 5));
      } catch (e) {
        // If cache fails, try server
        followRequestsSnapshot = await _firestore
            .collection('users')
            .doc(currentUserId)
            .collection('follow_requests')
            .limit(30)
            .get(const GetOptions(source: Source.server))
            .timeout(const Duration(seconds: 10));
      }

      if (!mounted) return;

      setState(() {
        followRequests = followRequestsSnapshot.docs
            .map((doc) => {
                  'followerId': doc['followerId'],
                  'timestamp': doc['timestamp'],
                })
            .toList();
      });

      await fetchUserDetails();
    } catch (e) {
      if (_retryCount < _maxRetries) {
        _retryCount++;
        await Future.delayed(Duration(seconds: 2 * _retryCount)); // Exponential backoff
        await fetchFollowRequests();
      } else {
        if (!mounted) return;
        setState(() {
          _isLoading = false;
          _errorMessage = e.toString();
        });
      }
    }
  }

  Future<void> fetchUserDetails() async {
    try {
      List<Map<String, dynamic>> fetchedUsers = [];
      
      for (var request in followRequests) {
        final followerId = request['followerId'];
        DocumentSnapshot userDoc;

        // Try cache first
        try {
          userDoc = await _firestore
              .collection('users')
              .doc(followerId)
              .get(const GetOptions(source: Source.cache))
              .timeout(const Duration(seconds: 3));
        } catch (e) {
          // If cache fails, try server
          userDoc = await _firestore
              .collection('users')
              .doc(followerId)
              .get(const GetOptions(source: Source.server))
              .timeout(const Duration(seconds: 5));
        }

        if (userDoc.exists) {
          fetchedUsers.add({
            'followerId': followerId,
            'name': userDoc['name'] ?? '',
            'pictureUrl': userDoc['profilePicUrl'] ?? '',
            'handler': userDoc['handler'] ?? '',
          });
        }
      }

      if (!mounted) return;

      setState(() {
        usersDetails = fetchedUsers;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = e.toString();
      });
    }
  }

  String capitalizeName(String name) {
    return name.split(' ').map((word) {
      return word.isEmpty
          ? ''
          : word[0].toUpperCase() + word.substring(1).toLowerCase();
    }).join(' ');
  }

  @override
  void didChangeDependencies() {
    fetchFollowRequests();
    super.didChangeDependencies();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final themeState = ref.watch(themeProvider);
    final userState = ref.read(userProvider.notifier);
    final theme = Theme.of(context);
    final kMyTextStyle = TextStyle(
        fontSize: 18,
        color: themeState.isDarkMode ? Colors.white : theme.primaryColor);

    return Scaffold(
      backgroundColor: themeState.isDarkMode
          ? theme.appBarTheme.backgroundColor
          : theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(localizations!.followRequestsTitle),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            if (_errorMessage.isNotEmpty)
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(
                  'Error: $_errorMessage',
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            if (_isLoading)
              const Expanded(
                child: Center(child: CircularProgressIndicator()),
              )
            else ...[
              Text(
                AppLocalizations.of(context)!
                    .followRequests(followRequests.length),
                style: kMyTextStyle,
              ),
              Expanded(
                child: usersDetails.isEmpty
                    ? Center(
                        child: Text(
                          _errorMessage.isEmpty
                              ? localizations.noFollowRequests 
                              : 
                              localizations.errorLoadingRequests,
                          style: theme.textTheme.bodyLarge,
                        ),
                      )
                    : ListView.builder(
                        itemCount: usersDetails.length,
                        itemBuilder: (context, index) {
                          final user = usersDetails[index];
                          return Container(
                            decoration: BoxDecoration(
                              color: themeState.isDarkMode
                                  ? theme.appBarTheme.backgroundColor
                                  : theme.cardColor,
                              borderRadius: BorderRadius.circular(12.0),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha:0.1),
                                  blurRadius: 4.0,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            margin: const EdgeInsets.symmetric(vertical: 8.0),
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Row(
                                children: [
                                  InkWell(
                                    onTap: () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (ctx) => ProfilePage(
                                            userId: user['followerId'],
                                          ),
                                        ),
                                      );
                                    },
                                    child: CircleAvatar(
                                      radius: 30,
                                      backgroundColor: themeState.isDarkMode
                                          ? theme.canvasColor
                                          : theme.primaryColor,
                                      backgroundImage:
                                          user['pictureUrl'].isNotEmpty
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
                                              style: TextStyle(
                                                color: themeState.isDarkMode
                                                    ? Colors.black54
                                                    : Colors.white,
                                                fontSize: 18,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            )
                                          : null,
                                    ),
                                  ),
                                  const SizedBox(width: 16.0),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          capitalizeName(user['name']),
                                          style:
                                              theme.textTheme.bodyLarge?.copyWith(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        Text(
                                          "@${user['handler']}",
                                          style:
                                              theme.textTheme.bodyMedium?.copyWith(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w500,
                                            color: themeState.isDarkMode
                                                ? Colors.white70
                                                : Colors.black54,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 16.0),
                                  Column(
                                    children: [
                                      ElevatedButton(
                                        onPressed: () async {
                                          if (!mounted) return;
                                          try {
                                            await userState.acceptFollowRequest(
                                                widget.userId, user['followerId']);
                                            await fetchFollowRequests();
                                          } catch (e) {
                                            if (!mounted) return;
                                            setState(() {
                                              _errorMessage = e.toString();
                                            });
                                          }
                                        },
                                        child: Text(localizations.accept),
                                      ),
                                      const SizedBox(height: 8.0),
                                      ElevatedButton(
                                        onPressed: () async {
                                          if (!mounted) return;
                                          try {
                                            await userState.rejectFollowRequest(
                                                widget.userId, user['followerId']);
                                            await fetchFollowRequests();
                                          } catch (e) {
                                            if (!mounted) return;
                                            setState(() {
                                              _errorMessage = e.toString();
                                            });
                                          }
                                        },
                                        child: Text(
                                          localizations.decline,
                                          style: TextStyle(color: Colors.redAccent),
                                        ),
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
          ],
        ),
      ),
    );
  }
}