import 'package:back_in_249/helpers/user_provider.dart';
import 'package:flutter/material.dart';

import 'follow_counts.dart';
import 'profile_image.dart';

Widget buildProfileHeader(double height, String name, String? currentUserId, UserProvider userProvider, BuildContext context, userDetails, uid, isFollowing) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          CircleAvatar(
            radius: 50,
            backgroundColor: const Color(
                                0xFF31C48D),
            backgroundImage: profileImage(userDetails),
            child: profileImage(userDetails) == null 
                ? Text(
                    name.substring(0, 1).toUpperCase(),
                    style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w600),
                  )
                : null,
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(
              name,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),
          const SizedBox(width: 15),
          buildFollowCounts(userDetails, context),
          if (currentUserId != null && uid != currentUserId)
            ElevatedButton(
              onPressed: () async{
               await userProvider.toggleFollow(currentUserId, uid, isFollowing);
              },
              child: Text(isFollowing ? 'Unfollow' : 'Follow',style: TextStyle(color: isFollowing ? Colors.redAccent : Theme.of(context).primaryColor,fontSize: 16, fontWeight: FontWeight.w800),),
            ),
        ],
      ),
    );
  }