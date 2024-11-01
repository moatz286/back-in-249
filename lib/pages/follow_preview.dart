import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';

import 'package:back_in_249/pages/profile.dart';
import '../providers/theme_provider.dart';
import '../widgets/Profile/profile_image.dart';
import '../widgets/loading.dart';

class FollowersPage extends StatelessWidget {
  final List<String>
      userIds; // Assume this is passed when calling FollowersPage
  final String title;
  const FollowersPage({super.key, required this.userIds, required this.title});

  Future<List<Map<String, dynamic>>> fetchFollowers() async {
    List<Map<String, dynamic>> followers = [];

    for (String userId in userIds) {
      DocumentSnapshot doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .get();
      if (doc.exists) {
        followers.add(doc.data() as Map<String, dynamic>);
      }
    }

    return followers;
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
    final themeProvider = Provider.of<ThemeProvider>(context);
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: themeProvider.isDarkMode ? theme.appBarTheme.backgroundColor : Colors.white,
      appBar: AppBar(
        title: Text(title),
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: fetchFollowers(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: LoadingIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text("${localizations!.error}: ${snapshot.error}",style: TextStyle(color: themeProvider.isDarkMode ? Colors.white : theme.primaryColor)));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            // TODO:: add no title found local
            return Center(child: Text("No $title found"));
          }

          List<Map<String, dynamic>> followers = snapshot.data!;

          return ListView.builder(
            itemCount: followers.length,
            itemBuilder: (context, index) {
              var follower = followers[index];
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: const Color(0xFF31C48D),
                  backgroundImage: profileImage(follower),
                  child: profileImage(follower) == null
                      ? Text(
                          follower['name'].substring(0, 1).toUpperCase(),
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w600),
                        )
                      : null,
                ),
                title: Text(capitalizeName(follower['name']),style: TextStyle(color: themeProvider.isDarkMode ? Colors.white : theme.primaryColor),), // adjust based on your structure
                onTap: () {
                  // Handle tap (e.g., navigate to profile)
                  Navigator.of(context).push(MaterialPageRoute(
                      builder: (context) =>
                          ProfilePage(userId: follower['id'],)));
                },
              );
            },
          );
        },
      ),
    );
  }
}
