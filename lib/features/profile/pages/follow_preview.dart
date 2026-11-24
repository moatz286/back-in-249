import 'package:flutter/material.dart';
import 'package:back_in_249/core/localization/app_localizations.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:back_in_249/features/profile/pages/profile.dart';
import 'package:back_in_249/core/theme/theme_provider.dart';
import 'package:back_in_249/features/profile/widgets/profile_image.dart';
import 'package:back_in_249/core/widgets/loading.dart';

class FollowersPage extends ConsumerWidget {
  final List<String> userIds; // Assume this is passed when calling FollowersPage
  final String title;
  const FollowersPage({super.key, required this.userIds, required this.title});

  Future<List<Map<String, dynamic>>> fetchFollowers() async {
    if (userIds.isEmpty) return [];

    // Fetch all followers' data in a single query
    final followersSnapshot = await FirebaseFirestore.instance
        .collection('users')
        .where(FieldPath.documentId, whereIn: userIds)
        .get();

    return followersSnapshot.docs.map((doc) {
      final data = doc.data();
      return {
        'id': doc.id,
        ...data,
      };
    }).toList();
  }

  String capitalizeName(String name) {
    return name.split(' ').map((word) {
      return word.isEmpty
          ? ''
          : word[0].toUpperCase() + word.substring(1).toLowerCase();
    }).join(' ');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localizations = AppLocalizations.of(context);
    final themeState = ref.watch(themeProvider);
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: themeState.isDarkMode
          ? theme.appBarTheme.backgroundColor
          : Colors.white,
          appBar: AppBar(title: Text(title),centerTitle: true,),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: fetchFollowers(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: LoadingIndicator());
          } else if (snapshot.hasError) {
            return Center(
              child: Text(
                "${localizations!.error}: ${snapshot.error}",
                style: TextStyle(
                  color: themeState.isDarkMode ? Colors.white : theme.primaryColor,
                ),
              ),
            );
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Text(
                "No $title found",
                style: TextStyle(
                  color: themeState.isDarkMode ? Colors.white : theme.primaryColor,
                ),
              ),
            );
          }

          final followers = snapshot.data!;

          return ListView.builder(
            itemCount: followers.length,
            itemBuilder: (context, index) {
              final follower = followers[index];
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: const Color(0xFF31C48D),
                  backgroundImage: profileImage(follower),
                  child: profileImage(follower) == null
                      ? Text(
                          follower['name'].substring(0, 1).toUpperCase(),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        )
                      : null,
                ),
                title: Text(
                  capitalizeName(follower['name']),
                  style: TextStyle(
                    color: themeState.isDarkMode ? Colors.white : theme.primaryColor,
                  ),
                ),
                onTap: () {
                  // Clear the profile data before navigating
                  // ref.read(profileProvider(follower['id']).notifier).clearProfileData();

                  // Navigate to the profile page
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => ProfilePage(
                        key: ValueKey(follower['id']), // Unique key for the new ProfilePage
                        userId: follower['id'],
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}