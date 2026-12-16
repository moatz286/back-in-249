import 'package:back_in_249/core/localization/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart'; // Import Riverpod

import 'package:back_in_249/core/theme/theme_provider.dart';
import 'package:back_in_249/features/profile/providers/user_relations_provider.dart';
import 'package:back_in_249/features/profile/widgets/follow_counts.dart';
import 'package:back_in_249/core/widgets/user_avatar.dart';
import 'package:back_in_249/features/profile/widgets/follow_button.dart' show confirmUnfollow;

class ProfileHeader extends ConsumerStatefulWidget {
  final double height;
  final String name;
  final String? currentUserId;
  final UserRelationsNotifier userRelations;
  final dynamic userDetails;
  final String uid;
  final bool isFollowing;

  const ProfileHeader({
    super.key,
    required this.height,
    required this.name,
    required this.currentUserId,
    required this.userRelations,
    required this.userDetails,
    required this.uid,
    required this.isFollowing,
  });

  @override
  ConsumerState<ProfileHeader> createState() => _ProfileHeaderState();
}

class _ProfileHeaderState extends ConsumerState<ProfileHeader> {
  late bool _isFollowing;

  @override
  void initState() {
    super.initState();
    _isFollowing = widget.isFollowing;
  }

  @override
  void didUpdateWidget(ProfileHeader old) {
    super.didUpdateWidget(old);
    if (old.isFollowing != widget.isFollowing) _isFollowing = widget.isFollowing;
  }

  String capitalizeName(String name) {
    return name.split(' ').map((word) {
      return word.isEmpty
          ? ''
          : word[0].toUpperCase() + word.substring(1).toLowerCase();
    }).join(' ');
  }

  Future<void> _toggleFollow() async {
    final isCurrentlyFollowing = _isFollowing;
    if (isCurrentlyFollowing &&
        !await confirmUnfollow(
            context, (widget.userDetails['name'] ?? '').toString())) {
      return;
    }

    // Update the local state to reflect the toggling
    if (!mounted) return;
    setState(() {
      _isFollowing = !isCurrentlyFollowing;
    });

    try {
      // Call toggleFollow with the current user ID, target user ID, and new following state
      await widget.userRelations.toggleFollow(
        widget.uid,
      );

      // Update the local state based on the fetched details
      if (!mounted) return;
      setState(() {
        _isFollowing =
            widget.userDetails['followers']?.contains(widget.currentUserId) ??
                false;
      });
    } catch (e) {
      // Handle errors and revert the state if the operation fails
      if (!mounted) return;
      setState(() {
        _isFollowing = isCurrentlyFollowing;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(
                '${AppLocalizations.of(context)!.failedToToggleFollow}: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeState = ref.watch(themeProvider);
    final theme = Theme.of(context);
    final localizations = AppLocalizations.of(context);
    // Provide a default value for isPrivate
    final isPrivate = widget.userDetails != null
        ? widget.userDetails['isPrivate'] ?? false
        : false;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          InkWell(
            onTap: () {
              showDialog(
                context: context,
                builder: (context) => Center(
                  child: UserAvatar(
                    profilePicUrl: widget.userDetails['profilePicUrl'],
                    name: widget.name,
                    radius: 150,
                  ),
                ),
              );
            },
            child: UserAvatar(
              profilePicUrl: widget.userDetails['profilePicUrl'],
              name: widget.name,
              radius: 50,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(
              capitalizeName(widget.name),
              style: theme.textTheme.headlineSmall!.copyWith(
                  color: themeState.isDarkMode
                      ? Colors.white
                      : theme.primaryColor),
            ),
          ),
          if ((widget.userDetails['bio'] as String?)?.trim().isNotEmpty ?? false)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                (widget.userDetails['bio'] as String).trim(),
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                    fontSize: 14,
                    color: themeState.isDarkMode
                        ? Colors.white70
                        : theme.primaryColor),
              ),
            ),
          buildFollowCounts(widget.userDetails, context),
          // Only show the follow/unfollow button if we are not looking at the current user's profile
          if (widget.currentUserId != null &&
              widget.uid != widget.currentUserId) ...[
            if (isPrivate && !_isFollowing)
              const SizedBox() // Do nothing (no button)
            else
              Padding(
                padding: const EdgeInsets.only(top: 4, bottom: 8),
                child: SizedBox(
                  width: 180,
                  child: _isFollowing
                      ? OutlinedButton(
                          onPressed: _toggleFollow,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.redAccent,
                            side: const BorderSide(color: Colors.redAccent),
                          ),
                          child: Text(localizations!.unfollow,
                              style: const TextStyle(
                                  fontSize: 15, fontWeight: FontWeight.w800)),
                        )
                      : ElevatedButton(
                          onPressed: _toggleFollow,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: theme.primaryColor,
                            foregroundColor: Colors.white,
                          ),
                          child: Text(
                              isPrivate
                                  ? localizations!.sendRequest
                                  : localizations!.follow,
                              style: const TextStyle(
                                  fontSize: 15, fontWeight: FontWeight.w800)),
                        ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
