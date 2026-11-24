import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'dart:async';
import 'package:back_in_249/data/local/database_helper.dart';
import 'package:back_in_249/features/notifications/services/notifications_channels.dart';
import 'package:back_in_249/core/connectivity/internet_connection_provider.dart';

// Define the state for EmojisProvider
class EmojisState {
  final Map<String, int> postEmojis; // Changed to Map<String, int> to track counts
  final String errorMessage;

  EmojisState({
    required this.postEmojis,
    this.errorMessage = '',
  });

  EmojisState copyWith({
    Map<String, int>? postEmojis,
    String? errorMessage,
  }) {
    return EmojisState(
      postEmojis: postEmojis ?? this.postEmojis,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

// Create a StateNotifier for EmojisProvider
class EmojisNotifier extends StateNotifier<EmojisState> {
  FirebaseFirestore? _firestoreOverride;
  FirebaseFirestore get _firestore =>
      _firestoreOverride ??= FirebaseFirestore.instance;
  final DatabaseHelper databaseHelper = DatabaseHelper();
  final Ref _ref;

  EmojisNotifier(this._ref,
      {FirebaseFirestore? firestore, bool listenForConnectivity = true})
      : _firestoreOverride = firestore,
        super(EmojisState(postEmojis: {})) {
    if (listenForConnectivity) {
      _listenForConnectionChanges();
    }
  }

  // Reactions made while offline are staged locally in Hive (see
  // _handleOfflineReaction) and previously never made it back to Firestore
  // once connectivity returned -- nothing called syncLocalReactionsWithFirestore.
  void _listenForConnectionChanges() {
    _ref.listen<bool>(internetConnectionProvider, (previous, next) {
      if (next && !(previous ?? false)) {
        syncLocalReactionsWithFirestore();
      }
    });
  }

  Future<void> initializeReactionsForUser(String userId) async {
    try {
      // This method might need rethinking based on your data structure
      // For now, we'll keep it empty or implement based on your needs
      state = state.copyWith(postEmojis: {});
    } catch (error) {
      _setError("Error initializing reactions: $error");
    }
  }

  Future<Map<String, List<String>>> getUserReactions(String postId) async {
    // This returns user IDs for each emoji - you might want to reconsider this structure
    try {
      final doc = await _firestore.collection('posts').doc(postId).get();
      if (doc.exists) {
        final data = doc.data();
        final emojis = data?['emojis'] as Map<String, dynamic>? ?? {};
        
        // Convert to the expected format
        final result = <String, List<String>>{};
        emojis.forEach((emoji, emojiData) {
          if (emojiData is Map<String, dynamic>) {
            final userIds = emojiData['userIds'] as List<dynamic>? ?? [];
            result[emoji] = userIds.map((id) => id.toString()).toList();
          }
        });
        
        return result;
      }
      return {};
    } catch (error) {
      _setError("Error getting user reactions: $error");
      return {};
    }
  }

  Future<void> toggleReaction(
      String postId, String postCreatorId, String userId, String emoji) async {
    bool hasInternet = _ref.read(internetConnectionProvider);
    state = state.copyWith(errorMessage: '');

    try {
      // Get current user reaction from Firestore (not local database)
      final currentEmoji = await getCurrentUserEmojiForPost(postId, userId);

      if (!hasInternet) {
        await _handleOfflineReaction(postId, userId, emoji, currentEmoji);
      } else {
        await _handleOnlineReaction(
            postId, postCreatorId, userId, emoji, currentEmoji);
      }

      await fetchPostReactions(postId);
    } catch (error) {
      _setError("Error toggling reaction: ${error.toString()}");
    }
  }

  Future<void> syncLocalReactionsWithFirestore() async {
  bool hasInternet = _ref.read(internetConnectionProvider);
  if (!hasInternet) return;

  try {
    // Use the new sync method
    await databaseHelper.syncReactionsToFirestore();
  } catch (e) {
    _setError("Error syncing reactions: ${e.toString()}");
  }
}

  // Fixed this method to properly fetch and count reactions
  Future<Map<String, int>> fetchPostReactions(String postId) async {
    try {
      final doc = await _firestore.collection('posts').doc(postId).get();
      if (!doc.exists) return {};

      final data = doc.data();
      final emojis = data?['emojis'] as Map<String, dynamic>? ?? {};
      
      // Count reactions for each emoji
      final emojiCounts = <String, int>{};
      emojis.forEach((emoji, emojiData) {
        if (emojiData is Map<String, dynamic>) {
          final userIds = emojiData['userIds'] as List<dynamic>? ?? [];
          emojiCounts[emoji] = userIds.length;
        }
      });

      state = state.copyWith(postEmojis: emojiCounts);
      return emojiCounts;
    } catch (error) {
      _setError("Error fetching post reactions: $error");
      return {};
    }
  }

  // Fixed this method to properly get the current user's emoji
  Future<String?> getCurrentUserEmojiForPost(String postId, String userId) async {
    try {
      final doc = await _firestore.collection('posts').doc(postId).get();
      if (!doc.exists) return null;

      final data = doc.data();
      final emojis = data?['emojis'] as Map<String, dynamic>? ?? {};
      
      // Find which emoji this user has reacted with
      for (final entry in emojis.entries) {
        final emojiData = entry.value as Map<String, dynamic>? ?? {};
        final userIds = emojiData['userIds'] as List<dynamic>? ?? [];
        
        if (userIds.contains(userId)) {
          return entry.key;
        }
      }
      
      return null;
    } catch (error) {
      _setError("Error getting user emoji: $error");
      return null;
    }
  }

  // Helper Methods
  Future<void> _handleOfflineReaction(
      String postId, String userId, String emoji, String? currentEmoji) async {
    // Store reaction locally for later sync
    await databaseHelper.addReaction(postId, userId, emoji);
    
    // Update UI state immediately
    final newCounts = Map<String, int>.from(state.postEmojis);
    
    // Remove from previous emoji if exists
    if (currentEmoji != null && currentEmoji.isNotEmpty) {
      newCounts[currentEmoji] = (newCounts[currentEmoji] ?? 1) - 1;
      if (newCounts[currentEmoji] == 0) newCounts.remove(currentEmoji);
    }
    
    // Add to new emoji
    newCounts[emoji] = (newCounts[emoji] ?? 0) + 1;
    
    state = state.copyWith(postEmojis: newCounts);
  }

  Future<void> _handleOnlineReaction(String postId, String postCreatorId,
      String userId, String emoji, String? currentEmoji) async {
    final postRef = _firestore.collection('posts').doc(postId);
    
    // Use a transaction to ensure data consistency
    await _firestore.runTransaction((transaction) async {
      final postSnapshot = await transaction.get(postRef);
      if (!postSnapshot.exists) throw Exception("Post does not exist");
      
      final data = postSnapshot.data() as Map<String, dynamic>;
      final emojis = Map<String, dynamic>.from(data['emojis'] ?? {});
      int totalReactions = data['totalReactions'] ?? 0;
      
      // Remove user from previous emoji if exists
      if (currentEmoji != null && currentEmoji.isNotEmpty) {
        final currentEmojiData = Map<String, dynamic>.from(
            emojis[currentEmoji] ?? {'userIds': []});
        final currentUserIds = List<String>.from(currentEmojiData['userIds'] ?? []);
        
        if (currentUserIds.contains(userId)) {
          currentUserIds.remove(userId);
          currentEmojiData['userIds'] = currentUserIds;
          emojis[currentEmoji] = currentEmojiData;
          totalReactions--;
          
          // Remove emoji entry if no users left
          if (currentUserIds.isEmpty) {
            emojis.remove(currentEmoji);
          }
        }
      }
      
      // Add user to new emoji if different from current
      if (currentEmoji != emoji) {
        final newEmojiData = Map<String, dynamic>.from(
            emojis[emoji] ?? {'userIds': []});
        final newUserIds = List<String>.from(newEmojiData['userIds'] ?? []);
        
        if (!newUserIds.contains(userId)) {
          newUserIds.add(userId);
          newEmojiData['userIds'] = newUserIds;
          emojis[emoji] = newEmojiData;
          totalReactions++;
        }
      }
      
      // Update the document
      transaction.update(postRef, {
        'emojis': emojis,
        'totalReactions': totalReactions,
      });
    });
    
    // Send notification if it's a new reaction to someone else's post
    if (currentEmoji != emoji && userId != postCreatorId) {
      await _sendNotification(postCreatorId, userId, postId);
    }
  }

  Future<void> _sendNotification(
      String postCreatorId, String userId, String postId) async {
    try {
      final userDoc = await _firestore.collection('users').doc(userId).get();
      if (!userDoc.exists) return;
      
      final userData = userDoc.data();
      final userName = userData?['name'] ?? 'Someone';
      
      // Send notification to the post creator
      NotificationsServices.sendReactionNotification(
        senderId: userId,
        receiverId: postCreatorId,
        senderName: userName,
        postId: postId,
      );
    } catch (error) {
      debugPrint("Error sending notification: $error");
    }
  }

  void _setError(String message) {
    state = state.copyWith(errorMessage: message);
    // Clear error after 3 seconds
    Timer(const Duration(seconds: 3), () {
      state = state.copyWith(errorMessage: '');
    });
  }
}

// Create a Riverpod provider for EmojisNotifier
final emojisProvider =
    StateNotifierProvider<EmojisNotifier, EmojisState>((ref) {
  return EmojisNotifier(ref);
});