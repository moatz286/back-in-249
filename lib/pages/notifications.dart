import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../providers/notification_provider.dart';
import 'package:provider/provider.dart';

import '../providers/theme_provider.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  @override
  void initState() {
    super.initState();
    final String currentUserId =
        FirebaseAuth.instance.currentUser!.uid; // Get current user ID
    Provider.of<NotificationProvider>(context, listen: false)
        .fetchNotifications(currentUserId);
  }

  Future<Map<String, String>> fetchUserDetails(String userId) async {
    DocumentSnapshot userDoc =
        await FirebaseFirestore.instance.collection('users').doc(userId).get();
    if (userDoc.exists) {
      return {
        'name': userDoc['name'],
        'profilePic': userDoc['profilePicUrl'],
      };
    }
    return {'name': 'Unknown', 'profilePic': ''};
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
    final notificationProvider = Provider.of<NotificationProvider>(context);
    final themeProvider = Provider.of<ThemeProvider>(context);
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: themeProvider.isDarkMode
          ? theme.appBarTheme.backgroundColor
          : Colors.white,
      appBar: AppBar(title:  Text(localizations!.notifications)),
      body: FutureBuilder(
        future:
            Future.wait(notificationProvider.notifications.map((notification) {
          return fetchUserDetails(notification.userId);
        }).toList()),
        builder: (context, AsyncSnapshot<List<Map<String, String>>> snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
                child: Text(
              localizations.error_fetching_notifications, 
              style: TextStyle(color: themeProvider.isDarkMode ? Colors.white : theme.primaryColor),
            ));
          }
          if (snapshot.data!.isEmpty) {
            return Center(
                child: Text(
              localizations.no_notifications,
              style: TextStyle(color: themeProvider.isDarkMode ? Colors.white : theme.primaryColor),
            ));
          }
          final userDetailsList = snapshot.data ?? [];

          return ListView.builder(
            itemCount: notificationProvider.notifications.length,
            itemBuilder: (context, index) {
              final notification = notificationProvider.notifications[index];
              final userDetails = userDetailsList[index];
              final formattedName = capitalizeName(userDetails['name'] ?? '');

              return ListTile(
                leading: CircleAvatar(
                  backgroundImage:
                      NetworkImage(userDetails['profilePic'] ?? ''),
                ),
                title: Text(
                  notification.type == 'follow'
                      ? "$formattedName ${localizations.followedYou}"
                      : "$formattedName ${localizations.reactToYourPost}",
                  style: TextStyle(color: themeProvider.isDarkMode ? Colors.white : theme.primaryColor),
                ),
                subtitle: Text(
                  notification.timestamp.toDate().toString(),
                  style: TextStyle(color: themeProvider.isDarkMode ? Colors.white : theme.primaryColor),
                ), // Format it as you like
              );
            },
          );
        },
      ),
    );
  }
}
