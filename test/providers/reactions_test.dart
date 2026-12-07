import 'dart:io';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'package:back_in_249/core/config/hive_config.dart';
import 'package:back_in_249/core/connectivity/internet_connection_provider.dart';
import 'package:back_in_249/features/feed/providers/post_provider.dart';
import 'package:back_in_249/features/reactions/providers/emoji_provider.dart';
import 'package:back_in_249/features/reactions/reaction_math.dart';
import 'package:back_in_249/models/post.dart';
import 'package:back_in_249/models/reaction.dart';

Map<String, dynamic> _emojis(Map<String, List<String>> byEmoji) => {
      for (final e in byEmoji.entries) e.key: {'userIds': e.value},
    };

class _OfflineConnection extends InternetConnectionNotifier {
  _OfflineConnection() : super(skipRealCheck: true) {
    state = false;
  }
}

PostModel _post(String id, String userId, {Map<String, dynamic>? emojis}) =>
    PostModel(
      id: id,
      userId: userId,
      timestamp: DateTime(2024, 1, 15),
      image: ['https://example.com/img.jpg'],
      location: 'Khartoum',
      caption: 'caption',
      emojis: emojis ?? {},
      totalReactions: 0,
      name: 'User',
      handler: 'user',
      profilePicUrl: '',
      bio: '',
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    final tempDir = Directory.systemTemp.createTempSync('back_in_249_reactions');
    Hive.init(tempDir.path);
    await HiveConfig.init();
    await HiveConfig.openBoxes();
  });

  setUp(() async {
    await Hive.box<Reaction>('reactions').clear();
    await Hive.box<PostModel>('posts').clear();
  });

  group('toggleReactionIn', () {
    test('adds a first reaction', () {
      final r = toggleReactionIn({}, 'u1', '👍');
      expect(r.userEmoji, '👍');
      expect(r.previousEmoji, '');
      expect(r.total, 1);
      expect(r.isNewReaction, isTrue);
      expect(r.emojis['👍']['userIds'], ['u1']);
    });

    test('tapping the same emoji removes the reaction', () {
      final start = _emojis({'👍': ['u1', 'u2']});
      final r = toggleReactionIn(start, 'u1', '👍');
      expect(r.userEmoji, '');
      expect(r.total, 1);
      expect(r.isNewReaction, isFalse);
      expect(r.emojis['👍']['userIds'], ['u2']);
    });

    test('tapping a different emoji switches, and drops emptied emojis', () {
      final start = _emojis({'👍': ['u1'], '😂': ['u2']});
      final r = toggleReactionIn(start, 'u1', '😂');
      expect(r.previousEmoji, '👍');
      expect(r.userEmoji, '😂');
      expect(r.emojis.containsKey('👍'), isFalse);
      expect(r.emojis['😂']['userIds'], ['u2', 'u1']);
      expect(r.total, 2);
      expect(r.isNewReaction, isTrue);
    });

    test('does not modify its input', () {
      final start = _emojis({'👍': ['u1']});
      toggleReactionIn(start, 'u1', '😂');
      expect(start['👍']['userIds'], ['u1']);
      expect(start.containsKey('😂'), isFalse);
    });

    test('recomputes the total instead of trusting a drifted count', () {
      // totalReactions on the post may be wrong; the result is derived from
      // the user lists.
      final r = toggleReactionIn(_emojis({'👍': ['a', 'b', 'c']}), 'd', '👍');
      expect(r.total, 4);
    });

    test('userEmojiIn finds the user\'s emoji or returns empty', () {
      final e = _emojis({'👍': ['u1'], '😂': ['u2']});
      expect(userEmojiIn(e, 'u2'), '😂');
      expect(userEmojiIn(e, 'nobody'), '');
      expect(userEmojiIn(null, 'u1'), '');
    });
  });

  group('EmojisNotifier.toggleReaction', () {
    ProviderContainer containerFor(FakeFirebaseFirestore firestore,
        {bool offline = false}) {
      final container = ProviderContainer(overrides: [
        internetConnectionProvider.overrideWith((ref) => offline
            ? _OfflineConnection()
            : InternetConnectionNotifier(skipRealCheck: true)),
        emojisProvider.overrideWith((ref) => EmojisNotifier(ref,
            firestore: firestore, listenForConnectivity: false)),
      ]);
      addTearDown(container.dispose);
      return container;
    }

    test('online: one transaction stores emojis and an exact total', () async {
      final firestore = FakeFirebaseFirestore();
      await firestore.collection('posts').doc('p1').set(
          _post('p1', 'owner', emojis: _emojis({'😂': ['u2']})).toMap());
      final notifier = containerFor(firestore).read(emojisProvider.notifier);

      final r = await notifier.toggleReaction(
        postId: 'p1',
        postCreatorId: 'owner',
        userId: 'u1',
        emoji: '👍',
        currentEmojis: const {},
      );

      expect(r.userEmoji, '👍');
      final data = (await firestore.collection('posts').doc('p1').get()).data()!;
      expect(data['totalReactions'], 2);
      expect(userEmojiIn(Map<String, dynamic>.from(data['emojis']), 'u1'), '👍');
      expect(userEmojiIn(Map<String, dynamic>.from(data['emojis']), 'u2'), '😂');
    });

    test('online: starts from the server copy, not the caller\'s stale one',
        () async {
      final firestore = FakeFirebaseFirestore();
      await firestore.collection('posts').doc('p1').set(
          _post('p1', 'owner', emojis: _emojis({'😂': ['u2', 'u3']})).toMap());
      final notifier = containerFor(firestore).read(emojisProvider.notifier);

      // The card thinks the post has no reactions.
      final r = await notifier.toggleReaction(
        postId: 'p1',
        postCreatorId: 'owner',
        userId: 'u1',
        emoji: '👍',
        currentEmojis: const {},
      );

      expect(r.total, 3, reason: 'u2 and u3 must not be lost');
    });

    test('online: a failed save throws instead of pretending to succeed',
        () async {
      final firestore = FakeFirebaseFirestore(); // post p1 does not exist
      final notifier = containerFor(firestore).read(emojisProvider.notifier);

      expect(
        () => notifier.toggleReaction(
          postId: 'p1',
          postCreatorId: 'owner',
          userId: 'u1',
          emoji: '👍',
          currentEmojis: const {},
        ),
        throwsA(isA<StateError>()),
      );
    });

    test('offline: adding queues the reaction locally', () async {
      final notifier =
          containerFor(FakeFirebaseFirestore(), offline: true)
              .read(emojisProvider.notifier);

      final r = await notifier.toggleReaction(
        postId: 'p1',
        postCreatorId: 'owner',
        userId: 'u1',
        emoji: '👍',
        currentEmojis: const {},
      );

      expect(r.userEmoji, '👍');
      final queued = Hive.box<Reaction>('reactions').get('p1_u1');
      expect(queued?.emoji, '👍');
    });

    test('offline: removing is refused rather than re-adding it on sync',
        () async {
      final notifier =
          containerFor(FakeFirebaseFirestore(), offline: true)
              .read(emojisProvider.notifier);

      expect(
        () => notifier.toggleReaction(
          postId: 'p1',
          postCreatorId: 'owner',
          userId: 'u1',
          emoji: '👍',
          currentEmojis: _emojis({'👍': ['u1']}),
        ),
        throwsA(isA<StateError>()),
      );
      expect(Hive.box<Reaction>('reactions').isEmpty, isTrue);
    });
  });

  group('PostNotifier.applyReaction', () {
    test('updates one post in place without refetching the feed', () async {
      final firestore = FakeFirebaseFirestore();
      final auth = MockFirebaseAuth(signedIn: false);
      final container = ProviderContainer(overrides: [
        internetConnectionProvider
            .overrideWith((ref) => InternetConnectionNotifier(skipRealCheck: true)),
        postProvider.overrideWith((ref) => PostNotifier(ref,
            auth: auth, firestore: firestore, listenForConnectivity: false)),
      ]);
      addTearDown(container.dispose);
      final notifier = container.read(postProvider.notifier);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      container.read(postProvider.notifier).state = PostState(
          postsFromFollowers: [_post('a', 'x'), _post('b', 'x')]);

      notifier.applyReaction('b', _emojis({'👍': ['u1']}), 1);

      final posts = container.read(postProvider).postsFromFollowers;
      expect(posts.map((p) => p.id), ['a', 'b']);
      expect(posts[0].totalReactions, 0);
      expect(posts[1].totalReactions, 1);
      expect(userEmojiIn(posts[1].emojis, 'u1'), '👍');
    });
  });
}
