import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:back_in_249/features/profile/providers/profile_provider.dart';
import 'package:back_in_249/features/profile/providers/user_relations_provider.dart';

void main() {
  // Regression test for the bug where the requester's "Follow" button never
  // flipped to "Requested": `followRequests` is populated from a Firestore
  // stream on `users/{targetUserId}/follow_requests`, which only the
  // target user can read -- the requester's own listener gets
  // PERMISSION_DENIED and resets to an empty list, so the button stayed on
  // "Follow" forever even though the request was created successfully.
  // `markRequestSent()` is the optimistic flag that the button now checks
  // instead, set immediately by the caller after the request is sent.
  test('markRequestSent() flips hasSentRequest without touching the '
      'followRequests list', () async {
    final firestore = FakeFirebaseFirestore();
    final auth = MockFirebaseAuth(
      signedIn: true,
      mockUser: MockUser(uid: 'requester', email: 'requester@example.com'),
    );
    await firestore.collection('users').doc('target').set({
      'name': 'Target',
      'handler': 'target',
      'isPrivate': true,
      'followers': <String>[],
    });

    final notifier = ProfileNotifier('target', firestore: firestore, auth: auth);
    // Let the notifier's listeners attach before asserting state.
    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect(notifier.state.hasSentRequest, isFalse);

    notifier.markRequestSent();

    expect(notifier.state.hasSentRequest, isTrue);
    // The underlying stream-backed list is unaffected -- the fix is purely
    // an additional, independent signal the UI also checks.
    expect(notifier.state.followRequests, isEmpty);
  });

  // Regression test for tapping "Requested" doing nothing -- it should
  // cancel the pending request: delete the doc from the target's
  // `follow_requests` subcollection and flip the optimistic flag back off
  // (the requester can't rely on the stream to reflect this either, same
  // PERMISSION_DENIED reasoning as markRequestSent above).
  test('cancelFollowRequest() deletes the pending request doc and clears '
      'the optimistic flag', () async {
    final firestore = FakeFirebaseFirestore();
    final auth = MockFirebaseAuth(
      signedIn: true,
      mockUser: MockUser(uid: 'requester', email: 'requester@example.com'),
    );
    await firestore.collection('users').doc('target').set({
      'name': 'Target',
      'handler': 'target',
      'isPrivate': true,
      'followers': <String>[],
    });
    await firestore
        .collection('users')
        .doc('target')
        .collection('follow_requests')
        .doc('requester')
        .set({'followerId': 'requester', 'status': 'pending'});

    final container = ProviderContainer(overrides: [
      userRelationsProvider.overrideWith(
          (ref) => UserRelationsNotifier(ref, auth: auth, firestore: firestore)),
    ]);
    addTearDown(container.dispose);

    // Pin the autoDispose profileProvider('target') alive for the test and
    // mark the request as already sent, matching the state the button
    // would be in right before a cancel.
    final sub = container.listen(profileProvider('target'), (p, n) {});
    container.read(profileProvider('target').notifier).markRequestSent();
    expect(container.read(profileProvider('target')).hasSentRequest, isTrue);

    await container
        .read(userRelationsProvider.notifier)
        .cancelFollowRequest('target');

    expect(container.read(profileProvider('target')).hasSentRequest, isFalse);
    final remaining = await firestore
        .collection('users')
        .doc('target')
        .collection('follow_requests')
        .where('followerId', isEqualTo: 'requester')
        .get();
    expect(remaining.docs, isEmpty);

    sub.close();
  });
}
