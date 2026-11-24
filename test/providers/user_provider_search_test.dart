import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:back_in_249/features/profile/providers/user_discovery_provider.dart';

Map<String, dynamic> _userMap({
  required String id,
  required String name,
  String? nameLower,
  required String handler,
}) =>
    {
      'id': id,
      'name': name,
      if (nameLower != null) 'nameLower': nameLower,
      'handler': handler,
      'email': '$id@example.com',
      'bio': '',
      'profilePicUrl': '',
      'following': <String>[],
      'followers': <String>[],
      'posts': <String>[],
      'bookmarks': <String>[],
      'isPrivate': false,
    };

void main() {
  test(
      'searchUsers finds a mixed-case name via nameLower, matching what a '
      'lowercase-typed query would miss on the raw `name` field', () async {
    final firestore = FakeFirebaseFirestore();
    // Written the way signUp/edit_profile now write it: both `name` (as
    // typed) and the normalized `nameLower`.
    await firestore.collection('users').doc('u1').set(_userMap(
          id: 'u1',
          name: 'John Doe',
          nameLower: 'john doe',
          handler: 'johndoe',
        ));

    final auth = MockFirebaseAuth(signedIn: true, mockUser: MockUser(uid: 'u1'));
    final container = ProviderContainer(overrides: [
      userDiscoveryProvider.overrideWith(
          (ref) => UserDiscoveryNotifier(auth: auth, firestore: firestore)),
    ]);
    addTearDown(container.dispose);

    await container.read(userDiscoveryProvider.notifier).searchUsers('john');

    final results = container.read(userDiscoveryProvider).searchResults;
    expect(results.map((u) => u.id), contains('u1'));
  });

  test(
      'searchUsers still finds older docs written before nameLower existed, '
      'via the legacy `name` fallback query', () async {
    final firestore = FakeFirebaseFirestore();
    // No `nameLower` field, simulating a user created before the fix, with
    // stored casing that happens to match the query casing.
    await firestore.collection('users').doc('u2').set(_userMap(
          id: 'u2',
          name: 'jane smith',
          handler: 'janesmith',
        ));

    final auth = MockFirebaseAuth(signedIn: true, mockUser: MockUser(uid: 'u2'));
    final container = ProviderContainer(overrides: [
      userDiscoveryProvider.overrideWith(
          (ref) => UserDiscoveryNotifier(auth: auth, firestore: firestore)),
    ]);
    addTearDown(container.dispose);

    await container.read(userDiscoveryProvider.notifier).searchUsers('jane');

    final results = container.read(userDiscoveryProvider).searchResults;
    expect(results.map((u) => u.id), contains('u2'));
  });
}
