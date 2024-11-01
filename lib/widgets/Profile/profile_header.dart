import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

import 'package:back_in_249/providers/theme_provider.dart';
import 'package:back_in_249/providers/user_provider.dart';
import 'follow_counts.dart';
import 'profile_image.dart';

class ProfileHeader extends StatefulWidget {
  final double height;
  final String name;
  final String? currentUserId;
  final UserProvider userProvider;
  final dynamic userDetails; // Replace with an appropriate type
  final String uid;
  final bool isFollowing;
  final Future<void> fetchDetails;

  const ProfileHeader({
    super.key,
    required this.height,
    required this.name,
    required this.currentUserId,
    required this.userProvider,
    required this.userDetails,
    required this.uid,
    required this.isFollowing, required this.fetchDetails,
  });

  @override
  State<ProfileHeader> createState() => _ProfileHeaderState();
}

class _ProfileHeaderState extends State<ProfileHeader> {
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
  if(!mounted) return;
  setState(() {
    _isFollowing = !isCurrentlyFollowing;
  });

  // Call toggleFollow with the current user ID, target user ID, and new following state
  await widget.userProvider.toggleFollow(
    widget.currentUserId!,
    widget.uid,
    isCurrentlyFollowing // passing the current following state
  );

  // Optionally, you could also set a state for showing success/error messages
  if(!mounted) return;
  setState(() {
    widget.fetchDetails;
  });
}

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final theme = Theme.of(context);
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
                          fontSize: 32, fontWeight: FontWeight.w600, color: themeProvider.isDarkMode ? Colors.white : Colors.black),
                    )
                  : null,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(
              capitalizeName(widget.name),
              style: theme.textTheme.headlineSmall!.copyWith(color: themeProvider.isDarkMode ? Colors.white : theme.primaryColor),
            ),
          ),
          const SizedBox(width: 15),
          buildFollowCounts(widget.userDetails, context),
          // Only show the follow/unfollow button if we are not looking at the current user's profile
        if (widget.currentUserId != null && widget.uid != widget.currentUserId) ...[
          if (widget.userDetails['isPrivate'] || ( widget.userDetails['hasSentRequest'] ?? false))
            const SizedBox() // Do nothing (no button)
          else 
            ElevatedButton(
              onPressed: _toggleFollow,
              child: Text(
                _isFollowing ? AppLocalizations.of(context)!.unfollow : AppLocalizations.of(context)!.follow,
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
