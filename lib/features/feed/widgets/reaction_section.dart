import 'package:back_in_249/core/localization/app_localizations.dart';
import 'package:flutter/material.dart';

/// The reaction picker shown in a bottom sheet.
///
/// Purely presentational: it shows the post's own reaction data ([emojis]) and
/// reports a tap through [onEmojiTap]. It does no Firestore reads of its own --
/// it used to fetch the post again on open and keep counts in a provider
/// shared by every post, which could show another post's counts.
class ReactionSection extends StatelessWidget {
  /// The post's reactions: `{emoji: {'userIds': [...]}}`.
  final Map<String, dynamic> emojis;

  /// The current user's reaction on this post ('' if none).
  final String selectedEmoji;

  /// Called with the tapped emoji after the sheet has closed.
  final ValueChanged<String> onEmojiTap;

  /// Set only for the post's owner: opens the list of who reacted.
  final VoidCallback? onShowReactors;

  const ReactionSection({
    super.key,
    required this.emojis,
    required this.selectedEmoji,
    required this.onEmojiTap,
    this.onShowReactors,
  });

  // Chosen from older Unicode emoji versions (6.0-9.0) for broad device
  // support. 🫂 (Unicode 13.0) and 🥹 (Unicode 14.0) previously used here
  // rendered as blank boxes on older Android versions (confirmed on an
  // API 29 device) since the glyphs simply don't exist in those OS builds'
  // emoji fonts -- no font fallback trick can render a glyph that isn't
  // present anywhere on the device.
  static const List<String> _emojiList = [
    "❤️", "👍", "😂", "😢", "🤗", "😔", "😭", "🥺", "💔"
  ];

  Map<String, int> get _emojiCounts => {
        for (final entry in emojis.entries)
          if (entry.value is Map &&
              ((entry.value as Map)['userIds'] as List? ?? const []).isNotEmpty)
            entry.key: ((entry.value as Map)['userIds'] as List).length,
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;
    final counts = _emojiCounts;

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
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    AppLocalizations.of(context)!.addReaction,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: textColor,
                    ),
                  ),
                ),
                if (onShowReactors != null && counts.isNotEmpty)
                  TextButton.icon(
                    onPressed: onShowReactors,
                    icon: const Icon(Icons.people_outline, size: 20),
                    label: Text(AppLocalizations.of(context)!.seeWhoReacted),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Emoji buttons
          _buildEmojiButtons(context, buttonColor),
          const SizedBox(height: 16),

          // Reactions list
          if (counts.isNotEmpty) ...[
            const Divider(height: 1),
            const SizedBox(height: 12),
            Expanded(child: _buildReactionsList(counts, textColor)),
          ] else
            Expanded(
              child: Center(
                child: Text(
                  AppLocalizations.of(context)!.noReactionsYet,
                  style: TextStyle(color: textColor.withValues(alpha: 0.6)),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildReactionsList(Map<String, int> counts, Color textColor) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: counts.length,
      itemBuilder: (context, index) {
        final emoji = counts.keys.elementAt(index);
        final count = counts.values.elementAt(index);

        return ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Text(emoji, style: const TextStyle(fontSize: 24)),
          title: Text(
            '$count ${count == 1 ? 'reaction' : 'reactions'}',
            style: TextStyle(color: textColor),
          ),
          trailing: selectedEmoji == emoji
              ? const Icon(Icons.check, color: Colors.green, size: 20)
              : null,
        );
      },
    );
  }

  Widget _buildEmojiButtons(BuildContext context, Color buttonColor) {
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
            child: _buildEmojiButton(context, emoji, buttonColor, isSelected),
          );
        },
      ),
    );
  }

  Widget _buildEmojiButton(
      BuildContext context, String emoji, Color buttonColor, bool isSelected) {
    return GestureDetector(
      onTap: () {
        // Close the sheet first, then let the card apply the change: the
        // card owns the optimistic update and the save.
        Navigator.of(context).pop();
        onEmojiTap(emoji);
      },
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
