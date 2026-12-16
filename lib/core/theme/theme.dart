import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Shared spacing scale, used instead of ad hoc numbers (4/8/10/12/16/18/20
/// recurred independently across the app before this).
class AppSpacing {
  AppSpacing._();
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
}

/// Shared border-radius scale, replacing the ad hoc 6/8/10/12/15/16/20/25
/// values that recurred independently across the app before this.
class AppRadius {
  AppRadius._();
  static const double small = 8;
  static const double medium = 12;
  static const double large = 16;
}

/// The brand palette, exposed so tests can guard WCAG contrast
/// (test/theme_contrast_test.dart). Change colors here, not inline.
class AppColors {
  AppColors._();
  static const lightPrimary = Color(0xFF007229);
  static const lightAppBar = Color(0xFF0F7D52);
  static const lightCard = Color(0xFFC9EFC7);
  static const lightText = Color(0xFF2F6F65);
  static const darkPrimary = Color(0xFF4DB6A4);
  static const darkAppBar = Color(0xFF2A7468);
  static const darkAccent = Color(0xFF31C48D);
  static const darkBackground = Color(0xFF202020);
}

const _lightPrimary = AppColors.lightPrimary;
// Darkened from 0xFF31C48D: white text on that green was only 2.2:1 (WCAG AA needs 4.5:1).
const _lightAppBar = AppColors.lightAppBar;
const _lightCard = AppColors.lightCard;
const _divider = Color(0xFFADBFB8);

// Define light theme
final ThemeData lightTheme = ThemeData(
  fontFamily: GoogleFonts.notoSans().fontFamily,
  primaryColor: _lightPrimary,
  scaffoldBackgroundColor: Colors.white,
  appBarTheme: const AppBarTheme(
    backgroundColor: _lightAppBar,
    iconTheme: IconThemeData(color: Colors.white),
    titleTextStyle: TextStyle(color: Colors.white, fontSize: 20),
  ),
  textTheme: const TextTheme(
    bodyLarge: TextStyle(color: AppColors.lightText), // 4.65:1 on the card green
    headlineLarge: TextStyle(color: Color(0xFF0F7D52)),
    // Add more styles if needed
  ),
  cardColor: _lightCard,
  dividerColor: _divider,
  colorScheme: ColorScheme.fromSwatch().copyWith(
    primary: _lightPrimary,
    onPrimary: Colors.white,
    secondary: _lightAppBar,
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      backgroundColor: _lightPrimary,
      foregroundColor: Colors.white,
    ),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: _lightPrimary,
      foregroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.large),
      ),
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg, vertical: AppSpacing.md),
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.large),
      borderSide: const BorderSide(color: _lightAppBar),
    ),
    filled: true,
    fillColor: Colors.white,
    hintStyle: const TextStyle(color: Color(0xFF5F7A74)),
    labelStyle: const TextStyle(color: Color(0xFF4F6B65)),
    floatingLabelStyle: const TextStyle(color: _lightPrimary),
  ),
  cardTheme: CardThemeData(
    color: _lightCard,
    elevation: 1,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.large),
    ),
  ),
  snackBarTheme: SnackBarThemeData(
    backgroundColor: _lightAppBar,
    contentTextStyle: const TextStyle(color: Colors.white),
    behavior: SnackBarBehavior.floating,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.small),
    ),
  ),
  dialogTheme: DialogThemeData(
    backgroundColor: Colors.white,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.large),
    ),
  ),
);

const _darkPrimary = AppColors.darkPrimary;
const _darkAppBar = AppColors.darkAppBar;
const _darkCard = AppColors.darkAccent;
const _darkBackground = AppColors.darkBackground;

// Define dark theme
final ThemeData darkTheme = ThemeData(
  fontFamily: GoogleFonts.notoSans().fontFamily,
  primaryColor: _darkPrimary,
  // Was previously `.withValues(alpha: 0.1)` -- a near-transparent
  // background that made dark mode render washed out. Fully opaque here.
  scaffoldBackgroundColor: _darkBackground,
  appBarTheme: const AppBarTheme(
    backgroundColor: _darkAppBar,
    iconTheme: IconThemeData(color: Colors.white),
    titleTextStyle: TextStyle(color: Colors.white, fontSize: 20),
  ),
  textTheme: const TextTheme(
    bodyLarge: TextStyle(color: Colors.white),
    headlineLarge: TextStyle(color: Color(0xFFC9EFC7)),
  ),
  cardColor: _darkCard,
  dividerColor: _divider,
  colorScheme: ColorScheme.fromSwatch(brightness: Brightness.dark).copyWith(
    primary: _darkCard,
    onPrimary: _darkBackground,
    secondary: _darkCard,
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      backgroundColor: _darkCard,
      foregroundColor: _darkBackground,
    ),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: _darkCard,
      foregroundColor: _darkBackground,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.large),
      ),
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg, vertical: AppSpacing.md),
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.large),
      borderSide: const BorderSide(color: _darkPrimary),
    ),
    filled: true,
    fillColor: _darkBackground,
    hintStyle: const TextStyle(color: Color(0xFF9DB8B1)),
    labelStyle: const TextStyle(color: Color(0xFFB5CCC6)),
  ),
  cardTheme: CardThemeData(
    color: const Color(0xFF2A2A2A),
    elevation: 1,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.large),
    ),
  ),
  snackBarTheme: SnackBarThemeData(
    backgroundColor: _darkCard,
    contentTextStyle: const TextStyle(color: _darkBackground),
    behavior: SnackBarBehavior.floating,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.small),
    ),
  ),
  dialogTheme: DialogThemeData(
    backgroundColor: const Color(0xFF2A2A2A),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.large),
    ),
  ),
);
