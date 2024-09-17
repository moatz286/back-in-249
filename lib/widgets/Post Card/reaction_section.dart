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
  return SizedBox(
    height: 100,
    child: Column(
      children: [
        const SizedBox(
          height: 20,
        ),

        // Emoji reaction display
        Expanded(
          child: ListView(
            children: emojisProvider.postEmojis.entries.map((entry) {
              return ListTile(
                title: Text(
                  "${entry.key}: ${entry.value}", // Username: Emoji
                  style: const TextStyle(
                    fontSize: 20,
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
              icon: const Text(
                "❤️",
              ), // Heart emoji
              onPressed: () async {
                await postProvider.toggleReaction(
                  postId,
                  userId,
                  "❤️",
                );
              },
            ),
            IconButton(
              icon: const Text("👍"), // Thumbs up emoji
              onPressed: () async {
                await postProvider.toggleReaction(
                  postId,
                  userId,
                  "👍",
                );
              },
            ),
            IconButton(
              icon: const Text(
                "😂",
              ), // Laughing emoji
              onPressed: () async {
                await postProvider.toggleReaction(
                  postId,
                  userId,
                  "😂",
                );
              },
            ),
            IconButton(
              icon: const Text(
                "😢",
              ), // Sad emoji
              onPressed: () async {
                await postProvider.toggleReaction(
                  postId,
                  userId,
                  "😢",
                );
              },
            ),
            // Add more emojis as needed
          ],
        ),
      ],
    ),
  );
}
