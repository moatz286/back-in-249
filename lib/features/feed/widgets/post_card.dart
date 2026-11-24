import 'package:back_in_249/l10n/app_localizations.dart';
import 'package:back_in_249/providers/bookmark_provider.dart';
import 'package:back_in_249/services/deep_link_service.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/emoji_provider.dart';
import '../../providers/theme_provider.dart';
// import '../../providers/emoji_provider.dart';
import '../../providers/post_provider.dart';
import '../../models/post.dart';
import 'card_header.dart';
import 'card_image.dart';
import 'reaction_section.dart';
import 'details_section.dart';

class PostCard extends ConsumerStatefulWidget {
  final PostModel post;
  final double myHeight;
  final double myWidth;

  const PostCard({
    super.key,
    required this.post,
    required this.myHeight,
    required this.myWidth,
  });

  @override
  ConsumerState<PostCard> createState() => _PostCardState();
}

class _PostCardState extends ConsumerState<PostCard> {
  bool isAnimating = false;
  String selectedEmoji = '';
  int localTotalReactions = 0;
  String currentUserId = FirebaseAuth.instance.currentUser!.uid;

  @override
  void initState() {
    super.initState();
    localTotalReactions = widget.post.totalReactions;
    currentUserId = FirebaseAuth.instance.currentUser!.uid;
  }

  

  Future<void> _fetchReactions() async {
    try {
      if (!mounted) return;
      final emojisProviderNotifier = ref.read(emojisProvider.notifier);
      final userId = FirebaseAuth.instance.currentUser!.uid;
      selectedEmoji = (await emojisProviderNotifier.getCurrentUserEmojiForPost(
        widget.post.id,
        userId,
      )) ?? '';
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error fetching user reactions: $error")),
      );
    }
  }

  Future<void> _checkIfBookmarked() async {
    if (!mounted) return;
    final bookmarkNotifier =
        ref.read(bookmarkProvider(widget.post.id).notifier);
    await bookmarkNotifier.checkIfBookmarked();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _checkIfBookmarked();
    _fetchReactions();
  }

  @override
  Widget build(BuildContext context) {
    final bookmarkProviderNotifier = ref.read(postProvider.notifier);
    final themeState = ref.watch(themeProvider);
    final theme = Theme.of(context);

    return Container(
      color: themeState.isDarkMode
          ? theme.appBarTheme.backgroundColor
          : theme.cardColor,
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 1),
      child: Column(
        children: [
          _buildCardHeader(),
          const SizedBox(height: 8),
          _buildCardImage(context),
          _buildReactionButtons(bookmarkProviderNotifier),
          DetailsSection(
            post: widget.post
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildCardHeader() {
    final postData = widget.post;
    return CardHeader(
      post: postData,
      userName: postData.name,
      profilePicUrl: postData.profilePicUrl,
      bio: postData.bio,
    );
  }

  Widget _buildCardImage(BuildContext context) {

    // final isLandscape =
    //     MediaQuery.of(context).orientation == Orientation.landscape;

    return cardImage(
      context,
      widget.myWidth,
      widget.myHeight  ,
      widget.post.image,
      widget.post.location,
    );
  }

  Widget _buildReactionButtons(PostNotifier postProviderNotifier) {
    final theme = Theme.of(context);
    final iconColor = theme.textTheme.bodyLarge!.color;
    const iconSize = 30.0;

    return Consumer(
      builder: (context, ref, child) {
        final isBookmarked =
            ref.watch(bookmarkProvider(widget.post.id)).isBookmarked;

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
              icon: selectedEmoji.isEmpty
                  ? Icon(Icons.favorite_border_outlined,
                      color: iconColor, size: iconSize)
                  : Text(selectedEmoji,
                      style: const TextStyle(fontSize: iconSize)),
            ),
            IconButton(
              onPressed: () {
                // Share functionality
                FirebaseHostingLinkService.sharePost(widget.post, context);
              },
              icon:
                  Icon(Icons.share_outlined, color: iconColor, size: iconSize),
            ),
            const Spacer(),
            IconButton(
              onPressed: () async {
                if (!mounted) return;

                final bookmarkNotifier =
                    ref.read(bookmarkProvider(widget.post.id).notifier);
                await bookmarkNotifier.toggleBookmark(currentUserId);

                if (!context.mounted) return;

                final isBookmarked =
                    ref.read(bookmarkProvider(widget.post.id)).isBookmarked;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    backgroundColor: theme.cardColor,
                    content: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          isBookmarked
                              ? AppLocalizations.of(context)!
                                  .label_added_to_bookmarks
                              : AppLocalizations.of(context)!
                                  .label_removed_from_bookmarks,
                        ),
                      ],
                    ),
                  ),
                );
              },
              icon: Icon(
                isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                color: iconColor,
                size: 30,
              ),
            ),
          ],
        );
      },
    );
  }

  void updateTotalReactions(bool isAdding) {
    if (mounted) {
      setState(() {
        localTotalReactions += isAdding ? 1 : -1;
      });
    }
  }

  void updateSelectedEmoji(String emoji) {
    if (!mounted) return;
    setState(() {
      selectedEmoji = emoji;
    });
  }
}
