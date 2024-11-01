import 'package:back_in_249/pages/post_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:provider/provider.dart';

import 'package:back_in_249/widgets/loading.dart';
import '../pages/profile.dart';
import '../providers/theme_provider.dart';
import '../providers/user_provider.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  bool isShowUsers = false;
  bool isLoading = true;
  bool isFollowing = false;

  FocusNode focusController = FocusNode();

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final userProvider = Provider.of<UserProvider>(context);
    String currentUserId = userProvider
        .userModel!.id; // Assuming you have a current user in your provider
    final themeProvider = Provider.of<ThemeProvider>(context);

    final theme = Theme.of(context);
    String capitalizeName(String name) {
      return name.split(' ').map((word) {
        return word.isEmpty
            ? ''
            : word[0].toUpperCase() + word.substring(1).toLowerCase();
      }).join(' ');
    }

    return Scaffold(
      backgroundColor: themeProvider.isDarkMode
          ? theme.appBarTheme.backgroundColor
          : Colors.white,
      appBar: AppBar(
        backgroundColor: theme.appBarTheme.backgroundColor,
        title: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Form(
            child: TextFormField(
              focusNode: focusController,
              onTapOutside: (event) => focusController.unfocus(),
              decoration: InputDecoration(
                hintText: localizations!.searchForUsers,
                filled: true,
                fillColor: theme.inputDecorationTheme.fillColor,
                border: OutlineInputBorder(
                  borderSide: BorderSide(color: theme.primaryColor),
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              onChanged: (text) {
                if (text.isEmpty) {
                  userProvider.searchResults
                      .clear(); // Clear search results when text is empty
                  if (!mounted) return;
                  setState(() {
                    isShowUsers = false; // Show posts when the text is empty
                  });
                } else {
                  userProvider.searchUsers(text);
                  if (!mounted) return;
                  setState(() {
                    isShowUsers =
                        true; // Show user search results when there is input
                  });
                }
              },
            ),
          ),
        ),
      ),
      body: isShowUsers
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    const SizedBox(height: 16),
                    Expanded(
                      child: ListView.builder(
                        itemCount: userProvider.searchResults.length,
                        itemBuilder: (context, index) {
                          final user = userProvider.searchResults[index];
                          return ListTile(
                            title: Text(
                              capitalizeName(user.name),
                              style: theme.textTheme.bodyLarge?.copyWith(
                                  fontSize: 16, fontWeight: FontWeight.w600),
                            ),
                            subtitle: Text(
                              "@${user.handler}",
                              style: theme.textTheme.bodyMedium?.copyWith(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.white70),
                            ),
                            leading: CircleAvatar(
                              backgroundColor: themeProvider.isDarkMode
                                  ? Colors.white38
                                  : theme.appBarTheme.backgroundColor,
                              backgroundImage: user.profilePicUrl.isNotEmpty
                                  ? CachedNetworkImageProvider(
                                      user.profilePicUrl)
                                  : null,
                              child: user.profilePicUrl.isEmpty
                                  ? Text(
                                      user.name.isNotEmpty
                                          ? user.name
                                              .substring(0, 1)
                                              .toUpperCase()
                                          : "?",
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    )
                                  : null,
                            ),
                            onTap: () {
                              // Navigate to profile page
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) => ProfilePage(
                                    userId: user.id,
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            )
          : FutureBuilder<QuerySnapshot>(
              future: FirebaseFirestore.instance.collection('posts').get(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: LoadingIndicator());
                }

                if (snapshot.hasError) {
                  return Center(
                      child: Text("${localizations.error}: ${snapshot.error}"));
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return Center(child: Text(localizations.postNotFound));
                }

                final posts = snapshot.data!.docs;

                return Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: MasonryGridView.builder(
                    crossAxisSpacing: 4,
                    mainAxisSpacing: 4,
                    gridDelegate:
                        const SliverSimpleGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                    ),
                    itemCount: posts.length,
                    itemBuilder: (context, index) {
                      final DocumentSnapshot postSnapshot = posts[index];
                      final data = postSnapshot.data() as Map<String, dynamic>;

                      final userId = data[
                          'userId']; // Assuming you store userId in the post

                      // Fetch user details for privacy check (consider caching this for performance)
                      return FutureBuilder<DocumentSnapshot>(
                        future: FirebaseFirestore.instance
                            .collection('users')
                            .doc(userId)
                            .get(),
                        builder: (context, userSnapshot) {
                          if (userSnapshot.hasError || !userSnapshot.hasData) {
                            return const SizedBox(); // Handle error or no user data gracefully
                          }
                          final userData =
                              userSnapshot.data!.data() as Map<String, dynamic>;
                          final bool isPrivate = userData['isPrivate'] ?? true;
                          userProvider
                              .isFollowing(currentUserId, userId)
                              .then((following) {
                            isFollowing = following;
                          }); // Check follow status

                          // Determine if we should show the post based on privacy settings
                          if (isPrivate && !isFollowing) {
                            return const SizedBox(); // Invisible if private and not following
                          }

                          // Extracting the first image for display
                          final List<dynamic>? images =
                              data['image'] as List<dynamic>?;
                          final String? imageUrl =
                              (images != null && images.isNotEmpty)
                                  ? images[0] as String
                                  : null;

                          if (imageUrl == null) {
                            return const SizedBox(); // Placeholder if image is null
                          }

                          return InkWell(
                            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (ctx) => PostScreen(
                              postId: postSnapshot.id,
                              userId: userId,
                            ),)),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8.0),
                              child: CachedNetworkImage(
                                imageUrl: imageUrl,
                                placeholder: (context, url) => Container(
                                  color: theme.primaryColor,
                                  width: CachedNetworkImage(imageUrl: imageUrl)
                                      .width,
                                  height: CachedNetworkImage(imageUrl: imageUrl)
                                      .height,
                                ),
                                fit: BoxFit.cover,
                                errorWidget: (context, url, error) =>
                                    const Icon(Icons.error),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                );
              },
            ),
    );
  }
}
