import 'package:hive/hive.dart';

part 'bookmark.g.dart';

@HiveType(typeId: 0)
class BookmarkModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String userId;

  @HiveField(2)
  final DateTime timestamp;

  BookmarkModel({
    required this.id,
    required this.userId,
    required this.timestamp,
  });

  factory BookmarkModel.fromJson(Map<String, dynamic> data) {
    return BookmarkModel(
      id: data['id'],
      userId: data['userId'],
      timestamp: DateTime.parse(data['timestamp']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  BookmarkModel copyWith({
    String? id,
    String? userId,
    DateTime? timestamp,
  }) {
    return BookmarkModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      timestamp: timestamp ?? this.timestamp,
    );
  }
}
