import 'package:flutter/material.dart';
import 'package:back_in_249/providers/theme_provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'follow_request.dart';
import '../l10n/app_localizations.dart';
import '../models/dirction.dart';
import '../models/follow_reques_model.dart';
import '../providers/profile_provider.dart';
import '../providers/user_provider.dart';
import '../pages/user_suggestions_page.dart';
import '../pages/bookmarks.dart';
import '../widgets/Profile/options_menu.dart';
import '../widgets/Profile/profile_header.dart';
import '../widgets/Profile/user_post_grid.dart';
import '../widgets/loading.dart';
import '../widgets/report.dart';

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
  final currentUser = FirebaseAuth.instance.currentUser!.uid;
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
              content: Text('Error loading profile: ${next.errorMessage}')),
        );
      }
    });
    final profileProviderNotifier = ref.read(profileProvider(_userId).notifier);
    final userProviderNotifier = ref.read(userProvider.notifier);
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
        leading: FirebaseAuth.instance.currentUser!.uid == _userId &&
                isPrivate == true
            ? IconButton(
                icon: followRequests.isNotEmpty
                    ? Badge(
                        label: Text(
                          followRequests.length.toString(),
                          style: const TextStyle(color: Colors.white),
                        ),
                        child: const Icon(Icons.notifications),
                      )
                    : const Icon(Icons.notifications),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) =>
                          FollowRequestsPage(userId: currentUser),
                    ),
                  );
                },
              )
            : null,
        actions: [
          if (currentUser == _userId)
            Row(
              children: [
                IconButton(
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
                  icon: Icon(Icons.person_add_alt_outlined),
                ),
                IconButton(
                  onPressed: () => showOptionsMenu(
                      context, ref, FirebaseAuth.instance.currentUser!.uid),
                  icon: const Icon(Icons.more_vert_outlined),
                ),
              ],
            )
          else ...[
            IconButton(
              icon: const Icon(Icons.more_vert_outlined),
              onPressed: () {
                showOptionsMenu2(context, ref, _userId, profileState);
              },
            ),
          ],
        ],
        title: isPrivate ? Row(
                mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (isPrivate) ...{
              Icon(
                Icons.lock,
                size: 20,
                color: Colors.white,
              )
            },
            SizedBox(width: 5,),
            Text(
              profileState.userDetails != null
                  ? AppDirection.isRTL(context)
                      ? "${handler.length > 8 ? handler.substring(0,6) : handler}@"
                      : "@${handler.length > 8 ? handler.substring(0,6) : handler}"
                  : localizations!.profile,
              style: theme.textTheme.titleLarge
                  ?.copyWith(color: Colors.white, fontSize: 16),
                  softWrap: true,
            ),
          ],
        ) : Text(
              profileState.userDetails != null
                  ? AppDirection.isRTL(context)
                      ? "$handler@"
                      : "@$handler"
                  : localizations!.profile,
              style: theme.textTheme.titleLarge
                  ?.copyWith(color: Colors.white, fontSize: 16),
                  softWrap: true,
            ),
        centerTitle: true,
      ),
      body: isBlocked
          ? blockWidget(localizations, theme, context, profileState, profileProviderNotifier,_userId,
              userProviderNotifier)
          : SizedBox(
              height: MediaQuery.of(context).size.height - 50,
              child: _buildProfileBody(profileState, profileProviderNotifier,
                  userProviderNotifier, name, isPrivate, localizations, theme)),
    );
  }

  Widget _buildProfileBody(
    ProfileState profileState,
    ProfileNotifier profileProviderNotifier,
    UserNotifier userProviderNotifier,
    String name,
    bool isPrivate,
    AppLocalizations? localizations,
    ThemeData theme,
  ) {
    // RE-CALCULATE RELATIONAL STATE LOCALLY FOR CLEANER LOGIC
    final currentUser = FirebaseAuth.instance.currentUser!.uid;
    final List<String> followers =
        List<String>.from(profileState.userDetails?['followers'] ?? []);
    final List<FollowRequest> followRequests = profileState.followRequests
        .map((req) => FollowRequest.fromMap(req))
        .toList();

    final bool isFollowing = followers.contains(currentUser);
    final bool isRequestSentToThisUser = followRequests.any((request) =>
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
              () {},
              disabled: true,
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

          return RefreshIndicator(
            onRefresh: () async {
              if (mounted) {
                await profileProviderNotifier.refreshProfile();
              }
            },
            child: ListView(
              children: [
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: ProfileHeader(
                    height: availableHeight,
                    name: name,
                    currentUserId: currentUser,
                    userProvider: userProviderNotifier,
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
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ElevatedButton(
          onPressed: disabled ? null : onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor:
                disabled ? theme.disabledColor : theme.primaryColor,
          ),
          child: Text(
            text,
            style: TextStyle(
              color: disabled ? Colors.black54 : Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    );
  }
  // Widget _buildProfileBody(
  //   ProfileState profileState,
  //   ProfileNotifier profileProviderNotifier,
  //   UserNotifier userProviderNotifier,
  //   String name,
  //   bool isPrivate,
  //   AppLocalizations? localizations,
  //   ThemeData theme,
  // ) {
  //   return Builder(
  //     builder: (context) {
  //       return LayoutBuilder(
  //         builder: (context, constraints) {
  //           final availableHeight = constraints.maxHeight -
  //               Scaffold.of(context).appBarMaxHeight! -
  //               MediaQuery.of(context).padding.top;

  //           return RefreshIndicator(
  //             onRefresh: () async {
  //               if (mounted) {
  //                 await profileProviderNotifier.refreshProfile();
  //               }
  //             },
  //             child: ListView(
  //               children: [
  //                 Padding(
  //                   padding: const EdgeInsets.all(8.0),
  //                   child: ProfileHeader(
  //                     height: availableHeight,
  //                     name: name,
  //                     currentUserId: currentUser,
  //                     userProvider: userProviderNotifier,
  //                     userDetails: profileState.userDetails ?? {},
  //                     uid: _userId,
  //                     isFollowing: isFollowing,
  //                     // canInteract: profileProviderNotifier.canInteract(),
  //                   ),
  //                 ),
  //                 const Divider(),
  //                 if (profileState.userDetails != null) ...[
  //                   if (isPrivate &&
  //                       FirebaseAuth.instance.currentUser!.uid != _userId) ...[
  //                     if (isFollowing)
  //                       _buildPostsSection(profileState, availableHeight)
  //                     else if (profileState.hasSentRequest)
  //                       Center(
  //                         child: Padding(
  //                           padding: const EdgeInsets.all(16.0),
  //                           child: ElevatedButton(
  //                             onPressed: () {},
  //                             child: Text(
  //                               localizations!.requested,
  //                               style: TextStyle(
  //                                 color: theme.primaryColor,
  //                                 fontSize: 16,
  //                                 fontWeight: FontWeight.w800,
  //                               ),
  //                             ),
  //                           ),
  //                         ),
  //                       )
  //                     else
  //                       Center(
  //                         child: Padding(
  //                           padding: const EdgeInsets.all(16.0),
  //                           child: ElevatedButton(
  //                             onPressed: () {
  //                               if (mounted && profileProviderNotifier.canInteract()) {
  //                                 userProviderNotifier.toggleFollow(
  //                                     _userId);
  //                               }
  //                             },
  //                             child: Text(
  //                               localizations!.follow,
  //                               style: TextStyle(
  //                                 color: theme.primaryColor,
  //                                 fontSize: 16,
  //                                 fontWeight: FontWeight.w800,
  //                               ),
  //                             ),
  //                           ),
  //                         ),
  //                       ),
  //                   ] else ...[
  //                     _buildPostsSection(profileState, availableHeight),
  //                   ],
  //                 ] else ...[
  //                   Center(child: Text(localizations!.userDetailsNotAvailable)),
  //                 ],
  //               ],
  //             ),
  //           );
  //         },
  //       );
  //     }
  //   );
  // }

  Widget _buildPostsSection(ProfileState profileState, double availableHeight, ThemeData theme) {
    if (profileState.userPosts.isEmpty && !profileState.isLoading) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Text(
                AppLocalizations.of(context)!.noPostsYet,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: Colors.black54,
                ),
              ),
SizedBox(height: 20,),
              Icon(Icons.no_photography_outlined, size: 64, color: theme.primaryColor,)
            ],
          ),
        ),
      );
    }

    return SizedBox(
      height: availableHeight * 0.5,
      child: UserPostsGrid(
        userPosts: profileState.userPosts,
        availableHeight: availableHeight * 0.6,
        userId: _userId,
      ),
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
  UserNotifier userProviderNotifier,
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
  final userProviderNotifier = ref.read(userProvider.notifier);
  final profileProviderNotifier = ref.read(profileProvider(userId).notifier);

  showModalBottomSheet(
    context: context,
    builder: (context) {
      return Wrap(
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
            leading: const Icon(Icons.report),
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
      );
    },
  );
}
