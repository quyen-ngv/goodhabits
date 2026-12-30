import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../domain/models/plant.dart';

/// Colours the companion is drawn with.
@immutable
class CompanionColors {
  const CompanionColors({
    required this.body,
    required this.face,
    required this.plant,
    required this.flower,
    required this.muted,
    required this.shadow,
  });

  CompanionColors.of(ColorScheme scheme)
    : body = scheme.onSurface,
      face = scheme.surface,
      plant = scheme.secondary,
      flower = scheme.tertiary,
      muted = scheme.onSurfaceVariant,
      shadow = scheme.onSurface.withValues(alpha: 0.10);

  final Color body;
  final Color face;
  final Color plant;
  final Color flower;
  final Color muted;
  final Color shadow;

  @override
  bool operator ==(Object other) =>
      other is CompanionColors &&
      other.body == body &&
      other.face == face &&
      other.plant == plant &&
      other.flower == flower &&
      other.muted == muted &&
      other.shadow == shadow;

  @override
  int get hashCode => Object.hash(body, face, plant, flower, muted, shadow);
}

/// Everything that can move on the companion at one instant. The animation
/// rig changes these values; the app icon uses one fixed pose.
class CompanionPose {
  /// Height factor of the body; width shrinks to keep its area (1 = at rest).
  double stretch = 1;

  /// How far the body is off the ground, as a fraction of the canvas.
  double lift = 0;

  /// Lean of the body around its base, in radians.
  double tilt = 0;

  /// 1 = eyes open, 0 = closed.
  double eyeOpen = 1;
  double eyeScale = 1;

  /// Shape of a closed eye: -1 = happy arch, 0 = flat, 1 = sleeping curve.
  double lidCurve = 0;
  double smile = 0;

  /// Where the eyes look, each axis in -1..1.
  Offset look = Offset.zero;

  /// Size of the plant on its head, 0..1 (a little more while it springs).
  double growth = 0;

  /// Enlarges the plant; the app icon uses a bolder sprout.
  double plantScale = 1;
  double bloom = 0;

  /// The flower the plant opens into.
  FlowerKind flower = FlowerKind.daisy;

  /// Progress of the petals thrown out when the flower opens: 0 = none,
  /// then up to 1.
  double burst = 0;

  /// Lean of the plant, in radians.
  double sway = 0;

  /// Strength of the sleeping "z"s and of the proud sparkles, 0..1.
  double sleep = 0;
  double sparkle = 0;

  /// Seconds, drives the drifting "z"s and twinkling sparkles.
  double time = 0;
}

/// Draws the companion standing on the bottom of a square [size].
void paintCompanion(
  Canvas canvas,
  Size size,
  CompanionPose pose,
  CompanionColors colors, {
  bool withShadow = true,
  BlendMode faceBlendMode = BlendMode.srcOver,
}) {
  final u = size.shortestSide;
  final ground = size.height - u * 0.06;
  final centerX = size.width / 2;
  final stretch = pose.stretch.clamp(0.75, 1.3);
  final width = u * 0.72 / stretch;
  final height = u * 0.56 * stretch;

  if (withShadow) {
    final spread = (1 - pose.lift * 1.8).clamp(0.45, 1.0);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(centerX, ground),
        width: width * 0.86 * spread,
        height: u * 0.07 * spread,
      ),
      Paint()..color = colors.shadow,
    );
  }

  canvas.save();
  canvas.translate(centerX, ground - u * 0.012);
  if (pose.sleep > 0.02) _paintSleep(canvas, u, width, height, pose, colors);
  if (pose.sparkle > 0.02) {
    _paintSparkles(canvas, u, width, height, pose, colors);
  }

  canvas.translate(0, -pose.lift * u);
  canvas.rotate(pose.tilt);

  // The plant goes first so the head covers the foot of its stem.
  paintPlant(
    canvas,
    Offset(0, -height + u * 0.012),
    u * pose.plantScale,
    growth: 0.16 + 0.84 * pose.growth,
    bloom: pose.bloom,
    sway: pose.sway,
    kind: pose.flower,
    plant: colors.plant,
    flower: colors.flower,
    flowerHeart: colors.face,
  );

  canvas.drawRRect(
    RRect.fromRectAndCorners(
      Rect.fromLTWH(-width / 2, -height, width, height),
      topLeft: Radius.elliptical(width * 0.47, height * 0.54),
      topRight: Radius.elliptical(width * 0.47, height * 0.54),
      bottomLeft: Radius.elliptical(width * 0.40, height * 0.42),
      bottomRight: Radius.elliptical(width * 0.40, height * 0.42),
    ),
    Paint()..color = colors.body,
  );
  _paintFace(canvas, u, width, height, pose, colors.face, faceBlendMode);
  if (pose.burst > 0 && pose.burst < 1) {
    _paintBurst(
      canvas,
      Offset(0, -height - u * 0.35 * pose.plantScale),
      u,
      pose.burst,
      flowerColor(pose.flower, colors.flower),
    );
  }
  canvas.restore();
}

void _paintFace(
  Canvas canvas,
  double u,
  double width,
  double height,
  CompanionPose pose,
  Color color,
  BlendMode blendMode,
) {
  final shift = Offset(
    pose.look.dx * width * 0.05,
    pose.look.dy * height * 0.05,
  );
  final eyeY = -height * 0.55;
  final gap = width * 0.175;
  final radius = u * 0.043 * pose.eyeScale;
  final open = pose.eyeOpen.clamp(0.0, 1.0);
  final stroke = Paint()
    ..blendMode = blendMode
    ..style = PaintingStyle.stroke
    ..strokeWidth = u * 0.03
    ..strokeCap = StrokeCap.round;

  for (final side in const [-1.0, 1.0]) {
    final eye = Offset(side * gap, eyeY) + shift;
    if (open > 0.03) {
      canvas.drawOval(
        Rect.fromCenter(
          center: eye,
          width: radius * 2,
          height: radius * 2 * open,
        ),
        Paint()
          ..color = color
          ..blendMode = blendMode,
      );
    }
    // The closed lid only shows once the eye is nearly shut, so a blink reads
    // as the eye narrowing and not as a line laid over it.
    final lid = ((0.5 - open) / 0.5).clamp(0.0, 1.0);
    if (lid > 0) {
      final arch = -pose.lidCurve;
      // Wide for the curved lids of a mood, eye-sized for a flat blink.
      final half = radius * (1 + 0.3 * arch.abs());
      stroke.color = color.withValues(alpha: color.a * lid);
      canvas.drawPath(
        Path()
          ..moveTo(eye.dx - half, eye.dy + arch * radius * 0.45)
          ..quadraticBezierTo(
            eye.dx,
            eye.dy - arch * radius * 1.35,
            eye.dx + half,
            eye.dy + arch * radius * 0.45,
          ),
        stroke,
      );
    }
  }

  if (pose.smile > 0.03) {
    final smile = pose.smile.clamp(0.0, 1.0);
    final half = u * 0.048;
    final mouth = Offset(0, -height * 0.36) + shift * 0.6;
    stroke.color = color.withValues(alpha: color.a * smile);
    canvas.drawPath(
      Path()
        ..moveTo(mouth.dx - half, mouth.dy)
        ..quadraticBezierTo(
          mouth.dx,
          mouth.dy + half * 1.1 * smile,
          mouth.dx + half,
          mouth.dy,
        ),
      stroke,
    );
  }
}

/// Draws a plant growing upwards from [root]. [u] is the size of the canvas
/// the companion would be drawn on, so the plant keeps its proportions.
void paintPlant(
  Canvas canvas,
  Offset root,
  double u, {
  required double growth,
  required double bloom,
  required Color plant,
  required Color flower,
  required Color flowerHeart,
  double sway = 0,
  FlowerKind kind = FlowerKind.daisy,
}) {
  final g = growth.clamp(0.0, 1.25);
  final stemHeight = u * 0.31 * g;
  final start = Offset(0, u * 0.02);
  final control = Offset(-u * 0.03 * g, -stemHeight * 0.5);
  final tip = Offset(u * 0.022 * g, -stemHeight);
  Offset onStem(double t) {
    final a = (1 - t) * (1 - t);
    final b = 2 * (1 - t) * t;
    final c = t * t;
    return start * a + control * b + tip * c;
  }

  canvas.save();
  canvas.translate(root.dx, root.dy);
  canvas.rotate(sway);
  final fill = Paint()..color = plant;
  canvas.drawPath(
    Path()
      ..moveTo(start.dx, start.dy)
      ..quadraticBezierTo(control.dx, control.dy, tip.dx, tip.dy),
    Paint()
      ..color = plant
      ..style = PaintingStyle.stroke
      ..strokeWidth = u * 0.027
      ..strokeCap = StrokeCap.round,
  );

  void leaf(Offset at, double angle, double length) {
    if (length <= 0) return;
    canvas.save();
    canvas.translate(at.dx, at.dy);
    canvas.rotate(angle);
    canvas.drawPath(
      Path()
        ..quadraticBezierTo(length * 0.58, -length * 0.42, 0, -length)
        ..quadraticBezierTo(-length * 0.58, -length * 0.42, 0, 0),
      fill,
    );
    canvas.restore();
  }

  // Side leaves appear one after the other as the stem gets taller.
  leaf(onStem(0.40), -1.25, u * 0.115 * _ramp(g, 0.30, 0.55));
  leaf(onStem(0.68), 1.2, u * 0.105 * _ramp(g, 0.55, 0.80));
  // The first two leaves stay at the tip.
  final tipLeaf = u * (0.05 + 0.065 * math.min(g, 1.0));
  leaf(tip, -0.82, tipLeaf);
  leaf(tip, 0.82, tipLeaf);

  if (bloom > 0.02) {
    paintFlower(
      canvas,
      tip + Offset(0, -u * 0.06),
      u,
      kind: kind,
      scale: bloom.clamp(0.0, 1.3),
      daisy: flower,
      daisyHeart: flowerHeart,
    );
  }
  canvas.restore();
}

/// The petal colour of [kind]. The daisy takes the theme's own [daisy].
Color flowerColor(FlowerKind kind, Color daisy) => switch (kind) {
  FlowerKind.daisy => daisy,
  FlowerKind.cosmos => const Color(0xFFF472B6),
  FlowerKind.tulip => const Color(0xFFFB7185),
  FlowerKind.forgetMeNot => const Color(0xFF60A5FA),
  FlowerKind.sunflower => const Color(0xFFF59E0B),
  FlowerKind.moonflower => const Color(0xFFA78BFA),
};

/// Draws the head of a flower around [heart]. [u] is the size of the canvas
/// the companion would be drawn on.
void paintFlower(
  Canvas canvas,
  Offset heart,
  double u, {
  required FlowerKind kind,
  required Color daisy,
  required Color daisyHeart,
  double scale = 1,
}) {
  final petal = Paint()..color = flowerColor(kind, daisy);

  void round(int count, double reach, double radius) {
    for (var i = 0; i < count; i++) {
      final angle = -math.pi / 2 + i * 2 * math.pi / count;
      canvas.drawCircle(
        heart + Offset(math.cos(angle), math.sin(angle)) * (u * reach * scale),
        u * radius * scale,
        petal,
      );
    }
  }

  void pointed(int count, double length, double width, {double turn = 0}) {
    final l = u * length * scale;
    final w = u * width * scale;
    for (var i = 0; i < count; i++) {
      canvas.save();
      canvas.translate(heart.dx, heart.dy);
      canvas.rotate(turn + i * 2 * math.pi / count);
      canvas.drawPath(
        Path()
          ..quadraticBezierTo(w, -l * 0.5, 0, -l)
          ..quadraticBezierTo(-w, -l * 0.5, 0, 0),
        petal,
      );
      canvas.restore();
    }
  }

  void centre(double radius, Color color) =>
      canvas.drawCircle(heart, u * radius * scale, Paint()..color = color);

  switch (kind) {
    case FlowerKind.daisy:
      round(5, 0.046, 0.04);
      centre(0.028, daisyHeart);
    case FlowerKind.cosmos:
      pointed(8, 0.092, 0.036);
      centre(0.026, const Color(0xFFFDE68A));
    case FlowerKind.tulip:
      // A cup of three petals, standing on the stem.
      final base = heart + Offset(0, u * 0.045 * scale);
      final l = u * 0.125 * scale;
      for (final lean in const [-0.42, 0.42, 0.0]) {
        canvas.save();
        canvas.translate(base.dx, base.dy);
        canvas.rotate(lean);
        canvas.drawPath(
          Path()
            ..quadraticBezierTo(l * 0.46, -l * 0.45, 0, -l)
            ..quadraticBezierTo(-l * 0.46, -l * 0.45, 0, 0),
          petal,
        );
        canvas.restore();
      }
    case FlowerKind.forgetMeNot:
      round(6, 0.044, 0.031);
      centre(0.024, const Color(0xFFFDE68A));
    case FlowerKind.sunflower:
      pointed(12, 0.098, 0.026);
      centre(0.042, const Color(0xFF92400E));
    case FlowerKind.moonflower:
      pointed(6, 0.105, 0.052, turn: math.pi / 6);
      centre(0.024, const Color(0xFFFFFFFF));
  }
}

/// Petals flying out from [from] as the flower opens, then falling.
void _paintBurst(
  Canvas canvas,
  Offset from,
  double u,
  double progress,
  Color color,
) {
  const count = 12;
  final fade = 1 - progress * progress;
  final paint = Paint()..color = color.withValues(alpha: color.a * fade);
  // Fast at first, slowing down.
  final reach = 1 - (1 - progress) * (1 - progress);
  for (var i = 0; i < count; i++) {
    final angle = i * 2 * math.pi / count + 0.3;
    final distance = u * (0.20 + 0.10 * (i % 3)) * reach;
    final at =
        from +
        Offset(math.cos(angle), math.sin(angle)) * distance +
        Offset(0, u * 0.22 * progress * progress);
    canvas.drawCircle(
      at,
      u * (0.026 + 0.008 * (i % 2)) * (1 - 0.4 * progress),
      paint,
    );
  }
}

void _paintSleep(
  Canvas canvas,
  double u,
  double width,
  double height,
  CompanionPose pose,
  CompanionColors colors,
) {
  final stroke = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  for (var i = 0; i < 2; i++) {
    final phase = (pose.time * 0.28 + i * 0.5) % 1.0;
    final at = Offset(
      width * 0.40 + phase * u * 0.10,
      -height * 0.92 - phase * u * 0.20,
    );
    final half = u * (0.018 + 0.016 * phase);
    stroke
      ..strokeWidth = u * 0.014
      ..color = colors.muted.withValues(
        alpha: math.sin(math.pi * phase) * pose.sleep.clamp(0.0, 1.0),
      );
    canvas.drawPath(
      Path()
        ..moveTo(at.dx - half, at.dy - half)
        ..lineTo(at.dx + half, at.dy - half)
        ..lineTo(at.dx - half, at.dy + half)
        ..lineTo(at.dx + half, at.dy + half),
      stroke,
    );
  }
}

void _paintSparkles(
  Canvas canvas,
  double u,
  double width,
  double height,
  CompanionPose pose,
  CompanionColors colors,
) {
  const spots = [
    Offset(-0.60, -0.92),
    Offset(0.62, -0.62),
    Offset(0.50, -1.22),
  ];
  for (var i = 0; i < spots.length; i++) {
    final twinkle = 0.5 + 0.5 * math.sin(pose.time * 2.2 + i * 2.1);
    final radius = u * (0.022 + 0.022 * twinkle);
    final at = Offset(spots[i].dx * width, spots[i].dy * height);
    final path = Path();
    for (var point = 0; point < 8; point++) {
      final reach = point.isEven ? radius : radius * 0.34;
      final angle = point * math.pi / 4;
      final corner = at + Offset(math.cos(angle), math.sin(angle)) * reach;
      point == 0
          ? path.moveTo(corner.dx, corner.dy)
          : path.lineTo(corner.dx, corner.dy);
    }
    canvas.drawPath(
      path..close(),
      Paint()
        ..color = colors.flower.withValues(
          alpha: (0.35 + 0.65 * twinkle) * pose.sparkle.clamp(0.0, 1.0),
        ),
    );
  }
}

/// 0 below [from], 1 above [to], smooth in between.
double _ramp(double value, double from, double to) {
  final t = ((value - from) / (to - from)).clamp(0.0, 1.0);
  return t * t * (3 - 2 * t);
}
