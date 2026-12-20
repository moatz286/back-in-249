import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:back_in_249/core/localization/app_localizations.dart';
import 'package:back_in_249/features/auth/pages/verify_email_page.dart';
import 'package:back_in_249/features/auth/providers/auth_provider.dart';
import 'package:back_in_249/features/auth/services/email_verification.dart';

class _FakeUser extends Fake implements User {
  _FakeUser({this.uid = 'u1'});

  @override
  final String uid;
  @override
  String? get email => 'new@example.com';

  bool verified = false;
  bool verifyOnReload = false;
  int sends = 0;
  int reloads = 0;
  bool deleted = false;

  @override
  bool get emailVerified => verified;
  @override
  Future<void> sendEmailVerification([ActionCodeSettings? s]) async => sends++;
  @override
  Future<void> reload() async {
    reloads++;
    if (verifyOnReload) verified = true;
  }

  @override
  Future<String?> getIdToken([bool forceRefresh = false]) async => 'token';
  @override
  Future<void> delete() async => deleted = true;
}

class _FakeAuth extends Fake implements FirebaseAuth {
  _FakeAuth(this.currentUser);
  @override
  final User? currentUser;
  String? languageCode;
  @override
  Future<void> setLanguageCode(String? code) async => languageCode = code;
}

void main() {
  group('needsEmailVerificationFor', () {
    final after = DateTime.utc(2026, 12, 21);
    final before = DateTime.utc(2026, 11, 1);

    test('new unverified email account must verify', () {
      expect(
          needsEmailVerificationFor(
              emailVerified: false, providerIds: ['password'], createdAt: after),
          isTrue);
    });
    test('verified accounts pass', () {
      expect(
          needsEmailVerificationFor(
              emailVerified: true, providerIds: ['password'], createdAt: after),
          isFalse);
    });
    test('accounts made before the cutoff are not locked out', () {
      expect(
          needsEmailVerificationFor(
              emailVerified: false, providerIds: ['password'], createdAt: before),
          isFalse);
    });
    test('Google accounts pass', () {
      expect(
          needsEmailVerificationFor(
              emailVerified: false,
              providerIds: ['google.com'],
              createdAt: after),
          isFalse);
      expect(
          needsEmailVerificationFor(
              emailVerified: false,
              providerIds: ['password', 'google.com'],
              createdAt: after),
          isFalse);
    });
    test('unknown creation time asks', () {
      expect(
          needsEmailVerificationFor(
              emailVerified: false, providerIds: ['password'], createdAt: null),
          isTrue);
    });
  });

  group('VerifyEmailPage', () {
    late _FakeUser user;
    late _FakeAuth auth;
    late int verifiedCalls;
    late int signOuts;

    Future<void> pump(WidgetTester tester, {Locale locale = const Locale('en')}) async {
      await tester.pumpWidget(ProviderScope(
        overrides: [firebaseAuthProvider.overrideWithValue(auth)],
        child: MaterialApp(
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: VerifyEmailPage(
            pollInterval: const Duration(seconds: 4),
            onVerified: () => verifiedCalls++,
            onSignOut: () async => signOuts++,
          ),
        ),
      ));
      await tester.pump();
    }

    setUp(() {
      user = _FakeUser();
      auth = _FakeAuth(user);
      verifiedCalls = 0;
      signOuts = 0;
    });

    testWidgets('sends the link once, shows the address, cools down resend',
        (tester) async {
      await pump(tester);
      expect(user.sends, 1);
      expect(auth.languageCode, 'en');
      expect(find.text('new@example.com'), findsOneWidget);
      expect(find.text('Send again in 60s'), findsOneWidget);
      // Resend is disabled while cooling down.
      await tester.tap(find.text('Send again in 60s'));
      await tester.pump();
      expect(user.sends, 1);
      await tester.pump(const Duration(seconds: 61));
      await tester.tap(find.text('Send the link again'));
      await tester.pump();
      expect(user.sends, 2);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('"I\'ve confirmed it" says not yet, then lets them in',
        (tester) async {
      await pump(tester);
      await tester.tap(find.text("I've confirmed it"));
      await tester.pump();
      await tester.pump();
      expect(find.text('Not confirmed yet. Open the link in the email first.'),
          findsOneWidget);
      expect(verifiedCalls, 0);

      user.verifyOnReload = true;
      await tester.tap(find.text("I've confirmed it"));
      await tester.pump();
      await tester.pump();
      expect(verifiedCalls, 1);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('checks on its own while open', (tester) async {
      await pump(tester);
      user.verifyOnReload = true;
      await tester.pump(const Duration(seconds: 5));
      await tester.pump();
      expect(verifiedCalls, 1);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('wrong email: removes the account and signs out',
        (tester) async {
      await pump(tester);
      await tester.tap(find.text('Wrong email? Sign up again'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remove and start over'));
      await tester.pump();
      await tester.pump();
      expect(user.deleted, isTrue);
      expect(signOuts, 1);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('Arabic: mails in Arabic and keeps the address left to right',
        (tester) async {
      user = _FakeUser(uid: 'u2');
      auth = _FakeAuth(user);
      await pump(tester, locale: const Locale('ar'));
      expect(auth.languageCode, 'ar');
      expect(find.text('أكّد بريدك الإلكتروني'), findsOneWidget);
      final dir = tester.widget<Directionality>(find
          .ancestor(
              of: find.byKey(const Key('verify-email-address')),
              matching: find.byType(Directionality))
          .first);
      expect(dir.textDirection, TextDirection.ltr);
      await tester.pumpWidget(const SizedBox());
    });
  });
}
