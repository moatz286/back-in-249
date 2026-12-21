import 'dart:math';

import 'package:back_in_249/features/profile/services/suggestion_ranking.dart';
import 'package:back_in_249/models/user.dart';
import 'package:flutter_test/flutter_test.dart';

UserModel user(String id,
        {String name = 'Name', String pic = '', String bio = '', int followers = 0, int posts = 0}) =>
    UserModel(
      id: id,
      isPrivate: false,
      email: '',
      name: name,
      handler: id,
      bio: bio,
      profilePicUrl: pic,
      password: '',
      bookmarks: const [],
      posts: List.generate(posts, (i) => 'p$i'),
      followers: List.generate(followers, (i) => 'f$i'),
      following: const [],
    );

void main() {
  test('more mutual connections rank higher', () {
    final a = SuggestionCandidate(user('a'), followedByMyFollowing: 1);
    final b = SuggestionCandidate(user('b'), followedByMyFollowing: 5);
    expect(suggestionScore(b), greaterThan(suggestionScore(a)));
  });

  test('people who follow me beat strangers with the same signals', () {
    final a = SuggestionCandidate(user('a'));
    final b = SuggestionCandidate(user('b'), followsMe: true);
    expect(suggestionScore(b), greaterThan(suggestionScore(a)));
  });

  test('complete profiles rank slightly higher', () {
    final bare = SuggestionCandidate(user('a'));
    final full = SuggestionCandidate(user('b', pic: 'x', bio: 'hi', posts: 3));
    expect(suggestionScore(full), greaterThan(suggestionScore(bare)));
  });

  test('rankSuggestions orders by score and respects the limit', () {
    final list = [
      SuggestionCandidate(user('weak')),
      SuggestionCandidate(user('best'), followedByMyFollowing: 6, followsMe: true),
      SuggestionCandidate(user('mid'), followedByMyFollowing: 2),
    ];
    final r = rankSuggestions(list, limit: 2, random: Random(1));
    expect(r.map((u) => u.id), ['best', 'mid']);
  });

  group('isSuggestable', () {
    final base = user('x');
    test('rejects me, followed, blocked and nameless accounts', () {
      expect(isSuggestable(user('me'), me: 'me', following: {}, excluded: {}), isFalse);
      expect(isSuggestable(base, me: 'me', following: {'x'}, excluded: {}), isFalse);
      expect(isSuggestable(base, me: 'me', following: {}, excluded: {'x'}), isFalse);
      expect(isSuggestable(user('y', name: '  '), me: 'me', following: {}, excluded: {}), isFalse);
    });
    test('accepts a normal account', () {
      expect(isSuggestable(base, me: 'me', following: {'z'}, excluded: {}), isTrue);
    });
  });
}
