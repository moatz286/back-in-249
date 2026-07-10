import 'package:hive/hive.dart';

part 'reaction.g.dart';

@HiveType(typeId: 2)
class Reaction {
  @HiveField(0)
  final String id;
  
  @HiveField(1)
  final String postId;
  
  @HiveField(2)
  final String userId;
  
  @HiveField(3)
  final String emoji;
  
  @HiveField(4)
  final DateTime timestamp;

  Reaction({
    required this.id,
    required this.postId,
    required this.userId,
    required this.emoji,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'postId': postId,
      'userId': userId,
      'emoji': emoji,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory Reaction.fromMap(Map<String, dynamic> map) {
    return Reaction(
      id: map['id'],
      postId: map['postId'],
      userId: map['userId'],
      emoji: map['emoji'],
      timestamp: DateTime.parse(map['timestamp']),
    );
  }
}