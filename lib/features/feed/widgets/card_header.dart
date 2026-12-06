import 'package:back_in_249/core/localization/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:back_in_249/models/post.dart';
import 'package:back_in_249/features/feed/providers/post_provider.dart';
import 'package:back_in_249/features/profile/pages/profile.dart';
import 'package:back_in_249/core/theme/theme_provider.dart';
import 'package:back_in_249/features/profile/providers/user_relations_provider.dart';
import 'package:back_in_249/core/widgets/report.dart';
import 'package:back_in_249/core/widgets/user_avatar.dart';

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
    final currentUserId = FirebaseAuth.instance.currentUser?.uid ?? '';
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
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: themeState.isDarkMode ? 0.3 : 0.1),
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
            child: UserAvatar(
              profilePicUrl: profilePicUrl,
              name: userName,
              radius: isLandscape ? 40 : 30,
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
                _showEditDialog(context, postProviderNotifier, localizations);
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

  Future<void> _showEditDialog(
    BuildContext context,
    PostNotifier postProviderNotifier,
    AppLocalizations localizations,
  ) async {
    final controller = TextEditingController(text: post.caption);
    final newCaption = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(localizations.label_edit),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLines: null,
          textCapitalization: TextCapitalization.sentences,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(localizations.label_cancel),
          ),
          TextButton(
            onPressed: () =>
                Navigator.of(dialogContext).pop(controller.text.trim()),
            child: Text(localizations.label_save),
          ),
        ],
      ),
    );
    controller.dispose();

    if (newCaption == null || newCaption == post.caption) return;
    final saved =
        await postProviderNotifier.editPost(post.copyWith(caption: newCaption));
    if (!saved && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              '${localizations.error}: ${postProviderNotifier.lastError}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _blockUser(
    BuildContext context,
    WidgetRef ref,
    String userId,
    PostNotifier postProviderNotifier,
    AppLocalizations localizations,
  ) async {
    try {
      await ref.read(userRelationsProvider.notifier).blockUser(userId);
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
    final deleted = await postProviderNotifier.deletePost(post);

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(deleted
            ? localizations.post_deleted
            : '${localizations.error}: ${postProviderNotifier.lastError}'),
        backgroundColor: deleted ? Colors.green : Colors.red,
      ),
    );
  }
}

