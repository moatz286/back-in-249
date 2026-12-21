import 'package:back_in_249/core/utils/capitlize_name.dart';
import 'package:back_in_249/core/widgets/adaptive.dart';
import 'package:back_in_249/core/localization/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:back_in_249/features/profile/providers/muted_users_provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:back_in_249/models/post.dart';
import 'package:back_in_249/features/feed/providers/post_provider.dart';
import 'package:back_in_249/features/profile/pages/profile.dart';
import 'package:back_in_249/features/profile/providers/user_relations_provider.dart';
import 'package:back_in_249/core/widgets/report.dart';
import 'package:back_in_249/core/widgets/user_avatar.dart';

class CardHeader extends ConsumerWidget {
  final PostModel post;
  final String userName;
  final String profilePicUrl;
  final String bio;

  /// Called after the post's caption/location was saved, so the card showing
  /// it can update immediately.
  final void Function(PostModel edited)? onEdited;

  const CardHeader({
    super.key,
    required this.post,
    required this.userName,
    required this.profilePicUrl,
    required this.bio,
    this.onEdited,
  });

  String capitalizeName(String name) {
    return name.split(' ').map((word) {
      return capitalizeWord(word);
    }).join(' ');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUserId = FirebaseAuth.instance.currentUser?.uid ?? '';
    final postProviderNotifier = ref.read(postProvider.notifier);
    final localizations = AppLocalizations.of(context);
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;

    // Some authors have no profile document (their account exists but the
    // profile was never saved). Show a plain label and don't open a profile
    // page that can only say "couldn't open".
    final hasProfile = userName.trim().isNotEmpty;
    final shownName =
        hasProfile ? userName : (localizations?.unknownUser ?? 'Unknown user');

    final VoidCallback? openProfile = !hasProfile
        ? null
        : () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => ProfilePage(userId: post.userId),
              ),
            );

    return Container(
      padding:
          EdgeInsets.symmetric(vertical: 4, horizontal: isLandscape ? 16 : 8),
      child: Row(
        children: [
          InkWell(
            onTap: openProfile,
            child: UserAvatar(
              profilePicUrl: profilePicUrl,
              name: shownName,
              radius: isLandscape ? 34 : 22,
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Padding(
              padding: const EdgeInsetsDirectional.only(start: 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  InkWell(
                    onTap: openProfile,
                    child: Text(
                      capitalizeName(shownName),
                      style: TextStyle(
                        fontSize: isLandscape ? 20 : 16,
                        fontWeight: FontWeight.w700,
                        color: Theme.of(context).textTheme.bodyLarge!.color,
                      ),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    bio.isEmpty ? (hasProfile ? localizations!.label_no_bio : '') : bio,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: isLandscape ? 14 : 12,
                      color: Theme.of(context)
                          .textTheme
                          .bodyLarge!
                          .color
                          ?.withValues(alpha: 0.65),
                    ),
                  ),
                ],
              ),
            ),
          ),
          IconButton(
            tooltip: AppLocalizations.of(context)!.a11yMoreOptions,
            onPressed: () {
              _showOptionsBottomSheet(context, ref, currentUserId,
                  postProviderNotifier, localizations!);
            },
            icon: Icon(
              Icons.adaptive.more,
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
      builder: (context) => SafeArea(
          child: ListView(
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
              leading: const Icon(Icons.volume_off_outlined),
              title: Text(localizations.muteUser),
              onTap: () async {
                Navigator.of(context).pop();
                final messenger = ScaffoldMessenger.of(context);
                final muted = ref.read(mutedUsersProvider.notifier);
                await muted.mute(post.userId);
                messenger.showSnackBar(SnackBar(
                  content: Text(localizations.userMuted),
                  action: SnackBarAction(
                    label: localizations.undo,
                    onPressed: () => muted.unmute(post.userId),
                  ),
                ));
              },
            ),
            ListTile(
              leading: const Icon(Icons.block, color: Colors.orange),
              title: Text(localizations.label_block),
              onTap: () async {
                Navigator.of(context).pop();
                await _blockUser(context, ref, post.userId,
                    postProviderNotifier, localizations);
              },
            ),
            ListTile(
              leading: const Icon(Icons.flag_outlined, color: Colors.red),
              title: Text(localizations.label_report),
              onTap: () {
                Navigator.of(context).pop();
                _showReportDialog(context, postProviderNotifier, localizations);
              },
            ),
          ],
        ],
      )),
    );
  }

  Future<void> _showEditDialog(
    BuildContext context,
    PostNotifier postProviderNotifier,
    AppLocalizations localizations,
  ) async {
    final controller = TextEditingController(text: post.caption);
    final newCaption = await showAdaptiveDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog.adaptive(
        title: Text(localizations.label_edit),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLines: null,
          textCapitalization: TextCapitalization.sentences,
        ),
        actions: [
          AdaptiveDialogAction(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(localizations.label_cancel),
          ),
          AdaptiveDialogAction(
            onPressed: () =>
                Navigator.of(dialogContext).pop(controller.text.trim()),
            child: Text(localizations.label_save),
          ),
        ],
      ),
    );
    // Not disposed here: the dialog is still animating out and its TextField
    // would use a disposed controller (the crash). It is garbage-collected.

    if (newCaption == null || newCaption == post.caption) return;
    final edited = post.copyWith(caption: newCaption);
    final saved = await postProviderNotifier.editPost(edited);
    if (saved) onEdited?.call(edited);
    if (!saved && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
              Text('${localizations.error}: ${postProviderNotifier.lastError}'),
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

  void _confirmDelete(BuildContext context, PostNotifier postProviderNotifier,
      AppLocalizations localizations) {
    showAdaptiveDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog.adaptive(
          title: Text(localizations.label_delete_post),
          content: Text(localizations.label_are_you_sure),
          actions: [
            AdaptiveDialogAction(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(localizations.label_cancel),
            ),
            AdaptiveDialogAction(
              destructive: true,
              onPressed: () async {
                Navigator.of(context).pop(); // Close confirmation dialog first
                await _deletePost(context, postProviderNotifier, localizations);
              },
              child: Text(localizations.label_delete),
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
