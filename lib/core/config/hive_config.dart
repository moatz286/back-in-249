// hive_config.dart
import 'package:hive_flutter/hive_flutter.dart';
import 'package:back_in_249/models/user.dart';
import 'package:back_in_249/models/post.dart';
import 'package:back_in_249/models/notification.dart';
import 'package:back_in_249/models/reaction.dart';

class HiveConfig {
  /// Post creates/edits/deletes made while offline, replayed on reconnect
  /// (see PostRepository.flushPendingOps). Keyed by post id.
  static const String pendingPostOpsBox = 'pending_post_ops';

  static bool _adaptersRegistered = false;

  static Future<void> init() async {
    if (_adaptersRegistered) return;
    
    try {
      // Register adapters only once with correct typeIds
      if (!Hive.isAdapterRegistered(0)) {
        Hive.registerAdapter(NotificationModelAdapter());
      }
      if (!Hive.isAdapterRegistered(1)) {
        Hive.registerAdapter(PostModelAdapter());
      }
      if (!Hive.isAdapterRegistered(2)) {
        Hive.registerAdapter(ReactionAdapter());
      }
      if (!Hive.isAdapterRegistered(3)) {
        Hive.registerAdapter(UserModelAdapter());
      }
      
      _adaptersRegistered = true;
    } catch (e) {
      rethrow;
    }
  }

  static Future<void> openBoxes() async {
    try {
      // Open boxes with error handling
      if (!Hive.isBoxOpen('users')) {
        await Hive.openBox<UserModel>('users');
      }
      if (!Hive.isBoxOpen('posts')) {
        await Hive.openBox<PostModel>('posts');
      }
      if (!Hive.isBoxOpen('reactions')) {
        await Hive.openBox<Reaction>('reactions');
      }
      if (!Hive.isBoxOpen('notifications')) {
        await Hive.openBox<NotificationModel>('notifications');
      }
      if (!Hive.isBoxOpen('bookmarks')) {
        await Hive.openBox<List<String>>('bookmarks');
      }
      if (!Hive.isBoxOpen('app_settings')) {
        await Hive.openBox('app_settings');
      }
      if (!Hive.isBoxOpen(pendingPostOpsBox)) {
        await Hive.openBox(pendingPostOpsBox);
      }
    } catch (e) {
      await _recreateBoxes();
    }
  }

  static Future<void> _recreateBoxes() async {
    try {
      // Delete all corrupted boxes
      await Hive.deleteBoxFromDisk('users');
      await Hive.deleteBoxFromDisk('posts');
      await Hive.deleteBoxFromDisk('reactions');
      await Hive.deleteBoxFromDisk('notifications');
      await Hive.deleteBoxFromDisk('bookmarks');
      await Hive.deleteBoxFromDisk('app_settings');
      await Hive.deleteBoxFromDisk(pendingPostOpsBox);
      
      // Recreate boxes
      await Hive.openBox<UserModel>('users');
      await Hive.openBox<PostModel>('posts');
      await Hive.openBox<Reaction>('reactions');
      await Hive.openBox<NotificationModel>('notifications');
      await Hive.openBox<List<String>>('bookmarks');
      await Hive.openBox('app_settings');
      await Hive.openBox(pendingPostOpsBox);
      
    } catch (e) {
      rethrow;
    }
  }

  // Clear all data (useful for debugging)
  static Future<void> clearAllData() async {
    try {
      final boxes = [
        'users', 'posts', 'reactions', 'notifications', 'bookmarks', 'app_settings',
        pendingPostOpsBox,
      ];
      
      for (final boxName in boxes) {
        if (Hive.isBoxOpen(boxName)) {
          final box = Hive.box(boxName);
          await box.clear();
        }
      }
    } catch (e) {
      rethrow;
    }
  }
}