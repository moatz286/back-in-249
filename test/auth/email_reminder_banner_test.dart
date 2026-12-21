// ignore_for_file: invalid_use_of_protected_member
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:back_in_249/core/localization/app_localizations.dart';
import 'package:back_in_249/features/auth/providers/auth_provider.dart';
import 'package:back_in_249/features/auth/widgets/email_reminder_banner.dart';

UserInfo _provider(String id) => UserInfo.fromJson({
      'uid': 'x',
      'isAnonymous': false,
      'isEmailVerified': false,
      'providerId': id,
    });

class _FakeUser extends Fake implements User {
  _FakeUser({this.verified = false, this.providers = const ['password']});

  @override
  String get uid => 'old1';
  @override
  String? get email => 'old@example.com';

  bool verified;
  final List<String> providers;
  bool verifyOnReload = false;
  int sends = 0;

  @override
  bool get emailVerified => verified;
  @override
  List<UserInfo> get providerData => providers.map(_provider).toList();
  @override
  Future<void> sendEmailVerification([ActionCodeSettings? s]) async => sends++;
  @override
  Future<void> reload() async {
    if (verifyOnReload) verified = true;
  }

  @override
  Future<String?> getIdToken([bool forceRefresh = false]) async => 'token';
}

class _FakeAuth extends Fake implements FirebaseAuth {
  _FakeAuth(this.currentUser);
  @override
  final User? currentUser;
  @override
  Future<void> setLanguageCode(String? code) async {}
}

const _text = 'Confirm your email so you can get back into your account if '
    'you ever log out or forget your password.';

Future<void> _pump(WidgetTester tester, User user) async {
  await tester.pumpWidget(ProviderScope(
    overrides: [firebaseAuthProvider.overrideWithValue(_FakeAuth(user))],
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const EmailReminderBanner(
        child: Scaffold(body: Text('app')),
      ),
    ),
  ));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('who gets reminded', () {
    expect(shouldRemindToVerify(_FakeUser()), isTrue);
    expect(shouldRemindToVerify(_FakeUser(verified: true)), isFalse);
    expect(shouldRemindToVerify(_FakeUser(providers: ['google.com'])), isFalse);
    expect(
        shouldRemindToVerify(_FakeUser(providers: ['password', 'google.com'])),
        isFalse);
  });

  testWidgets('shows above the app, with the address', (tester) async {
    await _pump(tester, _FakeUser());
    expect(find.text(_text), findsOneWidget);
    expect(find.text('old@example.com'), findsOneWidget);
    expect(find.text('app'), findsOneWidget);
  });

  testWidgets('not shown once confirmed', (tester) async {
    await _pump(tester, _FakeUser(verified: true));
    expect(find.byKey(const Key('email-reminder-banner')), findsNothing);
    expect(find.text('app'), findsOneWidget);
  });

  testWidgets('Later hides it and stays hidden for a week', (tester) async {
    final user = _FakeUser();
    await _pump(tester, user);
    await tester.tap(find.text('Later'));
    await tester.pumpAndSettle();
    expect(find.text(_text), findsNothing);
    final prefs = await SharedPreferences.getInstance();
    final until = prefs.getInt(EmailReminderBanner.snoozeKey('old1'))!;
    expect(
        DateTime.fromMillisecondsSinceEpoch(until)
            .difference(DateTime.now())
            .inDays,
        6);

    // Next launch: still snoozed.
    await tester.pumpWidget(const SizedBox());
    await _pump(tester, user);
    expect(find.text(_text), findsNothing);
  });

  testWidgets('send link, then Done confirms and hides it', (tester) async {
    final user = _FakeUser();
    await _pump(tester, user);
    await tester.tap(find.text('Send link'));
    await tester.pumpAndSettle();
    expect(user.sends, 1);
    expect(find.text('We sent a link to this address. Open it, then tap Done.'),
        findsOneWidget);

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.text('Not confirmed yet. Open the link in the email first.'),
        findsOneWidget);
    expect(find.byKey(const Key('email-reminder-banner')), findsOneWidget);

    user.verifyOnReload = true;
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('email-reminder-banner')), findsNothing);
    expect(find.text('Email confirmed. Thank you!'), findsOneWidget);
  });
}
