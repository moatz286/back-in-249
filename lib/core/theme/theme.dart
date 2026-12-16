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

  /// Inactive icons on the sand background (4.5:1+, WCAG AA).
  static const muted = Color(0xFF75664D);

  /// Inactive icons on the dark background.
  static const mutedDark = Color(0xFF9DB8B1);
}

/// The theme's working colors, exposed so tests can guard WCAG contrast
/// (test/theme_contrast_test.dart). Change colors here, not inline.
class AppColors {
  AppColors._();
  static const lightPrimary = BrandColors.teal;
  static const lightAppBar = BrandColors.teal;
  static const lightCard = BrandColors.sand;
  static const lightText = BrandColors.teal;
  static const darkPrimary = Color(0xFF4DB6A4);
  static const darkAppBar = BrandColors.tealDark;
  static const darkAccent = Color(0xFF4DB6A4);
  static const darkBackground = BrandColors.ink;
}

const _lightPrimary = AppColors.lightPrimary;
const _lightAppBar = AppColors.lightAppBar;
const _lightCard = AppColors.lightCard;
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
  ),
  textTheme: const TextTheme(
    bodyLarge: TextStyle(color: AppColors.lightText),
    headlineLarge: TextStyle(color: BrandColors.terracotta),
    // Add more styles if needed
  ),
  cardColor: _lightCard,
  dividerColor: _divider,
  colorScheme: ColorScheme.fromSwatch().copyWith(
    primary: _lightPrimary,
    onPrimary: Colors.white,
    secondary: BrandColors.terracotta,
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

const _darkPrimary = AppColors.darkPrimary;
const _darkAppBar = AppColors.darkAppBar;
const _darkAccent = AppColors.darkAccent;
const _darkBackground = AppColors.darkBackground;
const _darkSurface = Color(0xFF1B2E2B);
// Pages and cards that use `cardColor` as a surface: dark, so text stays readable.
const _darkCard = _darkSurface;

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
    headlineLarge: TextStyle(color: BrandColors.sand),
  ),
  cardColor: _darkCard,
  dividerColor: _divider,
  colorScheme: ColorScheme.fromSwatch(brightness: Brightness.dark).copyWith(
    primary: _darkAccent,
    onPrimary: _darkBackground,
    secondary: BrandColors.terracottaLight,
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      backgroundColor: _darkAccent,
      foregroundColor: _darkBackground,
    ),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: _darkAccent,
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
    color: _darkSurface,
    elevation: 1,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.large),
    ),
  ),
  snackBarTheme: SnackBarThemeData(
    backgroundColor: _darkAccent,
    contentTextStyle: const TextStyle(color: _darkBackground),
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
