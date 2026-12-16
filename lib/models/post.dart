import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hive/hive.dart';

part 'post.g.dart';

@HiveType(typeId: 1)
class PostModel {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String userId;

  @HiveField(2)
  final DateTime timestamp;

  @HiveField(3)
  final List<String> image;

  @HiveField(4)
  final String location;

  @HiveField(5)
  final String caption;

  @HiveField(6)
  final Map<String, dynamic> emojis;

  @HiveField(7)
  final int totalReactions;

  // New fields
  @HiveField(8)
  final String name;

  @HiveField(9)
  final String handler;

  @HiveField(10)
  final String profilePicUrl;

  // Added bio field
  @HiveField(11)
  final String bio;

  /// Optional map pin (set when the author drops a pin in Add Post). Older
  /// posts have none and simply don't appear on the map.
  @HiveField(12)
  final double? latitude;

  @HiveField(13)
  final double? longitude;

  /// When the photo was actually taken (from its EXIF data, editable by the
  /// author). `timestamp` stays the upload time, which orders the feed.
  @HiveField(14)
  final DateTime? takenAt;

  /// The date to show on the post: when the memory happened, if known.
  DateTime get displayDate => takenAt ?? timestamp;

  bool get hasCoordinates => latitude != null && longitude != null;

  PostModel({
    required this.id,
    required this.userId,
    required this.timestamp,
    required this.image,
    required this.location,
    required this.caption,
    required this.emojis,
    required this.totalReactions,
    required this.name,
    required this.handler,
    required this.profilePicUrl,
    required this.bio,
    this.latitude,
    this.longitude,
    this.takenAt,
  });

  /// Builds a post from a Firestore document, always trusting the document id
  /// over any `id` field stored inside the data. Older posts were written with
  /// a client-side UUID in `id` that differed from the real document id, which
  /// broke delete (it targeted a non-existent doc) and produced duplicates.
  factory PostModel.fromDoc(String docId, Map<String, dynamic> data) =>
      PostModel.fromMap({...data, 'id': docId});

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'timestamp': timestamp,
      'image': image,
      'location': location,
      'caption': caption,
      'emojis': emojis,
      'totalReactions': totalReactions,
      'name': name,
      'handler': handler,
      'profilePicUrl': profilePicUrl,
      'bio': bio,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (takenAt != null) 'takenAt': takenAt,
    };
  }

  factory PostModel.fromMap(Map<String, dynamic> map) {
    return PostModel(
      id: map['id'] ?? map['postId'],
      userId: map['userId'],
      timestamp: map['timestamp'] is DateTime
          ? map['timestamp']
          : (map['timestamp'] as Timestamp).toDate(),
      image: List<String>.from(map['image']),
      location: map['location'],
      caption: map['caption'],
      emojis: Map<String, dynamic>.from(map['emojis'] ?? {}),
      totalReactions: map['totalReactions'],
      name: map['name'] ?? '',
      handler: map['handler'] ?? '',
      profilePicUrl: map['profilePicUrl'] ?? '',
      bio: map['bio'] ?? '',
      latitude: (map['latitude'] as num?)?.toDouble(),
      longitude: (map['longitude'] as num?)?.toDouble(),
      takenAt: map['takenAt'] is DateTime
          ? map['takenAt']
          : (map['takenAt'] as Timestamp?)?.toDate(),
    );
  }

  // CopyWith method for easier updates
  PostModel copyWith({
    String? id,
    String? userId,
    DateTime? timestamp,
    List<String>? image,
    String? location,
    String? caption,
    Map<String, dynamic>? emojis,
    int? totalReactions,
    String? name,
    String? handler,
    String? profilePicUrl,
    String? bio,
    double? latitude,
    double? longitude,
    DateTime? takenAt,
  }) {
    return PostModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      timestamp: timestamp ?? this.timestamp,
      image: image ?? this.image,
      location: location ?? this.location,
      caption: caption ?? this.caption,
      emojis: emojis ?? this.emojis,
      totalReactions: totalReactions ?? this.totalReactions,
      name: name ?? this.name,
      handler: handler ?? this.handler,
      profilePicUrl: profilePicUrl ?? this.profilePicUrl,
      bio: bio ?? this.bio,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      takenAt: takenAt ?? this.takenAt,
    );
  }
}
