import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../providers/notification_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/shimmer_box.dart';


class NotificationsPage extends ConsumerWidget {
  final String receiverId;

  const NotificationsPage({required this.receiverId, super.key});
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
    final notificationState = ref.watch(notificationProvider(receiverId));
    final themeState = ref.watch(themeProvider);
    final theme = Theme.of(context);

    if (notificationState.isLoading) {
      return ListView.builder(
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 8,
        itemBuilder: (_, __) => const ShimmerListTile(),
      );
    }

    if (notificationState.errorMessage.isNotEmpty) {
      return Center(
        child: Text(
          notificationState.errorMessage,
          style: TextStyle(
            color: themeState.isDarkMode ? Colors.white : Colors.black,
          ),
        ),
      );
    }

    if (notificationState.notifications.isEmpty) {
      return Center(
        child: Text(
          localizations!.no_notifications,
          style: TextStyle(
            color: themeState.isDarkMode ? Colors.white : Colors.black,
          ),
        ),
      );
    }

    return ListView.builder(
      itemCount: notificationState.notifications.length,
      itemBuilder: (context, index) {
        final notification = notificationState.notifications[index];
        final formattedName = capitalizeName(notification.creatorName ?? '');
        final avi = notification.creatorProfilePic ?? 'https://firebasestorage.googleapis.com/v0/b/back-in-249.appspot.com/o/user-placeholder.png?alt=media&token=48619f3b-a335-4866-a156-7a0edcf6d8bc';

        String notificationText = '';
        switch (notification.type) {
          case 'follow_acceptance':
            notificationText = "$formattedName ${localizations!.accept}";
            break;
          case 'new_follower':
            notificationText = "$formattedName ${localizations!.followedYou}";
            break;
          case 'follow_request':
            notificationText = "$formattedName ${localizations!.requested}";
            break;
          default:
            notificationText = "$formattedName ${localizations!.reactToYourPost}";
        }

        return ListTile(
          leading: CircleAvatar(
            backgroundImage: avi.isNotEmpty
                ? CachedNetworkImageProvider(avi)
                : null,
            child: avi.isEmpty
                ? Text(
                    formattedName.isNotEmpty
                        ? formattedName[0].toUpperCase()
                        : '',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w600,
                      color: themeState.isDarkMode
                          ? Colors.white
                          : Colors.black,
                    ),
                  )
                : null,
          ),
          title: Text(
            notificationText,
            style: TextStyle(
              color: themeState.isDarkMode
                  ? Colors.white
                  : theme.primaryColor,
            ),
          ),
          subtitle: Text(
            DateFormat('MMM d, y - h:mm a').format(notification.timestamp),
            style: TextStyle(
              color: themeState.isDarkMode
                  ? Colors.white54
                  : Colors.black54,
            ),
          ),
        );
      },
    );
  }
}
// class NotificationsPage extends ConsumerWidget {
//   final String receiverId;

//   const NotificationsPage({required this.receiverId, super.key});

//   String capitalizeName(String name) {
//     return name.split(' ').map((word) {
//       return word.isEmpty
//           ? ''
//           : word[0].toUpperCase() + word.substring(1).toLowerCase();
//     }).join(' ');
//   }

//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final localizations = AppLocalizations.of(context);
//     final notificationState = ref.watch(notificationProvider(receiverId));
//     final themeState = ref.watch(themeProvider);
//     final theme = Theme.of(context);
//     return Scaffold(
//       backgroundColor: themeState.isDarkMode
//           ? theme.appBarTheme.backgroundColor
//           : Colors.white,
//       appBar: AppBar(title: Text(localizations!.notifications)),
//       body: notificationState.notifications.isEmpty
//     ? Center(
//         child: Text(
//           'No notifications found',
//           style: TextStyle(
//             color: themeState.isDarkMode ? Colors.white : Colors.black,
//           ),
//         ),
//       )
//     : ListView.builder(
//         itemCount: notificationState.notifications.length,
//         itemBuilder: (context, index) {
//           final notification = notificationState.notifications[index];
//           final userDetails = notificationState.notifications[index];
//           final formattedName = capitalizeName(userDetails.creatorName ?? '');
//           final avi = userDetails.creatorProfilePic ?? 'https://firebasestorage.googleapis.com/v0/b/back-in-249.appspot.com/o/user-placeholder.png?alt=media&token=48619f3b-a335-4866-a156-7a0edcf6d8bc';


//           String notificationText = '';
//           switch (notification.type) {
//             case 'follow_accepted':
//               notificationText = "$formattedName ${localizations.accept}";
//               break;
//             case 'follow':
//               notificationText = "$formattedName ${localizations.followedYou}";
//               break;
//             case 'follow_request':
//               notificationText = "$formattedName ${localizations.requested}";
//               break;
//             default:
//               notificationText =
//                   "$formattedName ${localizations.reactToYourPost}";
//           }

//           return ListTile(
//             leading: CircleAvatar(
//                backgroundImage: avi.isNotEmpty
//                   ? CachedNetworkImageProvider(avi)
//                   : null,
//               child: avi.isEmpty
//                   ? Text(
//                       formattedName.isNotEmpty
//                           ? formattedName[0].toUpperCase()
//                           : '',
//                       style: TextStyle(
//                           fontSize: 32,
//                           fontWeight: FontWeight.w600,
//                           color: themeState.isDarkMode
//                               ? Colors.white
//                               : Colors.black),
//                     )
//                   : null,
//             ),
//             title: Text(
//               notificationText,
//               style: TextStyle(
//                   color: themeState.isDarkMode
//                       ? Colors.white
//                       : theme.primaryColor),
//             ),
//             subtitle: Text(
//               notification.timestamp.toString(),
//               style: TextStyle(
//                   color: themeState.isDarkMode
//                       ? Colors.white
//                       : theme.primaryColor),
//             ),
//           );
//         },
//       ),
//     );
//   }
// }
