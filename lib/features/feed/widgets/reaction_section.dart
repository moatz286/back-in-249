import 'package:back_in_249/l10n/app_localizations.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/emoji_provider.dart';
import '../../providers/post_provider.dart';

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
  String currentUserId = FirebaseAuth.instance.currentUser!.uid;
  bool _isProcessing = false; 
  final List<String> _emojiList = [
    "❤️", "👍", "😂", "😢", "🫂", "😔", "🥹", "🥺", "💔"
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
      final userId = FirebaseAuth.instance.currentUser!.uid;
      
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

  Future<void> _handleEmojiSelection(String emoji) async {
    if (_isProcessing || !mounted) return;

    setState(() => _isProcessing = true);

    try {
      final isSameEmoji = selectedEmoji == emoji;
      final newEmoji = isSameEmoji ? '' : emoji;

      widget.onEmojiSelected(newEmoji);
      
      if (!mounted) return;
      await ref.read(emojisProvider.notifier).toggleReaction(
            widget.postId,
            widget.creatorId,
            widget.userId,
            emoji,
          );

      // Update local emoji counts
      if (isSameEmoji) {
        // Removing reaction
        setState(() {
          _emojiCounts[emoji] = (_emojiCounts[emoji] ?? 1) - 1;
          if (_emojiCounts[emoji] == 0) _emojiCounts.remove(emoji);
        });
        widget.updateTotalReactions(false);
      } else {
        // Adding or changing reaction
        // Changing from one emoji to another
        setState(() {
          _emojiCounts[selectedEmoji] = (_emojiCounts[selectedEmoji] ?? 1) - 1;
          if (_emojiCounts[selectedEmoji] == 0) _emojiCounts.remove(selectedEmoji);
          
          _emojiCounts[emoji] = (_emojiCounts[emoji] ?? 0) + 1;
        });
        // Total reactions count doesn't change when switching emojis
            }

      if (!mounted) return;
      await ref.read(postProvider.notifier).fetchPosts();

      if (mounted) {
        setState(() {
          selectedEmoji = (isSameEmoji ? null : emoji)!;
        });
      }
    } catch (error) {
      debugPrint('Error handling emoji selection: $error');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to update reaction')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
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