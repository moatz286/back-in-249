import 'package:back_in_249/models/post.dart';
import 'package:back_in_249/widgets/report.dart';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';

import '../../providers/post_provider.dart';
import '../../pages/profile.dart';
import '../../providers/theme_provider.dart';
import '../../providers/user_provider.dart';

class CardHeader extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final currentUserId = FirebaseAuth.instance.currentUser!.uid;
    final postProvider = Provider.of<PostProvider>(context);
    final themeProvider = Provider.of<ThemeProvider>(context);
    final localizations = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final TextStyle kMyTextStyle = TextStyle(
        color: Theme.of(context).primaryColor,
        fontSize: 16,
        fontWeight: FontWeight.w600);

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      decoration: BoxDecoration(
        color: themeProvider.isDarkMode
            ? theme.appBarTheme.backgroundColor
            : theme.scaffoldBackgroundColor, // Card color from the theme
        borderRadius: themeProvider.isDarkMode
            ? null
            : BorderRadius.circular(15), // Consistent with your theme
        boxShadow: [
          themeProvider.isDarkMode
              ? const BoxShadow()
              : BoxShadow(
                  color: Colors.black.withOpacity(0.1), // Subtle shadow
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
              radius: 30,
              backgroundColor: const Color(0xFF31C48D),
              backgroundImage: profilePicUrl == ''
                  ? null
                  : CachedNetworkImageProvider(
                      profilePicUrl,
                    ),
              child: profilePicUrl == ''
                  ? Text(
                      userName.isNotEmpty
                          ? userName.substring(0, 1).toUpperCase()
                          : '',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white, // White text color for initials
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
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context)
                          .textTheme
                          .bodyLarge!
                          .color, // Body text color from the theme
                    ),
                  ),
                  const SizedBox(height: 4),
                  // Optional: Bio textb
                  Text(
                    bio.isEmpty ? localizations!.label_no_bio : bio,
                    style: TextStyle(
                      fontSize: 12,
                      color: Theme.of(context)
                          .textTheme
                          .bodyLarge!
                          .color, // Using divider color for bio
                    ),
                  ),
                ],
              ),
            ),
          ),
          IconButton(
            onPressed: () {
              showModalBottomSheet(
                  context: context,
                  builder: (context) => ListView(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shrinkWrap: true,
                          children: [
                            if (post.userId == currentUserId) ...[
                              ListTile(
                                title: Text(localizations!.label_edit),
                                onTap: () {
                                  // Handle edit action
                                  Navigator.of(context).pop();
                                  // Place your edit function here, e.g., navigate to edit page
                                },
                              ),
                              ListTile(
                                title: Text(localizations.label_delete),
                                onTap: () {
                                  Navigator.of(context).pop();
                                  _confirmDelete(context, postProvider);
                                },
                              ),
                            ],
                            if (post.userId != currentUserId) ...[
                              ListTile(
                                title: Text(localizations!
                                    .label_block), // Add appropriate localization key
                                onTap: () async {
                                  Navigator.of(context).pop();
                                  await context
                                      .read<UserProvider>()
                                      .blockUser(post.userId);
                                  if (!context.mounted) return;
                                  ScaffoldMessenger.of(context)
                                      .showSnackBar(SnackBar(
                                    content: Text(localizations.user_blocked),
                                  ));
                                },
                              ),
                              ListTile(
                                title: Text(localizations.label_report),
                                onTap: () {
                                  Navigator.of(context)
                                      .pop(); // Close the context menu

                                  // Show the Report widget in a bottom sheet
                                  showModalBottomSheet(
                                    context: context,
                                    builder: (context) {
                                      return Report(
                                        id: post.id, // Pass the postId for the report
                                        type:
                                            "Report post", // Specify the type as needed
                                        reportFunction:
                                            (String id, String reason) async {
                                          // Call your provider to report the post
                                          await context
                                              .read<PostProvider>()
                                              .reportPost(id, reason);
                                          if (context.mounted) {
                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(
                                              SnackBar(
                                                  content: Text(
                                                      "Post reported for: $reason")),
                                            );
                                          }
                                        },
                                      );
                                    },
                                  );
                                },
                              ),
                            ],
                          ]));
            },
            icon: Icon(Icons.more_vert,
                color: Theme.of(context)
                    .textTheme
                    .bodyLarge!
                    .color), // Match icon color with theme
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, PostProvider postProvider) {
    final localizations = AppLocalizations.of(context);

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(localizations!.label_delete_post),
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
                Navigator.of(context).pop();
                await postProvider.deletePost(post).then((_) {
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(localizations.post_deleted)));
                });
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
}
