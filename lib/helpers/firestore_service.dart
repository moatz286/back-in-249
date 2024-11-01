import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Like a post with an emoji
  Future<void> reactToPost(String userId, String postId, String emoji) async {
    // Update the emojis map for the post with the user's emoji
    await _db.collection('posts').doc(postId).set({
      'emojis.$userId': emoji
    }, SetOptions(merge: true)); // Use merge to preserve existing data

    // If the selected emoji is a heart emoji, add it to the user's likes list
    if (emoji == "❤️") {
      // await _db.collection('users').doc(userId).set({'postId': postId});
      
    }
  }

  // Remove reaction from a post
  Future<void> removeReaction(String userId, String postId) async {
    // Remove the emoji reaction for the user from the post
    await _db.collection('posts').doc(postId).update({
      'emojis.$userId': FieldValue.delete()
    });

    // Remove from the user's likes list if it is removed
    var likesSnapshot = await _db.collection('users').doc(userId).collection('likes')
        .where('postId', isEqualTo: postId)
        .get();

    if (likesSnapshot.docs.isNotEmpty) {
      await likesSnapshot.docs.first.reference.delete();
    }
  }

  // Future<Map<String, dynamic>> getPostReactions(String postId) async {
  //   try {
  //     DocumentSnapshot doc = await _db.collection('posts').doc(postId).get();
  //     if (doc.exists) {
  //       final emojisData = doc.data() as Map<String, dynamic>;
  //       final emojis = emojisData['emojis'];
  //       return emojis; // Ensure you return the data as a Map
  //     } else {
  //       return {}; // Return an empty map if the document doesn't exist
  //     }
  //   } catch (e) {
  //     print("Error fetching reactions: $e");
  //     return {}; // Return empty on error
  //   }
  // }
  
Future<Map<String, String>> getPostReactions(String postId) async {
  DocumentSnapshot postSnapshot = await _db.collection('posts').doc(postId).get();
  
  // Safely cast the retrieved data to Map<String, dynamic>
  final data = postSnapshot.data();
  
  // Check if data is a Map
  if (data is Map<String, dynamic>) {
    // Check if 'emojis' is present and is a Map
    final emojisData = data['emojis'];
    if (emojisData is Map<String, dynamic>) {
      // Create a new Map<String, String> to hold the reactions
      Map<String, String> emojis = {};
      
      // Iterate through each key-value pair in the emojisData map
      emojisData.forEach((key, value) {
        // Only add to the new map if the value is a String
        if (value is String) {
          emojis[key] = value; // Store the value safely
        }
      });
      
      return emojis; // Return the safely constructed emojis map
    }
  }
  
  // Return an empty map if data is not valid
  return {};
}


  // Get bookmarked posts for a user
  Future<List<String>> getUserBookmarkedPosts(String userId) async {
  DocumentSnapshot bookmarkedPostsSnapshot = await _db.collection('users').doc(userId).get();

  Map<String, dynamic> bookmarked = bookmarkedPostsSnapshot.data() as Map<String, dynamic>;
  List<String> bookmarkedPosts = (bookmarked['bookmarks'] ?? []).cast<String>();

  return bookmarkedPosts;
}

  // Method to retrieve post data by ID
  Future<DocumentSnapshot> getPostById(String postId) async {
    return await _db.collection('posts').doc(postId).get();
  }
}