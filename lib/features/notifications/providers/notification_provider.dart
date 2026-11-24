import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/notification.dart';
import 'notifications_channels.dart';

// Define the state for NotificationProvider
class NotificationState {
  final List<NotificationModel> notifications;
  final String errorMessage;
  bool isLoading ;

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
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  final String receiverId; // Add receiverId as a parameter

  NotificationNotifier(this.receiverId)
      : super(NotificationState(notifications: [])) {
    _initialize();
  }

  Future<void> _initialize() async {
    await NotificationsServices.createNotificationChannels();
    await init();
    await fetchNotifications(receiverId); // Use the provided receiverId
  }

  Future<void> fetchNotifications(String receiverId) async {
    state = state.copyWith(isLoading: true);
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('notifications')
          .where('receiverId', isEqualTo: receiverId)
          .limit(30)
          .orderBy('timestamp', descending: true)
          .get();

      final notifications = await Future.wait(snapshot.docs.map((doc) async {
        final data = doc.data() as Map<String, dynamic>;

        // Fetch creator's details
        final creatorDoc =
            await _firestore.collection('users').doc(data['creatorId']).get();
        final creatorData = creatorDoc.data() ?? {};

        return NotificationModel(
          id: doc.id,
          type: data['type'],
          status: data['status'],
          creatorId: data['creatorId'],
          receiverId: data['receiverId'],
          timestamp: (data['timestamp'] as Timestamp).toDate(),
          creatorName: creatorData['name'],
          creatorProfilePic: creatorData['profilePicUrl'] ??
              'https://firebasestorage.googleapis.com/v0/b/back-in-249.appspot.com/o/user-placeholder.png?alt=media&token=48619f3b-a335-4866-a156-7a0edcf6d8bc',
        );
      }));
      state = state.copyWith(notifications: notifications, isLoading: false);
      // print(notificationProvide);
    } catch (e) {
      state = state.copyWith(
          errorMessage: "Error fetching notifications: ${e.toString()}");
    }
  }

  Future<void> init() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings =
        InitializationSettings(android: initializationSettingsAndroid);

    await _notificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        // Handle notification tap action here if needed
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
      payload: notification.id,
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
