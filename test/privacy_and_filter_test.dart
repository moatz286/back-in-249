import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:back_in_249/models/post.dart';
import 'package:back_in_249/models/post_filter.dart';
import 'package:back_in_249/models/user.dart';

PostModel _post({DateTime? takenAt, required DateTime uploaded}) => PostModel(
      id: 'p',
      userId: 'u',
      timestamp: uploaded,
      takenAt: takenAt,
      image: const ['https://example.com/a.jpg'],
      location: 'Omdurman',
      caption: '',
      emojis: const {},
      totalReactions: 0,
      name: 'N',
      handler: 'n',
      profilePicUrl: '',
      bio: '',
    );

void main() {
  group('UserModel privacy', () {
    final user = UserModel(
      id: 'u1',
      isPrivate: false,
      email: 'someone@example.com',
      name: 'Someone',
      handler: 'someone',
      bio: '',
      profilePicUrl: '',
      password: 'secret',
      bookmarks: const [],
      posts: const [],
      followers: const [],
      following: const [],
    );

    test('toMap never writes email or password to Firestore', () {
      final map = user.toMap();
      expect(map.containsKey('email'), isFalse);
      expect(map.containsKey('password'), isFalse);
      expect(map['name'], 'Someone');
    });

    test('fromMap copes with documents that no longer carry an email', () {
      final restored = UserModel.fromMap(user.toMap());
      expect(restored.email, '');
      expect(restored.password, '');
      expect(restored.handler, 'someone');
    });
  });

  group('PostFilter uses the photo date when there is one', () {
    // Uploaded in 2026, photographed in 2019.
    final old = _post(
        takenAt: DateTime(2019, 12, 19), uploaded: DateTime(2026, 7, 1));
    final plain = _post(uploaded: DateTime(2026, 7, 1));
    final in2019 = PostFilter(
        range: DateTimeRange(
            start: DateTime(2019, 1, 1), end: DateTime(2019, 12, 31)));
    final in2026 = PostFilter(
        range: DateTimeRange(
            start: DateTime(2026, 1, 1), end: DateTime(2026, 12, 31)));

    test('a post matches its photo date, not its upload date', () {
      expect(in2019.matches(old), isTrue);
      expect(in2026.matches(old), isFalse);
    });

    test('a post without a photo date falls back to the upload date', () {
      expect(in2026.matches(plain), isTrue);
      expect(in2019.matches(plain), isFalse);
    });
  });
}
