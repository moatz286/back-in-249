import 'dart:math';

import 'package:back_in_249/models/user.dart';

/// A possible "people you may know" account plus the signals used to rank it.
class SuggestionCandidate {
  final UserModel user;

  /// How many of the accounts I follow also follow this person.
  final int followedByMyFollowing;

  /// How many of the accounts I follow are followed by this person.
  final int followsMyFollowing;

  /// True when this person already follows me.
  final bool followsMe;

  const SuggestionCandidate(
    this.user, {
    this.followedByMyFollowing = 0,
    this.followsMyFollowing = 0,
    this.followsMe = false,
  });
}

/// An account worth showing: a real name, not already related to me.
bool isSuggestable(
  UserModel u, {
  required String me,
  required Set<String> following,
  required Set<String> excluded,
}) {
  if (u.id.isEmpty || u.id == me) return false;
  if (following.contains(u.id) || excluded.contains(u.id)) return false;
  return u.name.trim().isNotEmpty;
}

/// Higher is better. Mutual connections matter most (with diminishing
/// returns), then people who follow me, then profile completeness and a mild
/// popularity/activity signal. [jitter] (0..1) breaks ties so the list is not
/// identical on every refresh.
double suggestionScore(SuggestionCandidate c, {double jitter = 0}) {
  final u = c.user;
  var s = 0.0;
  s += 3.0 * log(1 + c.followedByMyFollowing) / ln2; // friends of friends
  s += 1.5 * log(1 + c.followsMyFollowing) / ln2; // they follow my circle
  if (c.followsMe) s += 2.5;
  if (u.profilePicUrl.isNotEmpty) s += 0.7;
  if (u.bio.trim().isNotEmpty) s += 0.4;
  s += 0.5 * log(1 + u.followers.length) / ln10; // popularity, capped by log
  s += 0.6 * min(u.posts.length, 5) / 5; // has shared something
  return s + jitter * 0.5;
}

/// Ranks [candidates], best first, and returns at most [limit] users.
List<UserModel> rankSuggestions(
  List<SuggestionCandidate> candidates, {
  int limit = 10,
  Random? random,
}) {
  final r = random ?? Random();
  final scored = [
    for (final c in candidates)
      (c: c, score: suggestionScore(c, jitter: r.nextDouble())),
  ]..sort((a, b) => b.score.compareTo(a.score));
  return scored.take(limit).map((e) => e.c.user).toList();
}
