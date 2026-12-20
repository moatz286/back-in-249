import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:back_in_249/core/localization/app_localizations.dart';
import 'package:back_in_249/features/auth/providers/auth_provider.dart';

/// Whether [user] can change their email here: only email/password accounts
/// (a Google account's address belongs to Google).
bool canChangeEmail(User? user) =>
    user != null && user.providerData.any((p) => p.providerId == 'password');

/// Asks for the new address and the current password, then has Firebase mail
/// a link to the new address. The email only changes once that link is
/// opened, so a typo in the new address can't lock anyone out. Firebase then
/// signs the account out everywhere, and the person signs in with the new
/// address. Shows the "check your new email" note itself; returns the new
/// address, or null if nothing was sent.
Future<String?> showChangeEmailDialog(BuildContext context) async {
  final sentTo = await showDialog<String>(
    context: context,
    builder: (_) => const ChangeEmailDialog(),
  );
  if (sentTo == null || !context.mounted) return sentTo;
  final l = AppLocalizations.of(context)!;
  await showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l.changeEmailSentTitle),
      content: Text(l.changeEmailSentBody(sentTo)),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: Text(MaterialLocalizations.of(ctx).okButtonLabel),
        ),
      ],
    ),
  );
  return sentTo;
}

class ChangeEmailDialog extends ConsumerStatefulWidget {
  const ChangeEmailDialog({super.key});

  @override
  ConsumerState<ChangeEmailDialog> createState() => _ChangeEmailDialogState();
}

class _ChangeEmailDialogState extends ConsumerState<ChangeEmailDialog> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  bool _hidePassword = true;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  String? _validateEmail(String? value) {
    final l = AppLocalizations.of(context)!;
    final v = (value ?? '').trim();
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v)) {
      return l.changeEmailInvalid;
    }
    final current = ref.read(firebaseAuthProvider).currentUser?.email ?? '';
    if (v.toLowerCase() == current.toLowerCase()) return l.changeEmailSame;
    return null;
  }

  Future<void> _submit() async {
    if (_busy || !(_formKey.currentState?.validate() ?? false)) return;
    final l = AppLocalizations.of(context)!;
    final lang = Localizations.localeOf(context).languageCode;
    final auth = ref.read(firebaseAuthProvider);
    final user = auth.currentUser;
    final current = user?.email;
    if (user == null || current == null) return;
    final newEmail = _email.text.trim();

    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      // Firebase wants a recent sign-in before changing the address.
      await user.reauthenticateWithCredential(EmailAuthProvider.credential(
          email: current, password: _password.text));
      await auth.setLanguageCode(lang);
      await user.verifyBeforeUpdateEmail(newEmail);
      if (mounted) Navigator.pop(context, newEmail);
    } on FirebaseAuthException catch (e) {
      debugPrint('Change email failed: ${e.code}');
      setState(() => _error = switch (e.code) {
            'wrong-password' || 'invalid-credential' =>
              l.changeEmailWrongPassword,
            'email-already-in-use' => l.changeEmailInUse,
            'invalid-email' => l.changeEmailInvalid,
            'too-many-requests' => l.verifyEmailTooMany,
            _ => l.verifyEmailFailed,
          });
    } catch (e) {
      debugPrint('Change email failed: $e');
      setState(() => _error = l.verifyEmailFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return AlertDialog(
      title: Text(l.changeEmail),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l.changeEmailHint, style: theme.textTheme.bodyMedium),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('change-email-new'),
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                autocorrect: false,
                textDirection: TextDirection.ltr,
                autofillHints: const [AutofillHints.email],
                decoration: InputDecoration(labelText: l.changeEmailNew),
                validator: _validateEmail,
              ),
              const SizedBox(height: 8),
              TextFormField(
                key: const Key('change-email-password'),
                controller: _password,
                obscureText: _hidePassword,
                textDirection: TextDirection.ltr,
                autofillHints: const [AutofillHints.password],
                decoration: InputDecoration(
                  labelText: l.changeEmailPassword,
                  suffixIcon: IconButton(
                    icon: Icon(_hidePassword
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined),
                    onPressed: () =>
                        setState(() => _hidePassword = !_hidePassword),
                  ),
                ),
                validator: (v) =>
                    (v ?? '').isEmpty ? l.changeEmailPasswordEmpty : null,
                onFieldSubmitted: (_) => _submit(),
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(_error!,
                    style: TextStyle(color: theme.colorScheme.error)),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.pop(context),
          child: Text(l.cancel),
        ),
        TextButton(
          onPressed: _busy ? null : _submit,
          child: _busy
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2))
              : Text(l.emailReminderSend),
        ),
      ],
    );
  }
}
