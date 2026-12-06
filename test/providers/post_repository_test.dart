import 'dart:io';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'package:back_in_249/core/config/hive_config.dart';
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

  test('fetchFollowingPosts never returns the same post twice', () async {
    final firestore = FakeFirebaseFirestore();
    // The user's own uid is already in `following`, and listed twice, and the
    // list is long enough to span two whereIn chunks.
    final following = [
      'u1',
      'u1',
      ...List.generate(40, (i) => 'followed_$i'),
    ];
    await firestore.collection('users').doc('u1').set({'following': following});
    await firestore.collection('posts').doc('own').set(_post('own', 'u1').toMap());
    for (var i = 0; i < 40; i++) {
      await firestore
          .collection('posts')
          .doc('p$i')
          .set(_post('p$i', 'followed_$i').toMap());
    }
    final repo = PostRepository(firestore: firestore);

    final posts = await repo.fetchFollowingPosts('u1');

    expect(posts!.length, 41);
    expect(posts.map((p) => p.id).toSet().length, 41);
  });
}
