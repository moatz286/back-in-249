import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:connectivity/connectivity.dart';
import '../helpers/database_helper.dart';
import '../models/post.dart';
import 'post_provider.dart';

class EmojisProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
    final FirebaseAuth _auth = FirebaseAuth.instance;

  final postProvider = PostProvider();
  final DatabaseHelper databaseHelper = DatabaseHelper();
  final Map<String, dynamic> _postEmojis = {};
  String _errorMessage = '';

  String get errorMessage => _errorMessage;
  Map<String, dynamic> get postEmojis => _postEmojis;

  Future<void> toggleReaction(
  String postId, String creatorId, String userId, String emoji) async {
  
  _errorMessage = '';
  notifyListeners();
  DocumentReference postRef = _firestore.collection('posts').doc(postId);

  try {
    final localReactions = await databaseHelper.getReactions(postId);
    String? currentEmoji = localReactions.entries
        .firstWhere((entry) => entry.value.contains(userId),
            orElse: () => const MapEntry("", []))
        .key;

    // Check connectivity
    var connectivityResult = await (Connectivity().checkConnectivity());
    if (connectivityResult == ConnectivityResult.none) {
      // Update locally only
      if (currentEmoji.isNotEmpty) {
        // If user taps on the selected emoji, remove it
        if (currentEmoji == emoji) {
          await databaseHelper.removeReaction(postId, userId);
        } else {
          // Update reaction if user selects a new emoji
          await databaseHelper.removeReaction(postId, userId);
          await databaseHelper.addReaction(postId, userId, emoji);
        }
      } else {
        // No current emoji, user is adding a new one
        await databaseHelper.addReaction(postId, userId, emoji);
      }
    } else {
      // Online - Update Firestore
      if (currentEmoji.isNotEmpty) {
        if (currentEmoji == emoji) {
          // If user taps on the currently selected emoji, remove it
          // Check total reactions before removing
          DocumentSnapshot postSnapshot = await postRef.get();
          int totalReactions = postSnapshot['totalReactions'] ?? 0;

          if (totalReactions > 0) {
            // Remove the user's reaction from the Firestore
            await postRef.update({
              'emojis.$currentEmoji.userIds': FieldValue.arrayRemove([userId]),
            });

            // Decrement the total reactions
            await postRef
              .update({'totalReactions': FieldValue.increment(-1)});
              
            // Remove reaction from local database
            await databaseHelper.removeReaction(postId, userId);
          }
        } else {
          // Switching to a new emoji
          DocumentSnapshot postSnapshot = await postRef.get();
          int totalReactions = postSnapshot['totalReactions'] ?? 0;

          if (totalReactions > 0) {
            // Remove the old emoji’s user ID
            await postRef.update({
              'emojis.$currentEmoji.userIds': FieldValue.arrayRemove([userId]),
            });

            // Add the new emoji's user ID
            await postRef.set({
              'emojis': {
                emoji: {
                  'userIds': FieldValue.arrayUnion([userId])
                },
              },
            }, SetOptions(merge: true));

            // Update local DB
            await databaseHelper.removeReaction(postId, userId);
            await databaseHelper.addReaction(postId, userId, emoji);
          } else {
            _errorMessage =
                "Can't switch reactions because total reactions would drop below zero.";
          }
        }
      } else {
        // User is adding a new reaction
        await postRef.set({
          'emojis': {
            emoji: {
              'userIds': FieldValue.arrayUnion([userId])
            },
          },
        }, SetOptions(merge: true));
        
        // Update total reactions count
        await postRef.update({'totalReactions': FieldValue.increment(1)});
        await databaseHelper.addReaction(postId, userId, emoji);

        // Send notification
        if(userId != _auth.currentUser!.uid) {
          await FirebaseFirestore.instance.collection('notifications').add({
            'userId': creatorId, // The user who created the post
            'currentUserId': userId, // The user who liked the post
            'type': 'like',
            'postId': postId,
            'timestamp': FieldValue.serverTimestamp(),
          });
        }
      }
    }

    await fetchPostReactions(postId); // Refresh emoji state after toggling
    await postProvider.fetchPosts();
    notifyListeners();
  } catch (error) {
    _errorMessage = "Error toggling reaction: ${error.toString()}";
  } finally {
    notifyListeners();
  }
}

  Future<void> syncLocalReactionsWithFirestore() async {
    // Implement this method to sync local reactions when the app comes back online
    var connectivityResult = await (Connectivity().checkConnectivity());
    if (connectivityResult != ConnectivityResult.none) {
      // Get all posts and their local reactions
      // Assuming you have a list of post IDs to check
      List<PostModel> localPosts = await databaseHelper.readPosts();
      for (PostModel post in localPosts) {
        Map<String, List<String>> localReactions =
            await databaseHelper.getReactions(post.id);

        for (var entry in localReactions.entries) {
          String emoji = entry.key;
          List<String> userIds = entry.value;

          DocumentReference postRef =
              _firestore.collection('posts').doc(post.id);
          final Map<String, dynamic> emojiData = {
            'userIds': FieldValue.arrayUnion(userIds)
          };

          await postRef.set({
            'emojis': {
              emoji: emojiData,
            },
          }, SetOptions(merge: true));

          await databaseHelper.removeReaction(
              post.id,
              userIds
                  as String); // Assuming you have a way to remove local reactions if they've been synced
        }
      }
    }
  }

  Future<String> fetchPostReactions(String postId) async {
    Map<String, List<String>> reactions =
        await databaseHelper.getReactions(postId);

    for (var entry in reactions.entries) {
      String emoji = entry.key;
      List<String> userIds = entry.value;

      return 'Emoji: $emoji, Users: ${userIds.join(', ')}';
    }
    return '';
  }

  Future<String?> getCurrentUserEmojiForPost(
      String postId, String userId) async {
    Map<String, List<String>> localReactions =
        await databaseHelper.getReactions(postId);

    String? currentEmoji = localReactions.entries
        .firstWhere((entry) => entry.value.contains(userId),
            orElse: () => const MapEntry("", []))
        .key;

    return currentEmoji.isNotEmpty ? currentEmoji : null;
  }

  Stream<Map<String, dynamic>> get emojisStream =>
      Stream.periodic(const Duration(seconds: 1), (_) => postEmojis);
}
