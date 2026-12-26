import 'package:flutter/material.dart';

/// "Calm focus" palette: deep ink surfaces with one soft violet accent.
abstract final class AppColors {
  static const primary = Color(0xFF8B7CFF);
  static const primaryDeep = Color(0xFF5B4BD6);
  static const teal = Color(0xFF4FD1C5);

  // Dark surfaces
  static const ink = Color(0xFF0B0D12);
  static const inkRaised = Color(0xFF13161F);
  static const inkHigh = Color(0xFF1B1F2C);
  static const inkLine = Color(0xFF262B3B);

  // Status
  static const success = Color(0xFF3DD68C);
  static const warning = Color(0xFFFFB454);
  static const error = Color(0xFFFF6B6B);

  // Priority
  static const priorityCritical = error;
  static const priorityHigh = warning;
  static const priorityMedium = Color(0xFF5AA9FF);
  static const priorityLow = Color(0xFF7C84A0);
}

abstract final class AppTheme {
  static final light = _build(
    ColorScheme.fromSeed(seedColor: AppColors.primaryDeep).copyWith(
      primary: AppColors.primaryDeep,
      onPrimary: Colors.white,
      primaryContainer: const Color(0xFFE7E3FF),
      onPrimaryContainer: const Color(0xFF1E1466),
      secondary: const Color(0xFF12877C),
      surface: const Color(0xFFF6F6FB),
      onSurface: const Color(0xFF171A26),
      onSurfaceVariant: const Color(0xFF5C6279),
      surfaceContainerLow: Colors.white,
      surfaceContainer: Colors.white,
      surfaceContainerHigh: const Color(0xFFEEEEF6),
      surfaceContainerHighest: const Color(0xFFE7E8F2),
      outline: const Color(0xFFA9AEC4),
      outlineVariant: const Color(0xFFE2E3EF),
      error: const Color(0xFFC93A3A),
    ),
  );

  static final dark = _build(
    ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.dark,
    ).copyWith(
      primary: AppColors.primary,
      onPrimary: const Color(0xFF120B3D),
      primaryContainer: const Color(0xFF2A2456),
      onPrimaryContainer: const Color(0xFFE5E1FF),
      secondary: AppColors.teal,
      onSecondary: const Color(0xFF00201C),
      surface: AppColors.ink,
      onSurface: const Color(0xFFE9EBF5),
      onSurfaceVariant: const Color(0xFF9AA0B8),
      surfaceContainerLow: AppColors.inkRaised,
      surfaceContainer: AppColors.inkRaised,
      surfaceContainerHigh: AppColors.inkHigh,
      surfaceContainerHighest: const Color(0xFF232838),
      outline: const Color(0xFF454C66),
      outlineVariant: AppColors.inkLine,
      error: AppColors.error,
    ),
  );

  static ThemeData _build(ColorScheme scheme) {
    final rounded = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
    );
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: 'Inter',
    );

    OutlineInputBorder field(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: color, width: width),
        );

    return base.copyWith(
      scaffoldBackgroundColor: scheme.surface,
      textTheme: base.textTheme.copyWith(
        headlineMedium: base.textTheme.headlineMedium?.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: -0.6,
        ),
        titleLarge: base.textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w600,
          letterSpacing: -0.3,
        ),
        titleSmall: base.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: 'Inter',
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.4,
          color: scheme.onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: scheme.surfaceContainerLow,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHigh,
        border: field(scheme.outlineVariant),
        enabledBorder: field(scheme.outlineVariant),
        focusedBorder: field(scheme.primary, 1.5),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(shape: rounded),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: rounded,
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        shape: const StadiumBorder(),
        side: BorderSide(color: scheme.outlineVariant),
        showCheckmark: false,
        selectedColor: scheme.primaryContainer,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        indicatorColor: scheme.primaryContainer,
        height: 68,
        elevation: 0,
        // Tighter than the default so words like "Kalendorius" stay on one line.
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontFamily: 'Inter',
            fontSize: 11,
            letterSpacing: 0,
            fontWeight: FontWeight.w500,
            color: states.contains(WidgetState.selected)
                ? scheme.onSurface
                : scheme.onSurfaceVariant,
          ),
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        indicatorColor: scheme.primaryContainer,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surfaceContainerHigh,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      ),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant, space: 1),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
