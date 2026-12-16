import 'package:back_in_249/features/settings/pages/language_selection.dart';
import 'package:back_in_249/features/settings/pages/blocked_accounts_page.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:back_in_249/core/localization/app_localizations.dart';
import 'package:back_in_249/features/profile/providers/profile_provider.dart';
import 'package:back_in_249/core/theme/theme_provider.dart';
import 'package:back_in_249/features/auth/providers/user_provider.dart';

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
              title: Text(localizations.notifications),
              trailing: const Icon(Icons.notifications_none_outlined),
              onTap: () {},
            ),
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
            ListTile(
              title: Text(localizations.delete_account),
              trailing: const Icon(Icons.delete_outline_sharp, color: Colors.redAccent,),
              onTap: () {},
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
                          ? 'Account set to private'
                          : 'Account set to public',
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
}
