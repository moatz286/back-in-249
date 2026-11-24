import 'package:back_in_249/core/localization/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:back_in_249/features/reactions/providers/emoji_provider.dart';
import 'package:back_in_249/features/feed/providers/post_provider.dart';

class ReactionSection extends ConsumerStatefulWidget {
  final String postId;
  final String userId;
  final String creatorId;
  final Function(String) onEmojiSelected;
  final Function(bool) updateTotalReactions;

  const ReactionSection({
    super.key,
    required this.postId,
    required this.creatorId,
    required this.userId,
    required this.onEmojiSelected,
    required this.updateTotalReactions,
  });

  @override
  ConsumerState<ReactionSection> createState() => _ReactionSectionState();
}

class _ReactionSectionState extends ConsumerState<ReactionSection> {
  bool isAnimating = false;
  String selectedEmoji = '';
  int localTotalReactions = 0;
  bool _isProcessing = false;
  // Chosen from older Unicode emoji versions (6.0-9.0) for broad device
  // support. 🫂 (Unicode 13.0) and 🥹 (Unicode 14.0) previously used here
  // rendered as blank boxes on older Android versions (confirmed on an
  // API 29 device) since the glyphs simply don't exist in those OS builds'
  // emoji fonts -- no font fallback trick can render a glyph that isn't
  // present anywhere on the device.
  final List<String> _emojiList = [
    "❤️", "👍", "😂", "😢", "🤗", "😔", "😭", "🥺", "💔"
  ];
  bool _hasFetchedReactions = false;
  Map<String, int> _emojiCounts = {};

  @override
  void initState() {
    super.initState();
    
    _loadUserReaction();
  }

  Future<void> _loadUserReaction() async {
    try {
      if (!mounted) return;
      
      setState(() => _isProcessing = true);
      
      final emojisProviderNotifier = ref.read(emojisProvider.notifier);
      final userId = widget.userId;

      // Get the user's reaction for this post
      final userEmoji = await emojisProviderNotifier.getCurrentUserEmojiForPost(
         widget.postId,
        userId,
      );
      
      if (mounted) {
        setState(() {
          selectedEmoji = userEmoji ?? '';
          _isProcessing = false;
        });
      }
    } catch (error) {
      if (!mounted) return;
      setState(() => _isProcessing = false);
    }
  }

  /// Applies the emoji change to local state (selection + counts) right
  /// away and dismisses the sheet immediately -- the actual Firestore
  /// transaction runs in the background afterwards. `messenger` is
  /// captured before the pop, since `context` here belongs to the sheet
  /// route and is gone once it's closed; a `ScaffoldMessengerState`
  /// captured beforehand stays valid for showing a revert error later.
  Future<void> _handleEmojiSelection(String emoji) async {
    if (_isProcessing || !mounted) return;

    final isSameEmoji = selectedEmoji == emoji;
    final newEmoji = isSameEmoji ? '' : emoji;
    final previousEmoji = selectedEmoji;
    final messenger = ScaffoldMessenger.of(context);
    // Captured while still mounted: this widget is disposed once the sheet
    // finishes closing, well before the awaited calls below resolve, and
    // `ref.read(...)` throws once that happens -- but calling a method on
    // an already-obtained notifier instance afterwards is safe.
    final emojisNotifier = ref.read(emojisProvider.notifier);
    final postNotifier = ref.read(postProvider.notifier);

    setState(() {
      _isProcessing = true;
      selectedEmoji = newEmoji;
      if (isSameEmoji) {
        // Removing reaction
        _emojiCounts[emoji] = (_emojiCounts[emoji] ?? 1) - 1;
        if (_emojiCounts[emoji] == 0) _emojiCounts.remove(emoji);
      } else {
        // Adding or changing reaction
        _emojiCounts[previousEmoji] = (_emojiCounts[previousEmoji] ?? 1) - 1;
        if (_emojiCounts[previousEmoji] == 0) _emojiCounts.remove(previousEmoji);
        _emojiCounts[emoji] = (_emojiCounts[emoji] ?? 0) + 1;
        // Total reactions count doesn't change when switching emojis
      }
    });
    widget.onEmojiSelected(newEmoji);
    if (isSameEmoji) widget.updateTotalReactions(false);

    Navigator.of(context).pop();

    try {
      await emojisNotifier.toggleReaction(
        widget.postId,
        widget.creatorId,
        widget.userId,
        emoji,
      );
      await postNotifier.fetchPosts();
    } catch (error) {
      debugPrint('Error handling emoji selection: $error');
      // The sheet is already gone -- revert the optimistic update on the
      // post card itself and let the user know it didn't actually save.
      widget.onEmojiSelected(previousEmoji);
      if (isSameEmoji) widget.updateTotalReactions(true);
      messenger.showSnackBar(
        const SnackBar(content: Text('Failed to update reaction')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final emojisState = ref.watch(emojisProvider);
    final theme = Theme.of(context);
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;

    // Fetch reactions only once
    if (!_hasFetchedReactions) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          ref.read(emojisProvider.notifier).fetchPostReactions(widget.postId);
          _hasFetchedReactions = true;
        }
      });
    }

    // Update local emoji counts from provider state
    if (emojisState.postEmojis.isNotEmpty && _emojiCounts.isEmpty) {
      _emojiCounts = Map.from(emojisState.postEmojis);
    }

    final textColor = theme.textTheme.bodyMedium?.color ?? Colors.black;
    final buttonColor = theme.primaryColor;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      height: isLandscape ? 200 : 160,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              // 'Add Reaction',
              AppLocalizations.of(context)!.addReaction,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
            ),
          ),
          const SizedBox(height: 12),
          
          // Emoji buttons
          _buildEmojiButtons(buttonColor),
          const SizedBox(height: 16),
          
          // Reactions list
          if (_emojiCounts.isNotEmpty) ...[
            const Divider(height: 1),
            const SizedBox(height: 12),
            Expanded(
              child: _buildReactionsList(textColor),
            ),
          ] else
            Expanded(
              child: Center(
                child: Text(
                  'No reactions yet',
                  style: TextStyle(color: textColor.withValues(alpha: 0.6)),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildReactionsList(Color textColor) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: _emojiCounts.length,
      itemBuilder: (context, index) {
        final emoji = _emojiCounts.keys.elementAt(index);
        final count = _emojiCounts.values.elementAt(index);
        
        return ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Text(emoji, style: const TextStyle(fontSize: 24)),
          title: Text(
            '$count ${count == 1 ? 'reaction' : 'reactions'}',
            style: TextStyle(color: textColor),
          ),
          trailing: selectedEmoji == emoji
              ? Icon(Icons.check, color: Colors.green, size: 20)
              : null,
        );
      },
    );
  }

  Widget _buildEmojiButtons(Color buttonColor) {
    return SizedBox(
      height: 60,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12.0),
        physics: const BouncingScrollPhysics(),
        itemCount: _emojiList.length,
        itemBuilder: (context, index) {
          final emoji = _emojiList[index];
          final isSelected = selectedEmoji == emoji;
          
          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 4.0),
            child: _buildEmojiButton(emoji, buttonColor, isSelected),
          );
        },
      ),
    );
  }

  Widget _buildEmojiButton(String emoji, Color buttonColor, bool isSelected) {
    return GestureDetector(
      onTap: () => _handleEmojiSelection(emoji),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          color: isSelected 
              ? buttonColor.withValues(alpha: 0.2) 
              : Colors.transparent,
          shape: BoxShape.circle,
          border: Border.all(
            color: isSelected ? buttonColor : Colors.transparent,
            width: 2,
          ),
        ),
        padding: const EdgeInsets.all(12),
        child: Text(
          emoji,
          style: TextStyle(
            fontSize: 24,
            shadows: isSelected
                ? [
                    Shadow(
                      blurRadius: 4.0,
                      color: buttonColor.withValues(alpha: 0.5),
                      offset: const Offset(0, 0),
                    ),
                  ]
                : null,
          ),
        ),
      ),
    );
  }
}