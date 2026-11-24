import 'package:back_in_249/core/localization/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:back_in_249/core/navigation/pages_provider.dart';
import 'package:back_in_249/features/profile/providers/profile_provider.dart';
import 'package:back_in_249/core/theme/theme_provider.dart';
import 'package:back_in_249/features/auth/providers/user_provider.dart';
import 'package:back_in_249/features/profile/widgets/edit_profile.dart';

void showOptionsMenu(BuildContext context, WidgetRef ref, String uid) {
  final localizations = AppLocalizations.of(context);
  final theme = Theme.of(context);
  if (!context.mounted) return;
  final themeState = ref.watch(themeProvider);
  final profileState = ref.watch(profileProvider(uid));
  ref.read(pageControllerProvider.notifier);

  showModalBottomSheet(
    context: context,
    backgroundColor: themeState.isDarkMode
        ? theme.appBarTheme.backgroundColor
        : theme.colorScheme.surface,
    elevation: 10.0,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20.0)),
    ),
    builder: (BuildContext context) {
      return Consumer(builder: (context, ref, _) {
        final profileNotifier = ref.read(profileProvider(uid).notifier);
        final currentPrivacy = profileState.userDetails?['isPrivate'] ?? false;
        return SizedBox(
          height: 300,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: <Widget>[
                Text(
                  localizations!.accountSettings,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),
                SwitchListTile(
                  activeThumbColor:
                      theme.primaryColor, // Color when the switch is on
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
                      color: themeState.isDarkMode
                          ? Colors.white
                          : theme.primaryColor,
                    ),
                  ),
                  value: currentPrivacy,
                  onChanged: (newValue) async {
                    if (!context.mounted) return;
                    Navigator.of(context).pop();
                    await ref.read(userProvider.notifier).togglePrivacy(uid);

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
                    color: themeState.isDarkMode
                        ? Colors.white
                        : theme.primaryColor,
                  ),
                ),
                const Divider(color: Colors.grey),
                const SizedBox(height: 10),
                InkWell(
                  onTap: () {
                    Navigator.of(context).pop();
                    if (!context.mounted) return;
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const EditProfilePage(),
                      ),
                    );
                  },
                  child: ListTile(
                    enabled: profileState.userDetails!['isPrivate'],
                    leading: Icon(Icons.edit,
                        color: themeState.isDarkMode
                            ? Colors.white
                            : theme.primaryColor),
                    title: Text(
                      localizations.editProfile,
                      style: TextStyle(
                          color: themeState.isDarkMode
                              ? Colors.white
                              : theme.primaryColor),
                    ),
                  ),
                ),
                ListTile(
                  onTap: () async {
                    if (context.mounted) {
                      await ref.read(userProvider.notifier).signOut(ref);
                      if (!context.mounted) return;
                      Navigator.of(context).pop();
                    }
                  },
                  leading:
                      const Icon(Icons.exit_to_app_outlined, color: Colors.red),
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
      });
    },
  );
}
