import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

class WebNotificationHandler {
  static bool _permissionRequested = false;
  
  // Check if we can request permissions (only in response to user action)
  static Future<bool> canRequestPermission() async {
    if (!kIsWeb) return true; // Mobile can request anytime
    
    final settings = await FirebaseMessaging.instance.getNotificationSettings();
    return settings.authorizationStatus == AuthorizationStatus.notDetermined ||
           settings.authorizationStatus == AuthorizationStatus.denied;
  }
  
  // Request permission (should only be called from a user-triggered event)
  static Future<bool> requestPermission() async {
    if (!kIsWeb) {
      // Mobile handling
      final settings = await FirebaseMessaging.instance.requestPermission();
      return settings.authorizationStatus == AuthorizationStatus.authorized;
    }
    
    // Web: only request if not already requested and in response to user action
    if (_permissionRequested) {
      final currentStatus = await FirebaseMessaging.instance.getNotificationSettings();
      return currentStatus.authorizationStatus == AuthorizationStatus.authorized;
    }
    
    try {
      final settings = await FirebaseMessaging.instance.requestPermission();
      _permissionRequested = true;
      return settings.authorizationStatus == AuthorizationStatus.authorized;
    } catch (e) {
      return false;
    }
  }
  
  // Get current permission status
  static Future<AuthorizationStatus> getPermissionStatus() async {
    final settings = await FirebaseMessaging.instance.getNotificationSettings();
    return settings.authorizationStatus;
  }
  
  // Get FCM token with proper web handling
  static Future<String?> getFCMToken() async {
    if (kIsWeb) {
      final status = await getPermissionStatus();
      if (status != AuthorizationStatus.authorized) {
        return null;
      }
    }
    final token = await FirebaseMessaging.instance.getToken();
    debugPrint('FCM Token: $token');
    return token;
  }
}