import 'package:hive/hive.dart';

part 'notification.g.dart';

@HiveType(typeId: 0)
class NotificationModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String type;

  @HiveField(2)
  String status;

  @HiveField(3)
  String creatorId;

  @HiveField(4)
  String receiverId;

  @HiveField(5)
  DateTime timestamp;

  @HiveField(6)
  String? creatorName;

  @HiveField(7)
  String? creatorProfilePic;

  NotificationModel({
    required this.id,
    required this.type,
    required this.status,
    required this.creatorId,
    required this.receiverId,
    required this.timestamp,
    this.creatorName,
    this.creatorProfilePic,
  });

  // Optional: fromMap and toMap for easier conversion if needed
  factory NotificationModel.fromMap(Map<String, dynamic> data) {
    return NotificationModel(
      id: data['id'],
      type: data['type'],
      status: data['status'],
      creatorId: data['creatorId'],
      receiverId: data['receiverId'],
      timestamp: data['timestamp'],
      creatorName: data['creatorName'],
      creatorProfilePic: data['creatorProfilePic'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'type': type,
      'status': status,
      'creatorId': creatorId,
      'receiverId': receiverId,
      'timestamp': timestamp,
      'creatorName': creatorName,
      'creatorProfilePic': creatorProfilePic,
    };
  }
}