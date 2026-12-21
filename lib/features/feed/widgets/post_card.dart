import 'package:back_in_249/core/localization/app_localizations.dart';
import 'package:back_in_249/features/profile/providers/bookmark_provider.dart';
import 'package:back_in_249/features/feed/services/deep_link_service.dart';
import 'package:flutter/material.dart';
import 'package:back_in_249/features/feed/widgets/reactors_sheet.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:back_in_249/features/reactions/providers/emoji_provider.dart';
import 'package:back_in_249/features/reactions/reaction_math.dart';
import 'package:back_in_249/core/theme/theme_provider.dart';
// import '../../providers/emoji_provider.dart';
import 'package:back_in_249/features/feed/providers/post_provider.dart';
import 'package:back_in_249/models/post.dart';
import 'package:back_in_249/features/feed/widgets/card_header.dart';
import 'package:back_in_249/features/feed/widgets/card_image.dart';
import 'package:back_in_249/features/feed/widgets/reaction_section.dart';
import 'package:back_in_249/features/feed/widgets/details_section.dart';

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

  /// The post as this card shows it. Starts as [PostCard.post] and is updated
  /// optimistically when the user reacts, then with the server's answer.
  late PostModel _post;

  /// The current user's reaction on this post ('' if none), derived from
  /// [_post] -- no Firestore read. (Each card used to fetch its whole post
  /// document just to find this, again on every theme/locale/keyboard change.)
  String selectedEmoji = '';

  // Resolved lazily rather than in a field initializer, so this widget
  // doesn't require a signed-in Firebase user just to be constructed
  // (e.g. in tests), and doesn't crash if auth races to null.
  String get currentUserId => FirebaseAuth.instance.currentUser?.uid ?? '';

  @override
  void initState() {
    super.initState();
    _syncFromWidget();
    // Once, after the first frame (provider state can't change mid-build).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _checkIfBookmarked();
    });
  }

  @override
  void didUpdateWidget(PostCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    // A newer copy of the post arrived (feed refetch, reaction applied, ...).
    if (!identical(oldWidget.post, widget.post)) _syncFromWidget();
  }

  void _syncFromWidget() {
    _post = widget.post;
    selectedEmoji = userEmojiIn(_post.emojis, currentUserId);
  }

  Future<void> _checkIfBookmarked() async {
    final bookmarkNotifier =
        ref.read(bookmarkProvider(widget.post.id).notifier);
    await bookmarkNotifier.checkIfBookmarked();
  }

  /// Handles a tap on [emoji] in the reaction sheet: updates the card
  /// immediately, saves in the background, and reverts with a message if the
  /// save fails (it used to stay on screen even though nothing was stored).
  Future<void> _react(String emoji) async {
    final userId = currentUserId;
    if (userId.isEmpty) return;

    final before = _post;
    final previousSelected = selectedEmoji;
    final optimistic = toggleReactionIn(before.emojis, userId, emoji);
    setState(() {
      _post = before.copyWith(
          emojis: optimistic.emojis, totalReactions: optimistic.total);
      selectedEmoji = optimistic.userEmoji;
    });

    // Everything needing `ref`/`context` is grabbed before the first await.
    final messenger = ScaffoldMessenger.of(context);
    final emojisNotifier = ref.read(emojisProvider.notifier);
    final postNotifier = ref.read(postProvider.notifier);
    try {
      final result = await emojisNotifier.toggleReaction(
        postId: before.id,
        postCreatorId: before.userId,
        userId: userId,
        emoji: emoji,
        currentEmojis: before.emojis,
      );
      // Keep the feed list and local cache in step -- no feed refetch needed.
      postNotifier.applyReaction(before.id, result.emojis, result.total);
      if (!mounted) return;
      setState(() {
        _post = _post.copyWith(emojis: result.emojis, totalReactions: result.total);
        selectedEmoji = result.userEmoji;
      });
    } catch (error) {
      debugPrint('Error updating reaction: $error');
      if (mounted) {
        setState(() {
          _post = before;
          selectedEmoji = previousSelected;
        });
      }
      messenger.showSnackBar(SnackBar(
        content: Text(error is StateError
            ? error.message
            : 'Failed to update reaction'),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final bookmarkProviderNotifier = ref.read(postProvider.notifier);
    final themeState = ref.watch(themeProvider);
    final theme = Theme.of(context);

    final isDark = themeState.isDarkMode;

    // One rounded card per post; header, image and details sit flat inside it.
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
      padding: const EdgeInsets.only(top: 4, bottom: 6),
      decoration: BoxDecoration(
        color: isDark ? theme.appBarTheme.backgroundColor : Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.08),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildCardHeader(),
          const SizedBox(height: 4),
          _buildCardImage(context),
          _buildReactionButtons(bookmarkProviderNotifier),
          DetailsSection(post: _post),
        ],
      ),
    );
  }

  Widget _buildCardHeader() {
    final postData = _post;
    return CardHeader(
      post: postData,
      onEdited: (edited) => setState(() => _post =
          _post.copyWith(caption: edited.caption, location: edited.location)),
      userName: postData.name,
      profilePicUrl: postData.profilePicUrl,
      bio: postData.bio,
    );
  }

  Widget _buildCardImage(BuildContext context) =>
      PostImages(
        // Double tap adds a heart (never removes one, like other apps).
        onDoubleTap: () {
          if (selectedEmoji != '❤️') _react('❤️');
        },
        images: _post.image,
        location: _post.location,
        description: _post.caption.isNotEmpty
            ? _post.caption
            : AppLocalizations.of(context)!.a11yPostPhoto(_post.name),
      );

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
              tooltip: AppLocalizations.of(context)!.a11yReact,
              onPressed: () {
                showModalBottomSheet(
                    context: context,
                    builder: (ctx) => ReactionSection(
                          emojis: _post.emojis,
                          selectedEmoji: selectedEmoji,
                          onEmojiTap: _react,
                          onShowReactors: _post.userId == currentUserId
                              ? () {
                                  Navigator.of(ctx).pop();
                                  showReactorsSheet(context, _post.emojis);
                                }
                              : null,
                        ));
              },
              icon: selectedEmoji.isEmpty
                  ? Icon(Icons.favorite_border_outlined,
                      color: iconColor, size: iconSize)
                  // Emoji glyphs render visually larger than a line icon at
                  // the same fontSize -- using iconSize (30) here made the
                  // selected reaction look oversized next to the share/
                  // bookmark icons beside it.
                  : Text(selectedEmoji, style: const TextStyle(fontSize: 22)),
            ),
            IconButton(
              tooltip: AppLocalizations.of(context)!.a11yShare,
              onPressed: () {
                // Share functionality
                FirebaseHostingLinkService.sharePost(widget.post, context);
              },
              icon:
                  Icon(Icons.adaptive.share, color: iconColor, size: iconSize),
            ),
            const Spacer(),
            IconButton(
              tooltip: AppLocalizations.of(context)!.a11yBookmark,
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
}
