import 'package:back_in_249/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/post.dart';
import '../../providers/post_provider.dart';
import '../../pages/profile.dart';
import '../../providers/theme_provider.dart';
import '../../providers/user_provider.dart';
import '../report.dart';

class CardHeader extends ConsumerWidget {
  final PostModel post;
  final String userName;
  final String profilePicUrl;
  final String bio;

  const CardHeader({
    super.key,
    required this.post,
    required this.userName,
    required this.profilePicUrl,
    required this.bio,
  });

  String capitalizeName(String name) {
    return name.split(' ').map((word) {
      return word.isEmpty
          ? ''
          : word[0].toUpperCase() + word.substring(1).toLowerCase();
    }).join(' ');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUserId = FirebaseAuth.instance.currentUser!.uid;
    final postProviderNotifier = ref.read(postProvider.notifier);
    final themeState = ref.watch(themeProvider);
    final localizations = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;

    return Container(
      padding:
          EdgeInsets.symmetric(vertical: 8, horizontal: isLandscape ? 16 : 4),
      decoration: BoxDecoration(
        color: themeState.isDarkMode
            ? theme.appBarTheme.backgroundColor
            : theme.scaffoldBackgroundColor,
        borderRadius: themeState.isDarkMode ? null : BorderRadius.circular(15),
        boxShadow: [
          themeState.isDarkMode
              ? const BoxShadow()
              : BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1), // Fixed: withOpacity
                  blurRadius: 10,
                  spreadRadius: 2,
                  offset: const Offset(0, 4),
                ),
        ],
      ),
      child: Row(
        children: [
          InkWell(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => ProfilePage(
                  userId: post.userId,
                ),
              ),
            ),
            child: CircleAvatar(
              radius: isLandscape ? 40 : 30,
              backgroundColor: const Color(0xFF31C48D),
              backgroundImage: profilePicUrl.isEmpty // Fixed: isEmpty instead of == ''
                  ? null
                  : CachedNetworkImageProvider(profilePicUrl),
              child: profilePicUrl.isEmpty // Fixed: isEmpty instead of == ''
                  ? Text(
                      userName.isNotEmpty
                          ? userName.substring(0, 1).toUpperCase()
                          : '',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    )
                  : null,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(left: 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    capitalizeName(userName),
                    style: TextStyle(
                      fontSize: isLandscape ? 22 : 18,
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).textTheme.bodyLarge!.color,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    bio.isEmpty ? localizations!.label_no_bio : bio,
                    style: TextStyle(
                      fontSize: isLandscape ? 14 : 12,
                      color: Theme.of(context).textTheme.bodyLarge!.color,
                    ),
                  ),
                ],
              ),
            ),
          ),
          IconButton(
            onPressed: () {
              _showOptionsBottomSheet(
                context, 
                ref, 
                currentUserId, 
                postProviderNotifier, 
                localizations!
              );
            },
            icon: Icon(
              Icons.more_vert,
              color: Theme.of(context).textTheme.bodyLarge!.color,
            ),
          ),
        ],
      ),
    );
  }

  void _showOptionsBottomSheet(
    BuildContext context,
    WidgetRef ref,
    String currentUserId,
    PostNotifier postProviderNotifier,
    AppLocalizations localizations,
  ) {
    showModalBottomSheet(
      context: context,
      builder: (context) => ListView(
        padding: const EdgeInsets.symmetric(vertical: 16),
        shrinkWrap: true,
        children: [
          if (post.userId == currentUserId) ...[
            ListTile(
              leading: const Icon(Icons.edit),
              title: Text(localizations.label_edit),
              onTap: () {
                Navigator.of(context).pop();
                // TODO: Implement edit functionality
                _showEditNotImplemented(context, localizations);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: Text(localizations.label_delete),
              onTap: () {
                Navigator.of(context).pop();
                _confirmDelete(context, postProviderNotifier, localizations);
              },
            ),
          ],
          if (post.userId != currentUserId) ...[
            ListTile(
              leading: const Icon(Icons.block, color: Colors.orange),
              title: Text(localizations.label_block),
              onTap: () async {
                Navigator.of(context).pop();
                await _blockUser(context, ref, post.userId, postProviderNotifier, localizations);
              },
            ),
            ListTile(
              leading: const Icon(Icons.report, color: Colors.red),
              title: Text(localizations.label_report),
              onTap: () {
                Navigator.of(context).pop();
                _showReportDialog(context, postProviderNotifier, localizations);
              },
            ),
          ],
        ],
      ),
    );
  }

  void _showEditNotImplemented(BuildContext context, AppLocalizations localizations) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(localizations.feature_coming_soon),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _blockUser(
    BuildContext context,
    WidgetRef ref,
    String userId,
    PostNotifier postProviderNotifier,
    AppLocalizations localizations,
  ) async {
    try {
      await ref.read(userProvider.notifier).blockUser(userId);
      await postProviderNotifier.fetchPosts();
      
      if (!context.mounted) return;
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(localizations.user_blocked),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${localizations.error}: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _showReportDialog(
    BuildContext context,
    PostNotifier postProviderNotifier,
    AppLocalizations localizations,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return Report(
          id: post.id,
          type: "Report post",
          reportFunction: (String id, String reason) async {
            try {
              await postProviderNotifier.reportPost(id, reason);
              if (context.mounted) {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text("${localizations.post_reported}: $reason"),
                    backgroundColor: Colors.green,
                  ),
                );
              }
            } catch (e) {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('${localizations.error}: $e'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            }
          },
        );
      },
    );
  }

  void _confirmDelete(
    BuildContext context, 
    PostNotifier postProviderNotifier, 
    AppLocalizations localizations
  ) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(localizations.label_delete_post),
          content: Text(localizations.label_are_you_sure),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(localizations.label_cancel),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop(); // Close confirmation dialog first
                await _deletePost(context, postProviderNotifier, localizations);
              },
              child: Text(
                localizations.label_delete,
                style: const TextStyle(color: Colors.redAccent),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _deletePost(
    BuildContext context,
    PostNotifier postProviderNotifier,
    AppLocalizations localizations,
  ) async {
    try {
      await postProviderNotifier.deletePost(post);
      
      if (!context.mounted) return;
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(localizations.post_deleted),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${localizations.error}: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}

// import 'package:back_in_249/l10n/app_localizations.dart';
// import 'package:flutter/material.dart';
// import 'package:cached_network_image/cached_network_image.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart'; // Import Riverpod

// import '../../models/post.dart';
// import '../../providers/post_provider.dart'; // Updated to Riverpod
// import '../../pages/profile.dart';
// import '../../providers/theme_provider.dart'; // Updated to Riverpod
// import '../../providers/user_provider.dart';
// import '../report.dart'; // Updated to Riverpod

// class CardHeader extends ConsumerWidget {
//   final PostModel post;
//   final String userName;
//   final String profilePicUrl;
//   final String bio;

//   const CardHeader({
//     super.key,
//     required this.post,
//     required this.userName,
//     required this.profilePicUrl,
//     required this.bio,
//   });

//   String capitalizeName(String name) {
//     return name.split(' ').map((word) {
//       return word.isEmpty
//           ? ''
//           : word[0].toUpperCase() + word.substring(1).toLowerCase();
//     }).join(' ');
//   }

//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final currentUserId = FirebaseAuth.instance.currentUser!.uid;
//     final postProviderNotifier = ref.read(postProvider.notifier);
//     final themeState = ref.watch(themeProvider);
//     final localizations = AppLocalizations.of(context);
//     final theme = Theme.of(context);
//     final isLandscape =
//         MediaQuery.of(context).orientation == Orientation.landscape;

//     return Container(
//       padding:
//           EdgeInsets.symmetric(vertical: 8, horizontal: isLandscape ? 16 : 4),
//       decoration: BoxDecoration(
//         color: themeState.isDarkMode
//             ? theme.appBarTheme.backgroundColor
//             : theme.scaffoldBackgroundColor,
//         borderRadius: themeState.isDarkMode ? null : BorderRadius.circular(15),
//         boxShadow: [
//           themeState.isDarkMode
//               ? const BoxShadow()
//               : BoxShadow(
//                   color: Colors.black.withValues(alpha:0.1),
//                   blurRadius: 10,
//                   spreadRadius: 2,
//                   offset: const Offset(0, 4),
//                 ),
//         ],
//       ),
//       child: Row(
//         children: [
//           InkWell(
//             onTap: () => Navigator.of(context).push(
//               MaterialPageRoute(
//                 builder: (context) => ProfilePage(
//                   userId: post.userId,
//                 ),
//               ),
//             ),
//             child: CircleAvatar(
//               radius: isLandscape ? 40 : 30,
//               backgroundColor: const Color(0xFF31C48D),
//               backgroundImage: profilePicUrl == ''
//                   ? null
//                   : CachedNetworkImageProvider(
//                       profilePicUrl,
//                     ),
//               child: profilePicUrl == ''
//                   ? Text(
//                       userName.isNotEmpty
//                           ? userName.substring(0, 1).toUpperCase()
//                           : '',
//                       style: const TextStyle(
//                         fontSize: 16,
//                         fontWeight: FontWeight.bold,
//                         color: Colors.white,
//                       ),
//                     )
//                   : null,
//             ),
//           ),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Padding(
//               padding: const EdgeInsets.only(left: 8),
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     capitalizeName(userName),
//                     style: TextStyle(
//                       fontSize: isLandscape ? 22 : 18,
//                       fontWeight: FontWeight.w600,
//                       color: Theme.of(context).textTheme.bodyLarge!.color,
//                     ),
//                   ),
//                   const SizedBox(height: 4),
//                   Text(
//                     bio.isEmpty ? localizations!.label_no_bio : bio,
//                     style: TextStyle(
//                       fontSize: isLandscape ? 14 : 12,
//                       color: Theme.of(context).textTheme.bodyLarge!.color,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//           IconButton(
//             onPressed: () {
//               showModalBottomSheet(
//                   context: context,
//                   builder: (context) => ListView(
//                           padding: const EdgeInsets.symmetric(vertical: 16),
//                           shrinkWrap: true,
//                           children: [
//                             if (post.userId == currentUserId) ...[
//                               ListTile(
//                                 title: Text(localizations!.label_edit),
//                                 onTap: () {
//                                   Navigator.of(context).pop();
//                                 },
//                               ),
//                               ListTile(
//                                 title: Text(localizations.label_delete),
//                                 onTap: () {
//                                   Navigator.of(context).pop();
//                                   _confirmDelete(context, postProviderNotifier);
//                                 },
//                               ),
//                             ],
//                             if (post.userId != currentUserId) ...[
//                               ListTile(
//                                 title: Text(localizations!.label_block),
//                                 onTap: () async {
//                                   Navigator.of(context).pop();

//                                   await ref
//                                       .read(userProvider.notifier)
//                                       .blockUser(post.userId);
//                                   await postProviderNotifier.fetchPosts();
//                                   if (!context.mounted) return;
//                                   ScaffoldMessenger.of(context).showSnackBar(
//                                     SnackBar(
//                                       content: Text(localizations.user_blocked),
//                                     ),
//                                   );
//                                 },
//                               ),
//                               ListTile(
//                                 title: Text(localizations.label_report),
//                                 onTap: () {
//                                   Navigator.of(context).pop();

//                                   showModalBottomSheet(
//                                     context: context,
//                                     builder: (context) {
//                                       return Report(
//                                         id: post.id,
//                                         type: "Report post",
//                                         reportFunction:
//                                             (String id, String reason) async {
//                                           await postProviderNotifier.reportPost(
//                                               id, reason);
//                                           if (context.mounted) {
//                                             ScaffoldMessenger.of(context)
//                                                 .showSnackBar(
//                                               SnackBar(
//                                                 content: Text(
//                                                     "Post reported for: $reason"),
//                                               ),
//                                             );
//                                           }
//                                         },
//                                       );
//                                     },
//                                   );
//                                 },
//                               ),
//                             ],
//                           ]));
//             },
//             icon: Icon(
//               Icons.more_vert,
//               color: Theme.of(context).textTheme.bodyLarge!.color,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   void _confirmDelete(BuildContext context, PostNotifier postProviderNotifier) {
//     final localizations = AppLocalizations.of(context);

//     showDialog(
//       context: context,
//       builder: (BuildContext context) {
//         return AlertDialog(
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(16),
//           ),
//           title: Text(localizations!.label_delete_post),
//           content: Text(localizations.label_are_you_sure),
//           actions: [
//             TextButton(
//               onPressed: () {
//                 Navigator.of(context).pop();
//               },
//               child: Text(localizations.label_cancel),
//             ),
//             TextButton(
//               onPressed: () async {
//                 // Navigator.of(context).pop();
//                 await postProviderNotifier.deletePost(post).then((_) {
//                   if (!context.mounted) return;
//                   Navigator.of(context).pop();
//                   ScaffoldMessenger.of(context).showSnackBar(
//                     SnackBar(content: Text(localizations.post_deleted)),
//                   );
//                 });
//               },
//               child: Text(
//                 localizations.label_delete,
//                 style: const TextStyle(color: Colors.redAccent),
//               ),
//             ),
//           ],
//         );
//       },
//     );
//   }
// }
