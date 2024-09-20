import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../helpers/post_provider.dart';
import '../../helpers/emoji_provider.dart';

SizedBox reactionSection(
  BuildContext context,
  EmojisProvider emojisProvider,
  String postId,
  String userId,
) {
  final postProvider = Provider.of<PostProvider>(context);
  
  // Define theme styles
  final textColor = Theme.of(context).textTheme.bodyMedium?.color ?? Colors.black; // Text color based on theme
  final buttonColor = Theme.of(context).iconTheme.color ?? Colors.black; // Icon button color

  final emojisStyle = TextStyle(color: buttonColor, fontSize: 25);
  return SizedBox(
    height: 60,
    child: Column(
      children: [
        // const SizedBox(height: 20),

        // Emoji reaction display
        Expanded(
          child: ListView(
            children: emojisProvider.postEmojis.entries.map((entry) {
              return ListTile(
                title: Text(
                  "${entry.key}: ${entry.value}", // Username: Emoji
                  style: TextStyle(
                    fontSize: 20,
                    color: textColor, // Use theme text color
                  ),
                ),
              );
            }).toList(),
          ),
        ),

        // Emoji picker
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            IconButton(
              icon: Text(
                "❤️",
                style: emojisStyle, // Use theme button color
              ), 
              onPressed: () async {
                await postProvider.toggleReaction(postId, userId, "❤️");
              },
            ),
            IconButton(
              icon: Text(
                "👍",
                style: emojisStyle, // Use theme button color
              ),
              onPressed: () async {
                await postProvider.toggleReaction(postId, userId, "👍");
              },
            ),
            IconButton(
              icon: Text(
                "😂",
                style: emojisStyle, // Use theme button color
              ), 
              onPressed: () async {
                await postProvider.toggleReaction(postId, userId, "😂");
              },
            ),
            IconButton(
              icon: Text(
                "😢",
                style: emojisStyle, // Use theme button color
              ),
              onPressed: () async {
                await postProvider.toggleReaction(postId, userId, "😢");
              },
            ),
            // Add more emojis as needed
          ],
        ),
      ],
    ),
  );
}