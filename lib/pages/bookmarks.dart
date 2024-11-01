import 'package:cached_network_image/cached_network_image.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import '../helpers/firestore_service.dart';
import '../providers/post_provider.dart';
import '../providers/theme_provider.dart';

class Bookmarks extends StatelessWidget {
  final String userId;

  const Bookmarks({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    final FirestoreService firestoreService = FirestoreService();
    final postProvider = Provider.of<PostProvider>(context);
    final localizations = AppLocalizations.of(context);
    final themeProvider = Provider.of<ThemeProvider>(context);
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: themeProvider.isDarkMode
          ? theme.appBarTheme.backgroundColor
          : theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(localizations!.bookmarks),
        centerTitle: true,
      ),
      body: FutureBuilder<List<String>>(
        future: firestoreService.getUserBookmarkedPosts(userId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(
                child: Text(
              "${localizations.error}: ${snapshot.error}",
              style: TextStyle(
                  color: themeProvider.isDarkMode
                      ? Colors.white
                      : theme.primaryColor),
            ));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
                child: Text(
              AppLocalizations.of(context)!.noBookmarks,
              style: TextStyle(
                  color: themeProvider.isDarkMode
                      ? Colors.white
                      : theme.primaryColor),
            ));
          }

          final bookmarkedPostIds = snapshot.data!;

          return ListView.builder(
            itemCount: bookmarkedPostIds.length,
            itemBuilder: (context, index) {
              final postId = bookmarkedPostIds[index];

              return FutureBuilder<DocumentSnapshot>(
                future: firestoreService.getPostById(postId),
                builder: (context, postSnapshot) {
                  if (postSnapshot.connectionState == ConnectionState.waiting) {
                    return ListTile(
                        title: Text(
                      AppLocalizations.of(context)!.loading,
                      style: TextStyle(
                          color: themeProvider.isDarkMode
                              ? Colors.white
                              : theme.primaryColor),
                    ));
                  } else if (postSnapshot.hasError) {
                    return ListTile(
                        title: Text(
                      AppLocalizations.of(context)!.errorLoadingPost,
                      style: TextStyle(
                          color: themeProvider.isDarkMode
                              ? Colors.white
                              : theme.primaryColor),
                    ));
                  } else if (!postSnapshot.hasData) {
                    return ListTile(
                        title: Text(
                      AppLocalizations.of(context)!.postNotFound,
                      style: TextStyle(
                          color: themeProvider.isDarkMode
                              ? Colors.white
                              : theme.primaryColor),
                    ));
                  }

                  final postData =
                      postSnapshot.data!.data() as Map<String, dynamic>;
                  return ListTile(
                    title: Text(
                      postData['caption'] ?? localizations.noCaption,
                      style: TextStyle(
                          color: theme.textTheme.bodyLarge!.color,
                          fontSize: 16,
                          fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      postData['location'] ?? localizations.noLocation,
                      style: TextStyle(
                          color: theme.textTheme.bodyLarge!.color,
                          fontSize: 16,
                          fontWeight: FontWeight.w600),
                    ),
                    trailing: IconButton(
                      onPressed: () async {
                        await postProvider.bookmarkPost(
                            FirebaseAuth.instance.currentUser!.uid,
                            postData['post.id']);
                      },
                      icon: Icon(Icons.bookmark,
                          color: themeProvider.isDarkMode
                              ? theme.textTheme.bodyLarge!.color
                              : theme.primaryColor),
                    ), // Heart emoji for liked indication
                    leading: CircleAvatar(
                      radius: 35,
                      backgroundImage: CachedNetworkImageProvider(
                        postData['image'][0],
                      ),
                    ),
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
