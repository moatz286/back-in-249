import 'package:cloud_firestore/cloud_firestore.dart';

class NotificationModel {
  final String id;
  final String userId; // The user who received the notification
  final String currentUserId; // The user who triggered the action
  final String type; // "like" or "follow"
  final String postId; // Optional, only for likes
  final Timestamp timestamp;

  NotificationModel({
    required this.id,
    required this.userId,
    required this.currentUserId,
    required this.type,
    required this.postId,
    required this.timestamp,
  });

  // Add a method to convert Firestore data to a NotificationModel
  factory NotificationModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return NotificationModel(
      id: doc.id,
      userId: data['userId'],
      currentUserId: data['currentUserId'] ?? '',
      type: data['type'],
      postId: data['postId'] ?? '',
      timestamp: data['timestamp'],
    );
  }
}