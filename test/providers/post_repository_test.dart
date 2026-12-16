import 'dart:io';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'package:back_in_249/core/config/hive_config.dart';
import 'package:back_in_249/data/local/database_helper.dart';
import 'package:back_in_249/data/repositories/post_repository.dart';
import 'package:back_in_249/models/post.dart';

PostModel _post(String id, String userId) => PostModel(
      id: id,
      userId: userId,
      timestamp: DateTime(2024, 1, 15),
      image: ['https://example.com/img.jpg'],
      location: 'Khartoum',
      caption: 'caption $id',
      emojis: {},
      totalReactions: 0,
      name: 'User',
      handler: 'user',
      profilePicUrl: '',
      bio: '',
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    final tempDir =
        Directory.systemTemp.createTempSync('back_in_249_post_repository_test');
    Hive.init(tempDir.path);
    await HiveConfig.init();
    await HiveConfig.openBoxes();
  });

  setUp(() async {
    await Hive.box<PostModel>('posts').clear();
    await Hive.box(HiveConfig.pendingPostOpsBox).clear();
  });

  PostModel withReactions(PostModel p) => p.copyWith(
        emojis: {
          '❤️': {
            'userIds': ['someone_else']
          }
        },
        totalReactions: 1,
      );

  test('createPost uses post.id as the Firestore document id', () async {
    final firestore = FakeFirebaseFirestore();
    await firestore.collection('users').doc('u1').set({'posts': []});
    final repo = PostRepository(firestore: firestore);

    await repo.createPost(_post('p1', 'u1'), hasInternet: true);

    final doc = await firestore.collection('posts').doc('p1').get();
    expect(doc.exists, isTrue);
    expect(doc.data()!['id'], 'p1');
    // Exactly one document: no second auto-id copy.
    expect((await firestore.collection('posts').get()).docs.length, 1);
    final user = await firestore.collection('users').doc('u1').get();
    expect(user.data()!['posts'], ['p1']);
  });

  test('deletePost removes the Firestore document and the user reference',
      () async {
    final firestore = FakeFirebaseFirestore();
    await firestore.collection('users').doc('u1').set({'posts': []});
    final repo = PostRepository(firestore: firestore);
    final post = _post('p1', 'u1');
    await repo.createPost(post, hasInternet: true);

    await repo.deletePost(post, hasInternet: true);

    expect((await firestore.collection('posts').doc('p1').get()).exists, isFalse);
    final user = await firestore.collection('users').doc('u1').get();
    expect(user.data()!['posts'], isEmpty);
  });

  test(
      'legacy posts whose stored id differs from the document id load with the '
      'document id, so they can be deleted', () async {
    final firestore = FakeFirebaseFirestore();
    await firestore.collection('users').doc('u1').set({
      'following': [],
      'posts': ['docId1'],
    });
    // Old behaviour: doc created via add() with a different UUID in `id`.
    await firestore
        .collection('posts')
        .doc('docId1')
        .set(_post('client-uuid-1', 'u1').toMap());
    final repo = PostRepository(firestore: firestore);

    final posts = await repo.fetchFollowingPosts('u1');

    expect(posts!.single.id, 'docId1');
    await repo.deletePost(posts.single, hasInternet: true);
    expect(
        (await firestore.collection('posts').doc('docId1').get()).exists, isFalse);
  });

  test('fetchFollowingPosts pages newest-first and never repeats a post',
      () async {
    final firestore = FakeFirebaseFirestore();
    // The user's own uid is already in `following`, and listed twice, and the
    // list is long enough to span two whereIn chunks.
    final following = [
      'u1',
      'u1',
      ...List.generate(40, (i) => 'followed_$i'),
    ];
    await firestore.collection('users').doc('u1').set({'following': following});
    await firestore.collection('posts').doc('own').set(
        _post('own', 'u1').copyWith(timestamp: DateTime(2024, 3, 1)).toMap());
    for (var i = 0; i < 40; i++) {
      await firestore.collection('posts').doc('p$i').set(_post('p$i', 'followed_$i')
          .copyWith(timestamp: DateTime(2024, 2, 1).add(Duration(hours: i)))
          .toMap());
    }
    final repo = PostRepository(firestore: firestore);

    final first = await repo.fetchFollowingPosts('u1');
    expect(first!.length, PostRepository.feedPageSize);
    expect(repo.feedHasMore, isTrue);
    expect(first.first.id, 'own'); // newest
    final sorted = [...first]..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    expect(first.map((p) => p.id), sorted.map((p) => p.id));

    final second = await repo.fetchFollowingPosts('u1', before: first.last.timestamp);
    // The cursor is inclusive (so posts sharing a timestamp are never
    // skipped): the boundary post comes back and the caller drops it.
    final firstIds = first.map((p) => p.id).toSet();
    final fresh = second!.where((p) => !firstIds.contains(p.id)).toList();
    expect(fresh.length, 41 - PostRepository.feedPageSize);
    expect(repo.feedHasMore, isFalse);

    final all = [...first, ...fresh];
    expect(all.map((p) => p.id).toSet().length, 41);
  });

  group('offline operations', () {
    test('an offline delete is queued, hidden from the next fetch, then sent',
        () async {
      final firestore = FakeFirebaseFirestore();
      await firestore.collection('users').doc('u1').set({'following': []});
      final repo = PostRepository(firestore: firestore);
      final post = _post('p1', 'u1');
      await repo.createPost(post, hasInternet: true);

      await repo.deletePost(post, hasInternet: false);

      // Still on the server, but locally gone and queued.
      expect((await firestore.collection('posts').doc('p1').get()).exists, isTrue);
      expect(DatabaseHelper().getCachedPost('p1'), isNull);
      expect(await Hive.box(HiveConfig.pendingPostOpsBox).get('p1'), isNotNull);

      // A fetch flushes the queue first, so the post never reappears.
      final posts = await repo.fetchFollowingPosts('u1');
      expect(posts, isEmpty);
      expect((await firestore.collection('posts').doc('p1').get()).exists, isFalse);
      expect(Hive.box(HiveConfig.pendingPostOpsBox).isEmpty, isTrue);
    });

    test('a post created then deleted offline never reaches the server',
        () async {
      final firestore = FakeFirebaseFirestore();
      final repo = PostRepository(firestore: firestore);
      final post = _post('p1', 'u1');

      await repo.createPost(post, hasInternet: false);
      await repo.deletePost(post, hasInternet: false);
      await repo.flushPendingOps('u1');

      expect(Hive.box(HiveConfig.pendingPostOpsBox).isEmpty, isTrue);
      expect((await firestore.collection('posts').get()).docs, isEmpty);
    });

    test('a post created offline is pushed on sync, with the user list updated',
        () async {
      final firestore = FakeFirebaseFirestore();
      await firestore.collection('users').doc('u1').set({'posts': []});
      final repo = PostRepository(firestore: firestore);

      await repo.createPost(_post('p1', 'u1'), hasInternet: false);
      expect((await firestore.collection('posts').doc('p1').get()).exists, isFalse);

      await repo.syncWithFirebase('u1');

      final doc = await firestore.collection('posts').doc('p1').get();
      expect(doc.exists, isTrue);
      expect(doc.data()!['id'], 'p1');
      expect((await firestore.collection('users').doc('u1').get()).data()!['posts'],
          ['p1']);
      expect(Hive.box(HiveConfig.pendingPostOpsBox).isEmpty, isTrue);
    });

    test('syncing an offline edit changes only caption/location, not reactions',
        () async {
      final firestore = FakeFirebaseFirestore();
      await firestore.collection('users').doc('u1').set({'posts': []});
      final repo = PostRepository(firestore: firestore);
      // Server copy has a reaction from another user.
      await firestore
          .collection('posts')
          .doc('p1')
          .set(withReactions(_post('p1', 'u1')).toMap());
      // This device cached the post BEFORE that reaction (stale), then edited
      // the caption offline.
      final stale = _post('p1', 'u1');
      await DatabaseHelper().createPost(stale);
      await repo.editPost(stale.copyWith(caption: 'edited offline'),
          hasInternet: false);

      await repo.syncWithFirebase('u1');

      final data = (await firestore.collection('posts').doc('p1').get()).data()!;
      expect(data['caption'], 'edited offline');
      expect(data['totalReactions'], 1, reason: 'reactions must not be reverted');
      expect((data['emojis'] as Map).containsKey('❤️'), isTrue);
    });

    test('an online edit changes only caption/location, not reactions',
        () async {
      final firestore = FakeFirebaseFirestore();
      final repo = PostRepository(firestore: firestore);
      await firestore
          .collection('posts')
          .doc('p1')
          .set(withReactions(_post('p1', 'u1')).toMap());
      await DatabaseHelper().createPost(_post('p1', 'u1'));

      // The card still holds the stale, reaction-less copy.
      await repo.editPost(_post('p1', 'u1').copyWith(caption: 'new'),
          hasInternet: true);

      final data = (await firestore.collection('posts').doc('p1').get()).data()!;
      expect(data['caption'], 'new');
      expect(data['totalReactions'], 1);
    });

    test('sync only sends the signed-in user\'s queued operations', () async {
      final firestore = FakeFirebaseFirestore();
      await firestore.collection('users').doc('u1').set({'posts': []});
      await firestore.collection('users').doc('u2').set({'posts': []});
      final repo = PostRepository(firestore: firestore);
      await repo.createPost(_post('mine', 'u1'), hasInternet: false);
      await repo.createPost(_post('theirs', 'u2'), hasInternet: false);

      await repo.syncWithFirebase('u1');

      expect((await firestore.collection('posts').doc('mine').get()).exists, isTrue);
      expect((await firestore.collection('posts').doc('theirs').get()).exists, isFalse);
      expect(Hive.box(HiveConfig.pendingPostOpsBox).keys, ['theirs']);
    });
  });

  group('cache and delete', () {
    test('replaceCachedPosts drops stale posts but keeps unsynced offline ones',
        () async {
      final firestore = FakeFirebaseFirestore();
      final repo = PostRepository(firestore: firestore);
      await DatabaseHelper().createPost(_post('stale', 'other'));
      await repo.createPost(_post('offline', 'u1'), hasInternet: false);

      await repo.replaceCachedPosts([_post('fresh', 'other')]);

      final db = DatabaseHelper();
      expect(db.getCachedPost('stale'), isNull);
      expect(db.getCachedPost('fresh'), isNotNull);
      expect(db.getCachedPost('offline'), isNotNull);
    });

    test('deleting a post whose document is already gone does not throw',
        () async {
      final firestore = FakeFirebaseFirestore();
      await firestore.collection('users').doc('u1').set({'posts': ['p1']});
      final repo = PostRepository(firestore: firestore);

      await repo.deletePost(_post('p1', 'u1'), hasInternet: true);

      expect((await firestore.collection('users').doc('u1').get()).data()!['posts'],
          isEmpty);
    });
  });
}
