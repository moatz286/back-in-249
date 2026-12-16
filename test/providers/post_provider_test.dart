import 'dart:async';
import 'dart:io';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'package:back_in_249/core/config/hive_config.dart';
import 'package:back_in_249/core/connectivity/internet_connection_provider.dart';
import 'package:back_in_249/features/feed/providers/post_provider.dart';

Map<String, dynamic> _postMap(String id, String userId) => {
      'id': id,
      'userId': userId,
      'timestamp': DateTime(2024, 1, 15),
      'image': ['https://example.com/img.jpg'],
      'location': 'Khartoum',
      'caption': 'caption $id',
      'emojis': {},
      'totalReactions': 0,
      'name': 'User',
      'handler': 'user',
      'profilePicUrl': '',
      'bio': '',
    };

/// Waits for [postProvider]'s fetch to settle (`isLoading == false`).
/// [PostNotifier.fetchPosts] does real Hive file I/O, so this listens for
/// the state change rather than assuming a fixed delay is enough.
Future<void> _awaitSettled(ProviderContainer container) async {
  if (!container.read(postProvider).isLoading) return;
  final completer = Completer<void>();
  final sub = container.listen(postProvider, (previous, next) {
    if (!next.isLoading) completer.complete();
  });
  await completer.future.timeout(const Duration(seconds: 5));
  sub.close();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    final tempDir =
        Directory.systemTemp.createTempSync('back_in_249_post_provider_test');
    Hive.init(tempDir.path);
    await HiveConfig.init();
    await HiveConfig.openBoxes();
  });

  test('fetchPosts merges results across whereIn chunks for >30 following',
      () async {
    final firestore = FakeFirebaseFirestore();
    // Firestore's whereIn caps at 30 ids per query. Build 35 followed users
    // (36 including the current user) so fetchPosts must issue >1 chunked
    // query and merge the results, exercising the fix for the bug where a
    // single unchunked whereIn silently failed/threw past the 30-id limit.
    final following = List.generate(35, (i) => 'followed_$i');
    await firestore.collection('users').doc('u1').set({'following': following});

    for (var i = 0; i < following.length; i++) {
      final userId = following[i];
      await firestore.collection('posts').doc('post_$userId').set({
        ..._postMap('post_$userId', userId),
        'timestamp': DateTime(2024, 1, 15).add(Duration(minutes: i)),
      });
    }
    // Also add a post from the current user, who fetchPosts adds to the
    // following list itself.
    await firestore.collection('posts').doc('post_u1').set(
          _postMap('post_u1', 'u1'),
        );

    final auth = MockFirebaseAuth(signedIn: true, mockUser: MockUser(uid: 'u1'));
    final container = ProviderContainer(overrides: [
      internetConnectionProvider.overrideWith(
        (ref) => InternetConnectionNotifier(skipRealCheck: true),
      ),
      postProvider.overrideWith((ref) => PostNotifier(
            ref,
            auth: auth,
            firestore: firestore,
            listenForConnectivity: false,
          )),
    ]);
    addTearDown(container.dispose);

    await _awaitSettled(container);
    final state = container.read(postProvider);

    expect(state.errorMessage, isEmpty);
    // 35 followed users + the current user = 36 posts: the first page holds
    // 30, the rest arrive with loadMore().
    expect(state.postsFromFollowers.length, 30);
    expect(state.hasMore, isTrue);
    await container.read(postProvider.notifier).loadMore();
    final all = container.read(postProvider);
    expect(all.postsFromFollowers.length, 36);
    expect(all.hasMore, isFalse);
    expect(
      all.postsFromFollowers.map((p) => p.id).toSet(),
      {...following.map((u) => 'post_$u'), 'post_u1'},
    );
  });

  test('fetchPosts returns an empty, error-free state when signed out',
      () async {
    final firestore = FakeFirebaseFirestore();
    final auth = MockFirebaseAuth(signedIn: false);
    final container = ProviderContainer(overrides: [
      internetConnectionProvider.overrideWith(
        (ref) => InternetConnectionNotifier(skipRealCheck: true),
      ),
      postProvider.overrideWith((ref) => PostNotifier(
            ref,
            auth: auth,
            firestore: firestore,
            listenForConnectivity: false,
          )),
    ]);
    addTearDown(container.dispose);

    await _awaitSettled(container);
    final state = container.read(postProvider);

    expect(state.errorMessage, isEmpty);
    expect(state.postsFromFollowers, isEmpty);
  });
}
