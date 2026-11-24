import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'package:back_in_249/core/config/hive_config.dart';
import 'package:back_in_249/core/localization/app_localizations.dart';
import 'package:back_in_249/features/feed/pages/feed.dart';
import 'package:back_in_249/core/connectivity/internet_connection_provider.dart';
import 'package:back_in_249/features/feed/providers/post_provider.dart';

/// Wraps [Feed] with a real [PostNotifier] wired to fakes, so the
/// constructor's own [PostNotifier.fetchPosts] call runs against fake
/// Firestore/auth instead of the real Firebase singletons or network.
Widget _wrap({required FirebaseAuth auth, required FirebaseFirestore firestore}) {
  return ProviderScope(
    overrides: [
      internetConnectionProvider.overrideWith(
        (ref) => InternetConnectionNotifier(skipRealCheck: true),
      ),
      postProvider.overrideWith(
        (ref) => PostNotifier(
          ref,
          auth: auth,
          firestore: firestore,
          listenForConnectivity: false,
        ),
      ),
    ],
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const Feed(currentUserId: 'u1'),
    ),
  );
}

/// Repeatedly pumps until [finder] matches or the bounded retry count is
/// exhausted. [fetchPosts] does real Hive file I/O, which the widget test's
/// fake clock does not reliably wait for on its own, so each iteration
/// yields to the real event loop via [WidgetTester.runAsync] first.
Future<void> _pumpUntilFound(WidgetTester tester, Finder finder,
    {int maxTries = 40}) async {
  for (var i = 0; i < maxTries; i++) {
    await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 20)));
    await tester.pump(const Duration(milliseconds: 50));
    if (finder.evaluate().isNotEmpty) return;
  }
}

/// Same real-I/O-yielding strategy as [_pumpUntilFound], but waits for
/// [postProvider]'s `isLoading` to settle instead of a widget appearing.
Future<void> _pumpUntilSettled(WidgetTester tester, ProviderContainer container,
    {int maxTries = 40}) async {
  for (var i = 0; i < maxTries; i++) {
    if (!container.read(postProvider).isLoading) return;
    await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 20)));
    await tester.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  setUpAll(() async {
    final tempDir = Directory.systemTemp.createTempSync('back_in_249_test');
    Hive.init(tempDir.path);
    await HiveConfig.init();
    await HiveConfig.openBoxes();
  });

  testWidgets('signed-out user sees the empty state, not a crash',
      (tester) async {
    final auth = MockFirebaseAuth(signedIn: false);
    final firestore = FakeFirebaseFirestore();

    await tester.pumpWidget(_wrap(auth: auth, firestore: firestore));
    await _pumpUntilFound(tester, find.byType(ListView));

    expect(find.text('Retry'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'signed-in user with no posts sees the empty state, not the error state',
      (tester) async {
    final firestore = FakeFirebaseFirestore();
    await firestore.collection('users').doc('u1').set({'following': []});
    final auth = MockFirebaseAuth(signedIn: true, mockUser: MockUser(uid: 'u1'));

    await tester.pumpWidget(_wrap(auth: auth, firestore: firestore));
    final container =
        ProviderScope.containerOf(tester.element(find.byType(Feed)));
    await _pumpUntilSettled(tester, container);

    expect(container.read(postProvider).errorMessage, isEmpty);
    expect(find.text('Retry'), findsNothing);
  });
}
