import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

abstract final class AppColors {
  // Primary
  static const primary = Color(0xFF6750A4);
  static const onPrimary = Color(0xFFFFFFFF);
  static const primaryContainer = Color(0xFFEADDFF);

  // Secondary
  static const secondary = Color(0xFF625B71);
  static const secondaryContainer = Color(0xFFE8DEF8);

  // Tertiary — Pomodoro accent
  static const tertiary = Color(0xFFE8403E);
  static const tertiaryContainer = Color(0xFFFFDAD6);

  // Surfaces
  static const surface = Color(0xFFFFFBFE);
  static const surfaceDark = Color(0xFF1C1B1F);

  // Status
  static const success = Color(0xFF4CAF50);
  static const warning = Color(0xFFFF9800);
  static const error = Color(0xFFB3261E);

  // Priority
  static const priorityCritical = Color(0xFFE8403E);
  static const priorityHigh = Color(0xFFFF9800);
  static const priorityMedium = Color(0xFF2196F3);
  static const priorityLow = Color(0xFF9E9E9E);
}

abstract final class AppTheme {
  static final _textTheme = GoogleFonts.interTextTheme();

  static final light = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorSchemeSeed: AppColors.primary,
    textTheme: _textTheme,
    cardTheme: const CardThemeData(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      shape: CircleBorder(),
    ),
  );

  static final dark = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorSchemeSeed: AppColors.primary,
    textTheme: _textTheme,
    cardTheme: const CardThemeData(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      shape: CircleBorder(),
    ),
  );
}
