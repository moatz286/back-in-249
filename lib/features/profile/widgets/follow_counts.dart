import 'package:back_in_249/core/localization/app_localizations.dart';
import 'package:flutter/material.dart';

import 'package:back_in_249/models/dirction.dart';
import 'package:back_in_249/features/profile/pages/follow_preview.dart';
import 'package:back_in_249/features/profile/widgets/follow_count_button.dart';

Widget buildFollowCounts(Map<String, dynamic> userDetails,BuildContext context) {
  // Provide default empty lists if the fields are null
  final posts = userDetails['posts'] ?? [];
  final following = userDetails['following'] ?? [];
  final followers = userDetails['followers'] ?? [];

  return Padding(
    padding: const EdgeInsets.only(left: 8.0),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        buildFollowCountButton(
          AppDirection.isRTL(context)
              ? "${AppLocalizations.of(context)!.posts} ${posts.length}"
              : "${posts.length} ${AppLocalizations.of(context)!.posts}",
          () {},
          context,
        ),
        const SizedBox(width: 15),
        buildFollowCountButton(
          AppDirection.isRTL(context)
              ? "${AppLocalizations.of(context)!.following} ${followers.length}"
              : "${following.length} ${AppLocalizations.of(context)!.following}",
          () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => FollowersPage(
                  title: AppLocalizations.of(context)!.following,
                  userIds: List<String>.from(following),
                ),
              ),
            );
          },
          context,
        ),
        const SizedBox(width: 15),
        buildFollowCountButton(
          AppDirection.isRTL(context)
              ? "${AppLocalizations.of(context)!.followers} ${followers.length}"
              : "${followers.length} ${AppLocalizations.of(context)!.followers}",
          () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => FollowersPage(
                  title: AppLocalizations.of(context)!.followers,
                  userIds: List<String>.from(followers),
                ),
              ),
            );
          },
          context,
        ),
      ],
    ),
  );
}
