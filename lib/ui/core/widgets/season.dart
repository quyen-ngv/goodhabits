import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'scene_world.dart';

/// What drifts through the scene in one part of the year.
enum SeasonMotif { snow, petals, fireflies, leaves }

/// The light decoration of one month.
@immutable
class Season {
  const Season._(this.motif, this.colors, {this.hasLights = false});

  final SeasonMotif motif;
  final List<Color> colors;

  /// Whether a string of little lamps hangs across the top.
  final bool hasLights;

  static const _white = Color(0xFFFFFFFF);

  static const _months = [
    Season._(SeasonMotif.snow, [_white, Color(0xFFDDF1FF)]),
    Season._(SeasonMotif.petals, [Color(0xFFFF8FB1), Color(0xFFFFC2D4)]),
    Season._(SeasonMotif.petals, [Color(0xFFFFD3E0), Color(0xFFFFB0CB)]),
    Season._(SeasonMotif.petals, [_white, Color(0xFFFFE3EC)]),
    Season._(SeasonMotif.petals, [Color(0xFFD9C2FF), _white]),
    Season._(SeasonMotif.fireflies, [Color(0xFFFFF3A0)]),
    Season._(SeasonMotif.fireflies, [Color(0xFFFFE08A)]),
    Season._(SeasonMotif.fireflies, [Color(0xFFFFD166)], hasLights: true),
    Season._(SeasonMotif.leaves, [Color(0xFFFFD166), Color(0xFFB5C95A)]),
    Season._(SeasonMotif.leaves, [Color(0xFFFF9F45), Color(0xFFE2603A)]),
    Season._(SeasonMotif.leaves, [Color(0xFFC8553D), Color(0xFFA9743A)]),
    Season._(SeasonMotif.snow, [_white], hasLights: true),
  ];

  static Season of(DateTime day) => _months[day.month - 1];
}

/// Decorates every scene below it for [season]; null leaves them plain.
class SeasonScope extends InheritedWidget {
  const SeasonScope({super.key, required this.season, required super.child});

  final Season? season;

  static Season? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SeasonScope>()?.season;

  @override
  bool updateShouldNotify(SeasonScope old) => old.season != season;
}

/// Draws [season] over a scene [w] wide and [h] tall, [t] seconds after it
/// appeared. Few and small, so the companion stays what one looks at.
void paintSeason(Canvas canvas, double w, double h, double t, Season season) {
  final random = math.Random(29);
  final colors = season.colors;
  switch (season.motif) {
    case SeasonMotif.snow:
      for (var flake = 0; flake < 26; flake++) {
        final x = random.nextDouble();
        final pace = 0.5 + random.nextDouble() * 0.5;
        final fall = (random.nextDouble() + t * 0.045 * pace) % 1;
        paintScrap(
          canvas,
          'flake',
          Offset(
            w * x + math.sin(t * pace + flake) * w * 0.015,
            h * (fall * 1.04 - 0.02),
          ),
          math.max(4, h * 0.040 * pace),
          0,
          colors[flake % colors.length].withValues(alpha: 0.9),
        );
      }
    case SeasonMotif.petals || SeasonMotif.leaves:
      final isLeaf = season.motif == SeasonMotif.leaves;
      final long = h * (isLeaf ? 0.046 : 0.034);
      for (var piece = 0; piece < 14; piece++) {
        final x = random.nextDouble();
        final pace = 0.6 + random.nextDouble() * 0.6;
        final fall = (random.nextDouble() + t * 0.032 * pace) % 1;
        paintScrap(
          canvas,
          isLeaf ? 'leaf' : 'petal_one',
          Offset(
            w * ((x + fall * 0.18) % 1) + math.sin(t * pace + piece) * w * 0.02,
            h * (fall * 1.08 - 0.04),
          ),
          long,
          t * pace * 0.8 + piece,
          colors[piece % colors.length].withValues(alpha: 0.95),
        );
      }
    case SeasonMotif.fireflies:
      for (var fly = 0; fly < 12; fly++) {
        final x = random.nextDouble();
        final y = 0.42 + random.nextDouble() * 0.48;
        final pace = 0.3 + random.nextDouble() * 0.5;
        final glow = 0.25 + 0.75 * (0.5 + 0.5 * math.sin(t * pace * 2 + fly));
        final at = Offset(
          w * (x + 0.04 * math.sin(t * pace + fly)),
          h * (y + 0.04 * math.sin(t * pace * 1.4 + fly * 2)),
        );
        final color = colors[fly % colors.length];
        paintGlow(
          canvas,
          at,
          math.max(4, h * 0.026),
          color.withValues(alpha: 0.9 * glow),
        );
      }
  }
  if (season.hasLights) _paintLights(canvas, w, h, t);
}

/// A string of lamps in three swags along the top edge.
void _paintLights(Canvas canvas, double w, double h, double t) {
  const lamps = [
    Color(0xFFFFD166),
    Color(0xFFFF7A7A),
    Color(0xFF7EE0A8),
    Color(0xFF8CC8FF),
  ];
  const swags = 3;
  const perSwag = 5;
  final wire = Path()..moveTo(0, 0);
  for (var swag = 0; swag < swags; swag++) {
    wire.quadraticBezierTo(
      w * (swag + 0.5) / swags,
      h * 0.12,
      w * (swag + 1) / swags,
      0,
    );
  }
  canvas.drawPath(
    wire,
    Paint()
      ..color = const Color(0xFF334155).withValues(alpha: 0.7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1, h * 0.005),
  );
  final radius = math.max(1.8, h * 0.014);
  for (var lamp = 0; lamp < swags * perSwag; lamp++) {
    final along = (lamp % perSwag + 0.5) / perSwag;
    final at = Offset(
      w * (lamp ~/ perSwag + along) / swags,
      // Where the curve of the wire is at that point.
      h * 0.24 * along * (1 - along) + radius,
    );
    final glow = 0.65 + 0.35 * math.sin(t * 0.9 + lamp * 1.7);
    final color = lamps[lamp % lamps.length];
    paintGlow(canvas, at, radius * 3.4, color.withValues(alpha: 0.7 * glow));
    paintScrap(canvas, 'petal_one', at, radius * 2.8, math.pi, color);
  }
}
