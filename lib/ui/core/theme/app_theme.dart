import 'package:flutter/material.dart';

/// Spacing on a 4/8-point grid.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;
}

abstract final class AppRadius {
  static const double card = 20;
  static const double button = 16;
}

/// Fresh mint base with white cards, a leaf-green lead colour and a warm
/// amber for streaks and rewards.
abstract final class AppTheme {
  static const _accent = Color(0xFF059669);
  static const _accentDark = Color(0xFF34D399);
  static const _streak = Color(0xFFD97706);
  static const _streakDark = Color(0xFFFBBF24);

  static ThemeData get light => _build(
    const ColorScheme(
      brightness: Brightness.light,
      primary: Color(0xFF059669),
      onPrimary: Colors.white,
      secondary: _accent,
      onSecondary: Colors.white,
      tertiary: _streak,
      onTertiary: Colors.black,
      error: Color(0xFFDC2626),
      onError: Colors.white,
      surface: Color(0xFFF3FAF6),
      onSurface: Color(0xFF0F172A),
      onSurfaceVariant: Color(0xFF52606D),
      surfaceContainer: Colors.white,
      outlineVariant: Color(0xFFDCEBE3),
    ),
  );

  static ThemeData get dark => _build(
    const ColorScheme(
      brightness: Brightness.dark,
      primary: Color(0xFF34D399),
      onPrimary: Color(0xFF052E22),
      secondary: _accentDark,
      onSecondary: Color(0xFF0A0A0A),
      tertiary: _streakDark,
      onTertiary: Colors.black,
      error: Color(0xFFF87171),
      onError: Colors.black,
      surface: Color(0xFF0B1310),
      onSurface: Color(0xFFF8FAFC),
      onSurfaceVariant: Color(0xFFA3B3AB),
      surfaceContainer: Color(0xFF15201B),
      outlineVariant: Color(0xFF24352D),
    ),
  );

  static ThemeData _build(ColorScheme scheme) {
    final base = ThemeData(colorScheme: scheme, useMaterial3: true);
    final text = base.textTheme;
    return base.copyWith(
      scaffoldBackgroundColor: scheme.surface,
      textTheme: text.copyWith(
        headlineSmall: text.headlineSmall?.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: -0.5,
        ),
        titleMedium: text.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        bodyLarge: text.bodyLarge?.copyWith(height: 1.5),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(56),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.button),
          ),
          textStyle: text.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainer,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.button),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.button),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
      ),
    );
  }
}
