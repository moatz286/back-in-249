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

const _lightPrimary = Color(0xFF007229);
const _lightAppBar = Color(0xFF31C48D);
const _lightCard = Color(0xFFC9EFC7);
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
    bodyLarge: TextStyle(color: Color(0xFF398378)),
    headlineLarge: TextStyle(color: Color(0xFF31C48D)),
    // Add more styles if needed
  ),
  cardColor: _lightCard,
  dividerColor: _divider,
  colorScheme:
      ColorScheme.fromSwatch().copyWith(secondary: _lightAppBar),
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

const _darkPrimary = Color(0xFF398378);
const _darkAppBar = Color(0xFF398378);
const _darkCard = Color(0xFF31C48D);
const _darkBackground = Color(0xFF202020);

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
  colorScheme: ColorScheme.fromSwatch(brightness: Brightness.dark)
      .copyWith(secondary: _darkCard),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: _darkCard,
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
      borderSide: const BorderSide(color: _darkPrimary),
    ),
    filled: true,
    fillColor: _darkBackground,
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
    contentTextStyle: const TextStyle(color: Colors.white),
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
