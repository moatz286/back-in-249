import 'package:back_in_249/core/localization/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:back_in_249/core/localization/language_provider.dart';

class LanguageSelection extends ConsumerWidget {
  const LanguageSelection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final currentLocale = ref.watch(currentLocaleProvider);
    final languageNotifier = ref.read(languageProvider.notifier);
    final local = AppLocalizations.of(context);
    
    String selectedLanguage = currentLocale.languageCode;

    return Scaffold(
      backgroundColor: theme.cardColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
      
              // Title
              Center(
                child: Text(
                  local!.language,
                  style: TextStyle(
                    color: theme.primaryColor,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 40),
      
              Text(
                local.suggested,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
      
              // English option
              _buildLanguageOption(
                title: "English",
                value: 'en',
                groupValue: selectedLanguage,
                onChanged: (val) {
                  languageNotifier.changeLanguageByCode(val);
                  // Optional: You can add a snackbar or toast here
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Language changed to English')),
                  );
                },
                textColor: Colors.white,
              ),
      
              // Arabic option
              _buildLanguageOption(
                title: "Arabic",
                value: 'ar',
                groupValue: selectedLanguage,
                onChanged: (val) {
                  languageNotifier.changeLanguageByCode(val);
                  // Optional: You can add a snackbar or toast here
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('تم تغيير اللغة إلى العربية')),
                  );
                },
                textColor: Colors.white,
              ),
      
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLanguageOption({
    required String title,
    required String value,
    required String groupValue,
    required ValueChanged<String> onChanged,
    required Color textColor,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title,
            style: TextStyle(color: textColor, fontSize: 16, height: 1.8)),
            RadioGroup(onChanged: (val) {
              onChanged;
            }, child: SizedBox())
        
      ],
    );
  }
}