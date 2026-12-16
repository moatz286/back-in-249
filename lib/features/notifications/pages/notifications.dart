import 'package:back_in_249/core/widgets/adaptive.dart';
import 'package:flutter/material.dart';
import 'package:back_in_249/core/localization/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:back_in_249/features/notifications/providers/notification_provider.dart';
import 'package:back_in_249/core/theme/theme_provider.dart';
import 'package:back_in_249/core/widgets/shimmer_box.dart';
import 'package:back_in_249/core/widgets/empty_state.dart';
import 'package:back_in_249/core/widgets/error_state.dart';
import 'package:back_in_249/core/widgets/user_avatar.dart';
import 'package:back_in_249/features/notifications/services/notifications_channels.dart';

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

  // Icon badge shown over the avatar's corner, distinguishing notification
  // types at a glance the way the rest of the app already does for post
  // reaction badges.
  IconData _typeIcon(String type) {
    switch (type) {
      case 'follow_request':
        return Icons.how_to_reg_rounded;
      case 'follow_acceptance':
        return Icons.check_circle_rounded;
      case 'new_follower':
        return Icons.person_add_alt_1_rounded;
      default:
        return Icons.favorite_rounded;
    }
  }

  Color _typeColor(String type, ThemeData theme) {
    switch (type) {
      case 'follow_request':
      case 'follow_acceptance':
      case 'new_follower':
        return theme.primaryColor;
      default:
        return Colors.redAccent;
    }
  }

  // "2m", "3h", "5d" for anything recent, falling back to a date once it's
  // more than a week old -- matches the glanceable style of the reaction
  // count badges on post tiles elsewhere in the app, rather than the full
  // "MMM d, y - h:mm a" timestamp this previously always showed.
  String _relativeTime(DateTime timestamp) {
    final diff = DateTime.now().difference(timestamp);
    if (diff.inMinutes < 1) return 'now';
    if (diff.inHours < 1) return '${diff.inMinutes}m';
    if (diff.inDays < 1) return '${diff.inHours}h';
    if (diff.inDays < 7) return '${diff.inDays}d';
    return DateFormat('MMM d, y').format(timestamp);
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
      return ErrorStateWidget(
        message: notificationState.errorMessage,
        onRetry: () => ref
            .read(notificationProvider(receiverId).notifier)
            .fetchNotifications(receiverId),
      );
    }

    if (notificationState.notifications.isEmpty) {
      return EmptyStateWidget(
        icon: Icons.notifications_none,
        title: localizations!.no_notifications,
      );
    }

    final hasUnread = notificationState.notifications.any((n) => !n.isRead);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: hasUnread
                    ? () => ref
                        .read(notificationProvider(receiverId).notifier)
                        .markAllAsRead(receiverId)
                    : null,
                child: Text(localizations!.markAllAsRead),
              ),
              TextButton(
                onPressed: () => _confirmClearAll(context, ref, localizations),
                child: Text(
                  localizations.clearAll,
                  style: const TextStyle(color: Colors.redAccent),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: RefreshIndicator.adaptive(
            onRefresh: () => ref
                .read(notificationProvider(receiverId).notifier)
                .fetchNotifications(receiverId),
            child: ListView.separated(
              itemCount: notificationState.notifications.length,
              separatorBuilder: (_, __) => Divider(
                height: 1,
                indent: 72,
                color: themeState.isDarkMode ? Colors.white12 : Colors.black12,
              ),
              itemBuilder: (context, index) {
                final notification = notificationState.notifications[index];
                final formattedName =
                    capitalizeName(notification.creatorName ?? '');
                final typeColor = _typeColor(notification.type, theme);

                String notificationText = '';
                switch (notification.type) {
                  case 'follow_acceptance':
                    notificationText =
                        "$formattedName ${localizations.accept}";
                    break;
                  case 'new_follower':
                    notificationText =
                        "$formattedName ${localizations.followedYou}";
                    break;
                  case 'follow_request':
                    notificationText =
                        "$formattedName ${localizations.requested}";
                    break;
                  default:
                    notificationText =
                        "$formattedName ${localizations.reactToYourPost}";
                }

                return ListTile(
                  tileColor: notification.isRead
                      ? null
                      : theme.primaryColor.withValues(alpha: 0.06),
                  onTap: () {
                    if (!notification.isRead) {
                      ref
                          .read(notificationProvider(receiverId).notifier)
                          .markAsRead(notification.id);
                    }
                    NotificationsServices.navigateForNotification(
                      type: notification.type,
                      creatorId: notification.creatorId,
                      receiverId: notification.receiverId,
                      postId: notification.postId,
                    );
                  },
                  leading: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      UserAvatar(
                        profilePicUrl: notification.creatorProfilePic,
                        name: formattedName,
                        radius: 24,
                      ),
                      Positioned(
                        bottom: -2,
                        right: -2,
                        child: Container(
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            color: typeColor,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: theme.scaffoldBackgroundColor,
                              width: 2,
                            ),
                          ),
                          child: Icon(
                            _typeIcon(notification.type),
                            size: 10,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  title: Text(
                    notificationText,
                    style: TextStyle(
                      color: themeState.isDarkMode
                          ? Colors.white
                          : theme.primaryColor,
                      fontWeight: notification.isRead
                          ? FontWeight.normal
                          : FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(
                    _relativeTime(notification.timestamp),
                    style: TextStyle(
                      color: themeState.isDarkMode
                          ? Colors.white54
                          : Colors.black54,
                    ),
                  ),
                  trailing: notification.isRead
                      ? null
                      : Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: theme.primaryColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _confirmClearAll(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations localizations,
  ) async {
    final confirmed = await showAdaptiveDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog.adaptive(
        title: Text(localizations.clearAllNotificationsTitle),
        content: Text(localizations.clearAllNotificationsMessage),
        actions: [
          AdaptiveDialogAction(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(localizations.label_cancel),
          ),
          AdaptiveDialogAction(
            destructive: true,
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(localizations.clearAll),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref
          .read(notificationProvider(receiverId).notifier)
          .clearAll(receiverId);
    }
  }
}
