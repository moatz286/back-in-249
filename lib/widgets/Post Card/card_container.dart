import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:zoom_pinch_overlay/zoom_pinch_overlay.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../providers/theme_provider.dart';
import '../../providers/emoji_provider.dart';
import '../../providers/post_provider.dart';
import '../../models/post.dart';
import 'card_header.dart';
import 'card_image.dart';
import 'reaction_section.dart';
import 'details_section.dart';

class CardContainer extends StatefulWidget {
  final PostModel post;
  // final UserProvider userProvider;
  final FirebaseFirestore firestore;
  final double width;
  final double height;
  // final String name;

  const CardContainer({
    super.key,
    required this.post,
    // required this.userProvider,
    required this.firestore,
    required this.width,
    required this.height,
    // required this.name,
  });

  @override
  State<CardContainer> createState() => _CardContainerState();
}

class _CardContainerState extends State<CardContainer> {
  bool isAnimating = false;
  bool _isBookmarked = false;
  String selectedEmoji = '';
  int localTotalReactions = 0;
  String userName = '';
  String userBio = '';
  String userProfilePicUrl = '';
  String currentUserId = FirebaseAuth.instance.currentUser!.uid;

  @override
  void initState() {
    super.initState();
    localTotalReactions = widget.post.totalReactions;
    _fetchReactions();
    _fetchUserData();
    _checkIfBookmarked();
  }

  Future<void> _fetchUserData() async {
    try {
      DocumentSnapshot userDoc = await widget.firestore
          .collection('users')
          .doc(widget.post.userId)
          .get();
      if (userDoc.exists) {
        var userData = userDoc.data() as Map<String, dynamic>;
        if (!mounted) return;
        setState(() {
          userName = userData['name'] ?? '';
          userBio = userData['bio'] ??
              AppLocalizations.of(context)!
                  .label_no_bio; // Use localized no bio          userProfilePicUrl = userData['profilePicUrl'] ?? '';
        });
      }
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error fetching user data: $error")));
    }
  }

  Future<void> _fetchReactions() async {
    try {
      final userId = FirebaseAuth.instance.currentUser!.uid;
      final emojisProvider =
          Provider.of<EmojisProvider>(context, listen: false);

      // Await the Future to get the actual emoji
      String? currentEmoji = await emojisProvider.getCurrentUserEmojiForPost(
          widget.post.id, userId);

      if (currentEmoji != null && mounted) {
        setState(() {
          selectedEmoji = currentEmoji; // Update selectedEmoji
        });
      }
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error fetching user reactions: $error")));
    }
  }

  Future<void> _checkIfBookmarked() async {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) return;

    DocumentReference userRef =
        FirebaseFirestore.instance.collection('users').doc(userId);
    DocumentSnapshot userSnapshot = await userRef.get();
    final data = userSnapshot.data() as Map<String, dynamic>?;

    // Check if the post is already bookmarked
    final List bookmarks = data?['bookmarks'] ?? [];
    if (!mounted) return;
    setState(() {
      _isBookmarked = bookmarks.contains(widget.post.id);
    });
  }

  void updateTotalReactions(bool isAdding) {
    if (mounted) {
      setState(() {
        localTotalReactions += isAdding ? 1 : -1;
      });
    }
  }

//   void _sharePost() {
//   final String postContent = widget.post.caption; // The content you want to share
//   final String postId = widget.post.id as String; // You might want to share the link to the post

//   // If your app supports web links, build the shareable link
//   final String shareLink = "https://yourapp.com/posts/$postId"; // Update with your actual link

//   Share.share("$postContent\n\nCheck out this post: $shareLink");
// }

  @override
  Widget build(BuildContext context) {
    final postProvider = Provider.of<PostProvider>(context);
    final themeProvider = Provider.of<ThemeProvider>(context);
    final theme = Theme.of(context);
    final postId = widget.post.id;
    return Container(
      color: themeProvider.isDarkMode
          ? theme.appBarTheme.backgroundColor
          : theme.cardColor,
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 1),
      child: Column(
        children: [
          _buildCardHeader(),
          const SizedBox(
            height: 8,
          ),
          _buildCardImage(context),
          _buildReactionButtons(postProvider),
          DetailsSection(
            name: userName,
            postId: postId,
            date: widget.post.timestamp.toDate(),
            caption: widget.post.caption,
            totalReactions: localTotalReactions,
          ),
          const SizedBox(
            height: 40,
          ),
        ],
      ),
    );
  }

  Widget _buildCardHeader() {
    return CardHeader(
      post: widget.post,
      userName: userName,
      profilePicUrl: userProfilePicUrl,
      bio: userBio,
    );
  }

  Widget _buildCardImage(BuildContext context) {
    final emojisProvider = Provider.of<EmojisProvider>(context);

    final postId = widget.post.id;
    final postCreatorId = widget.post.userId;

    return GestureDetector(
      onDoubleTap: () async {
        if (!mounted) return;
        setState(() {
          isAnimating = true;
        });
        String? currentEmoji = await emojisProvider.getCurrentUserEmojiForPost(
            postId,
            currentUserId); // Assuming this method retrieves the user's current emoji for the post

        updateSelectedEmoji(selectedEmoji == currentEmoji ? '' : selectedEmoji);
        if (currentEmoji == selectedEmoji) {
          // User is removing the emoji
          await emojisProvider.toggleReaction(
              postId, postCreatorId, currentUserId, selectedEmoji);
          updateTotalReactions(false); // Decrease count
          await emojisProvider.getCurrentUserEmojiForPost(
              postId, currentUserId);
        } else {
          // User is adding a new emoji
          await emojisProvider.toggleReaction(
              postId, postCreatorId, currentUserId, selectedEmoji);
          updateTotalReactions(true); // Increase count
        }
      },
      child: ZoomOverlay(
        // Your ZoomOverlay configuration
        child:
            cardImage(context, widget.width, widget.height, widget.post.image),
      ),
    );
  }

  Widget _buildReactionButtons(PostProvider postProvider) {
    final theme = Theme.of(context);
    final iconColor =
        theme.textTheme.bodyLarge!.color; // Get icon color from theme
    // var theme;
    const iconSize = 30.0; // Set default icon size
    return Row(
      children: [
        IconButton(
          onPressed: () {
            showModalBottomSheet(
                context: context,
                builder: (ctx) => ReactionSection(
                      postId: widget.post.id,
                      creatorId: widget.post.userId,
                      userId: currentUserId,
                      onEmojiSelected: updateSelectedEmoji,
                      updateTotalReactions: updateTotalReactions,
                    ));
          },
          icon: selectedEmoji.isEmpty // Check if no emoji is selected
              ? Icon(Icons.favorite_border_outlined,
                  color: iconColor, size: iconSize) // Default heart icon
              : Text(selectedEmoji,
                  style: const TextStyle(
                    fontSize: iconSize,
                  )), // User's selected emoji
        ),
        IconButton(
            onPressed: () {
              // _sharePost();
            },
            icon: Icon(Icons.share_outlined, color: iconColor, size: iconSize)),
        const Spacer(),
        IconButton(
          onPressed: () async {
            if (!mounted) return;
            setState(() {
              _isBookmarked =
                  !_isBookmarked; // Toggle the current bookmark state
            });

            // Then, perform the bookmark operation
            await postProvider.bookmarkPost(
                FirebaseAuth.instance.currentUser!.uid, widget.post.id);

            // Show a snackbar with feedback
            if (!mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              backgroundColor: theme.cardColor,
              content: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(_isBookmarked
                      ? AppLocalizations.of(context)!.label_added_to_bookmarks
                      : AppLocalizations.of(context)!
                          .label_removed_from_bookmarks),
                ],
              ),
            ));
          },
          icon: Icon(
            _isBookmarked ? Icons.bookmark : Icons.bookmark_border,
            color: iconColor,
            size: 30,
          ),
        ),
      ],
    );
  }

  void updateSelectedEmoji(String emoji) {
    if (!mounted) return;
    setState(() {
      selectedEmoji = emoji; // This reacts instantly to changes
    });
  }
}
