import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:back_in_249/models/notification.dart';
import 'package:back_in_249/features/notifications/services/notifications_channels.dart';

// Define the state for NotificationProvider
class NotificationState {
  final List<NotificationModel> notifications;
  final String errorMessage;
  bool isLoading;

  NotificationState({
    required this.notifications,
    this.errorMessage = '',
    this.isLoading = false,
  });

  NotificationState copyWith({
    List<NotificationModel>? notifications,
    String? errorMessage,
    bool? isLoading,
  }) {
    return NotificationState(
      notifications: notifications ?? this.notifications,
      errorMessage: errorMessage ?? this.errorMessage,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

// Create a StateNotifier for NotificationProvider
class NotificationNotifier extends StateNotifier<NotificationState> {
  FirebaseFirestore? _firestoreOverride;
  FirebaseFirestore get _firestore =>
      _firestoreOverride ??= FirebaseFirestore.instance;
  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  final String receiverId; // Add receiverId as a parameter

  NotificationNotifier(this.receiverId, {FirebaseFirestore? firestore})
      : _firestoreOverride = firestore,
        super(NotificationState(notifications: [])) {
    _initialize();
  }

  Future<void> _initialize() async {
    await NotificationsServices.createNotificationChannels();
    await init();
    await fetchNotifications(receiverId); // Use the provided receiverId
    if (mounted) _listen();
  }

  StreamSubscription<QuerySnapshot>? _sub;
  final Map<String, Map<String, dynamic>> _creatorCache = {};

  Query get _query => _firestore
      .collection('notifications')
      .where('receiverId', isEqualTo: receiverId)
      .limit(30)
      .orderBy('timestamp', descending: true);

  /// Keeps the list live: new pushes/reactions/follow requests show up in the
  /// tab (and the badge) without having to reopen the app.
  void _listen() {
    _sub?.cancel();
    _sub = _query.snapshots().listen(
      (snap) async {
        try {
          final list = await _mapDocs(snap.docs);
          if (!mounted) return;
          state = state.copyWith(notifications: list, isLoading: false);
        } catch (e) {
          debugPrint('Notification stream map error: $e');
        }
      },
      onError: (e) => debugPrint('Notification stream error: $e'),
    );
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  Future<List<NotificationModel>> _mapDocs(
      List<QueryDocumentSnapshot> docs) async {
    return Future.wait(docs.map((doc) async {
      final data = doc.data() as Map<String, dynamic>;
      final creatorId = data['creatorId'] as String?;

      Map<String, dynamic> creatorData = {};
      if (creatorId != null) {
        final cached = _creatorCache[creatorId];
        if (cached != null) {
          creatorData = cached;
        } else {
          final creatorDoc =
              await _firestore.collection('users').doc(creatorId).get();
          creatorData = creatorDoc.data() ?? {};
          _creatorCache[creatorId] = creatorData;
        }
      }

      return NotificationModel(
        id: doc.id,
        type: data['type'],
        status: data['status'],
        creatorId: data['creatorId'],
        receiverId: data['receiverId'],
        timestamp:
            (data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
        creatorName: creatorData['name'],
        creatorProfilePic: creatorData['profilePicUrl'] ??
            'https://firebasestorage.googleapis.com/v0/b/back-in-249.appspot.com/o/user-placeholder.png?alt=media&token=48619f3b-a335-4866-a156-7a0edcf6d8bc',
        postId: data['postId'],
        isRead: data['read'] ?? false,
      );
    }));
  }

  Future<void> fetchNotifications(String receiverId) async {
    state = state.copyWith(isLoading: true);
    try {
      final snapshot = await _query.get();
      final notifications = await _mapDocs(snapshot.docs);
      if (!mounted) return;
      state = state.copyWith(notifications: notifications, isLoading: false);
    } catch (e) {
      if (!mounted) return;
      state = state.copyWith(
          errorMessage: "Error fetching notifications: ${e.toString()}",
          isLoading: false);
    }
  }

  Future<void> markAsRead(String notificationId) async {
    final index = state.notifications.indexWhere((n) => n.id == notificationId);
    if (index == -1 || state.notifications[index].isRead) return;

    // Optimistic -- flip the local copy immediately, revert if the write fails.
    final previous = state.notifications;
    final updated = [...previous];
    updated[index] = NotificationModel(
      id: updated[index].id,
      type: updated[index].type,
      status: updated[index].status,
      creatorId: updated[index].creatorId,
      receiverId: updated[index].receiverId,
      timestamp: updated[index].timestamp,
      creatorName: updated[index].creatorName,
      creatorProfilePic: updated[index].creatorProfilePic,
      postId: updated[index].postId,
      isRead: true,
    );
    state = state.copyWith(notifications: updated);

    try {
      await _firestore
          .collection('notifications')
          .doc(notificationId)
          .update({'read': true});
    } catch (e) {
      state = state.copyWith(notifications: previous);
      debugPrint('Error marking notification as read: $e');
    }
  }

  Future<void> markAllAsRead(String receiverId) async {
    final unread = state.notifications.where((n) => !n.isRead).toList();
    if (unread.isEmpty) return;

    state = state.copyWith(
      notifications: state.notifications
          .map((n) => n.isRead
              ? n
              : NotificationModel(
                  id: n.id,
                  type: n.type,
                  status: n.status,
                  creatorId: n.creatorId,
                  receiverId: n.receiverId,
                  timestamp: n.timestamp,
                  creatorName: n.creatorName,
                  creatorProfilePic: n.creatorProfilePic,
                  postId: n.postId,
                  isRead: true,
                ))
          .toList(),
    );

    try {
      final batch = _firestore.batch();
      for (final notification in unread) {
        batch.update(
          _firestore.collection('notifications').doc(notification.id),
          {'read': true},
        );
      }
      await batch.commit();
    } catch (e) {
      state = state.copyWith(
          errorMessage: "Error marking notifications as read: ${e.toString()}");
      await fetchNotifications(receiverId);
    }
  }

  Future<void> clearAll(String receiverId) async {
    if (state.notifications.isEmpty) return;
    final cleared = state.notifications;
    state = state.copyWith(notifications: []);

    try {
      final batch = _firestore.batch();
      for (final notification in cleared) {
        batch.delete(
            _firestore.collection('notifications').doc(notification.id));
      }
      await batch.commit();
    } catch (e) {
      state = state.copyWith(
          errorMessage: "Error clearing notifications: ${e.toString()}");
      await fetchNotifications(receiverId);
    }
  }

  Future<void> init() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@drawable/ic_stat_notification');

    // iOS needs Darwin settings too or initialize() throws (Crashlytics:
    // "iOS settings must be set when targeting iOS"). Permission is requested
    // separately through Firebase Messaging.
    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    );

    await _notificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        final payload = response.payload;
        if (payload == null) return;
        try {
          final data = jsonDecode(payload) as Map<String, dynamic>;
          NotificationsServices.navigateForNotification(
            type: data['type'] as String?,
            creatorId: (data['senderId'] ?? data['creatorId']) as String?,
            receiverId: data['receiverId'] as String?,
            postId: data['postId'] as String?,
          );
        } catch (e) {
          debugPrint('Error parsing notification payload: $e');
        }
      },
    );
  }

  static Future<String?> downloadAndSaveImage(String url) async {
    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final directory = await getTemporaryDirectory();
        final filePath = '${directory.path}/profile_pic.jpg';
        final file = File(filePath);
        await file.writeAsBytes(response.bodyBytes);
        return filePath;
      }
    } catch (e) {
      debugPrint('Error downloading image: $e');
    }
    return null;
  }

  Future<void> showLocalNotification(NotificationModel notification) async {
    // Determine which channel to use based on notification type
    String channelId;
    String channelName;

    switch (notification.type) {
      case 'follow_request':
        channelId = NotificationsServices.followRequestChannel.id;
        channelName = NotificationsServices.followRequestChannel.name;
        break;
      case 'follow_acceptance':
        channelId = NotificationsServices.followAcceptanceChannel.id;
        channelName = NotificationsServices.followAcceptanceChannel.name;
        break;
      case 'new_follower':
        channelId = NotificationsServices.newFollowerChannel.id;
        channelName = NotificationsServices.newFollowerChannel.name;
        break;
      case 'reaction':
        channelId = NotificationsServices.reactionChannel.id;
        channelName = NotificationsServices.reactionChannel.name;
        break;
      default:
        channelId = 'misc_channel';
        channelName = 'Miscellaneous';
    }

    final String? profilePicUrl = notification.creatorProfilePic;
    String? localImagePath;

    if (profilePicUrl != null) {
      localImagePath = await downloadAndSaveImage(profilePicUrl);
    }

    final AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
      channelId,
      channelName,
      importance: Importance.high,
      priority: Priority.high,
      styleInformation: localImagePath != null
          ? BigPictureStyleInformation(
              FilePathAndroidBitmap(localImagePath),
              largeIcon: FilePathAndroidBitmap(localImagePath),
              contentTitle: _getNotificationTitle(notification),
              summaryText: _getNotificationBody(notification),
            )
          : null,
    );

    final NotificationDetails platformChannelSpecifics =
        NotificationDetails(android: androidPlatformChannelSpecifics);

    await _notificationsPlugin.show(
      notification.id.hashCode,
      _getNotificationTitle(notification),
      _getNotificationBody(notification),
      platformChannelSpecifics,
      payload: jsonEncode({
        'type': notification.type,
        'creatorId': notification.creatorId,
        'receiverId': notification.receiverId,
        'postId': notification.postId,
      }),
    );
  }

  String _getNotificationTitle(NotificationModel notification) {
    switch (notification.type) {
      case 'follow_request':
        return 'Follow Request';
      case 'follow_acceptance':
        return 'Follow Request Accepted';
      case 'new_follower':
        return 'New Follower';
      case 'reaction':
        return 'New Reaction';
      default:
        return 'New Notification';
    }
  }

  String _getNotificationBody(NotificationModel notification) {
    switch (notification.type) {
      case 'follow_request':
        return '${notification.creatorName} wants to follow you';
      case 'follow_acceptance':
        return '${notification.creatorName} accepted your follow request';
      case 'new_follower':
        return '${notification.creatorName} started following you';
      case 'reaction':
        return '${notification.creatorName} reacted to your post';
      default:
        return 'You have a new notification';
    }
  }
}

// Create a Riverpod provider for NotificationNotifier
final notificationProvider = StateNotifierProvider.family<NotificationNotifier,
    NotificationState, String>(
  (ref, receiverId) {
    return NotificationNotifier(receiverId);
  },
);
