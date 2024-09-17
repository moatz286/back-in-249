import 'package:flutter/material.dart';

final ThemeData lightTheme = ThemeData(
  primaryColor: const Color(0xFF31C48D),
  scaffoldBackgroundColor: Colors.white,
  appBarTheme: const AppBarTheme(
    backgroundColor: Color(0xFF31C48D),
    iconTheme: IconThemeData(color: Colors.white),
    titleTextStyle: TextStyle(color: Colors.white, fontSize: 20),
  ),
  textTheme: const TextTheme(
    bodyLarge: TextStyle(color: Color(0xFF398378)),
    headlineLarge: TextStyle(color: Color(0xFF31C48D)),
  ),
  cardColor: const Color(0xFFC9EFC7),
  dividerColor: const Color(0xFFADBFB8), colorScheme: ColorScheme.fromSwatch().copyWith(secondary: const Color(0xFF31C48D)),
);

// Define dark theme
final ThemeData darkTheme = ThemeData(
  primaryColor: const Color(0xFF398378),
  scaffoldBackgroundColor: const Color(0xFF121212),
  appBarTheme: const AppBarTheme(
    backgroundColor: Color(0xFF398378),
    iconTheme: IconThemeData(color: Colors.white),
    titleTextStyle: TextStyle(color: Colors.white, fontSize: 20),
  ),
  textTheme: const TextTheme(
    bodyLarge: TextStyle(color: Colors.white),
    headlineLarge: TextStyle(color: Color(0xFFC9EFC7)),
  ),
  cardColor: const Color(0xFF31C48D),
  dividerColor: const Color(0xFFADBFB8), colorScheme: ColorScheme.fromSwatch().copyWith(secondary: const Color(0xFF31C48D)),
);