import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

/// The colours of the plans and the page that offers them: one for each
/// thing the app does, and one warm accent. Kept in one place so they can
/// move to the shared tokens later.
abstract final class PlanPalette {
  /// Stepping in front of apps.
  static const block = Color(0xFF7C3AED);

  /// Lists, habits and alarms.
  static const day = Color(0xFF16A34A);

  /// Money and the calendar.
  static const money = Color(0xFFEA580C);

  /// Writing things down in one line.
  static const chat = Color(0xFF0EA5E9);

  /// Savings, crowns and other small highlights.
  static const warm = Color(0xFFFFB020);

  /// What is written on [warm].
  static const onWarm = Color(0xFF3B2500);

  /// The buy button and the frame of the plan that stands out. White text
  /// is readable on every part of it.
  static const lead = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [Color(0xFF7C3AED), Color(0xFF4F46E5), Color(0xFF0284C7)],
  );

  /// [color] as text or an icon on the app's own surface.
  static Color ink(Color color, Brightness brightness) =>
      brightness == Brightness.dark
      ? Color.lerp(color, Colors.white, 0.45)!
      : Color.lerp(color, Colors.black, 0.22)!;

  /// [color] as a soft background on the app's own surface.
  static Color wash(Color color, Brightness brightness) =>
      color.withValues(alpha: brightness == Brightness.dark ? 0.24 : 0.13);

  /// [color] as a bright card with white text on it.
  static LinearGradient fill(Color color) => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color.lerp(color, Colors.black, 0.06)!,
      Color.lerp(color, Colors.black, 0.34)!,
    ],
  );
}

/// One of the four things the app does.
enum PlanFeature {
  block(PlanPalette.block, LucideIcons.hourglass),
  day(PlanPalette.day, LucideIcons.circle_check),
  money(PlanPalette.money, LucideIcons.calendar_check),
  chat(PlanPalette.chat, LucideIcons.pencil_line);

  const PlanFeature(this.color, this.icon);

  final Color color;
  final IconData icon;
}
