import 'package:cloud_firestore/cloud_firestore.dart';

class PostModel {
  final String id; // Nullable to handle auto-generated IDs
  final String userId;
  final Timestamp timestamp;
  final List<String> image;
  final String location;
  final String caption;
  final Map<String, dynamic> emojis;
  int totalReactions;

  PostModel({
    required this.id, // ID will be auto-generated for Firestore
    required this.userId,
    required this.timestamp,
    required this.image,
    required this.location,
    required this.caption,
    required this.emojis,
    required this.totalReactions,
  });

  factory PostModel.fromFirestore(DocumentSnapshot doc) {
    var data = doc.data() as Map<String, dynamic>;
    return PostModel(
      id: doc.id,
      userId: data['userId'],
      timestamp: data['timestamp'],
      image: List<String>.from(data['image'] ?? []),
      location: data['location'],
      caption: data['caption'],
      emojis: Map.from(data['emojis']),
      totalReactions: data['totalReactions'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'timestamp': timestamp,
      'image': image,
      'location': location,
      'caption': caption,
      'emojis': emojis,
      'totalReactions': totalReactions,
    };
  }

  PostModel copyWith({id}) {
    return PostModel(
      id: id,
      userId: userId,
      timestamp: timestamp,
      image: image,
      location: location,
      caption: caption,
      emojis: emojis,
      totalReactions: totalReactions,
    );
  }
}
