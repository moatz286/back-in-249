import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart'; // Localization import

import '../../pages/follow_preview.dart';
import 'follow_count_button.dart';

Widget buildFollowCounts(userDetails, context,) {
  debugPrint(userDetails?['posts'].length.toString());
    return Padding(
      padding: const EdgeInsets.only(left: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          buildFollowCountButton("${userDetails?['posts'].length} ${AppLocalizations.of(context)!.posts} ", () {}, context),
          const SizedBox(width: 15),
          buildFollowCountButton("${userDetails?['following'].length} ${AppLocalizations.of(context)!.following}", () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => FollowersPage(
                  title: AppLocalizations.of(context)!.following,
                  userIds: List<String>.from(userDetails?['following']) ,
                ),
              ),
            );
          }, context),
          const SizedBox(width: 15),
          buildFollowCountButton("${userDetails?['followers'].length} ${AppLocalizations.of(context)!.followers}", () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => FollowersPage(
                  title: AppLocalizations.of(context)!.followers,
                  userIds: List<String>.from(userDetails?['followers']),
                ),
              ),
            );
          }, context),
        ],
      ),
    );
  }