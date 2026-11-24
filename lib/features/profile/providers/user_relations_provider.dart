import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import 'package:back_in_249/data/repositories/user_repository.dart';
import 'package:back_in_249/features/auth/providers/user_provider.dart';
import 'package:back_in_249/features/notifications/services/notifications_channels.dart';
import 'package:back_in_249/features/profile/providers/profile_provider.dart';

class UserRelationsState {
  final String errorMessage;

  UserRelationsState({this.errorMessage = ''});

  UserRelationsState copyWith({String? errorMessage}) {
    return UserRelationsState(errorMessage: errorMessage ?? this.errorMessage);
  }
}

// Follow/unfollow, block/unblock, and reporting -- split out of the old
// UserNotifier god-class, which mixed these in with auth and search/
// suggestions. Auth + own-identity stays in features/auth/providers/
// user_provider.dart; search/suggestions moved to user_discovery_provider.dart.
class UserRelationsNotifier extends StateNotifier<UserRelationsState> {
  FirebaseAuth? _authOverride;
  FirebaseFirestore? _firestoreOverride;
  FirebaseAuth get _auth => _authOverride ??= FirebaseAuth.instance;
  FirebaseFirestore get _firestore =>
      _firestoreOverride ??= FirebaseFirestore.instance;
  UserRepository? _userRepoOverride;
  UserRepository get _userRepo =>
      _userRepoOverride ??= UserRepository(firestore: _firestoreOverride);
  final Ref _ref;

  final Map<String, List<String>> _blockedUsersCache = {};

  UserRelationsNotifier(this._ref,
      {FirebaseAuth? auth, FirebaseFirestore? firestore, UserRepository? userRepository})
      : _authOverride = auth,
        _firestoreOverride = firestore,
        _userRepoOverride = userRepository,
        super(UserRelationsState());

  Future<bool> isFollowing(String currentUserId, String targetUserId) async {
    try {
      DocumentSnapshot userDoc =
          await _firestore.collection('users').doc(targetUserId).get();
      if (userDoc.exists) {
        final user = userDoc.data() as Map<String, dynamic>? ?? {};
        final followers = user['followers'] as List<dynamic>? ?? [];
        return followers.contains(currentUserId);
      }
      return false;
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
      return false;
    }
  }

  Future<List<String>> fetchBlockedUsers(String userId) async {
    try {
      if (_blockedUsersCache.containsKey(userId)) {
        return _blockedUsersCache[userId]!;
      }

      final blockedUsers = await _userRepo.getBlockedUserIds(userId);
      _blockedUsersCache[userId] = blockedUsers;
      return blockedUsers;
    } catch (error) {
      state = state.copyWith(
          errorMessage: "Error fetching blocked users: ${error.toString()}");
      return [];
    }
  }

  Future<bool> isUserBlockedBy(
      String profileUserId, String currentUserId) async {
    List<String> blockedUsers = await fetchBlockedUsers(currentUserId);
    return blockedUsers.contains(profileUserId);
  }

  Future<void> acceptFollowRequest(String userId, String followerId) async {
    await _userRepo.deleteFollowRequestsFrom(
        targetUserId: userId, followerId: followerId);

    await _firestore.collection('users').doc(userId).update({
      'followers': FieldValue.arrayUnion([followerId]),
    });

    await _firestore.collection('users').doc(followerId).update({
      'following': FieldValue.arrayUnion([userId]),
    });

    final creatorDoc = await _firestore.collection('users').doc(userId).get();
    final creatorData = creatorDoc.data() ?? {};

    NotificationsServices.sendFollowAcceptanceNotification(
        senderId: userId,
        receiverId: followerId,
        senderName: creatorData['name']);
  }

  Future<void> rejectFollowRequest(String userId, String followerId) async {
    await _userRepo.deleteFollowRequestsFrom(
        targetUserId: userId, followerId: followerId);
  }

  /// Cancels a pending follow request this user sent to [targetUserId].
  /// Clears `hasSentRequest` optimistically first -- same reasoning as
  /// `markRequestSent()` in ProfileNotifier, the requester can't read the
  /// target's `follow_requests` stream to see this change reflected there.
  Future<void> cancelFollowRequest(String targetUserId) async {
    final currentUserId = _auth.currentUser?.uid;
    if (currentUserId == null) return;

    _ref.read(profileProvider(targetUserId).notifier).clearSentRequest();
    try {
      await _userRepo.deleteFollowRequestsFrom(
          targetUserId: targetUserId, followerId: currentUserId);
    } catch (error) {
      // Revert the optimistic clear if the delete actually failed.
      _ref.read(profileProvider(targetUserId).notifier).markRequestSent();
      state = state.copyWith(
          errorMessage: "Error cancelling follow request: ${error.toString()}");
    }
  }

  Future<void> toggleFollow(dynamic userIdOrIds) async {
    if (userIdOrIds is String) {
      await _toggleSingleFollow(userIdOrIds);
    } else if (userIdOrIds is List<String>) {
      await _toggleBulkFollow(userIdOrIds);
    } else {
      throw ArgumentError('toggleFollow accepts either String or List<String>');
    }
  }

  Future<void> _toggleSingleFollow(String profileUserId) async {
    try {
      final currentUserId = _auth.currentUser?.uid;
      if (currentUserId == null) return;

      final userRef = _firestore.collection('users').doc(currentUserId);
      final profileUserRef = _firestore.collection('users').doc(profileUserId);

      DocumentSnapshot profileUserSnapshot = await profileUserRef.get();
      final userData =
          profileUserSnapshot.data() as Map<String, dynamic>? ?? {};
      final bool isPrivate = userData['isPrivate'];
      final bool isFollowing1 = await isFollowing(currentUserId, profileUserId);

      if (isFollowing1) {
        // Unfollow logic
        await userRef.update({
          'following': FieldValue.arrayRemove([profileUserId]),
        });
        await profileUserRef.update({
          'followers': FieldValue.arrayRemove([currentUserId]),
        });
      } else {
        if (isPrivate) {
          // Private account follow request logic
          await _userRepo.addFollowRequest(
              targetUserId: profileUserId, followerId: currentUserId);
          _ref.read(profileProvider(profileUserId).notifier).markRequestSent();

          final creatorDoc =
              await _firestore.collection('users').doc(currentUserId).get();
          final creatorData = creatorDoc.data() ?? {};

          // Create notification
          NotificationsServices.sendFollowRequestNotification(
            senderId: currentUserId,
            receiverId: profileUserId,
            senderName: creatorData['name'],
          );
        } else {
          // Public account follow logic
          await userRef.update({
            'following': FieldValue.arrayUnion([profileUserId]),
          });
          await profileUserRef.update({
            'followers': FieldValue.arrayUnion([currentUserId]),
          });

          final creatorDoc =
              await _firestore.collection('users').doc(currentUserId).get();
          final creatorData = creatorDoc.data() ?? {};
          // Create notification
          NotificationsServices.sendNewFollowerNotification(
            senderId: currentUserId,
            receiverId: profileUserId,
            senderName: creatorData['name'],
          );
        }
      }
      await _ref.read(userProvider.notifier).fetchUserDetails(currentUserId);
    } catch (error) {
      state = state.copyWith(
          errorMessage: "Error toggling follow: ${error.toString()}");
    }
  }

  Future<void> _toggleBulkFollow(List<String> userIds) async {
    try {
      final currentUserId = _auth.currentUser?.uid;
      if (currentUserId == null) return;

      final userRef = _firestore.collection('users').doc(currentUserId);
      final batch = _firestore.batch();

      // First get all the users' privacy statuses
      final usersSnapshots = await _firestore
          .collection('users')
          .where(FieldPath.documentId, whereIn: userIds)
          .get();

      final privateUsers = <String>[];
      final publicUsers = <String>[];

      for (final doc in usersSnapshots.docs) {
        final userData = doc.data();
        if (userData['isPrivate'] == true) {
          privateUsers.add(doc.id);
        } else {
          publicUsers.add(doc.id);
        }
      }

      // Update current user's following list
      batch.update(userRef, {
        'following': FieldValue.arrayUnion(publicUsers),
      });

      // Update public users' followers lists
      for (final userId in publicUsers) {
        final profileUserRef = _firestore.collection('users').doc(userId);
        batch.update(profileUserRef, {
          'followers': FieldValue.arrayUnion([currentUserId]),
        });
      }

      // Commit the batch for public users
      await batch.commit();

      // Handle private users with follow requests
      final currentUserDoc = await userRef.get();
      final currentUserData = currentUserDoc.data() as Map<String, dynamic>;

      for (final userId in privateUsers) {
        // Add follow request
        await _userRepo.addFollowRequest(
            targetUserId: userId, followerId: currentUserId);
        NotificationsServices.sendFollowRequestNotification(
          senderId: currentUserId,
          receiverId: userId,
          senderName: currentUserData['name'],
        );
      }

      // Refresh user details
      await _ref.read(userProvider.notifier).fetchUserDetails(currentUserId);
    } catch (error) {
      state = state.copyWith(
          errorMessage: "Error toggling follow: ${error.toString()}");
    }
  }

  Future<void> blockUser(String userIdToBlock) async {
    final currentUserId = _auth.currentUser?.uid;
    if (currentUserId == null) return;
    try {
      await _userRepo.blockUser(
          blockerId: currentUserId, blockedId: userIdToBlock);
    } catch (error) {
      state = state.copyWith(
          errorMessage: "Error blocking user: ${error.toString()}");
    }
  }

  Future<void> unblockUser(String userIdToUnblock) async {
    final currentUserId = _auth.currentUser?.uid;
    if (currentUserId == null) return;
    try {
      await _userRepo.unblockUser(
          blockerId: currentUserId, blockedId: userIdToUnblock);
      final userToUnblock =
          _ref.read(profileProvider(userIdToUnblock).notifier);
      await userToUnblock.checkBlockStatus();
    } catch (error) {
      state = state.copyWith(
          errorMessage: "Error unblocking user: ${error.toString()}");
    }
  }

  Future<void> reportUser(String userId, String report) async {
    final currentUserId = _auth.currentUser?.uid;
    if (currentUserId == null) return;
    try {
      await _firestore.collection('reported_users').add({
        'userId': userId,
        'reportedBy': currentUserId,
        'report': report,
        'timestamp': FieldValue.serverTimestamp(),
      });
    } catch (error) {
      state = state.copyWith(
          errorMessage: "Error reporting user: ${error.toString()}");
    }
  }
}

final userRelationsProvider =
    StateNotifierProvider<UserRelationsNotifier, UserRelationsState>((ref) {
  return UserRelationsNotifier(ref);
});
