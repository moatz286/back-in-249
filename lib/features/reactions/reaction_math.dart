/// The result of one user toggling a reaction on a post.
class ReactionResult {
  /// The post's full `emojis` map after the change:
  /// `{emoji: {'userIds': [uid, ...]}}`.
  final Map<String, dynamic> emojis;

  /// What the user reacted with before the change ('' if nothing).
  final String previousEmoji;

  /// What the user has reacted with after the change ('' if nothing).
  final String userEmoji;

  /// Total number of reactions on the post after the change.
  final int total;

  const ReactionResult({
    required this.emojis,
    required this.previousEmoji,
    required this.userEmoji,
    required this.total,
  });

  /// True when the user ended up with a reaction they didn't have before
  /// (a new reaction, or a switch to a different emoji) -- i.e. when the post's
  /// owner should be notified.
  bool get isNewReaction => userEmoji.isNotEmpty && userEmoji != previousEmoji;
}

/// Which emoji [userId] has reacted with in [emojis], or '' if none.
String userEmojiIn(Map<String, dynamic>? emojis, String userId) {
  if (emojis == null) return '';
  for (final entry in emojis.entries) {
    final data = entry.value;
    if (data is Map && _userIds(data).contains(userId)) return entry.key;
  }
  return '';
}

/// Total number of reactions in [emojis].
int totalReactionsIn(Map<String, dynamic>? emojis) {
  if (emojis == null) return 0;
  var total = 0;
  for (final data in emojis.values) {
    if (data is Map) total += _userIds(data).length;
  }
  return total;
}

/// Applies "[userId] tapped [emoji]" to [emojis] and returns the new state.
///
/// One reaction per user: tapping the emoji you already have removes it;
/// tapping a different one switches to it. The input is not modified.
///
/// This is the single source of truth for reaction changes -- the Firestore
/// transaction, the offline path and the optimistic UI update all use it, so
/// they cannot disagree about what a tap does. The total is recomputed from
/// [emojis] rather than incremented, so a count that drifted out of sync with
/// the user lists corrects itself on the next reaction.
ReactionResult toggleReactionIn(
  Map<String, dynamic>? emojis,
  String userId,
  String emoji,
) {
  final previous = userEmojiIn(emojis, userId);

  // Deep copy, dropping this user from every emoji they appear in (normally
  // exactly one; more if the data was ever corrupted).
  final next = <String, dynamic>{};
  (emojis ?? const <String, dynamic>{}).forEach((key, data) {
    if (data is! Map) return;
    final copy = Map<String, dynamic>.from(data);
    final ids = _userIds(data)..remove(userId);
    if (ids.isEmpty) return; // no one left on this emoji
    copy['userIds'] = ids;
    next[key] = copy;
  });

  var userEmoji = '';
  if (emoji.isNotEmpty && previous != emoji) {
    final data = Map<String, dynamic>.from(
        (next[emoji] as Map?) ?? const <String, dynamic>{});
    data['userIds'] = [..._userIds(data), userId];
    next[emoji] = data;
    userEmoji = emoji;
  }

  return ReactionResult(
    emojis: next,
    previousEmoji: previous,
    userEmoji: userEmoji,
    total: totalReactionsIn(next),
  );
}

List<String> _userIds(Map data) =>
    ((data['userIds'] as List?) ?? const []).map((e) => e.toString()).toList();
