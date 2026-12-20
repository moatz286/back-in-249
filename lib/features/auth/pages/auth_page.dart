import 'package:back_in_249/core/widgets/web_max_width.dart';
import 'package:flutter/material.dart';
import 'package:back_in_249/core/widgets/sudan_wallpaper.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:back_in_249/features/auth/providers/auth_provider.dart';
import 'package:back_in_249/core/theme/theme_provider.dart';
import 'package:back_in_249/core/navigation/home.dart';
import 'package:back_in_249/features/auth/widgets/auth_form.dart';
import 'package:back_in_249/features/auth/pages/verify_email_page.dart';
import 'package:back_in_249/features/auth/providers/user_provider.dart';
import 'package:back_in_249/features/auth/services/email_verification.dart';
import 'package:back_in_249/features/auth/widgets/email_reminder_banner.dart';

class AuthPage extends ConsumerStatefulWidget {
  const AuthPage({super.key});

  @override
  ConsumerState<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends ConsumerState<AuthPage> {
  @override
  Widget build(BuildContext context) {
    // Rebuild when the theme toggles; the wallpaper reads it from Theme.
    ref.watch(themeProvider);

    final asyncAuth = ref.watch(authStateChangesProvider);

    return Scaffold(
      backgroundColor: SudanWallpaper.backgroundOf(context),
      body: SudanWallpaper(
        child: SafeArea(
          child: asyncAuth.when(
            loading: () => const SizedBox(),
            error: (e, st) => Center(child: Text('$e')),
            data: (user) {
              if (user == null) {
                return WebMaxWidth(
                  maxWidth: 480,
                  child: SizedBox(
                    width: double.infinity,
                    height: MediaQuery.of(context).size.height,
                    child: Padding(
                      padding: const EdgeInsets.all(18.0),
                      child: SingleChildScrollView(
                        child: Column(
                          children: [
                            ShaderMask(
                              blendMode: BlendMode.srcIn,
                              shaderCallback: (Rect bounds) {
                                return const LinearGradient(
                                  colors: [
                                    Colors.red,
                                    Colors.black,
                                    Colors.green,
                                  ],
                                ).createShader(bounds);
                              },
                              child: Text(
                                '249',
                                style: TextStyle(
                                  fontSize: 48,
                                  fontWeight: FontWeight.w800,
                                  color: Theme.of(context)
                                      .textTheme
                                      .displayLarge
                                      ?.color, // Use themed text color
                                ),
                              ),
                            ),
                            const AuthForm(),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }
              // On a fresh install this page replaces the welcome screen, so it
              // is the app's root and must apply the same email gate and
              // reminder as main.dart (otherwise a new, unconfirmed account
              // would land on the feed).
              final current =
                  ref.read(firebaseAuthProvider).currentUser ?? user;
              if (needsEmailVerification(current)) {
                return VerifyEmailPage(
                  key: ValueKey('verify-${user.uid}'),
                  onVerified: () => setState(() {}),
                  onSignOut: () => ref.read(userProvider.notifier).signOut(ref),
                );
              }
              return EmailReminderBanner(
                key: ValueKey('email-reminder-${user.uid}'),
                onSignOut: () => ref.read(userProvider.notifier).signOut(ref),
                child: const Home(),
              );
            },
          ),
        ),
      ),
    );
  }
}
