import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/post.dart';
import '../models/reaction.dart';
import '../models/user.dart';
import '../models/notification.dart';
import 'hive_config.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Box names
  static const String postsBox = 'posts';
  static const String usersBox = 'users';
  static const String reactionsBox = 'reactions';
  static const String bookmarksBox = 'bookmarks';
  static const String notificationsBox = 'notifications';

   static Future<void> init() async {
    // Use HiveConfig instead of direct registration
    await HiveConfig.init();
    await HiveConfig.openBoxes();
  }
  // ============ POST CLEANUP METHODS ============

  // Clean up posts including those with 0 images
  Future<void> cleanUpPosts(List<String> validPostIds) async {
    final box = Hive.box<PostModel>(postsBox);
    final allPosts = box.values.toList();

    // Find posts to delete: not in validPostIds OR have 0 images
    final idsToDelete = allPosts
        .where((post) => !validPostIds.contains(post.id) || post.image.isEmpty)
        .map((post) => post.id)
        .toList();

    if (kDebugMode) {
      print('Cleaning up ${idsToDelete.length} posts (invalid or 0 images)');
    }

    for (final id in idsToDelete) {
      await box.delete(id);
      await cleanUpPostRelations(id);
    }
  }

  // Clean up posts with 0 images only
  Future<void> cleanUpPostsWithNoImages() async {
    final box = Hive.box<PostModel>(postsBox);
    final postsWithNoImages =
        box.values.where((post) => post.image.isEmpty).toList();

    if (postsWithNoImages.isEmpty) {
      return;
    }
    for (final post in postsWithNoImages) {
      await box.delete(post.id);
      await cleanUpPostRelations(post.id);
    }
  }

  // Clean up invalid posts (not in valid list)
  Future<void> cleanUpInvalidPosts(List<String> validPostIds) async {
    final box = Hive.box<PostModel>(postsBox);
    final invalidPosts =
        box.values.where((post) => !validPostIds.contains(post.id)).toList();

    if (invalidPosts.isEmpty) {
      return;
    }

    for (final post in invalidPosts) {
      await box.delete(post.id);
      await cleanUpPostRelations(post.id);
    }
  }

  // Comprehensive cleanup: invalid posts + posts with 0 images
  Future<void> comprehensiveCleanUp(List<String> validPostIds) async {
    await cleanUpInvalidPosts(validPostIds);
    await cleanUpPostsWithNoImages();
  }

  // ============ POST VALIDATION METHODS ============

  // Check if a post is valid (has images and is in valid list)
  bool isPostValid(PostModel post, List<String> validPostIds) {
    return validPostIds.contains(post.id) && post.image.isNotEmpty;
  }

  // Get all invalid posts (no images or not in valid list)
  Future<List<PostModel>> getInvalidPosts(List<String> validPostIds) async {
    final box = Hive.box<PostModel>(postsBox);
    return box.values
        .where((post) => !validPostIds.contains(post.id) || post.image.isEmpty)
        .toList();
  }

  // Get posts with 0 images
  Future<List<PostModel>> getPostsWithNoImages() async {
    final box = Hive.box<PostModel>(postsBox);
    return box.values.where((post) => post.image.isEmpty).toList();
  }

  // ============ POST OPERATIONS ============

  Future<void> createPost(PostModel post) async {
    final box = Hive.box<PostModel>(postsBox);

    await box.put(post.id, post);
  }

  Future<List<PostModel>> readPosts() async {
    Hive.box<PostModel>(postsBox);
    return await getPostsWithEnsuredUserInfo();
  }

  // Read only valid posts (with images)
  Future<List<PostModel>> readValidPosts(List<String> validPostIds) async {
    Hive.box<PostModel>(postsBox);
    final allPosts = await getPostsWithEnsuredUserInfo();

    return allPosts
        .where(
            (post) => validPostIds.contains(post.id) && post.image.isNotEmpty)
        .toList();
  }

  Future<void> updatePost(PostModel post) async {
    final box = Hive.box<PostModel>(postsBox);

    // Validate post has images before updating
    if (post.image.isEmpty) {}

    await box.put(post.id, post);
  }

  Future<void> deletePost(PostModel post) async {
    final box = Hive.box<PostModel>(postsBox);
    if (!box.containsKey(post.id)) throw Exception('Post not found');

    await box.delete(post.id);
    await cleanUpPostRelations(post.id);
  }

  Future<void> deletePostById(String postId) async {
    final box = Hive.box<PostModel>(postsBox);
    if (!box.containsKey(postId)) throw Exception('Post not found');

    await box.delete(postId);
    await cleanUpPostRelations(postId);
  }

  // Delete specific posts with 0 images
  Future<void> deletePostsWithNoImages(List<String> postIds) async {
    final box = Hive.box<PostModel>(postsBox);

    for (final postId in postIds) {
      final post = box.get(postId);
      if (post != null && post.image.isEmpty) {
        await box.delete(postId);
        await cleanUpPostRelations(postId);
      }
    }
  }

  Future<void> insertPosts(List<PostModel> posts) async {
    final box = Hive.box<PostModel>(postsBox);

    // Filter out posts with 0 images before inserting
    final validPosts = posts.where((post) => post.image.isNotEmpty).toList();

    final invalidPosts = posts.where((post) => post.image.isEmpty).toList();

    if (invalidPosts.isNotEmpty) {}

    for (var post in validPosts) {
      await box.put(post.id, post);
    }
  }

  // ============ RELATION CLEANUP ============

  Future<void> cleanUpPostRelations(String postId) async {
    final reactionsBoxRef = Hive.box<Reaction>(reactionsBox);
    final bookmarksBoxRef = Hive.box<List<String>>(bookmarksBox);

    // Remove reactions for this post
    final reactionKeys = reactionsBoxRef.keys.where((key) {
      final reaction = reactionsBoxRef.get(key);
      return reaction != null && reaction.postId == postId;
    }).toList();

    for (final key in reactionKeys) {
      await reactionsBoxRef.delete(key);
    }

    // Remove bookmarks for this post
    for (final userId in bookmarksBoxRef.keys) {
      final bookmarks = bookmarksBoxRef.get(userId, defaultValue: [])!;
      if (bookmarks.contains(postId)) {
        bookmarks.remove(postId);
        await bookmarksBoxRef.put(userId, bookmarks);
      }
    }
  }

  // ============ MIGRATION METHODS (from previous code) ============

  Future<void> migrateOldPostsWithUserInfo() async {
    final box = Hive.box<PostModel>(postsBox);
    final allPosts = box.values.toList();

    final postsNeedingMigration = allPosts
        .where((post) =>
            post.name.isEmpty ||
            post.handler.isEmpty ||
            post.profilePicUrl.isEmpty)
        .toList();

    if (postsNeedingMigration.isEmpty) {
      return;
    }

    final userIds =
        postsNeedingMigration.map((post) => post.userId).toSet().toList();
    final userInfoMap = <String, Map<String, String>>{};

    for (final userId in userIds) {
      try {
        final userDoc = await _firestore.collection('users').doc(userId).get();
        if (userDoc.exists) {
          final userData = userDoc.data()!;
          userInfoMap[userId] = {
            'name': userData['name'] ?? 'Unknown User',
            'handler': userData['handler'] ?? '@unknown',
            'profilePicUrl': userData['profilePicUrl'] ?? '',
          };
        }
      } catch (e) {
        rethrow;
      }
    }

    for (final post in postsNeedingMigration) {
      final userInfo = userInfoMap[post.userId];
      if (userInfo != null) {
        final migratedPost = post.copyWith(
          name: userInfo['name']!,
          handler: userInfo['handler']!,
          profilePicUrl: userInfo['profilePicUrl']!,
        );
        await box.put(migratedPost.id, migratedPost);
      }
    }
  }

// Method to sync posts from Firestore with user info
  Future<void> syncPostsFromFirestoreWithUserInfo() async {
    try {
      final querySnapshot = await _firestore
          .collection('posts')
          .orderBy('timestamp', descending: true)
          .get();

      final posts = <PostModel>[];
      final userIds = <String>{};

      // First pass: collect all user IDs
      for (final doc in querySnapshot.docs) {
        final data = doc.data();
        userIds.add(data['userId']);
      }

      // Fetch all user data in batch
      final userInfoMap = <String, Map<String, String>>{};
      for (final userId in userIds) {
        try {
          final userDoc =
              await _firestore.collection('users').doc(userId).get();
          if (userDoc.exists) {
            final userData = userDoc.data()!;
            userInfoMap[userId] = {
              'name': userData['name'] ?? 'Unknown User',
              'handler': userData['handler'] ?? '@unknown',
              'profilePicUrl': userData['profilePicUrl'] ?? '',
            };
          } else {
            userInfoMap[userId] = {
              'name': 'Unknown User',
              'handler': '@unknown',
              'profilePicUrl': '',
            };
          }
        } catch (e) {
          userInfoMap[userId] = {
            'name': 'Unknown User',
            'handler': '@unknown',
            'profilePicUrl': '',
          };
        }
      }

      // Create posts with user info
      for (final doc in querySnapshot.docs) {
        final data = doc.data();
        final userId = data['userId'];
        final userInfo = userInfoMap[userId]!;

        final post = PostModel(
          id: doc.id,
          userId: userId,
          timestamp: data['timestamp'],
          image: List<String>.from(data['image'] ?? []),
          location: data['location'] ?? '',
          caption: data['caption'] ?? '',
          emojis: Map<String, dynamic>.from(data['emojis'] ?? {}),
          totalReactions: data['totalReactions'] ?? 0,
          name: userInfo['name']!,
          handler: userInfo['handler']!,
          profilePicUrl: userInfo['profilePicUrl']!,
          bio: data['bio'] ?? '',
        );

        posts.add(post);
      }

      await insertPosts(posts);
    } catch (e) {
      rethrow;
    }
  }

  // Method to update a single post with user info
  Future<void> updatePostWithUserInfo(String postId) async {
    final box = Hive.box<PostModel>(postsBox);
    final post = box.get(postId);
    if (post == null) return;

    // Skip if already has user info
    if (post.name.isNotEmpty &&
        post.handler.isNotEmpty &&
        post.profilePicUrl.isNotEmpty) {
      return;
    }

    try {
      final userDoc =
          await _firestore.collection('users').doc(post.userId).get();
      if (userDoc.exists) {
        final userData = userDoc.data()!;
        final updatedPost = post.copyWith(
          name: userData['name'] ?? 'Unknown User',
          handler: userData['handler'] ?? '@unknown',
          profilePicUrl: userData['profilePicUrl'] ?? '',
        );
        await box.put(postId, updatedPost);
      }
    } catch (e) {
      rethrow;
    }
  }

  // Method to get post with ensured user info
  Future<PostModel?> getPostWithEnsuredUserInfo(String postId) async {
    final box = Hive.box<PostModel>(postsBox);
    final post = box.get(postId);
    if (post == null) return null;

    // If post is missing user info, try to fetch it
    if (post.name.isEmpty ||
        post.handler.isEmpty ||
        post.profilePicUrl.isEmpty) {
      await updatePostWithUserInfo(postId);
      return box.get(postId); // Return updated post
    }

    return post;
  }

  // Method to get all posts with ensured user info
  Future<List<PostModel>> getPostsWithEnsuredUserInfo() async {
    final box = Hive.box<PostModel>(postsBox);
    final allPosts = box.values.toList();

    // Update posts missing user info in background
    final postsNeedingUpdate = allPosts
        .where((post) =>
            post.name.isEmpty ||
            post.handler.isEmpty ||
            post.profilePicUrl.isEmpty)
        .toList();

    if (postsNeedingUpdate.isNotEmpty) {
      for (final post in postsNeedingUpdate) {
        // Update in background without waiting
        updatePostWithUserInfo(post.id);
      }
    }

    return allPosts;
  }
  // ============ BOOKMARKS ============

  Future<void> addBookmark(String userId, String postId) async {
    final box = Hive.box<List<String>>(bookmarksBox);
    final bookmarks = box.get(userId, defaultValue: [])!;
    if (!bookmarks.contains(postId)) {
      bookmarks.add(postId);
      await box.put(userId, bookmarks);
    }
  }

  Future<void> removeBookmark(String userId, String postId) async {
    final box = Hive.box<List<String>>(bookmarksBox);
    final bookmarks = box.get(userId, defaultValue: [])!;
    bookmarks.remove(postId);
    await box.put(userId, bookmarks);
  }

  Future<List<String>> getBookmarks(String userId) async {
    final box = Hive.box<List<String>>(bookmarksBox);
    return box.get(userId, defaultValue: [])!;
  }

  // ============ REACTIONS ============

// Get all reactions from local database
  Future<List<Reaction>> getAllReactions() async {
    final box = Hive.box<Reaction>(reactionsBox);
    return box.values.toList();
  }

  // Get reactions for a specific user
  Future<List<Reaction>> getUserReactions(String userId) async {
    final box = Hive.box<Reaction>(reactionsBox);
    return box.values.where((reaction) => reaction.userId == userId).toList();
  }

  // Get a specific reaction
  Future<Reaction?> getReaction(String postId, String userId) async {
    final box = Hive.box<Reaction>(reactionsBox);
    return box.get('${postId}_$userId');
  }

  // Check if user has reacted to a post
  Future<bool> hasUserReacted(String postId, String userId) async {
    final box = Hive.box<Reaction>(reactionsBox);
    return box.containsKey('${postId}_$userId');
  }

  // Get count of reactions for a post
  Future<int> getReactionCount(String postId) async {
    final box = Hive.box<Reaction>(reactionsBox);
    return box.values.where((reaction) => reaction.postId == postId).length;
  }

  // Get count of specific emoji for a post
  Future<int> getEmojiCount(String postId, String emoji) async {
    final box = Hive.box<Reaction>(reactionsBox);
    return box.values
        .where(
            (reaction) => reaction.postId == postId && reaction.emoji == emoji)
        .length;
  }

  Future<void> cacheReactions(List<Reaction> reactions) async {
    final box = Hive.box<Reaction>(reactionsBox);
    for (final reaction in reactions) {
      await box.put('${reaction.postId}_${reaction.userId}', reaction);
    }
  }

  Future<List<Reaction>> getCachedReactions(String postId) async {
    final box = Hive.box<Reaction>(reactionsBox);
    return box.values.where((r) => r.postId == postId).toList();
  }

  Future<void> addReaction(String postId, String userId, String emoji) async {
    final box = Hive.box<Reaction>(reactionsBox);
    final reaction = Reaction(
      id: '${postId}_$userId',
      postId: postId,
      userId: userId,
      emoji: emoji,
      timestamp: DateTime.now(),
    );
    await box.put(reaction.id, reaction);
  }

  Future<void> removeReaction(String postId, String userId) async {
    final box = Hive.box<Reaction>(reactionsBox);
    await box.delete('${postId}_$userId');
  }

  Future<Map<String, List<String>>> getReactions(String postId) async {
    final box = Hive.box<Reaction>(reactionsBox);
    final reactions = <String, List<String>>{};

    for (final reaction in box.values.where((r) => r.postId == postId)) {
      reactions.putIfAbsent(reaction.emoji, () => []).add(reaction.userId);
    }

    return reactions;
  }

  // Get reactions as counts instead of user lists (more efficient for UI)
  Future<Map<String, int>> getReactionCounts(String postId) async {
    final box = Hive.box<Reaction>(reactionsBox);
    final counts = <String, int>{};

    for (final reaction in box.values.where((r) => r.postId == postId)) {
      counts[reaction.emoji] = (counts[reaction.emoji] ?? 0) + 1;
    }

    return counts;
  }

  // Clear all reactions for a post
  Future<void> clearPostReactions(String postId) async {
    final box = Hive.box<Reaction>(reactionsBox);
    final keysToRemove = <String>[];

    for (final key in box.keys) {
      final reaction = box.get(key);
      if (reaction != null && reaction.postId == postId) {
        keysToRemove.add(key);
      }
    }

    for (final key in keysToRemove) {
      await box.delete(key);
    }
  }

  // Clear all reactions for a user
  Future<void> clearUserReactions(String userId) async {
    final box = Hive.box<Reaction>(reactionsBox);
    final keysToRemove = <String>[];

    for (final key in box.keys) {
      final reaction = box.get(key);
      if (reaction != null && reaction.userId == userId) {
        keysToRemove.add(key);
      }
    }

    for (final key in keysToRemove) {
      await box.delete(key);
    }
  }

  // Sync local reactions to Firestore
  Future<void> syncReactionsToFirestore() async {
    final box = Hive.box<Reaction>(reactionsBox);
    final batch = _firestore.batch();
    final reactions = box.values.toList();

    // Group reactions by post ID for batch processing
    final reactionsByPost = <String, List<Reaction>>{};
    for (final reaction in reactions) {
      reactionsByPost.putIfAbsent(reaction.postId, () => []).add(reaction);
    }

    // Process each post's reactions
    for (final postId in reactionsByPost.keys) {
      final postRef = _firestore.collection('posts').doc(postId);
      final postReactions = reactionsByPost[postId]!;

      // Create a map of emoji to user IDs
      final emojiMap = <String, List<String>>{};
      for (final reaction in postReactions) {
        emojiMap.putIfAbsent(reaction.emoji, () => []).add(reaction.userId);
      }

      // Update Firestore
      batch.set(
          postRef,
          {
            'emojis': emojiMap,
            'totalReactions': postReactions.length,
          },
          SetOptions(merge: true));
    }

    try {
      await batch.commit();

      // Clear synced reactions
      for (final reaction in reactions) {
        await box.delete(reaction.id);
      }
    } catch (e) {
      debugPrint('Error syncing reactions to Firestore: $e');
      rethrow;
    }
  }
  
  // ============ USERS ============

  Future<void> createUser(UserModel user) async {
    final box = Hive.box<UserModel>(usersBox);
    await box.put(user.id, user);
  }

  Future<UserModel?> readUser(String userId) async {
    final box = Hive.box<UserModel>(usersBox);
    return box.get(userId);
  }

  Future<void> updateUser(UserModel user) async {
    final box = Hive.box<UserModel>(usersBox);
    await box.put(user.id, user);
  }

  Future<void> deleteUser(String userId) async {
    final box = Hive.box<UserModel>(usersBox);
    await box.delete(userId);
  }

  // ============ NOTIFICATIONS ============

  Future<void> addNotification(NotificationModel notification) async {
    final box = Hive.box<NotificationModel>(notificationsBox);
    await box.put(notification.id, notification);
  }

  Future<List<NotificationModel>> getNotifications() async {
    final box = Hive.box<NotificationModel>(notificationsBox);
    return box.values.toList();
  }

  Future<void> deleteNotification(String notificationId) async {
    final box = Hive.box<NotificationModel>(notificationsBox);
    await box.delete(notificationId);
  }
}
