import 'package:flutter/material.dart';
import 'package:back_in_249/core/theme/theme_provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:back_in_249/features/profile/pages/follow_request.dart';
import 'package:back_in_249/core/localization/app_localizations.dart';
import 'package:back_in_249/models/dirction.dart';
import 'package:back_in_249/models/follow_reques_model.dart';
import 'package:back_in_249/features/profile/providers/profile_provider.dart';
import 'package:back_in_249/features/profile/providers/user_relations_provider.dart';
import 'package:back_in_249/features/profile/pages/user_suggestions_page.dart';
import 'package:back_in_249/features/profile/pages/bookmarks.dart';
import 'package:back_in_249/features/profile/widgets/options_menu.dart';
import 'package:back_in_249/features/profile/widgets/profile_header.dart';
import 'package:back_in_249/features/profile/widgets/user_post_grid.dart';
import 'package:back_in_249/core/widgets/loading.dart';
import 'package:back_in_249/core/widgets/report.dart';
import 'package:back_in_249/core/widgets/empty_state.dart';

class ProfilePage extends ConsumerStatefulWidget {
  final String? userId;
  final bool isDarkMode;

  const ProfilePage({super.key, this.userId, this.isDarkMode = false});

  @override
  ConsumerState<ProfilePage> createState() => _ProfileState();
}

class _ProfileState extends ConsumerState<ProfilePage>
    with AutomaticKeepAliveClientMixin {
  late String _userId;
  final currentUser = FirebaseAuth.instance.currentUser?.uid ?? '';
  bool isFollowing = false;

  // List  followRequests = [];

  @override
  void initState() {
    super.initState();
    _userId = widget.userId ?? currentUser;
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final profileState = ref.watch(profileProvider(_userId));
    ref.listen<ProfileState>(profileProvider(_userId), (previous, next) {
      if (next.hasError) {
        // Show error message using ScaffoldMessenger
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(AppLocalizations.of(context)!.errorLoadingProfile)),
        );
      }
    });
    final profileProviderNotifier = ref.read(profileProvider(_userId).notifier);
    final userProviderNotifier = ref.read(userRelationsProvider.notifier);
    final themeState = ref.watch(themeProvider);
    final theme = Theme.of(context);
    final localizations = AppLocalizations.of(context);
    final List<FollowRequest> followRequests = profileState.followRequests
        .map((req) => FollowRequest.fromMap(req))
        .toList();

    final bool isPrivate = profileState.userDetails?['isPrivate'] ?? false;
    final String name =
        profileState.userDetails?['name'] ?? localizations?.user ?? 'User';
        final String handler = profileState.userDetails?['handler'] ?? '...';
// final List<String> followers = List<String>.from(profileState.userDetails?['followers'] ?? []);

// Relationship status checks
// final isFollowing = followers.contains(currentUser);
// followRequests.any((request) =>
//     request.followerId == currentUser && request.status == 'pending');

    // Check block status from profile state
    final isBlockedByCurrentUser = profileState.isBlockedByCurrentUser;
    final isBlockedByProfileUser = profileState.isBlockedByProfileUser;
    final isBlocked = isBlockedByCurrentUser || isBlockedByProfileUser;

    if (profileState.isLoading) {
      return const Center(child: LoadingIndicator());
    }
    return Scaffold(
      backgroundColor: themeState.isDarkMode
          ? theme.appBarTheme.backgroundColor
          : theme.scaffoldBackgroundColor,
      appBar: AppBar(
        // A visible menu button: with system gesture navigation the
        // left-edge swipe that opens the drawer is the OS back gesture.
        leading: currentUser == _userId &&
                (Scaffold.maybeOf(context)?.hasDrawer ?? false)
            ? IconButton(
                tooltip: AppLocalizations.of(context)!.a11yMenu,
                icon: const Icon(Icons.menu),
                onPressed: () => Scaffold.maybeOf(context)?.openDrawer(),
              )
            : null,
        actions: [
          if (currentUser == _userId)
            Row(
              children: [
                if (isPrivate)
                  IconButton(
                    tooltip: AppLocalizations.of(context)!.followRequestsTitle,
                    icon: followRequests.isNotEmpty
                        ? Badge(
                            label: Text(
                              followRequests.length.toString(),
                              style: const TextStyle(color: Colors.white),
                            ),
                            child: const Icon(Icons.how_to_reg_outlined),
                          )
                        : const Icon(Icons.how_to_reg_outlined),
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) =>
                              FollowRequestsPage(userId: currentUser),
                        ),
                      );
                    },
                  ),
                IconButton(
                  tooltip: AppLocalizations.of(context)!.bookmarks,
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (ctx) => Bookmarks(userId: currentUser),
                      ),
                    );
                  },
                  icon: const Icon(Icons.bookmark_border),
                ),
                IconButton(
                  tooltip: AppLocalizations.of(context)!.peopleYouMayKnow,
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (ctx) => UserSuggestionsPage(
                          onComplete: () {},
                          isComplete: true,
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.group_add_outlined),
                ),
                IconButton(
                  tooltip: AppLocalizations.of(context)!.a11yMoreOptions,
                  onPressed: () => showOptionsMenu(
                      context, ref, currentUser),
                  icon: Icon(Icons.adaptive.more),
                ),
              ],
            )
          else ...[
            IconButton(
              tooltip: AppLocalizations.of(context)!.a11yMoreOptions,
              icon: Icon(Icons.adaptive.more),
              onPressed: () {
                showOptionsMenu2(context, ref, _userId, profileState);
              },
            ),
          ],
        ],
        title: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (isPrivate) ...[
              const Icon(Icons.lock, size: 18, color: Colors.white),
              const SizedBox(width: 5),
            ],
            // Flexible + ellipsis so a long handle shrinks between the
            // leading/action buttons instead of painting underneath them.
            Flexible(
              child: Text(
                profileState.userDetails != null
                    ? AppDirection.isRTL(context)
                        ? "$handler@"
                        : "@$handler"
                    : localizations!.profile,
                style: theme.textTheme.titleLarge
                    ?.copyWith(color: Colors.white, fontSize: 16),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        centerTitle: true,
      ),
      body: isBlocked
          ? blockWidget(localizations, theme, context, profileState, profileProviderNotifier,_userId,
              userProviderNotifier)
          : _buildProfileBody(profileState, profileProviderNotifier,
              userProviderNotifier, name, isPrivate, localizations, theme),
    );
  }

  Widget _buildProfileBody(
    ProfileState profileState,
    ProfileNotifier profileProviderNotifier,
    UserRelationsNotifier userProviderNotifier,
    String name,
    bool isPrivate,
    AppLocalizations? localizations,
    ThemeData theme,
  ) {
    // RE-CALCULATE RELATIONAL STATE LOCALLY FOR CLEANER LOGIC
    final currentUser = FirebaseAuth.instance.currentUser?.uid ?? '';
    final List<String> followers =
        List<String>.from(profileState.userDetails?['followers'] ?? []);
    final List<FollowRequest> followRequests = profileState.followRequests
        .map((req) => FollowRequest.fromMap(req))
        .toList();

    final bool isFollowing = followers.contains(currentUser);
    // `followRequests` comes from a Firestore stream only the profile
    // owner can read -- the requester's own copy of it is always empty
    // (PERMISSION_DENIED), so `hasSentRequest` is the optimistic flag set
    // immediately after a request is sent and is what actually flips this
    // button on the requester's device.
    final bool isRequestSentToThisUser = profileState.hasSentRequest ||
        ref.watch(pendingFollowRequestsProvider).contains(_userId) ||
        followRequests.any((request) =>
            request.followerId == currentUser && request.status == 'pending');
    final bool isOwnProfile = currentUser == _userId;

    return Builder(builder: (context) {
      return LayoutBuilder(
        builder: (context, constraints) {
          final availableHeight = constraints.maxHeight -
              Scaffold.of(context).appBarMaxHeight! -
              MediaQuery.of(context).padding.top;

          Widget contentWidget;

          if (isOwnProfile || !isPrivate || isFollowing) {
            contentWidget = _buildPostsSection(profileState, availableHeight, theme);
          } else if (isPrivate && isRequestSentToThisUser) {
            contentWidget = _buildActionButton(
              localizations!.requested,
              theme,
              () {
                if (mounted) {
                  userProviderNotifier.cancelFollowRequest(_userId);
                }
              },
              muted: true,
            );
          } else if (isPrivate && !isFollowing) {
            contentWidget = _buildActionButton(
              localizations!.follow,
              theme,
              () {
                if (mounted && profileProviderNotifier.canInteract()) {
                  userProviderNotifier.toggleFollow(_userId);
                }
              },
            );
          } else {
            contentWidget =
                Center(child: Text(localizations!.userDetailsNotAvailable));
          }

          return RefreshIndicator.adaptive(
            onRefresh: () async {
              if (mounted) {
                await profileProviderNotifier.refreshProfile();
              }
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: ProfileHeader(
                    height: availableHeight,
                    name: name,
                    currentUserId: currentUser,
                    userRelations: userProviderNotifier,
                    userDetails: profileState.userDetails ?? {},
                    uid: _userId,
                    isFollowing: isFollowing,
                  ),
                ),
                const Divider(),
                if (profileState.userDetails != null)
                  contentWidget
                else
                  Center(child: Text(localizations!.userDetailsNotAvailable)),
              ],
            ),
          );
        },
      );
    });
  }

  Widget _buildActionButton(
    String text,
    ThemeData theme,
    VoidCallback onPressed, {
    bool disabled = false,
    // Grey like the disabled look, but still tappable -- used for
    // "Requested", where tapping cancels the pending request.
    bool muted = false,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ElevatedButton(
          onPressed: disabled ? null : onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor:
                disabled || muted ? theme.disabledColor : theme.primaryColor,
          ),
          child: Text(
            text,
            style: TextStyle(
              color: disabled || muted
                  ? theme.textTheme.bodyLarge?.color?.withValues(alpha: 0.6)
                  : Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    );
  }
  Widget _buildPostsSection(ProfileState profileState, double availableHeight, ThemeData theme) {
    if (profileState.userPosts.isEmpty && !profileState.isLoading) {
      return EmptyStateWidget(
        icon: Icons.no_photography_outlined,
        title: AppLocalizations.of(context)!.noPostsYet,
      );
    }

    return UserPostsGrid(
      userPosts: profileState.userPosts,
      availableHeight: availableHeight,
      userId: _userId,
    );
  }

  @override
  bool get wantKeepAlive => true;
}

Widget blockWidget(
  AppLocalizations? localizations,
  ThemeData theme,
  BuildContext context,
  ProfileState profileState,
  ProfileNotifier profileProviderNotifier,
  String userId,
  UserRelationsNotifier userProviderNotifier,
) {
  return Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          profileState.isBlockedByProfileUser
              ? localizations!.youAreBlocked
              : localizations!.you_have_blocked_this_user,
          style: TextStyle(fontSize: 20, color: theme.primaryColor),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 20),
        if (profileState.isBlockedByCurrentUser)
          ElevatedButton(
            onPressed: () async {
              await userProviderNotifier.unblockUser(userId);
              await profileProviderNotifier.refreshProfile();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(localizations.user_unblocked)),
                );
              }
            },
            child: Text(localizations.label_unblock),
          ),
      ],
    ),
  );
}

void showOptionsMenu2(
  BuildContext context,
  WidgetRef ref,
  String userId,
  ProfileState profileState,
) {
  final localizations = AppLocalizations.of(context);
  final userProviderNotifier = ref.read(userRelationsProvider.notifier);
  final profileProviderNotifier = ref.read(profileProvider(userId).notifier);

  showModalBottomSheet(
    context: context,
    builder: (context) {
      return SafeArea(child: Wrap(
        children: [
          ListTile(
            leading: const Icon(Icons.block),
            title: Text(profileState.isBlockedByCurrentUser
                ? localizations!.label_unblock
                : localizations!.label_block),
            onTap: () async {
              Navigator.of(context).pop();

              if (!context.mounted) return;

              if (profileState.isBlockedByCurrentUser) {
                await userProviderNotifier.unblockUser(userId);
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(localizations.user_unblocked)),
                );
              } else {
                await userProviderNotifier.blockUser(userId);
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(localizations.user_blocked)),
                );
              }

              // Refresh the profile to update block status
              await profileProviderNotifier.refreshProfile();
            },
          ),
          ListTile(
            leading: const Icon(Icons.flag_outlined),
            title: Text(localizations.label_report),
            onTap: () {
              Navigator.of(context).pop();

              showModalBottomSheet(
                context: context,
                builder: (context) {
                  return Report(
                    id: userId,
                    type: localizations.report_user,
                    reportFunction: (String id, String reason) async {
                      await userProviderNotifier.reportUser(id, reason);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                                "${localizations.user_reported_for} $reason"),
                          ),
                        );
                      }
                    },
                  );
                },
              );
            },
          ),
        ],
      ));
    },
  );
}
