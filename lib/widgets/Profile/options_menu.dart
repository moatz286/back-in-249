import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:provider/provider.dart';

import '../../providers/theme_provider.dart';
import '../../providers/user_provider.dart';
import '../../widgets/Profile/edit_profile.dart';

void showOptionsMenu(BuildContext context, UserProvider userProvider) {
  final localizations = AppLocalizations.of(context);
  final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final theme = Theme.of(context);
  showModalBottomSheet(
    context: context,
    backgroundColor: themeProvider.isDarkMode ? theme.appBarTheme.backgroundColor : theme.colorScheme.surface, // Match background color with theme
    elevation: 10.0, // Added elevation for depth
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20.0)), // Rounded top corners
    ),
    builder: (BuildContext context) {
      
      return SizedBox(
        height: 300, // Increased height for better spacing and comfort
        child: Padding(
          padding: const EdgeInsets.all(16.0), // Consistent padding around the entire content
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: <Widget>[
              Text(
                localizations!.accountSettings, // Title for the modal
                style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 20), // Add space between title and switch
              SwitchListTile(
                activeColor: theme.colorScheme.primary, // Primary color for switch
                title:  Text(localizations.privateAccount,style: TextStyle(color: themeProvider.isDarkMode ? Colors.white : theme.primaryColor)),
                value: userProvider.userModel?.isPrivate ?? false,
                
                onChanged: (newValue) async {
                  await userProvider.togglePrivacy(userProvider.userModel!.id);
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        newValue ? localizations.editProfile
 : 'Account set to public',
                      ),
                      duration: const Duration(seconds: 2),
                    ),
                  );
                },
                secondary:  Icon(Icons.lock, color: themeProvider.isDarkMode ? Colors.white : theme.primaryColor), // Icon color
              ),
              const Divider(color: Colors.grey), // Divider color for consistency
              const SizedBox(height: 10), // Space after the divider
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
                child:  ListTile(
                  leading:  Icon(Icons.edit, color: themeProvider.isDarkMode ? Colors.white : Colors.blue), // Color for edit icon
                  title: Text(localizations.editProfile,style: TextStyle(color: themeProvider.isDarkMode ? Colors.white : theme.primaryColor),
),
                ),
              ),
              ListTile(
                onTap: () async {
                await userProvider.signOut();
                
                if (!context.mounted) return;
                Navigator.of(context).pop();
              },
                leading: const Icon(Icons.exit_to_app_outlined, color: Colors.red), // Color for exit icon
                title: Text(
                  localizations.logout,
                  style:  TextStyle(color: themeProvider.isDarkMode ? Colors.white : Colors.redAccent), // Red color for logout option
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}