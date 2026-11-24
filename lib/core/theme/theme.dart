import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// Define light theme
final ThemeData lightTheme = ThemeData(
  fontFamily: GoogleFonts.notoSans().fontFamily,
  primaryColor: const Color(0xFF007229),
  scaffoldBackgroundColor: Colors.white,
  appBarTheme: const AppBarTheme(
    backgroundColor: Color(0xFF31C48D),
    iconTheme: IconThemeData(color: Colors.white),
    titleTextStyle: TextStyle(color: Colors.white, fontSize: 20),
  ),
  textTheme: const TextTheme(
    bodyLarge: TextStyle(color: Color(0xFF398378)),
    headlineLarge: TextStyle(color: Color(0xFF31C48D)),
    // Add more styles if needed
  ),
  cardColor: const Color(0xFFC9EFC7),
  dividerColor: const Color(0xFFADBFB8),
  colorScheme:
      ColorScheme.fromSwatch().copyWith(secondary: const Color(0xFF31C48D)),
);

// Define dark theme
final ThemeData darkTheme = ThemeData(
  fontFamily: GoogleFonts.notoSans().fontFamily,

  primaryColor: const Color(0xFF398378),
  scaffoldBackgroundColor:
      const Color.fromARGB(255, 32, 32, 32).withValues(alpha: 0.1),
  appBarTheme: const AppBarTheme(
    backgroundColor: Color(0xFF398378),
    iconTheme: IconThemeData(color: Colors.white),
    titleTextStyle: TextStyle(color: Colors.white, fontSize: 20),
  ),
  inputDecorationTheme: const InputDecorationTheme(
    border: OutlineInputBorder(
      borderSide: BorderSide(color: Color(0xFF398378)),
    ),
  ),
  // elevatedButtonTheme: const ElevatedButtonThemeData(style: ButtonStyle(backgroundColor: WidgetStatePropertyAll())),
  textTheme: const TextTheme(
    bodyLarge: TextStyle(color: Colors.white),
    headlineLarge: TextStyle(color: Color(0xFFC9EFC7)),
  ),
  cardColor: const Color(0xFF31C48D),
  dividerColor: const Color(0xFFADBFB8),
  colorScheme:
      ColorScheme.fromSwatch().copyWith(secondary: const Color(0xFF31C48D)),
);
