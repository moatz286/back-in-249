import 'package:flutter/material.dart';
import 'package:back_in_249/core/localization/app_localizations.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:back_in_249/features/profile/pages/profile.dart';
import 'package:back_in_249/core/theme/theme_provider.dart';
import 'package:back_in_249/features/profile/widgets/profile_image.dart';
import 'package:back_in_249/core/widgets/loading.dart';

class FollowersPage extends ConsumerStatefulWidget {
  final List<String> userIds; // Assume this is passed when calling FollowersPage
  final String title;
  const FollowersPage({super.key, required this.userIds, required this.title});

  @override
  ConsumerState<FollowersPage> createState() => _FollowersPageState();
}

class _FollowersPageState extends ConsumerState<FollowersPage> {
  // Created once. Building the future inside build() reloaded the whole list
  // (second spinner) every time the page rebuilt, e.g. on coming back from a
  // profile.
  late final Future<List<Map<String, dynamic>>> _future = fetchFollowers();

  Future<List<Map<String, dynamic>>> fetchFollowers() async {
    final userIds = widget.userIds;
    if (userIds.isEmpty) return [];

    // whereIn accepts at most 30 ids per query.
    final chunks = <List<String>>[
      for (var i = 0; i < userIds.length; i += 30)
        userIds.sublist(i, (i + 30).clamp(0, userIds.length)),
    ];
    final snaps = await Future.wait([
      for (final c in chunks)
        FirebaseFirestore.instance
            .collection('users')
            .where(FieldPath.documentId, whereIn: c)
            .get(),
    ]);

    return [
      for (final snap in snaps)
        for (final doc in snap.docs) {'id': doc.id, ...doc.data()},
    ];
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
    final title = widget.title;
    final localizations = AppLocalizations.of(context);
    final themeState = ref.watch(themeProvider);
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: themeState.isDarkMode
          ? theme.appBarTheme.backgroundColor
          : Colors.white,
          appBar: AppBar(title: Text(title),centerTitle: true,),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _future,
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
                  backgroundColor: const Color(0xFF0F7D52),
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