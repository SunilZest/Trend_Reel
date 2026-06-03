import 'package:flutter/material.dart';

class AppTheme {
  static const Color primary = Color(0xFF4A00E0);
  static const Color accent = Color(0xFFFF6B6B);
  static const Gradient primaryGradient = LinearGradient(
    colors: [Color(0xFF4A00E0), Color(0xFF8E2DE2)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static ThemeData light() => ThemeData(
        brightness: Brightness.light,
        primaryColor: primary,
        colorScheme: ColorScheme.fromSwatch(primarySwatch: Colors.deepPurple).copyWith(secondary: accent),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          elevation: 0,
        ),
        scaffoldBackgroundColor: Colors.white,
        floatingActionButtonTheme: const FloatingActionButtonThemeData(backgroundColor: primary),
        // Use default Card theme; individual cards specify rounding/elevation.
        textTheme: const TextTheme(
          headlineSmall: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
          bodyMedium: TextStyle(fontSize: 14),
        ),
      );
}
