import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:back_in_249/core/localization/app_localizations.dart';
import 'package:back_in_249/core/theme/theme.dart';
import 'package:back_in_249/features/auth/providers/auth_provider.dart';
import 'package:back_in_249/features/auth/widgets/change_email_dialog.dart';

/// Whether [user] should see the gentle reminder: an email/password account
/// (Google confirms addresses itself) that has not confirmed its address.
/// New accounts never get this far unconfirmed (see VerifyEmailPage), so in
/// practice these are accounts made before confirmation was required.
bool shouldRemindToVerify(User user) {
  if (user.emailVerified) return false;
  final providers = user.providerData.map((p) => p.providerId).toSet();
  return providers.contains('password') && !providers.contains('google.com');
}

/// A slim banner above the app asking older accounts to confirm their email,
/// so they can recover the account later. It never blocks anything: "Later"
/// hides it for [snooze], and it goes away for good once the address is
/// confirmed.
class EmailReminderBanner extends ConsumerStatefulWidget {
  const EmailReminderBanner({
    super.key,
    required this.child,
    this.snooze = const Duration(days: 7),
    this.onSignOut,
  });

  /// Signs out once Firebase has ended the session, which it does after the
  /// email is changed (the person then signs in with the new address).
  final Future<void> Function()? onSignOut;

  final Widget child;
  final Duration snooze;

  static String snoozeKey(String uid) => 'emailReminderSnoozedUntil_$uid';

  @override
  ConsumerState<EmailReminderBanner> createState() =>
      _EmailReminderBannerState();
}

class _EmailReminderBannerState extends ConsumerState<EmailReminderBanner>
    with WidgetsBindingObserver {
  bool _visible = false;
  bool _sent = false;
  bool _busy = false;

  /// The new address a change-email link was sent to, if any.
  String? _pendingEmail;

  FirebaseAuth get _auth => ref.read(firebaseAuthProvider);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _decide();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // People come back from their mail app after tapping the link.
    if (state == AppLifecycleState.resumed &&
        _visible &&
        (_sent || _pendingEmail != null)) {
      _check(quiet: true);
    }
  }

  Future<void> _decide() async {
    final user = _auth.currentUser;
    if (user == null || !shouldRemindToVerify(user)) return;
    final prefs = await SharedPreferences.getInstance();
    final until = prefs.getInt(EmailReminderBanner.snoozeKey(user.uid)) ?? 0;
    if (DateTime.now().millisecondsSinceEpoch < until) return;
    if (mounted) setState(() => _visible = true);
  }

  void _toast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _later() async {
    final user = _auth.currentUser;
    setState(() => _visible = false);
    if (user == null) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(EmailReminderBanner.snoozeKey(user.uid),
        DateTime.now().add(widget.snooze).millisecondsSinceEpoch);
  }

  Future<void> _send() async {
    final user = _auth.currentUser;
    if (user == null || _busy) return;
    final l = AppLocalizations.of(context)!;
    final lang = Localizations.localeOf(context).languageCode;
    setState(() => _busy = true);
    try {
      await _auth.setLanguageCode(lang);
      await user.sendEmailVerification();
      if (mounted) setState(() => _sent = true);
    } on FirebaseAuthException catch (e) {
      _toast(e.code == 'too-many-requests'
          ? l.verifyEmailTooMany
          : l.verifyEmailFailed);
    } catch (_) {
      _toast(l.verifyEmailFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _check({bool quiet = false}) async {
    final user = _auth.currentUser;
    if (user == null || _busy) return;
    final l = AppLocalizations.of(context)!;
    setState(() => _busy = true);
    try {
      await user.reload();
      final fresh = _auth.currentUser;
      if (fresh != null && fresh.emailVerified) {
        try {
          await fresh.getIdToken(true);
        } catch (_) {}
        if (mounted) setState(() => _visible = false);
        _toast(l.emailReminderConfirmed);
      } else if (!quiet) {
        _toast(l.verifyEmailNotYet);
      }
    } on FirebaseAuthException catch (e) {
      // The email was changed (or the account removed): Firebase ended this
      // session, so sign out and let them sign in again.
      if (const {'user-token-expired', 'user-not-found', 'user-disabled'}
          .contains(e.code)) {
        await widget.onSignOut?.call();
        return;
      }
      if (!quiet) _toast(l.verifyEmailFailed);
    } catch (_) {
      if (!quiet) _toast(l.verifyEmailFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _changeEmail() async {
    final sentTo = await showChangeEmailDialog(context);
    if (sentTo != null && mounted) setState(() => _pendingEmail = sentTo);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final show = _visible && l != null;
    final dark = Theme.of(context).brightness == Brightness.dark;
    // Sand with teal text in light mode, teal with white in dark mode (a step
    // lighter than the dark app bar, so the two don't merge):
    // both well above 4.5:1.
    final bg = dark ? BrandColors.teal : BrandColors.sand;
    final fg = dark ? Colors.white : BrandColors.teal;
    final email = _auth.currentUser?.email ?? '';

    return Column(
      children: [
        AnimatedSize(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          child: show
              ? Material(
                  key: const Key('email-reminder-banner'),
                  color: bg,
                  child: SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                          16, 10, 8, 4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(top: 2),
                                child: Icon(Icons.mark_email_unread_outlined,
                                    size: 20, color: fg),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _pendingEmail != null
                                          ? l.emailReminderChangePending
                                          : _sent
                                              ? l.emailReminderSentText
                                              : l.emailReminderText,
                                      style: TextStyle(
                                          color: fg,
                                          fontSize: 13.5,
                                          height: 1.35),
                                    ),
                                    const SizedBox(height: 2),
                                    // Shown so a mistyped address is obvious.
                                    Directionality(
                                      textDirection: TextDirection.ltr,
                                      child: Text(
                                        _pendingEmail ?? email,
                                        style: TextStyle(
                                            color: fg,
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w700),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          Wrap(
                            alignment: WrapAlignment.end,
                            children: [
                              TextButton(
                                onPressed: _busy ? null : _changeEmail,
                                style: TextButton.styleFrom(foregroundColor: fg),
                                child: Text(l.changeEmail),
                              ),
                              TextButton(
                                onPressed: _busy ? null : _later,
                                style: TextButton.styleFrom(foregroundColor: fg),
                                child: Text(l.emailReminderLater),
                              ),
                              TextButton(
                                onPressed: _busy
                                    ? null
                                    : (_sent || _pendingEmail != null
                                        ? () => _check()
                                        : _send),
                                style: TextButton.styleFrom(
                                    foregroundColor: fg,
                                    // Keep the app font; only the weight
                                    // changes.
                                    textStyle: Theme.of(context)
                                        .textTheme
                                        .labelLarge
                                        ?.copyWith(
                                            fontWeight: FontWeight.w700)),
                                child: Text(_sent || _pendingEmail != null
                                    ? l.emailReminderDone
                                    : l.emailReminderSend),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              : const SizedBox(width: double.infinity),
        ),
        Expanded(
          // The banner already covers the status bar when shown, so the app
          // below must not add that inset a second time.
          child: MediaQuery.removePadding(
            context: context,
            removeTop: show,
            child: widget.child,
          ),
        ),
      ],
    );
  }
}
