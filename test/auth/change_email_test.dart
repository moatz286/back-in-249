// ignore_for_file: invalid_use_of_protected_member
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:back_in_249/core/localization/app_localizations.dart';
import 'package:back_in_249/features/auth/providers/auth_provider.dart';
import 'package:back_in_249/features/auth/services/email_verification.dart';
import 'package:back_in_249/features/auth/widgets/change_email_dialog.dart';
import 'package:back_in_249/features/auth/widgets/email_reminder_banner.dart';

UserInfo _provider(String id) => UserInfo.fromJson({
      'uid': 'x',
      'isAnonymous': false,
      'isEmailVerified': false,
      'providerId': id,
    });

class _FakeUser extends Fake implements User {
  _FakeUser({this.providers = const ['password']});
  final List<String> providers;

  @override
  String get uid => 'u1';
  @override
  String? get email => 'sara@gmial.com';
  @override
  bool get emailVerified => false;
  @override
  List<UserInfo> get providerData => providers.map(_provider).toList();

  String? reauthPassword;
  String? requestedEmail;
  FirebaseAuthException? reauthError;
  FirebaseAuthException? updateError;
  FirebaseAuthException? reloadError;

  @override
  Future<UserCredential> reauthenticateWithCredential(
      AuthCredential credential) async {
    reauthPassword = (credential as EmailAuthCredential).password;
    if (reauthError != null) throw reauthError!;
    return _FakeCredential();
  }

  @override
  Future<void> verifyBeforeUpdateEmail(String newEmail,
      [ActionCodeSettings? actionCodeSettings]) async {
    if (updateError != null) throw updateError!;
    requestedEmail = newEmail;
  }

  @override
  Future<void> reload() async {
    if (reloadError != null) throw reloadError!;
  }
}

class _FakeCredential extends Fake implements UserCredential {}

class _FakeAuth extends Fake implements FirebaseAuth {
  _FakeAuth(this.currentUser);
  @override
  final User? currentUser;
  @override
  Future<void> setLanguageCode(String? code) async {}
}

Widget _app(_FakeUser user, Widget home) => ProviderScope(
      overrides: [firebaseAuthProvider.overrideWithValue(_FakeAuth(user))],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: home,
      ),
    );

Widget _opener() => Scaffold(
      body: Builder(
        builder: (context) => TextButton(
          onPressed: () => showChangeEmailDialog(context),
          child: const Text('open'),
        ),
      ),
    );

Future<void> _fill(WidgetTester tester, String email, String password) async {
  await tester.enterText(find.byKey(const Key('change-email-new')), email);
  await tester.enterText(
      find.byKey(const Key('change-email-password')), password);
  await tester.tap(find.descendant(
      of: find.byType(ChangeEmailDialog), matching: find.text('Send link')));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('only email accounts can change their email here', () {
    expect(canChangeEmail(_FakeUser()), isTrue);
    expect(canChangeEmail(_FakeUser(providers: ['google.com'])), isFalse);
    expect(canChangeEmail(null), isFalse);
  });

  testWidgets('checks the password, then mails the new address',
      (tester) async {
    final user = _FakeUser();
    await tester.pumpWidget(_app(user, _opener()));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await _fill(tester, 'sara@gmail.com', 'secret1');
    expect(user.reauthPassword, 'secret1');
    expect(user.requestedEmail, 'sara@gmail.com');
    expect(find.text('Check your new email'), findsOneWidget);
    expect(
        find.text('We sent a link to sara@gmail.com. Open it to switch to '
            'this address, then sign in again with it.'),
        findsOneWidget);
  });

  testWidgets('rejects a bad or unchanged address before calling Firebase',
      (tester) async {
    final user = _FakeUser();
    await tester.pumpWidget(_app(user, _opener()));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await _fill(tester, 'not-an-email', 'secret1');
    expect(find.text('Enter a valid email address.'), findsOneWidget);
    await _fill(tester, 'SARA@gmial.com', 'secret1');
    expect(find.text("That's already your email."), findsOneWidget);
    await _fill(tester, 'sara@gmail.com', '');
    expect(find.text('Enter your current password.'), findsOneWidget);
    expect(user.reauthPassword, isNull);
  });

  testWidgets('explains a wrong password and an address already in use',
      (tester) async {
    final user = _FakeUser()
      ..reauthError = FirebaseAuthException(code: 'invalid-credential');
    await tester.pumpWidget(_app(user, _opener()));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await _fill(tester, 'sara@gmail.com', 'nope');
    expect(find.text('Wrong password.'), findsOneWidget);

    user
      ..reauthError = null
      ..updateError = FirebaseAuthException(code: 'email-already-in-use');
    await _fill(tester, 'sara@gmail.com', 'secret1');
    expect(
        find.text('Another account already uses this email.'), findsOneWidget);
    // Still open, so they can fix it.
    expect(find.byType(ChangeEmailDialog), findsOneWidget);
  });

  testWidgets(
      'banner: change email, then sign out once Firebase ends the '
      'session', (tester) async {
    final user = _FakeUser();
    var signOuts = 0;
    await tester.pumpWidget(_app(
        user,
        EmailReminderBanner(
          onSignOut: () async => signOuts++,
          child: const Scaffold(body: Text('app')),
        )));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Change email'));
    await tester.pumpAndSettle();
    await _fill(tester, 'sara@gmail.com', 'secret1');
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    // The banner now points at the new address.
    expect(find.text('sara@gmail.com'), findsOneWidget);
    expect(
        find.text('Open the link we sent to your new address, then tap Done '
            'and sign in again with it.'),
        findsOneWidget);

    user.reloadError = FirebaseAuthException(code: 'user-token-expired');
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(signOuts, 1);
  });

  group('syncProfileEmail', () {
    test('copies the new address onto the profile', () async {
      final db = FakeFirebaseFirestore();
      await db.collection('users').doc('u1').set({'email': 'old@x.com'});
      expect(await syncProfileEmail(db, 'u1', 'new@x.com'), isTrue);
      expect((await db.collection('users').doc('u1').get()).data()!['email'],
          'new@x.com');
    });
    test('never adds an email to a profile that has none', () async {
      final db = FakeFirebaseFirestore();
      await db.collection('users').doc('u1').set({'name': 'A'});
      expect(await syncProfileEmail(db, 'u1', 'new@x.com'), isFalse);
      expect(
          (await db.collection('users').doc('u1').get())
              .data()!
              .containsKey('email'),
          isFalse);
    });
    test('leaves matching or missing profiles alone', () async {
      final db = FakeFirebaseFirestore();
      await db.collection('users').doc('u1').set({'email': 'same@x.com'});
      expect(await syncProfileEmail(db, 'u1', 'same@x.com'), isFalse);
      expect(await syncProfileEmail(db, 'nobody', 'a@x.com'), isFalse);
      expect(await syncProfileEmail(db, 'u1', null), isFalse);
    });
  });
}
