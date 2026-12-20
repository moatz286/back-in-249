import 'package:back_in_249/features/settings/pages/language_selection.dart';
import 'package:back_in_249/features/settings/pages/blocked_accounts_page.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:back_in_249/core/localization/app_localizations.dart';
import 'package:back_in_249/features/profile/providers/profile_provider.dart';
import 'package:back_in_249/core/theme/theme_provider.dart';
import 'package:back_in_249/features/auth/providers/user_provider.dart';
import 'package:back_in_249/features/auth/widgets/change_email_dialog.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUserId = FirebaseAuth.instance.currentUser?.uid ?? '';
    final profileState = ref.watch(profileProvider(currentUserId));

    final profileNotifier = ref.read(profileProvider(currentUserId).notifier);
    final currentPrivacy = profileState.userDetails?['isPrivate'] ?? false;
    final localizations = AppLocalizations.of(context);
    final themeState = ref.watch(themeProvider);
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: themeState.isDarkMode
          ? theme.appBarTheme.backgroundColor
          : theme.cardColor,
      appBar: AppBar(
        title: Text(localizations!.settings),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            // Add more settings options here as needed
            ListTile(
              title: Text(localizations.language),
              trailing: const Icon(Icons.language),
              onTap: () {
                // Navigate to account settings page
                Navigator.of(context).push(
                    MaterialPageRoute(builder: (ctx) => LanguageSelection()));
              },
            ),
            ListTile(
              title: Text(localizations.blockedAccounts),
              trailing: const Icon(Icons.block_outlined),
              onTap: () {
                Navigator.of(context).push(MaterialPageRoute(
                    builder: (ctx) => const BlockedAccountsPage()));
              },
            ),
            ListTile(
              title: Text(localizations.mutedAccounts),
              trailing: const Icon(Icons.volume_off_outlined),
              onTap: () {
                Navigator.of(context).push(MaterialPageRoute(
                    builder: (ctx) => const BlockedAccountsPage(muted: true)));
              },
            ),
            // Email accounts only: a Google account's address is Google's.
            if (canChangeEmail(FirebaseAuth.instance.currentUser))
              ListTile(
                title: Text(localizations.changeEmail),
                subtitle: Text(
                  FirebaseAuth.instance.currentUser?.email ?? '',
                  textDirection: TextDirection.ltr,
                ),
                trailing: const Icon(Icons.alternate_email),
                onTap: () => showChangeEmailDialog(context),
              ),
            ListTile(
              title: Text(localizations.delete_account),
              trailing: const Icon(Icons.delete_outline_sharp, color: Colors.redAccent,),
              onTap: () => _confirmDeleteAccount(context, ref),
            ),
            SwitchListTile.adaptive(
              activeThumbColor:
                  theme.colorScheme.primary, // Color when the switch is on
              inactiveThumbColor: themeState.isDarkMode
                  ? Colors.grey[
                      400] // Thumb color when the switch is off (dark mode)
                  : Colors.grey[
                      600], // Thumb color when the switch is off (light mode)
              inactiveTrackColor: themeState.isDarkMode
                  ? Colors.grey[
                      600] // Track color when the switch is off (dark mode)
                  : Colors.grey[
                      400], // Track color when the switch is off (light mode)
              title: Text(
                localizations.privateAccount,
                style: TextStyle(
                  color:
                      themeState.isDarkMode ? Colors.white : theme.primaryColor,
                ),
              ),
              value: currentPrivacy,
              onChanged: (newValue) async {
                if (!context.mounted) return;
                await ref
                    .read(userProvider.notifier)
                    .togglePrivacy(currentUserId);

                // Force refresh the profile data
                await profileNotifier.refreshProfile();

                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      newValue
                          ? localizations.accountSetPrivate
                          : localizations.accountSetPublic,
                    ),
                  ),
                );
              },
              secondary: Icon(
                Icons.lock,
                color:
                    themeState.isDarkMode ? Colors.white : theme.primaryColor,
              ),
            ),
            ListTile(
              onTap: () async {
                // signOut() pops this page and returns to the login screen.
                await ref.read(userProvider.notifier).signOut(ref);
              },
              leading:
                  const Icon(Icons.logout, color: Colors.red),
              title: Text(
                localizations.logout,
                style: TextStyle(
                  color: themeState.isDarkMode
                      ? Colors.white
                      : theme.textTheme.bodyLarge!.color,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDeleteAccount(BuildContext context, WidgetRef ref) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    final usesPassword =
        user.providerData.any((p) => p.providerId == 'password');
    final password = await showDialog<String>(
      context: context,
      builder: (_) => _DeleteAccountDialog(askPassword: usesPassword),
    );
    if (password == null || !context.mounted) return;

    final l = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref
          .read(userProvider.notifier)
          .deleteAccount(ref, password: password);
    } on FirebaseAuthException catch (e) {
      final wrong = e.code == 'wrong-password' ||
          e.code == 'invalid-credential' ||
          e.code == 'invalid-login-credentials';
      messenger.showSnackBar(SnackBar(
          content: Text(wrong ? l.deleteAccountWrongPassword : l.deleteAccountFailed)));
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l.deleteAccountFailed)));
    }
  }
}

/// Asks for confirmation (and the password for email accounts). Pops with the
/// password ('' for Google accounts) or null when cancelled.
class _DeleteAccountDialog extends StatefulWidget {
  const _DeleteAccountDialog({required this.askPassword});
  final bool askPassword;

  @override
  State<_DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<_DeleteAccountDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(l.deleteAccountTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.deleteAccountBody),
          if (widget.askPassword) ...[
            const SizedBox(height: 16),
            TextField(
              controller: _controller,
              obscureText: true,
              autofocus: true,
              autofillHints: const [AutofillHints.password],
              decoration: InputDecoration(labelText: l.deleteAccountPasswordHint),
              onChanged: (_) => setState(() {}),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l.cancel),
        ),
        TextButton(
          style: TextButton.styleFrom(foregroundColor: Colors.red.shade800),
          onPressed: widget.askPassword && _controller.text.isEmpty
              ? null
              : () => Navigator.pop(context, _controller.text),
          child: Text(l.deleteAccountConfirm),
        ),
      ],
    );
  }
}
