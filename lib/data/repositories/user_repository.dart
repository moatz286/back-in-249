import 'package:cloud_firestore/cloud_firestore.dart';

/// Wraps the `users` collection reads/writes that were duplicated across
/// UserRelationsNotifier, BookmarkNotifier, and ProfileNotifier -- each had
/// its own copy of the blocked_users / follow_requests subcollection logic.
/// Real-time listeners (profile_provider.dart's `.snapshots()` subscriptions)
/// stay where they are; this covers the one-shot get/set/update operations.
class UserRepository {
  FirebaseFirestore? _firestoreOverride;
  FirebaseFirestore get _firestore =>
      _firestoreOverride ??= FirebaseFirestore.instance;

  UserRepository({FirebaseFirestore? firestore})
      : _firestoreOverride = firestore;

  DocumentReference<Map<String, dynamic>> _userDoc(String userId) =>
      _firestore.collection('users').doc(userId);

  Future<DocumentSnapshot<Map<String, dynamic>>> getUserDoc(String userId) =>
      _userDoc(userId).get();

  Future<void> updateUserDoc(String userId, Map<String, dynamic> data) =>
      _userDoc(userId).update(data);

  /// Whether [blockedId] is present in [blockerId]'s `blocked_users`
  /// subcollection -- i.e. whether blockerId has blocked blockedId.
  Future<bool> isBlockedBy(String blockerId, String blockedId) async {
    final doc = await _userDoc(blockerId)
        .collection('blocked_users')
        .doc(blockedId)
        .get();
    return doc.exists;
  }

  Future<List<String>> getBlockedUserIds(String userId, {int limit = 1000}) async {
    final snapshot = await _userDoc(userId)
        .collection('blocked_users')
        .limit(limit)
        .get();
    return snapshot.docs.map((doc) => doc.id).toList();
  }

  /// Removes any follower/following relationship in both directions between
  /// the two users, then records the block under [blockerId]'s
  /// `blocked_users` subcollection.
  Future<void> blockUser({
    required String blockerId,
    required String blockedId,
  }) async {
    await _firestore.runTransaction((transaction) async {
      final blockerRef = _userDoc(blockerId);
      final blockedRef = _userDoc(blockedId);

      final blockerSnapshot = await transaction.get(blockerRef);
      final blockedSnapshot = await transaction.get(blockedRef);

      if (blockerSnapshot.exists && blockedSnapshot.exists) {
        List<dynamic> blockerFollowers = blockerSnapshot['followers'] ?? [];
        List<dynamic> blockerFollowing = blockerSnapshot['following'] ?? [];

        if (blockerFollowers.contains(blockedId)) {
          transaction.update(blockerRef, {
            'followers': FieldValue.arrayRemove([blockedId]),
          });
        }
        if (blockerFollowing.contains(blockedId)) {
          transaction.update(blockerRef, {
            'following': FieldValue.arrayRemove([blockedId]),
          });
        }

        List<dynamic> blockedFollowers = blockedSnapshot['followers'] ?? [];
        List<dynamic> blockedFollowing = blockedSnapshot['following'] ?? [];

        if (blockedFollowers.contains(blockerId)) {
          transaction.update(blockedRef, {
            'followers': FieldValue.arrayRemove([blockerId]),
          });
        }
        if (blockedFollowing.contains(blockerId)) {
          transaction.update(blockedRef, {
            'following': FieldValue.arrayRemove([blockerId]),
          });
        }

        transaction.set(
            blockerRef.collection('blocked_users').doc(blockedId),
            {'blocked': true});
      }
    });
  }

  Future<void> unblockUser({
    required String blockerId,
    required String blockedId,
  }) {
    return _userDoc(blockerId)
        .collection('blocked_users')
        .doc(blockedId)
        .delete();
  }

  // Keyed by followerId (instead of an auto-generated id) so there can only
  // ever be one pending request per follower -- a double-tap just
  // overwrites the same doc instead of creating a duplicate -- and so a
  // cancel can delete it directly by id. A query-then-delete (the previous
  // approach) requires read/list permission on the target's subcollection,
  // which the requester doesn't have (only the target can read their own
  // follow_requests); a direct doc delete only needs Firestore to permit a
  // write to that specific doc id.
  Future<void> addFollowRequest({
    required String targetUserId,
    required String followerId,
  }) {
    return _userDoc(targetUserId)
        .collection('follow_requests')
        .doc(followerId)
        .set({
      'followerId': followerId,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  /// Deletes the pending follow request from [followerId] to
  /// [targetUserId] -- used by accepting, rejecting, and cancelling one.
  Future<void> deleteFollowRequestsFrom({
    required String targetUserId,
    required String followerId,
  }) async {
    final requests = _userDoc(targetUserId).collection('follow_requests');
    // Older app versions filed requests under random ids (sometimes twice),
    // so deleting by follower id alone left them pending. Remove them all.
    final legacy = await requests.where('followerId', isEqualTo: followerId).get();
    final batch = (requests.firestore).batch();
    batch.delete(requests.doc(followerId));
    for (final d in legacy.docs) {
      if (d.id != followerId) batch.delete(d.reference);
    }
    await batch.commit();
  }

  Future<bool> isPostBookmarked(String userId, String postId) async {
    final doc = await getUserDoc(userId);
    if (!doc.exists) return false;
    final bookmarks = doc.data()?['bookmarks'] as List<dynamic>? ?? [];
    return bookmarks.contains(postId);
  }

  Future<void> setPostBookmarked({
    required String userId,
    required String postId,
    required bool bookmarked,
  }) {
    return updateUserDoc(userId, {
      'bookmarks': bookmarked
          ? FieldValue.arrayUnion([postId])
          : FieldValue.arrayRemove([postId]),
    });
  }
}
