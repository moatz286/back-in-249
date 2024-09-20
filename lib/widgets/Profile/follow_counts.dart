import 'package:flutter/material.dart';

import '../../pages/follow_preview.dart';
import 'follow_count_button.dart';

Widget buildFollowCounts(userDetails, context,) {
    return Padding(
      padding: const EdgeInsets.only(left: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          buildFollowCountButton("${userDetails?['posts'].length} posts", () {}, context),
          const SizedBox(width: 15),
          buildFollowCountButton("${userDetails?['following'].length} following", () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => FollowPreview(
                  title: 'Following',
                  followers: userDetails?['following'],
                ),
              ),
            );
          }, context),
          const SizedBox(width: 15),
          buildFollowCountButton("${userDetails?['followers'].length} followers", () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => FollowPreview(
                  title: 'Followers',
                  followers: userDetails?['followers'],
                ),
              ),
            );
          }, context),
        ],
      ),
    );
  }