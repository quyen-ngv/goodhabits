import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

import '../widgets/paint.dart';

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
  static const double card = 24;
  static const double button = 28;

  /// Small boxes inside a card, tiles in a grid, and round-ended pills.
  static const double small = 12;
  static const double tile = 16;
  static const double pill = 20;
}

/// The bright colours that tell things apart, such as areas, categories and
/// how near a day is. Drawings have their own.
abstract final class AppColors {
  static const amber = Color(0xFFF59E0B);

  /// The yellow of a warning sign. Too light for thin lines and words on a
  /// light page, so it is used for filled shapes.
  static const warning = Color(0xFFFFC107);
  static const emerald = Color(0xFF10B981);
  static const sky = Color(0xFF0EA5E9);
  static const green = Color(0xFF16A34A);
  static const violet = Color(0xFF8B5CF6);
  static const red = Color(0xFFEF4444);

  /// The green of the meadow, for what is done or switched on.
  static const meadow = Color(0xFF3F9A6B);

  /// What lies under the painted lead colour (see [AppPaint.lead]).
  static const lead = Color(0xFF5B43E6);
}

/// The few gradients the app uses, so every bright surface matches.
abstract final class AppGradients {
  /// Gold for levels and rewards.
  static const reward = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFD977), Color(0xFFFFC93C)],
  );
}

/// Soft see-through cards with no hard edges on a painted sky (see
/// [PaintedPage]), gold for highlights, and round heavy lettering. The
/// indigo lead colour is kept for the main action and for what is chosen.
abstract final class AppTheme {
  static final ThemeData light = _build(
    const ColorScheme(
      brightness: Brightness.light,
      primary: Color(0xFF5F47FF),
      onPrimary: Colors.white,
      primaryContainer: Color(0xFFE8E4FF),
      onPrimaryContainer: Color(0xFF2C1E99),
      secondary: Color(0xFF4A32E0),
      onSecondary: Colors.white,
      secondaryContainer: Color(0xFFE8E4FF),
      onSecondaryContainer: Color(0xFF170C5C),
      tertiary: Color(0xFFE08A00),
      onTertiary: Colors.white,
      tertiaryContainer: Color(0xFFFFC93C),
      onTertiaryContainer: Color(0xFF1C1A2E),
      error: Color(0xFFDC2626),
      onError: Colors.white,
      surface: Color(0xFFF3EDFC),
      onSurface: Color(0xFF1C1A2E),
      onSurfaceVariant: Color(0xFF57536B),
      // Cards and boxes let the brushwork of the page through.
      surfaceContainerLowest: Color(0xB3FFFFFF),
      surfaceContainerLow: Color(0xFFF9F8FF),
      surfaceContainer: Color(0xB3FFFFFF),
      surfaceContainerHigh: Color(0xFFECE8FF),
      surfaceContainerHighest: Color(0xFFE0DBF5),
      outline: Color(0xFF8D88A0),
      outlineVariant: Color(0xFFDEDBEA),
    ),
  );

  static final ThemeData dark = _build(
    const ColorScheme(
      brightness: Brightness.dark,
      primary: Color(0xFF9483FF),
      onPrimary: Color(0xFF170C5C),
      primaryContainer: Color(0xFF2A2360),
      onPrimaryContainer: Color(0xFFE8E4FF),
      secondary: Color(0xFF7460FF),
      onSecondary: Colors.white,
      secondaryContainer: Color(0xFF2A2360),
      onSecondaryContainer: Color(0xFFE8E4FF),
      tertiary: Color(0xFFFFC93C),
      onTertiary: Color(0xFF1C1A2E),
      tertiaryContainer: Color(0xFFFFC93C),
      onTertiaryContainer: Color(0xFF1C1A2E),
      error: Color(0xFFFF6B6B),
      onError: Colors.black,
      surface: Color(0xFF1A1830),
      onSurface: Colors.white,
      onSurfaceVariant: Color(0xFFB4AFCB),
      surfaceContainerLowest: Color(0x990E0D18),
      surfaceContainerLow: Color(0xFF1E1B2C),
      surfaceContainer: Color(0xB32E2A40),
      surfaceContainerHigh: Color(0xFF302D3C),
      surfaceContainerHighest: Color(0xFF3A3648),
      outline: Color(0xFF7F7A9C),
      outlineVariant: Color(0xFF3A3648),
    ),
  );

  static ThemeData _build(ColorScheme scheme) {
    final base = ThemeData(
      colorScheme: scheme,
      useMaterial3: true,
      fontFamily: 'Nunito',
      // The same ripple on every phone; iOS would get a plainer one.
      splashFactory: InkSparkle.splashFactory,
    );
    final text = base.textTheme;
    final ink = scheme.brightness == Brightness.light
        ? const Color(0xFF453B75)
        : const Color(0xFFD9D3F5);
    TextStyle? heavy(TextStyle? style, FontWeight weight, [double? spacing]) =>
        style?.copyWith(fontWeight: weight, letterSpacing: spacing);
    return base.copyWith(
      // The painted page shows through.
      scaffoldBackgroundColor: Colors.transparent,
      textTheme: text.copyWith(
        displaySmall: heavy(text.displaySmall, FontWeight.w900, -0.5),
        headlineLarge: heavy(text.headlineLarge, FontWeight.w900, -0.5),
        headlineMedium: heavy(text.headlineMedium, FontWeight.w900, -0.4),
        headlineSmall: heavy(text.headlineSmall, FontWeight.w800, -0.2),
        titleLarge: heavy(text.titleLarge, FontWeight.w800, 0),
        titleMedium: heavy(text.titleMedium, FontWeight.w700, 0),
        titleSmall: heavy(text.titleSmall, FontWeight.w700, 0),
        labelLarge: heavy(text.labelLarge, FontWeight.w700, 0),
        labelMedium: heavy(text.labelMedium, FontWeight.w700, 0),
        labelSmall: heavy(text.labelSmall, FontWeight.w700, 0),
        bodyLarge: text.bodyLarge?.copyWith(
          height: 1.45,
          fontWeight: FontWeight.w500,
          letterSpacing: 0,
        ),
        bodyMedium: text.bodyMedium?.copyWith(
          fontWeight: FontWeight.w500,
          letterSpacing: 0,
        ),
        bodySmall: text.bodySmall?.copyWith(
          fontWeight: FontWeight.w600,
          letterSpacing: 0,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        // iOS would put the title in the middle.
        centerTitle: false,
        // A see-through bar says nothing about what lies under it.
        systemOverlayStyle:
            (scheme.brightness == Brightness.light
                    ? SystemUiOverlayStyle.dark
                    : SystemUiOverlayStyle.light)
                .copyWith(statusBarColor: Colors.transparent),
      ),
      // One arrow for every phone, not the thin one of iOS.
      actionIconTheme: ActionIconThemeData(
        backButtonIconBuilder: (_) => const Icon(LucideIcons.arrow_left),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(56),
          shape: const StadiumBorder(),
          textStyle: text.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: 0,
          ),
        ).copyWith(backgroundBuilder: paintedButtonBackground),
      ),
      // Everything that is not the main action is written in ink.
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: ink),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: ink,
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      switchTheme: SwitchThemeData(
        trackColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) &&
                  !states.contains(WidgetState.disabled)
              ? AppColors.meadow
              : null,
        ),
        thumbColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) &&
                  !states.contains(WidgetState.disabled)
              ? Colors.white
              : null,
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: AppColors.meadow,
        linearTrackColor: scheme.outlineVariant,
      ),
      popupMenuTheme: PopupMenuThemeData(color: scheme.surfaceContainerLow),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerLowest,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
          borderSide: BorderSide(color: scheme.primary, width: 2),
        ),
      ),
      // iOS keeps its own slide: going back with a swipe from the edge
      // comes with it.
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: PaintedTransitionsBuilder(
            FadeForwardsPageTransitionsBuilder(),
          ),
          TargetPlatform.iOS: PaintedTransitionsBuilder(
            CupertinoPageTransitionsBuilder(),
          ),
        },
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
      ),
    );
  }
}

/// Lists end the same way on every phone: they stretch a little and do not
/// bounce, which would tear the full-width scenes off the top on iOS.
class SameScroll extends MaterialScrollBehavior {
  const SameScroll();

  @override
  TargetPlatform getPlatform(BuildContext context) => TargetPlatform.android;
}
