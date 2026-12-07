import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'dart:async';
import 'package:back_in_249/data/local/database_helper.dart';
import 'package:back_in_249/features/notifications/services/notifications_channels.dart';
import 'package:back_in_249/core/connectivity/internet_connection_provider.dart';
import 'package:back_in_249/features/reactions/reaction_math.dart';

// State for EmojisProvider. Per-post reaction data lives on the post itself
// (PostModel.emojis); this only reports background errors.
class EmojisState {
  final String errorMessage;

  EmojisState({this.errorMessage = ''});

  EmojisState copyWith({String? errorMessage}) =>
      EmojisState(errorMessage: errorMessage ?? this.errorMessage);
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
        super(EmojisState()) {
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

  /// Applies [userId]'s tap on [emoji] to the post and returns the result.
  ///
  /// Throws if it can't be saved, so the caller can revert its optimistic UI
  /// (this used to swallow errors, leaving a reaction on screen that was never
  /// stored). Online it is a single transaction -- it used to be three reads
  /// plus the transaction -- and the owner notification is sent in the
  /// background so a slow notifications server can't hold the reaction up.
  ///
  /// [currentEmojis] is the caller's copy of the post's reactions; it is only
  /// used offline, where there is no server copy to read.
  Future<ReactionResult> toggleReaction({
    required String postId,
    required String postCreatorId,
    required String userId,
    required String emoji,
    required Map<String, dynamic> currentEmojis,
  }) async {
    final hasInternet = _ref.read(internetConnectionProvider);
    if (!hasInternet) {
      return _toggleOffline(postId, userId, emoji, currentEmojis);
    }

    final result = await _toggleOnline(postId, userId, emoji);
    if (result.isNewReaction && userId != postCreatorId) {
      unawaited(_sendNotification(postCreatorId, userId, postId));
    }
    return result;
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

  Future<ReactionResult> _toggleOffline(String postId, String userId,
      String emoji, Map<String, dynamic> currentEmojis) async {
    final result = toggleReactionIn(currentEmojis, userId, emoji);
    if (result.userEmoji.isEmpty) {
      // The offline queue only records "set my reaction to X", so it can't
      // express removing one. (It used to queue the same emoji again, which
      // re-added the reaction when it synced.)
      throw StateError('You are offline. Reactions can only be removed online.');
    }
    await databaseHelper.addReaction(postId, userId, result.userEmoji);
    return result;
  }

  Future<ReactionResult> _toggleOnline(
      String postId, String userId, String emoji) {
    final postRef = _firestore.collection('posts').doc(postId);
    return _firestore.runTransaction<ReactionResult>((transaction) async {
      final snapshot = await transaction.get(postRef);
      if (!snapshot.exists) throw StateError('Post does not exist');

      final stored = (snapshot.data()?['emojis'] as Map?)?.cast<String, dynamic>();
      final result = toggleReactionIn(stored, userId, emoji);
      transaction.update(postRef, {
        'emojis': result.emojis,
        'totalReactions': result.total,
      });
      return result;
    });
  }

  Future<void> _sendNotification(
      String postCreatorId, String userId, String postId) async {
    try {
      final userDoc = await _firestore.collection('users').doc(userId).get();
      if (!userDoc.exists) return;

      final userName = userDoc.data()?['name'] ?? 'Someone';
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
    // Clear the error after 3 seconds (unless this notifier is gone by then).
    Timer(const Duration(seconds: 3), () {
      if (mounted) state = state.copyWith(errorMessage: '');
    });
  }
}

// Create a Riverpod provider for EmojisNotifier
final emojisProvider =
    StateNotifierProvider<EmojisNotifier, EmojisState>((ref) {
  return EmojisNotifier(ref);
});