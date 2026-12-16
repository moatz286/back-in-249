import 'package:back_in_249/core/localization/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:back_in_249/core/localization/language_provider.dart';
import 'package:back_in_249/core/theme/theme.dart';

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
      
              _buildLanguageOption(
                context: context,
                title: 'English',
                value: 'en',
                groupValue: selectedLanguage,
                onChanged: languageNotifier.changeLanguageByCode,
              ),
              _buildLanguageOption(
                context: context,
                title: 'العربية',
                value: 'ar',
                groupValue: selectedLanguage,
                onChanged: languageNotifier.changeLanguageByCode,
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLanguageOption({
    required BuildContext context,
    required String title,
    required String value,
    required String groupValue,
    required ValueChanged<String> onChanged,
  }) {
    final selected = value == groupValue;
    final theme = Theme.of(context);
    final color = theme.brightness == Brightness.dark
        ? Colors.white
        : AppColors.lightText;
    return Semantics(
      button: true,
      selected: selected,
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        minVerticalPadding: 12,
        title: Text(title,
            style: TextStyle(
                color: color,
                fontSize: 16,
                fontWeight: selected ? FontWeight.bold : FontWeight.normal)),
        trailing: selected ? Icon(Icons.check_circle, color: color) : null,
        onTap: () => onChanged(value),
      ),
    );
  }
}
