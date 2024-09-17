import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../helpers/firestore_service.dart';

class LikesPage extends StatelessWidget {
  final String userId;

  const LikesPage({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    final FirestoreService firestoreService = FirestoreService();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Likes"),
      ),
      body: FutureBuilder<List<String>>(
        future: firestoreService.getUserLikedPosts(userId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("You have not liked any posts."));
          }

          final likedPostIds = snapshot.data!;

          return ListView.builder(
            itemCount: likedPostIds.length,
            itemBuilder: (context, index) {
              final postId = likedPostIds[index];

              return FutureBuilder<DocumentSnapshot>(
                future: firestoreService.getPostById(postId),
                builder: (context, postSnapshot) {
                  if (postSnapshot.connectionState == ConnectionState.waiting) {
                    return const ListTile(title: Text("Loading..."));
                  } else if (postSnapshot.hasError) {
                    return const ListTile(title: Text("Error loading post"));
                  } else if (!postSnapshot.hasData) {
                    return const ListTile(title: Text("Post not found"));
                  }

                  final postData = postSnapshot.data!.data() as Map<String, dynamic>;

                  return ListTile(
                    title: Text(postData['caption'] ?? 'No Title'),
                    subtitle: Text(postData['location'] ?? 'No Content'),
                    trailing: const Text("❤️"), // Heart emoji for liked indication
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}