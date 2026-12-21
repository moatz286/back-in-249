import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:back_in_249/core/localization/app_localizations.dart';
import 'package:back_in_249/core/widgets/sudan_wallpaper.dart';
import 'package:back_in_249/core/widgets/web_max_width.dart';
import 'package:back_in_249/features/auth/providers/auth_provider.dart';
import 'package:back_in_249/features/auth/widgets/change_email_dialog.dart';

/// Shown after an email sign-up until the address is confirmed. Firebase
/// mails a link; this screen sends it, lets the person send it again, checks
/// on its own every few seconds (and whenever the app comes back to the
/// front, which is when people return from their mail app), and lets someone
/// who typed the wrong address remove the new account and sign up again.
class VerifyEmailPage extends ConsumerStatefulWidget {
  const VerifyEmailPage({
    super.key,
    required this.onVerified,
    required this.onSignOut,
    this.pollInterval = const Duration(seconds: 4),
    this.resendCooldown = const Duration(seconds: 60),
  });

  /// Called once the address is confirmed.
  final VoidCallback onVerified;

  /// Signs out (used after removing the account, and by the sign-out link).
  final Future<void> Function() onSignOut;

  final Duration pollInterval;
  final Duration resendCooldown;

  @override
  ConsumerState<VerifyEmailPage> createState() => _VerifyEmailPageState();
}

class _VerifyEmailPageState extends ConsumerState<VerifyEmailPage>
    with WidgetsBindingObserver {
  /// Accounts that were already sent a link while the app was open, so
  /// rebuilding this page doesn't mail them again.
  static final Set<String> _sentThisSession = {};

  Timer? _poll;
  Timer? _cooldownTicker;
  int _cooldownLeft = 0;
  bool _checking = false; // a check the user asked for: shows the spinner
  bool _polling = false; // a silent background check: never shows it
  bool _busy = false;
  bool _done = false;

  FirebaseAuth get _auth => ref.read(firebaseAuthProvider);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _poll = Timer.periodic(widget.pollInterval, (_) => _check(quiet: true));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final uid = _auth.currentUser?.uid;
      if (uid != null && _sentThisSession.add(uid)) _send(quiet: true);
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _poll?.cancel();
    _cooldownTicker?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _check(quiet: true);
  }

  void _toast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _startCooldown() {
    _cooldownTicker?.cancel();
    setState(() => _cooldownLeft = widget.resendCooldown.inSeconds);
    _cooldownTicker = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return t.cancel();
      setState(() => _cooldownLeft--);
      if (_cooldownLeft <= 0) t.cancel();
    });
  }

  Future<void> _send({bool quiet = false}) async {
    final user = _auth.currentUser;
    if (user == null || _cooldownLeft > 0) return;
    final l = AppLocalizations.of(context)!;
    final lang = Localizations.localeOf(context).languageCode;
    _startCooldown();
    try {
      // Mail the link in the app's language.
      await _auth.setLanguageCode(lang);
      await user.sendEmailVerification();
      if (!quiet) _toast(l.verifyEmailSent);
    } on FirebaseAuthException catch (e) {
      debugPrint('sendEmailVerification failed: ${e.code}');
      _toast(e.code == 'too-many-requests'
          ? l.verifyEmailTooMany
          : l.verifyEmailFailed);
    } catch (e) {
      debugPrint('sendEmailVerification failed: $e');
      _toast(l.verifyEmailFailed);
    }
  }

  Future<void> _check({bool quiet = false}) async {
    if (_done || _busy || _checking || (quiet && _polling)) return;
    final user = _auth.currentUser;
    if (user == null) return;
    final l = AppLocalizations.of(context)!;
    if (quiet) {
      _polling = true;
    } else {
      setState(() => _checking = true);
    }
    try {
      await user.reload();
      final fresh = _auth.currentUser;
      if (fresh != null && fresh.emailVerified) {
        _done = true;
        _poll?.cancel();
        // Refresh the ID token so it carries email_verified: true.
        try {
          await fresh.getIdToken(true);
        } catch (_) {}
        widget.onVerified();
        return;
      }
      if (!quiet) _toast(l.verifyEmailNotYet);
    } on FirebaseAuthException catch (e) {
      // The account was deleted or disabled elsewhere.
      // After an email change Firebase ends the session (user-token-expired):
      // sign out so they sign in with the new address.
      if (const {'user-token-expired', 'user-not-found', 'user-disabled'}
          .contains(e.code)) {
        await widget.onSignOut();
        return;
      }
      if (!quiet) _toast(l.verifyEmailFailed);
    } catch (_) {
      if (!quiet) _toast(l.verifyEmailFailed);
    } finally {
      if (quiet) {
        _polling = false;
      } else {
        _checking = false;
        if (mounted) setState(() {});
      }
    }
  }

  Future<void> _startOver() async {
    final l = AppLocalizations.of(context)!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.verifyEmailWrong),
        content: Text(l.verifyEmailWrongConfirm),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l.cancel)),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l.verifyEmailWrongAction)),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _busy = true);
    _poll?.cancel();
    try {
      // The onUserDelete Cloud Function removes the profile with it, which
      // also frees the name and handler for the new sign-up.
      await _auth.currentUser?.delete();
    } on FirebaseAuthException catch (e) {
      // Signed up a while ago: Firebase wants a fresh sign-in to delete.
      // Signing out still lets them sign up again with the right address.
      debugPrint('Delete unverified account failed: ${e.code}');
    } catch (e) {
      debugPrint('Delete unverified account failed: $e');
    }
    await widget.onSignOut();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final email = _auth.currentUser?.email ?? '';

    return Scaffold(
      backgroundColor: SudanWallpaper.backgroundOf(context),
      body: SudanWallpaper(
        child: SafeArea(
          child: WebMaxWidth(
            maxWidth: 480,
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Icon(Icons.mark_email_unread_outlined,
                        size: 72, color: theme.colorScheme.primary),
                    const SizedBox(height: 16),
                    Text(
                      l.verifyEmailTitle,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      l.verifyEmailBody,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 8),
                    // The address on its own line, left to right even in
                    // Arabic, so a typo is easy to spot.
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: SelectableText(
                        email,
                        key: const Key('verify-email-address'),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      l.verifyEmailCheckSpam,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 28),
                    FilledButton(
                      onPressed: _busy || _checking ? null : () => _check(),
                      child: _checking
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2))
                          : Text(l.verifyEmailDone),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed:
                          _busy || _cooldownLeft > 0 ? null : () => _send(),
                      child: Text(_cooldownLeft > 0
                          ? l.verifyEmailResendIn(_cooldownLeft)
                          : l.verifyEmailResend),
                    ),
                    const SizedBox(height: 20),
                    TextButton(
                      onPressed:
                          _busy ? null : () => showChangeEmailDialog(context),
                      child: Text(l.changeEmail),
                    ),
                    TextButton(
                      onPressed: _busy ? null : _startOver,
                      child: Text(l.verifyEmailWrong),
                    ),
                    TextButton(
                      onPressed: _busy ? null : () => widget.onSignOut(),
                      child: Text(l.logout),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
