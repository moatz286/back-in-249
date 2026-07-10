import 'package:back_in_249/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart'; // Import Riverpod

import '../../providers/theme_provider.dart';
import '../../providers/user_provider.dart';
import 'follow_counts.dart';
import 'profile_image.dart';

class ProfileHeader extends ConsumerStatefulWidget {
  final double height;
  final String name;
  final String? currentUserId;
  final UserNotifier userProvider;
  final dynamic userDetails;
  final String uid;
  final bool isFollowing;

  const ProfileHeader({
    super.key,
    required this.height,
    required this.name,
    required this.currentUserId,
    required this.userProvider,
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

  String capitalizeName(String name) {
    return name.split(' ').map((word) {
      return word.isEmpty
          ? ''
          : word[0].toUpperCase() + word.substring(1).toLowerCase();
    }).join(' ');
  }

  Future<void> _toggleFollow() async {
    final isCurrentlyFollowing = _isFollowing;

    // Update the local state to reflect the toggling
    if (!mounted) return;
    setState(() {
      _isFollowing = !isCurrentlyFollowing;
    });

    try {
      // Call toggleFollow with the current user ID, target user ID, and new following state
      await widget.userProvider.toggleFollow(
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
                  child: CircleAvatar(
                    radius: 150,
                    backgroundImage: profileImage(widget.userDetails),
                  ),
                ),
              );
            },
            child: CircleAvatar(
              radius: 50,
              backgroundColor: const Color(0xFF31C48D),
              backgroundImage: profileImage(widget.userDetails),
              child: profileImage(widget.userDetails) == null
                  ? Text(
                      widget.name.isNotEmpty
                          ? widget.name[0].toUpperCase()
                          : '',
                      style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w600,
                          color: themeState.isDarkMode
                              ? Colors.white
                              : Colors.black),
                    )
                  : null,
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
          Text(widget.userDetails['bio'],style: theme.textTheme.headlineSmall!.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.bold,
                  color: themeState.isDarkMode
                      ? Colors.white
                      : theme.primaryColor),
                      ),
          const SizedBox(width: 15),
          buildFollowCounts(widget.userDetails, context),
          // Only show the follow/unfollow button if we are not looking at the current user's profile
          if (widget.currentUserId != null &&
              widget.uid != widget.currentUserId) ...[
            if (isPrivate && !_isFollowing)
              const SizedBox() // Do nothing (no button)
            else
              ElevatedButton(
                onPressed: _toggleFollow,
                child: Text(
                  _isFollowing
                      ? localizations!.unfollow
                      : isPrivate
                          ? localizations!.sendRequest
                          : localizations!.follow,
                  style: TextStyle(
                    color: _isFollowing
                        ? Colors.redAccent
                        : Theme.of(context).primaryColor,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
