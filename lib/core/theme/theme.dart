import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:back_in_249/core/widgets/nubian_band.dart';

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

/// The brand palette, shared with the logo (tool/brand/build.py) and first
/// drawn from the earlier Nubian doorway logo: the teal
/// of a painted Nubian door, the sand and terracotta of mud-brick walls and
/// the Meroe pyramids, the gold of a Sudanese sunset and the blue of the Nile.
class BrandColors {
  BrandColors._();
  static const teal = Color(0xFF1E6B63);
  static const tealDark = Color(0xFF174F49);
  static const tealLight = Color(0xFF2E8A7E);
  static const sand = Color(0xFFF4E7CF);
  static const sandLight = Color(0xFFFBF7EF);
  static const terracotta = Color(0xFFC4512E);
  static const terracottaLight = Color(0xFFE9774F);
  static const gold = Color(0xFFE9A23B);
  static const nile = Color(0xFF2C7FA8);
  static const ink = Color(0xFF13211F);

  /// Inactive icons on the sand background.
  static const muted = Color(0xFFA8977A);

  /// The painted band along the bottom of every app bar.
  static const band = [terracotta, gold, sand];
}

const _lightPrimary = BrandColors.teal;
const _lightAppBar = BrandColors.teal;
const _lightCard = BrandColors.sand;
const _divider = Color(0xFFD9CBB0);

// Define light theme
final ThemeData lightTheme = ThemeData(
  fontFamily: GoogleFonts.notoSans().fontFamily,
  primaryColor: _lightPrimary,
  scaffoldBackgroundColor: BrandColors.sandLight,
  appBarTheme: const AppBarTheme(
    backgroundColor: _lightAppBar,
    iconTheme: IconThemeData(color: Colors.white),
    titleTextStyle: TextStyle(color: Colors.white, fontSize: 20),
    shape: NubianBandBorder(),
  ),
  textTheme: const TextTheme(
    bodyLarge: TextStyle(color: BrandColors.teal),
    headlineLarge: TextStyle(color: BrandColors.terracotta),
    // Add more styles if needed
  ),
  cardColor: _lightCard,
  dividerColor: _divider,
  colorScheme:
      ColorScheme.fromSwatch().copyWith(secondary: BrandColors.terracotta),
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
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.large),
      borderSide: const BorderSide(color: _lightPrimary, width: 2),
    ),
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

const _darkPrimary = BrandColors.tealLight;
const _darkAppBar = BrandColors.tealDark;
const _darkCard = BrandColors.tealLight;
const _darkBackground = BrandColors.ink;
const _darkSurface = Color(0xFF1B2E2B);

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
    shape: NubianBandBorder(),
  ),
  textTheme: const TextTheme(
    bodyLarge: TextStyle(color: Colors.white),
    headlineLarge: TextStyle(color: BrandColors.sand),
  ),
  cardColor: _darkCard,
  dividerColor: _divider,
  colorScheme: ColorScheme.fromSwatch(brightness: Brightness.dark)
      .copyWith(secondary: BrandColors.terracottaLight),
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
    color: _darkSurface,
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
    backgroundColor: _darkSurface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.large),
    ),
  ),
);
