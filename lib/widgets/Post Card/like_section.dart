import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../providers/user_provider.dart';
import '../like_animtion.dart';

Row likeSection(UserState userProvider, BuildContext context, List<String> likes, Function emojiPicker) {
  final Color iconColor = likes.contains(userProvider.userModel?.id) 
      ? Colors.red // Fill color if liked
      : Theme.of(context).iconTheme.color ?? Colors.grey; // Default color based on theme

  bool animate = false;
  return Row(
    children: [
      // Like Animation
      LikeAnimation(
        isAnimating: animate,
        smallLike: true,
        child: IconButton(
          onPressed: () async {
            animate = true;
            emojiPicker(context);
          },
          icon: Icon(
            likes.contains(FirebaseAuth.instance.currentUser!.uid)
                ? Icons.favorite // Filled heart icon if liked
                : Icons.favorite_border_sharp, // Outline heart icon if not liked
            size: 32,
            color: iconColor, // Use theme color for the icon
          ),
        ),
      ),
    ],
  );
}