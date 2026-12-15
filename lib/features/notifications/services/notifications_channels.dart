import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:back_in_249/features/auth/services/web_permission.dart';
import 'package:back_in_249/features/feed/pages/post_page.dart';
import 'package:back_in_249/features/feed/services/images_preloader.dart';
import 'package:back_in_249/features/profile/pages/follow_request.dart';
import 'package:back_in_249/features/profile/pages/profile.dart';
import 'package:back_in_249/models/post.dart';

class NotificationsServices {
  static final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  static bool permissionRequested = false;

  // Add local notifications plugin instance
  static final FlutterLocalNotificationsPlugin _localNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static const AndroidNotificationChannel followRequestChannel =
      AndroidNotificationChannel('follow_request_channel', 'Follow Requests',
          importance: Importance.high,
          description: 'Notifications for follow requests');

  static const AndroidNotificationChannel followAcceptanceChannel =
      AndroidNotificationChannel(
          'follow_acceptance_channel', 'Follow Acceptances',
          importance: Importance.high,
          description: 'Notifications for follow request acceptances');

  static const AndroidNotificationChannel newFollowerChannel =
      AndroidNotificationChannel('new_follower_channel', 'New Followers',
          importance: Importance.high,
          description: 'Notifications when someone follows you',
          enableVibration: true,
          showBadge: true);

  static const AndroidNotificationChannel reactionChannel =
      AndroidNotificationChannel('reaction_channel', 'Reactions',
          importance: Importance.high,
          description: 'Notifications for reactions to your posts');

  // Add a default channel for general notifications
  static const AndroidNotificationChannel defaultChannel =
      AndroidNotificationChannel('default_channel', 'General Notifications',
          importance: Importance.high,
          description: 'General notifications',
          enableVibration: true,
          showBadge: true);

  // Initialize Firebase Messaging - CALL THIS FROM YOUR MAIN FUNCTION
  static Future<void> initialize() async {
    try {
      // Create notification channels (mobile only)
      if (!kIsWeb) {
        await createNotificationChannels();
        await _initializeLocalNotifications();
      }

      // Request notification permissions
      await requestNotificationPermission();

      // Get the initial FCM token
      String? token = await _firebaseMessaging.getToken();
      if (token != null) {
        debugPrint('FCM Token: $token');
        await _syncTokenToFirestore(token);
      }

      // Keep the server's copy of the token current. It used to be saved only
      // at sign-in, so a refreshed/reinstalled token left the stored one stale
      // and pushes silently stopped.
      _firebaseMessaging.onTokenRefresh.listen((newToken) {
        debugPrint('FCM Token refreshed: $newToken');
        _syncTokenToFirestore(newToken);
      });
      FirebaseAuth.instance.authStateChanges().listen((user) async {
        if (user == null) return;
        _syncTokenToFirestore(await getFCMToken());
      });

      if (kIsWeb) {
        // Web-specific setup
        await _setupWebMessaging();
      } else {
        // Mobile-specific setup
        FirebaseMessaging.onMessage.listen(_handleForegroundMessage);
        FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationInteraction);

        // Get initial notification if app was launched from terminated state
        RemoteMessage? initialMessage = await _firebaseMessaging.getInitialMessage();
        if (initialMessage != null) {
          _handleNotificationInteraction(initialMessage);
        }
      }

      debugPrint('Firebase Messaging initialized successfully');
    } catch (e) {
      debugPrint('Error initializing Firebase Messaging: $e');
      // Don't throw, continue without messaging
    }
  }

  // Web-specific messaging setup
  static Future<void> _setupWebMessaging() async {
    try {
      // For web, we need to request permission and get token differently
      NotificationSettings settings = await _firebaseMessaging.requestPermission(
        alert: true,
        announcement: false,
        badge: true,
        carPlay: false,
        criticalAlert: false,
        provisional: false,
        sound: true,
      );

      debugPrint('Web notification permission: ${settings.authorizationStatus}');

      if (settings.authorizationStatus == AuthorizationStatus.authorized) {
        debugPrint('Web user granted notification permission');

        // Set vapid key for web push (get this from Firebase Console > Cloud Messaging > Web configuration)
        // await _firebaseMessaging.setAutoInitEnabled(true);

        // Listen for messages on web
        FirebaseMessaging.onMessage.listen((RemoteMessage message) {
          debugPrint('Web foreground message: ${message.messageId}');
          _showWebNotification(message);
        });

        FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
          debugPrint('Web notification opened: ${message.messageId}');
          _handleNotificationInteraction(message);
        });
      } else {
        debugPrint('Web notification permission denied: ${settings.authorizationStatus}');
      }
    } catch (e) {
      debugPrint('Error setting up web messaging: $e');
    }
  }

  // Show web notification using browser API
  static Future<void> _showWebNotification(RemoteMessage message) async {
    final notification = message.notification;
    if (notification != null) {
      try {
                _showSimpleWebNotification(notification.title ?? 'Notification', notification.body ?? '');

      } catch (e) {
        debugPrint('Error showing browser notification: $e');
        // Fallback to simple log
        _showSimpleWebNotification(notification.title ?? 'Notification', notification.body ?? '');
      }
    }
  }


  static void _showSimpleWebNotification(String title, String body) {
    // Simple fallback - just log to console
    debugPrint('Web Notification: $title - $body');
  }

  static Future<void> _initializeLocalNotifications() async {
    if (kIsWeb) return; // Skip on web

    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    final InitializationSettings settings = InitializationSettings(
      android: androidSettings,
      // Without Darwin settings flutter_local_notifications throws on iOS.
      // Permission is requested separately through Firebase Messaging.
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    );

    await _localNotificationsPlugin.initialize(settings);
  }

  static Future<void> createNotificationChannels() async {
    if (kIsWeb) return; // Skip on web

    await _localNotificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(followRequestChannel);

    await _localNotificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(followAcceptanceChannel);

    await _localNotificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(newFollowerChannel);

    await _localNotificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(reactionChannel);

    await _localNotificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(defaultChannel);
  }

  // Handle foreground messages (mobile only)
  static void _handleForegroundMessage(RemoteMessage message) {
    debugPrint('Received foreground message: ${message.messageId}');

    // Show local notification
    _showLocalNotification(message);
  }

  // Handle notification interaction (when user taps on notification)
  static void _handleNotificationInteraction(RemoteMessage message) {
    debugPrint('Notification opened: ${message.messageId}');
    final data = message.data;
    navigateForNotification(
      type: data['type'],
      creatorId: data['senderId'],
      receiverId: data['receiverId'],
      postId: data['postId'],
    );
  }

  /// Routes a notification tap to the right page -- shared by both the FCM
  /// tap handler above and the local-notification tap handler in
  /// NotificationNotifier (notification_provider.dart), since both need the
  /// same type -> destination mapping.
  static Future<void> navigateForNotification({
    required String? type,
    String? creatorId,
    String? receiverId,
    String? postId,
  }) async {
    final context = RootKey.navigatorKey.currentContext;
    if (context == null) return;

    switch (type) {
      case 'follow_request':
        final userId = receiverId ?? FirebaseAuth.instance.currentUser?.uid;
        if (userId == null) return;
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => FollowRequestsPage(userId: userId),
          ),
        );
        break;
      case 'follow_acceptance':
      case 'new_follower':
        if (creatorId == null) return;
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => ProfilePage(userId: creatorId),
          ),
        );
        break;
      case 'reaction':
        if (postId == null) return;
        final doc =
            await FirebaseFirestore.instance.collection('posts').doc(postId).get();
        if (!doc.exists) return;
        final post = PostModel.fromMap(doc.data()!);
        if (!context.mounted) return;
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => PostPage(post: post)),
        );
        break;
    }
  }

  // Show local notification (mobile only)
  static Future<void> _showLocalNotification(RemoteMessage message) async {
    if (kIsWeb) return; // Skip on web

    final notification = message.notification;

    if (notification != null) {
      // Determine which channel to use based on message data
      String channelId = defaultChannel.id;
      String? channelName = defaultChannel.name;

      if (message.data['type'] == 'follow_request') {
        channelId = followRequestChannel.id;
        channelName = followRequestChannel.name;
      } else if (message.data['type'] == 'reaction') {
        channelId = reactionChannel.id;
        channelName = reactionChannel.name;
      } else if (message.data['type'] == 'follow_acceptance') {
        channelId = followAcceptanceChannel.id;
        channelName = followAcceptanceChannel.name;
      } else if (message.data['type'] == 'new_follower') {
        channelId = newFollowerChannel.id;
        channelName = newFollowerChannel.name;
      }

      final AndroidNotificationDetails androidPlatformChannelSpecifics =
          AndroidNotificationDetails(
        channelId,
        channelName,
        channelDescription: 'Notification channel',
        importance: Importance.max,
        priority: Priority.high,
        showWhen: false,
      );

      final NotificationDetails platformChannelSpecifics = NotificationDetails(
        android: androidPlatformChannelSpecifics,
        // Add iOS details if needed
      );

      await _localNotificationsPlugin.show(
        message.hashCode,
        notification.title,
        notification.body,
        platformChannelSpecifics,
        payload: jsonEncode(message.data),
      );
    }
  }

  static bool get _isWeb => kIsWeb;

  static Future<String?> _getAppCheckToken() async {
    try {
      final token = await FirebaseAppCheck.instance.getToken();
      if (token != null && token.isNotEmpty) {
        return token;
      } else {
        return null;
      }
    } catch (e) {
      return null;
    }
  }

  static Future<String?> _getRecaptchaToken() async {
    try {
      // For web, we need to use a different approach to get reCAPTCHA tokens
      if (kIsWeb) {
        final appCheckToken = await _getAppCheckToken();
        return appCheckToken;
      } else {
        // On mobile, use App Check token
        return await _getAppCheckToken();
      }
    } catch (e) {
      return null;
    }
  }

  // Common method to send notifications with proper token handling
  static Future<Map<String, dynamic>> _prepareNotificationRequest({
    required String endpoint,
    required Map<String, dynamic> body,
  }) async {
    try {
      final baseURL = 'https://back-in-249-notifications.onrender.com';

      // Get the appropriate token
      final token = await _getRecaptchaToken();

      final Map<String, dynamic> requestBody = {
        ...body,
        'recaptchaToken': token,
        'recaptchaAction': 'send_notification', // Add action parameter
      };

      final Map<String, String> headers = {
        'Content-Type': 'application/json',
      };

      // Add App Check token to headers if available
      final appCheckToken = await _getAppCheckToken();
      if (appCheckToken != null && appCheckToken.isNotEmpty) {
        headers['X-Firebase-AppCheck'] = appCheckToken;
      }

      return {
        'url': '$baseURL/$endpoint',
        'body': requestBody,
        'headers': headers,
      };
    } catch (e) {
      rethrow;
    }
  }

  static Future<void> sendFollowRequestNotification({
    required String senderId,
    required String receiverId,
    required String senderName,
  }) async {
    try {
      // Get App Check token
      final request = await _prepareNotificationRequest(
        endpoint: 'send-follow-request',
        body: {
          'senderId': senderId,
          'receiverId': receiverId,
          'senderName': senderName,
        },
      );

      final response = await http.post(
        Uri.parse(request['url']),
        body: jsonEncode(request['body']),
        headers: request['headers'],
      );

      if (response.statusCode != 200) {
        throw Exception(
            'Failed to send follow request notification. Status code: ${response.statusCode}');
      }
      jsonDecode(response.body);
    } catch (e) {
      rethrow;
    }
  }

  static Future<void> sendFollowAcceptanceNotification({
    required String senderId,
    required String receiverId,
    required String senderName,
  }) async {
    try {
      // Get App Check token
      final request = await _prepareNotificationRequest(
        endpoint: 'send-follow-acceptance',
        body: {
          'senderId': senderId,
          'receiverId': receiverId,
          'senderName': senderName,
        },
      );

      final response = await http.post(
        Uri.parse(request['url']),
        body: jsonEncode(request['body']),
        headers: request['headers'],
      );

      if (response.statusCode != 200) {
        throw Exception(
            'Failed to send follow request notification. Status code: ${response.statusCode}');
      }
      jsonDecode(response.body);
    } catch (e) {
      rethrow;
    }
  }

  static Future<void> sendReactionNotification({
    required String senderId,
    required String receiverId,
    required String senderName,
    required String postId,
  }) async {
    try {
      final request = await _prepareNotificationRequest(
        endpoint: 'send-reaction',
        body: {
          'senderId': senderId,
          'receiverId': receiverId,
          'senderName': senderName,
          'postId': postId,
        },
      );

      final response = await http.post(
        Uri.parse(request['url']),
        body: jsonEncode(request['body']),
        headers: request['headers'],
      );
      if (response.statusCode != 200) {
        throw Exception(
            'Failed to send reaction notification. Status code: ${response.statusCode}');
      }
    } catch (e) {
      rethrow;
    }
  }

  static Future<void> sendNewFollowerNotification({
    required String senderId,
    required String receiverId,
    required String senderName,
  }) async {
    try {
      final request = await _prepareNotificationRequest(
        endpoint: 'send-new-follower',
        body: {
          'senderId': senderId,
          'receiverId': receiverId,
          'senderName': senderName,
        },
      );

      final response = await http.post(
        Uri.parse(request['url']),
        body: jsonEncode(request['body']),
        headers: request['headers'],
      );
      if (response.statusCode != 200) {
        throw Exception(
            'Failed to send new follower notification. Status code: ${response.statusCode}');
      }
    } catch (e) {
      rethrow;
    }
  }

  static Future<bool> requestNotificationPermission() async {
    try {
      if (!_isWeb) {
        // Mobile can request permission anytime
        NotificationSettings settings =
            await _firebaseMessaging.requestPermission(
          alert: true,
          badge: true,
          sound: true,
        );
        return settings.authorizationStatus == AuthorizationStatus.authorized;
      } else {
        // Web must request permission in response to user action
        NotificationSettings settings =
            await _firebaseMessaging.requestPermission(
          alert: true,
          badge: true,
          sound: true,
        );

        permissionRequested = true;
        return settings.authorizationStatus == AuthorizationStatus.authorized;
      }
    } catch (e) {
      debugPrint('Error requesting notification permission: $e');
      return false;
    }
  }

  static Future<String?> getFCMToken() async {
    try {
      // Use WebNotificationHandler for web, direct for mobile
      if (kIsWeb) {
        return await WebNotificationHandler.getFCMToken();
      } else {
        return await _firebaseMessaging.getToken();
      }
    } catch (e) {
      debugPrint('Error getting FCM token: $e');
      return null;
    }
  }

  static Future<AuthorizationStatus> getNotificationPermissionStatus() async {
    try {
      NotificationSettings settings =
          await _firebaseMessaging.getNotificationSettings();
      return settings.authorizationStatus;
    } catch (e) {
      debugPrint('Error getting notification permission status: $e');
      return AuthorizationStatus.notDetermined;
    }
  }

  // Check if we can request permissions
  static Future<bool> canRequestPermission() async {
    if (kIsWeb) {
      return await WebNotificationHandler.canRequestPermission();
    } else {
      // For mobile, we can always try to request
      return true;
    }
  }

  /// Writes this device's token straight to the signed-in user's document.
  /// Best effort: never throws, and does nothing while signed out.
  static Future<void> _syncTokenToFirestore(String? token) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || token == null || token.isEmpty) return;
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .update({
        'fcmToken': token,
        'fcmTokenUpdated': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('Could not sync FCM token: $e');
    }
  }

  static Future<void> saveFCMTokenToServer(String userId) async {
    try {
      String? token = await getFCMToken();
      if (token != null) {
        final baseURL = 'https://back-in-249-notifications.onrender.com';
        final appCheckToken = await _getAppCheckToken();
        final Map<String, dynamic> requestBody = {
          'userId': userId,
          'fcmToken': token,
        };

        final Map<String, String> headers = {
          'Content-Type': 'application/json',
        };

        if (appCheckToken != null && appCheckToken.isNotEmpty) {
          headers['X-Firebase-AppCheck'] = appCheckToken;
        }

        final response = await http.post(
          Uri.parse('$baseURL/save-fcm-token'),
          body: jsonEncode(requestBody),
          headers: headers,
        );

        if (response.statusCode != 200) {
          throw Exception(
              'Failed to save FCM token. Status code: ${response.statusCode}');
        }
      }
    } catch (e) {
      debugPrint('Error saving FCM token to server: $e');
      rethrow;
    }
  }

  static Future<void> deleteFCMTokenFromServer(String userId) async {
    try {
      final baseURL = 'https://back-in-249-notifications.onrender.com';
      final appCheckToken = await _getAppCheckToken();

      final Map<String, dynamic> requestBody = {
        'userId': userId,
        'recaptchaToken': appCheckToken
      };

      final Map<String, String> headers = {
        'Content-Type': 'application/json',
      };

      if (appCheckToken != null && appCheckToken.isNotEmpty) {
        headers['X-Firebase-AppCheck'] = appCheckToken;
      }

      final response = await http.post(
        Uri.parse('$baseURL/delete-fcm-token'),
        body: jsonEncode(requestBody),
        headers: headers,
      );

      if (response.statusCode != 200) {
        throw Exception(
            'Failed to delete FCM token. Status code: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Error deleting FCM token from server: $e');
      rethrow;
    }
  }
}
