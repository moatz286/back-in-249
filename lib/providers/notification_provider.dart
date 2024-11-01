import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../models/notification.dart';

class NotificationProvider with ChangeNotifier {
  List<NotificationModel> _notifications = [];
  
  final _firestore = FirebaseFirestore.instance;
    final String currentUserId = FirebaseAuth.instance.currentUser!.uid; // Get current user ID


  List<NotificationModel> get notifications => _notifications;
NotificationProvider(){
fetchNotifications(currentUserId);
}
  Future<void> fetchNotifications(String userId) async {
    userId = currentUserId;
  QuerySnapshot snapshot = await _firestore
      .collection('notifications')
      .where('userId', isEqualTo: userId)
      .orderBy('timestamp', descending: true)
      .get();

  

  _notifications = snapshot.docs
      .map((doc) => NotificationModel.fromFirestore(doc))
      .toList();

  notifyListeners();
}
}