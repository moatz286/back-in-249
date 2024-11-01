import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/emoji_provider.dart';
import '../../providers/post_provider.dart';

class ReactionSection extends StatefulWidget {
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
  State<ReactionSection> createState() => _ReactionSectionState();
}

class _ReactionSectionState extends State<ReactionSection> {
  String? _selectedEmoji;
  bool _isMounted = false;
  bool _isProcessing = false; // Flag to indicate if we are processing a toggle reaction

  @override
  void initState() {
    super.initState();
    _isMounted = true;
    fetchCurrentUserEmoji();
  }

  Future<void> fetchCurrentUserEmoji() async {
    String? currentEmoji = await Provider.of<EmojisProvider>(context, listen: false)
        .getCurrentUserEmojiForPost(widget.postId, widget.userId);
    
    if (_isMounted) {
      setState(() {
        _selectedEmoji = currentEmoji;
      });
    }
  }

  @override
  void dispose() {
    _isMounted = false;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final emojisProvider = Provider.of<EmojisProvider>(context);
    final postsProvider = Provider.of<PostProvider>(context);

    emojisProvider.fetchPostReactions(widget.postId);

    final textColor = Theme.of(context).textTheme.bodyMedium?.color ?? Colors.black;
    final buttonColor = Theme.of(context).primaryColor;
    final emojisStyle = TextStyle(color: buttonColor, fontSize: 25);

    return SizedBox(
      height: 100,
      child: Column(
        children: [
          Expanded(
            child: ListView(
              children: emojisProvider.postEmojis.entries.map((entry) {
                return ListTile(
                  title: Text(
                    "${entry.key}: ${entry.value}",
                    style: TextStyle(fontSize: 20, color: textColor),
                  ),
                );
              }).toList(),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              for (final emoji in ["❤️", "👍", "😂", "😢"])
                GestureDetector(
                  onTap: _isProcessing // Check processing flag
                      ? null // Disable interaction if processing
                      : () async {
                          // Close the bottom sheet/modal
                          Navigator.of(context).pop();
                          if(!mounted) return;
                          // Update processing flag
                          setState(() {
                            _isProcessing = true;
                          });

                          String? currentEmoji = await emojisProvider.getCurrentUserEmojiForPost(widget.postId, widget.userId);
                          bool isSameEmoji = currentEmoji == emoji;

                          widget.onEmojiSelected(isSameEmoji ? '' : emoji);

                          if (context.mounted) {
                            await emojisProvider.toggleReaction(widget.postId, widget.creatorId, widget.userId, emoji);
                            widget.updateTotalReactions(isSameEmoji ? false : true);
                            // widget.onEmojiSelected(isSameEmoji ? '' : emoji);
                            await postsProvider.fetchPosts();
                            if(!_isMounted) return;
                            setState(() {
                              
                            });
                          }

                          if (_isMounted) {
                            setState(() {
                              _selectedEmoji = isSameEmoji ? null : emoji; // Unselect if it was the same
                              _isProcessing = false; // Reset processing flag after toggle
                            });
                          }
                        },
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: _selectedEmoji == emoji ? buttonColor : Colors.transparent,
                        width: 3,
                      ),
                    ),
                    padding: const EdgeInsets.all(8.0),
                    child: Text(
                      emoji,
                      style: emojisStyle,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}