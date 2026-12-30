import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'companion_art.dart';

/// The part of the day the companion's little world is in.
enum DayPhase {
  morning,
  day,
  evening,
  night;

  static DayPhase at(DateTime time) => switch (time.hour) {
    >= 5 && < 11 => morning,
    >= 11 && < 17 => day,
    >= 17 && < 21 => evening,
    _ => night,
  };
}

/// Colours of the sky, the hills and the companion for one [DayPhase].
@immutable
class _SceneLook {
  const _SceneLook({
    required this.skyTop,
    required this.skyBottom,
    required this.light,
    required this.farHill,
    required this.nearHill,
    required this.plant,
  });

  final Color skyTop;
  final Color skyBottom;

  /// The sun or the moon.
  final Color light;
  final Color farHill;
  final Color nearHill;
  final Color plant;

  static _SceneLook of(DayPhase phase) => switch (phase) {
    DayPhase.morning => const _SceneLook(
      skyTop: Color(0xFF5BC0F8),
      skyBottom: Color(0xFFFFE9A8),
      light: Color(0xFFFFF7D6),
      farHill: Color(0xFF7BE0B0),
      nearHill: Color(0xFF34C98A),
      plant: Color(0xFF15803D),
    ),
    DayPhase.day => const _SceneLook(
      skyTop: Color(0xFF2FA8F5),
      skyBottom: Color(0xFFBDEBFF),
      light: Color(0xFFFFE566),
      farHill: Color(0xFF6BDD8E),
      nearHill: Color(0xFF2FBF6B),
      plant: Color(0xFF15803D),
    ),
    DayPhase.evening => const _SceneLook(
      skyTop: Color(0xFF6D3BD9),
      skyBottom: Color(0xFFFF9A5A),
      light: Color(0xFFFFD9A8),
      farHill: Color(0xFF3FAE7C),
      nearHill: Color(0xFF248A5E),
      plant: Color(0xFF86EFAC),
    ),
    DayPhase.night => const _SceneLook(
      skyTop: Color(0xFF17143F),
      skyBottom: Color(0xFF3B34A8),
      light: Color(0xFFFEF3C7),
      farHill: Color(0xFF237458),
      nearHill: Color(0xFF185A44),
      plant: Color(0xFF86EFAC),
    ),
  };
}

/// The colours the companion wears inside the scene of [phase], whatever
/// the app theme is.
CompanionColors sceneCompanionColors(DayPhase phase) => CompanionColors(
  body: const Color(0xFFFFFBEB),
  face: const Color(0xFF0F172A),
  plant: _SceneLook.of(phase).plant,
  flower: const Color(0xFFFBBF24),
  muted: Colors.white.withValues(alpha: 0.85),
  shadow: Colors.black.withValues(alpha: 0.16),
);

/// The companion's little world: a sky that follows the time of day, the
/// sun or the moon, and two green hills. [child] is laid over it.
class DayScene extends StatelessWidget {
  const DayScene({super.key, required this.phase, required this.child});

  final DayPhase phase;
  final Widget child;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(28),
    child: CustomPaint(
      painter: _ScenePainter(_SceneLook.of(phase), phase),
      child: child,
    ),
  );
}

class _ScenePainter extends CustomPainter {
  _ScenePainter(this.look, this.phase);

  final _SceneLook look;
  final DayPhase phase;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [look.skyTop, look.skyBottom],
        ).createShader(Offset.zero & size),
    );

    // A fine grid of dots gives the sky some texture; at night they are
    // stars of uneven brightness.
    final isNight = phase == DayPhase.night;
    final random = math.Random(7);
    const gap = 24.0;
    for (var y = gap / 2; y < h * 0.62; y += gap) {
      for (var x = gap / 2; x < w; x += gap) {
        final alpha = isNight ? 0.15 + random.nextDouble() * 0.55 : 0.16;
        if (isNight && random.nextDouble() < 0.45) continue;
        canvas.drawCircle(
          Offset(x, y),
          isNight ? 1.3 : 1.1,
          Paint()..color = Colors.white.withValues(alpha: alpha),
        );
      }
    }

    final at = switch (phase) {
      DayPhase.morning => Offset(w * 0.20, h * 0.36),
      DayPhase.day => Offset(w * 0.80, h * 0.26),
      DayPhase.evening => Offset(w * 0.80, h * 0.42),
      DayPhase.night => Offset(w * 0.80, h * 0.27),
    };
    final radius = w * 0.06;
    canvas.drawCircle(
      at,
      radius * 2.4,
      Paint()
        ..shader = RadialGradient(
          colors: [
            look.light.withValues(alpha: 0.45),
            look.light.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: at, radius: radius * 2.4)),
    );
    final disc = Path()..addOval(Rect.fromCircle(center: at, radius: radius));
    canvas.drawPath(
      isNight
          // A crescent: the disc with a bite taken out of it.
          ? Path.combine(
              PathOperation.difference,
              disc,
              Path()..addOval(
                Rect.fromCircle(
                  center: at + Offset(radius * 0.5, -radius * 0.3),
                  radius: radius * 0.9,
                ),
              ),
            )
          : disc,
      Paint()..color = look.light,
    );

    if (phase == DayPhase.morning || phase == DayPhase.day) {
      final cloud = Paint()..color = Colors.white.withValues(alpha: 0.75);
      void puff(Offset center, double s) {
        canvas.drawCircle(center, s, cloud);
        canvas.drawCircle(center + Offset(-s * 1.1, s * 0.25), s * 0.72, cloud);
        canvas.drawCircle(center + Offset(s * 1.15, s * 0.3), s * 0.66, cloud);
      }

      puff(
        Offset(w * (phase == DayPhase.day ? 0.22 : 0.74), h * 0.30),
        w * 0.035,
      );
      puff(Offset(w * 0.56, h * 0.17), w * 0.022);
    }

    canvas.drawPath(
      Path()
        ..moveTo(0, h * 0.62)
        ..quadraticBezierTo(w * 0.30, h * 0.34, w * 0.62, h * 0.50)
        ..quadraticBezierTo(w * 0.84, h * 0.60, w, h * 0.48)
        ..lineTo(w, h)
        ..lineTo(0, h)
        ..close(),
      Paint()..color = look.farHill,
    );
    canvas.drawPath(
      Path()
        ..moveTo(0, h * 0.80)
        ..quadraticBezierTo(w * 0.22, h * 0.66, w * 0.50, h * 0.70)
        ..quadraticBezierTo(w * 0.80, h * 0.74, w, h * 0.64)
        ..lineTo(w, h)
        ..lineTo(0, h)
        ..close(),
      Paint()..color = look.nearHill,
    );
  }

  @override
  bool shouldRepaint(_ScenePainter old) => old.phase != phase;
}
