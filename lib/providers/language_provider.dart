import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:shared_preferences/shared_preferences.dart';

// --- Supported Locales Configuration ---
const List<String> supportedLanguageCodes = ['en', 'ar'];
const Locale defaultLocale = Locale('en', '');


// Language state
class LanguageState {
  final Locale locale;
  
  LanguageState(this.locale);
  
  LanguageState copyWith({Locale? locale}) {
    return LanguageState(locale ?? this.locale);
  }
}

// Language provider
final languageProvider = StateNotifierProvider<LanguageNotifier, LanguageState>(
  (ref) => LanguageNotifier(),
);

class LanguageNotifier extends StateNotifier<LanguageState> {
  // Determine the best initial locale based on device and supported list.
  static Locale _getInitialLocale() {
    // Get the device's current preferred locale
    final deviceLocale = WidgetsBinding.instance.platformDispatcher.locale;
    final deviceLanguageCode = deviceLocale.languageCode;

    // Check if the device's language is supported
    if (supportedLanguageCodes.contains(deviceLanguageCode)) {
      return Locale(deviceLanguageCode, '');
    }

    // Otherwise, use the default locale ('en')
    return defaultLocale;
  }

  // Initialize the state with the determined initial locale (device's locale or 'en')
  LanguageNotifier() : super(LanguageState(_getInitialLocale())) {
    _loadSavedLanguage();
  }

  Future<void> _loadSavedLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    
    // 1. Check if a language is explicitly saved
    final savedLanguageCode = prefs.getString('language');

    if (savedLanguageCode != null && supportedLanguageCodes.contains(savedLanguageCode)) {
      // If a valid language is saved, use it
      state = state.copyWith(locale: Locale(savedLanguageCode, ''));
    } else {
      // 2. No valid saved language, so use the initial locale determined 
      //    in the constructor (device's locale if supported, or 'en').
      final initialLocale = _getInitialLocale();
      
      // Save this initial determination to SharedPreferences for consistency
      await prefs.setString('language', initialLocale.languageCode);
      
      // Update state if it wasn't already set to the initial locale
      state = state.copyWith(locale: initialLocale);
    }
  }

  Future<void> changeLanguage(Locale locale) async {
    // Only allow changing to supported locales
    if (!supportedLanguageCodes.contains(locale.languageCode)) {
      return; 
    }
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language', locale.languageCode);
    state = state.copyWith(locale: locale);
  }

  Future<void> changeLanguageByCode(String languageCode) async {
    // Only allow changing to supported language codes
    if (!supportedLanguageCodes.contains(languageCode)) {
      return;
    }
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language', languageCode);
    state = state.copyWith(locale: Locale(languageCode, ''));
  }
}

// Provider for accessing the current locale
final currentLocaleProvider = Provider<Locale>((ref) {
  return ref.watch(languageProvider).locale;
});