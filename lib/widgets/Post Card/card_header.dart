import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../pages/profile.dart';

FutureBuilder<DocumentSnapshot<Map<String, dynamic>>> cardHeader(
    FirebaseFirestore fireStore, String postUid) {
  return FutureBuilder(
      future: fireStore.collection('users').doc(postUid).get(),
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          var userData = snapshot.data!.data() as Map<String, dynamic>;
          final userId = userData['id'];
          final userName = userData['name'];
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context)
                  .scaffoldBackgroundColor, // Card color from the theme
              borderRadius:
                  BorderRadius.circular(15), // Consistent with your theme
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1), // Subtle shadow
                  blurRadius: 10,
                  spreadRadius: 2,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                InkWell(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => ProfilePage(userId: userId),
                    ),
                  ),
                  child: CircleAvatar(
                    radius: 25,
                    backgroundColor: const Color(0xFF31C48D),
                    backgroundImage: userData['profilePicUrl'] == ''
                        ? null
                        : CachedNetworkImageProvider(
                            userData['profilePicUrl'],
                          ),
                    child: userData['profilePicUrl'] == ''
                        ? Text(
                            userName.substring(0, 1).toUpperCase(),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color:
                                  Colors.white, // White text color for initials
                            ),
                          )
                        : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          userName,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            // color: Theme.of(context).textTheme.bodyLarge!.color, // Body text color from the theme
                          ),
                        ),
                        const SizedBox(height: 4),
                        // Optional: Bio text
                        Text(
                          userData['bio'] ?? 'No bio available',
                          style: TextStyle(
                            fontSize: 12,
                            color: Theme.of(context)
                                .dividerColor, // Using divider color for bio
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                postUid == FirebaseAuth.instance.currentUser?.uid
                    ? IconButton(
                        onPressed: () {
                          showDialog(
                              context: context,
                              builder: (context) => Dialog(
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    elevation: 0,
                                    child: ListView(
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 16),
                                      shrinkWrap: true,
                                      children: ["Delete", "Edit"]
                                          .map((e) => InkWell(
                                                onTap: () async {
                                                  // Handle actions
                                                },
                                                child: Container(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                      vertical: 12,
                                                      horizontal: 16),
                                                  child: Center(child: Text(e)),
                                                ),
                                              ))
                                          .toList(),
                                    ),
                                  ));
                        },
                        icon: const Icon(Icons.more_vert,
                            color: Color(
                                0xFF31C48D)), // Match icon color with theme
                      )
                    : const SizedBox(),
              ],
            ),
          );
        }
        return const SizedBox(); // Default return in case of loading
      });
}
