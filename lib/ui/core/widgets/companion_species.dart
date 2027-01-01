import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../../domain/models/journey.dart';
import '../../../domain/models/pet.dart';

const _cream = Color(0xFFFFF4DC);
const _ink = Color(0xFF1B1D26);
const _beak = Color(0xFFF59E0B);

/// What makes one kind of companion itself: its colours, its proportions and
/// where things sit on it.
///
/// Every kind is one plain shape in one colour with two eyes that look a
/// little to one side. What tells them apart is the outline, so each is
/// recognised at a glance, even very small.
@immutable
class Species {
  const Species({
    required this.body,
    required this.shade,
    this.light = _cream,
    this.eye = _cream,
    this.wide = 1,
    this.tall = 1,
    this.eyeY = 0.55,
    this.eyeGap = 0.125,
    this.gaze = 0,
    this.top = const Offset(0, 1),
    this.hat = const Offset(-0.20, 0.93),
    this.ribbon = const Offset(0.28, 0.90),
    this.neck = 0.20,
    this.lean = 0,
    this.eyeSize = 1,
  });

  /// The colour of the body, a darker one for ears and tips, and a lighter
  /// one for a belly.
  final Color body;
  final Color shade;
  final Color light;

  /// The colour of the eyes and the mouth.
  final Color eye;

  /// Width and height next to the plain pebble.
  final double wide;
  final double tall;

  /// Heights on the body, as fractions of its height above the ground.
  final double eyeY;
  final double neck;

  /// Half the distance between the eyes, and how far both sit to one side,
  /// as fractions of the width.
  final double eyeGap;
  final double gaze;

  /// Size of the eyes next to the plain ones.
  final double eyeSize;

  /// Where the plant grows from, a hat sits and a ribbon is tied: across as
  /// a fraction of the width, up as a fraction of the height.
  final Offset top;
  final Offset hat;
  final Offset ribbon;

  /// How it leans when it peeks out of its badge, in radians.
  final double lean;

  /// The mouth sits just under the eyes.
  double get mouthY => eyeY - 0.19;

  /// The same creature at [stage]: low and big-eyed when little, taller and
  /// slimmer when grown. A big one, and one without a stage, has the
  /// proportions above. What sits on it is placed by fractions of the body,
  /// so it fits at every age.
  Species atStage(GrowthStage? stage) => switch (stage) {
    null || GrowthStage.big => this,
    GrowthStage.baby => _shaped(
      wide: 1.02,
      tall: 0.88,
      down: 0.04,
      eyeGap: 1.10,
      eyeSize: 1.14,
    ),
    GrowthStage.small => _shaped(
      tall: 0.94,
      down: 0.02,
      eyeGap: 1.05,
      eyeSize: 1.07,
    ),
    GrowthStage.grown => _shaped(
      wide: 0.95,
      // Those that are tall already only slim down, or they would grow out
      // of their picture.
      tall: tall > 1.05 ? 1 : 1.04,
      down: -0.02,
      eyeSize: 0.94,
    ),
  };

  /// [down] moves the face, and the neck with it, so that a scarf never
  /// covers the mouth.
  Species _shaped({
    double wide = 1,
    double tall = 1,
    double down = 0,
    double eyeGap = 1,
    double eyeSize = 1,
  }) => Species(
    body: body,
    shade: shade,
    light: light,
    eye: eye,
    wide: this.wide * wide,
    tall: this.tall * tall,
    eyeY: eyeY - down,
    eyeGap: this.eyeGap * eyeGap,
    gaze: gaze,
    top: top,
    hat: hat,
    ribbon: ribbon,
    neck: neck - down,
    lean: lean,
    eyeSize: eyeSize,
  );

  static Species of(CompanionKind kind) => switch (kind) {
    CompanionKind.pebble => const Species(
      body: Color(0xFF8B6CF0),
      shade: Color(0xFF6A4DD0),
      tall: 0.94,
      eyeY: 0.50,
      gaze: -0.09,
      lean: 0.10,
    ),
    CompanionKind.cat => const Species(
      body: Color(0xFFF08A24),
      shade: Color(0xFFC96A10),
      wide: 0.92,
      eyeY: 0.56,
      gaze: 0.07,
      top: Offset(0, 0.99),
      hat: Offset(0, 1.0),
      ribbon: Offset(0.36, 1.06),
      lean: -0.12,
    ),
    CompanionKind.bunny => const Species(
      body: Color(0xFFC9B6F2),
      shade: Color(0xFFA68FE0),
      eye: _ink,
      wide: 0.80,
      tall: 1.06,
      eyeY: 0.60,
      eyeGap: 0.14,
      gaze: -0.06,
      hat: Offset(0, 1.0),
      ribbon: Offset(0.22, 1.02),
      lean: 0.14,
    ),
    CompanionKind.bear => const Species(
      body: Color(0xFF8A5A3A),
      shade: Color(0xFF6B4229),
      light: Color(0xFFC69A72),
      wide: 1.04,
      tall: 0.96,
      eyeY: 0.54,
      gaze: 0.08,
      hat: Offset(0, 1.0),
      lean: -0.08,
    ),
    CompanionKind.chick => const Species(
      body: Color(0xFFEBB728),
      shade: Color(0xFFCF9412),
      eye: _ink,
      wide: 0.84,
      tall: 1.02,
      eyeY: 0.60,
      eyeGap: 0.14,
      gaze: -0.08,
      top: Offset(0.10, 0.97),
      lean: 0.12,
    ),
    CompanionKind.puppy => const Species(
      body: Color(0xFFCB8D55),
      shade: Color(0xFF6E4428),
      eyeY: 0.52,
      gaze: 0.06,
      ribbon: Offset(0.10, 1.0),
      lean: -0.14,
    ),
    CompanionKind.fox => const Species(
      body: Color(0xFFF0604D),
      shade: Color(0xFF4A2420),
      eyeY: 0.54,
      gaze: -0.07,
      top: Offset(0, 0.99),
      hat: Offset(0, 1.0),
      ribbon: Offset(0.38, 1.10),
      lean: 0.10,
    ),
    CompanionKind.penguin => const Species(
      body: Color(0xFF3F5E9E),
      shade: Color(0xFF2C4577),
      wide: 0.80,
      tall: 1.18,
      eyeY: 0.72,
      eyeGap: 0.14,
      gaze: 0.05,
      neck: 0.44,
      lean: -0.10,
    ),
    CompanionKind.axolotl => const Species(
      body: Color(0xFFF7A3C0),
      shade: Color(0xFFE2649A),
      eye: _ink,
      wide: 1.10,
      tall: 0.88,
      eyeY: 0.54,
      eyeGap: 0.23,
      lean: 0.12,
    ),
    CompanionKind.cloud => const Species(
      body: Color(0xFFFFB995),
      shade: Color(0xFFF09468),
      eye: _ink,
      wide: 1.12,
      tall: 0.96,
      eyeY: 0.46,
      gaze: 0.09,
      top: Offset(0.02, 0.98),
      hat: Offset(-0.22, 0.86),
      ribbon: Offset(0.30, 0.82),
      neck: 0.14,
      lean: -0.10,
    ),
    CompanionKind.ghost => const Species(
      body: Color(0xFF35BDB8),
      shade: Color(0xFF1F9893),
      wide: 0.84,
      tall: 1.16,
      eyeY: 0.66,
      eyeGap: 0.14,
      gaze: -0.09,
      hat: Offset(-0.14, 0.96),
      ribbon: Offset(0.24, 0.93),
      neck: 0.36,
      lean: 0.16,
    ),
    CompanionKind.drop => const Species(
      body: Color(0xFF86C8F4),
      shade: Color(0xFF5AA5DC),
      eye: _ink,
      wide: 0.90,
      eyeY: 0.44,
      eyeGap: 0.14,
      gaze: 0.05,
      top: Offset(0.13, 1.30),
      hat: Offset(-0.22, 0.78),
      ribbon: Offset(0.30, 0.72),
      neck: 0.13,
      lean: -0.14,
    ),
  };
}

/// A block with elliptical corners, standing on y = 0.
Path _block(
  double w,
  double h, {
  required double topX,
  required double topY,
  required double bottomX,
  required double bottomY,
}) => Path()
  ..addRRect(
    RRect.fromRectAndCorners(
      Rect.fromLTWH(-w / 2, -h, w, h),
      topLeft: Radius.elliptical(w * topX, h * topY),
      topRight: Radius.elliptical(w * topX, h * topY),
      bottomLeft: Radius.elliptical(w * bottomX, h * bottomY),
      bottomRight: Radius.elliptical(w * bottomX, h * bottomY),
    ),
  );

/// The outline of the body of [kind], standing on y = 0 and centred on
/// x = 0, [w] wide and [h] tall (a few reach higher). [time] moves the
/// parts that never hold still.
Path speciesBody(CompanionKind kind, double w, double h, {double time = 0}) {
  switch (kind) {
    case CompanionKind.pebble:
      // A dome: flat on the ground, one round arch over it.
      return _block(w, h, topX: 0.5, topY: 0.80, bottomX: 0.16, bottomY: 0.18);
    case CompanionKind.cat:
      // Nearly a square.
      return _block(w, h, topX: 0.30, topY: 0.34, bottomX: 0.26, bottomY: 0.28);
    case CompanionKind.bunny:
      // A pill.
      return _block(w, h, topX: 0.5, topY: 0.40, bottomX: 0.36, bottomY: 0.24);
    case CompanionKind.bear:
      return _block(w, h, topX: 0.48, topY: 0.62, bottomX: 0.30, bottomY: 0.32);
    case CompanionKind.puppy:
      return _block(w, h, topX: 0.48, topY: 0.54, bottomX: 0.38, bottomY: 0.38);
    case CompanionKind.fox:
      // Broad at the cheeks, narrower at the chin.
      return Path()
        ..moveTo(0, -h)
        ..cubicTo(w * 0.34, -h, w * 0.52, -h * 0.80, w * 0.52, -h * 0.52)
        ..cubicTo(w * 0.52, -h * 0.20, w * 0.30, 0, 0, 0)
        ..cubicTo(-w * 0.30, 0, -w * 0.52, -h * 0.20, -w * 0.52, -h * 0.52)
        ..cubicTo(-w * 0.52, -h * 0.80, -w * 0.34, -h, 0, -h)
        ..close();
    case CompanionKind.chick:
      // An egg.
      return Path()
        ..moveTo(0, -h)
        ..cubicTo(w * 0.30, -h, w * 0.50, -h * 0.64, w * 0.50, -h * 0.36)
        ..cubicTo(w * 0.50, -h * 0.12, w * 0.30, 0, 0, 0)
        ..cubicTo(-w * 0.30, 0, -w * 0.50, -h * 0.12, -w * 0.50, -h * 0.36)
        ..cubicTo(-w * 0.50, -h * 0.64, -w * 0.30, -h, 0, -h)
        ..close();
    case CompanionKind.penguin:
      // A tall capsule.
      return _block(w, h, topX: 0.5, topY: 0.36, bottomX: 0.40, bottomY: 0.20);
    case CompanionKind.axolotl:
      // A wide, flat head.
      return _block(w, h, topX: 0.42, topY: 0.58, bottomX: 0.34, bottomY: 0.40);
    case CompanionKind.cloud:
      // Four puffs on a soft base.
      var path = Path()
        ..addRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(-w / 2, -h * 0.60, w, h * 0.60),
            Radius.circular(h * 0.30),
          ),
        );
      for (final (x, y, r) in const [
        (-0.30, 0.50, 0.17),
        (-0.10, 0.66, 0.22),
        (0.14, 0.64, 0.24),
        (0.34, 0.48, 0.15),
      ]) {
        path = Path.combine(
          PathOperation.union,
          path,
          Path()..addOval(
            Rect.fromCircle(center: Offset(w * x, -h * y), radius: w * r),
          ),
        );
      }
      return path;
    case CompanionKind.ghost:
      // A dome over a hem of three scallops.
      final bump = w / 6;
      final path = Path()
        ..moveTo(-w / 2, -bump)
        ..lineTo(-w / 2, -h * 0.52)
        ..cubicTo(-w / 2, -h * 0.86, -w * 0.28, -h, 0, -h)
        ..cubicTo(w * 0.28, -h, w / 2, -h * 0.86, w / 2, -h * 0.52)
        ..lineTo(w / 2, -bump);
      for (var i = 1; i <= 3; i++) {
        path.arcToPoint(
          Offset(w / 2 - i * bump * 2, -bump),
          radius: Radius.circular(bump),
        );
      }
      return path..close();
    case CompanionKind.drop:
      // A round drop whose tip curls to one side.
      return Path()
        ..moveTo(w * 0.13, -h * 1.30)
        ..cubicTo(w * 0.20, -h * 1.02, w * 0.50, -h * 0.74, w * 0.50, -h * 0.42)
        ..cubicTo(w * 0.50, -h * 0.14, w * 0.28, 0, 0, 0)
        ..cubicTo(-w * 0.28, 0, -w * 0.50, -h * 0.14, -w * 0.50, -h * 0.42)
        ..cubicTo(
          -w * 0.50,
          -h * 0.80,
          -w * 0.02,
          -h * 0.98,
          w * 0.13,
          -h * 1.30,
        )
        ..close();
  }
}

/// The paint for the body: its colour, a touch lighter where the light
/// falls from the upper left and a touch darker opposite.
Paint speciesFill(Color color, double w, double h) =>
    Paint()
      ..shader = ui.Gradient.linear(
        Offset(-w * 0.5, -h * 1.15),
        Offset(w * 0.5, 0),
        [
          Color.lerp(color, Colors.white, 0.10)!,
          color,
          Color.lerp(color, Colors.black, 0.07)!,
        ],
        const [0, 0.5, 1],
      );

/// Specks that give a flat colour the tooth of paper. In units of the
/// canvas, around the foot of the body.
final Float32List _grain = () {
  final random = math.Random(7);
  final points = Float32List(2 * 900);
  for (var i = 0; i < points.length; i += 2) {
    points[i] = random.nextDouble() * 1.1 - 0.55;
    points[i + 1] = -random.nextDouble() * 1.0;
  }
  return points;
}();

/// Scatters the grain over what is inside [clip].
void paintGrain(Canvas canvas, double u, Path clip) {
  final half = _grain.length ~/ 2;
  canvas
    ..save()
    ..clipPath(clip)
    ..scale(u)
    ..drawRawPoints(
      ui.PointMode.points,
      Float32List.sublistView(_grain, 0, half),
      Paint()
        ..color = const Color(0x17FFFFFF)
        ..strokeWidth = 0.011
        ..strokeCap = StrokeCap.round,
    )
    ..drawRawPoints(
      ui.PointMode.points,
      Float32List.sublistView(_grain, half),
      Paint()
        ..color = const Color(0x12000000)
        ..strokeWidth = 0.011
        ..strokeCap = StrokeCap.round,
    )
    ..restore();
}

/// The same paint as [fill], as a round line [width] thick.
Paint _line(Paint fill, double width) => Paint()
  ..shader = fill.shader
  ..color = fill.color
  ..style = PaintingStyle.stroke
  ..strokeWidth = width
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

/// A shape with softened corners: filled, then outlined with round joins.
void _soft(Canvas canvas, Path path, Paint fill, double edge) {
  canvas
    ..drawPath(path, fill)
    ..drawPath(path, _line(fill, edge));
}

/// A pointed ear on one [side]. With [tip], its top is dipped in a darker
/// colour.
void _pointedEar(
  Canvas canvas,
  double u,
  double w,
  double h,
  double side,
  Paint fill, {
  double reach = 1.24,
  double turn = 0,
  Color? tip,
}) {
  final foot = Offset(side * w * 0.47, -h * 0.70);
  final peak = Offset(side * w * 0.38, -h * reach);
  final inside = Offset(side * w * 0.08, -h * 0.96);
  final ear = Path()
    ..moveTo(foot.dx, foot.dy)
    ..lineTo(peak.dx, peak.dy)
    ..lineTo(inside.dx, inside.dy)
    ..close();
  canvas
    ..save()
    ..translate(side * w * 0.28, -h * 0.85)
    ..rotate(turn)
    ..translate(-side * w * 0.28, h * 0.85);
  _soft(canvas, ear, fill, u * 0.05);
  if (tip != null) {
    canvas
      ..save()
      ..clipRect(Rect.fromLTRB(-w, -h * 2, w, -h * (reach - 0.17)));
    _soft(canvas, ear, Paint()..color = tip, u * 0.05);
    canvas.restore();
  }
  canvas.restore();
}

/// A tail as one thick, round-ended line from the hip, swinging with [wag].
void _tail(
  Canvas canvas,
  double u,
  double w,
  double h,
  double wag,
  Paint fill, {
  double thick = 0.085,
  Color? tip,
}) {
  final end = Offset(w * (0.62 + wag * 0.5), -h * 0.62);
  canvas.drawPath(
    Path()
      ..moveTo(w * 0.30, -h * 0.12)
      ..cubicTo(w * 0.70, -h * 0.04, w * 0.76, -h * 0.38, end.dx, end.dy),
    _line(fill, u * thick),
  );
  if (tip != null) {
    canvas.drawCircle(end, u * thick * 0.5, Paint()..color = tip);
  }
}

/// Two small feet peeping out under the body.
void _feet(Canvas canvas, double u, double w, Color color) {
  for (final side in const [-1.0, 1.0]) {
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(side * w * 0.17, -u * 0.004),
        width: w * 0.22,
        height: u * 0.05,
      ),
      Paint()..color = color,
    );
  }
}

/// A rounded bar from its foot at the origin, pointing up.
void _bar(Canvas canvas, double width, double length, Paint paint) {
  canvas.drawRRect(
    RRect.fromRectAndRadius(
      Rect.fromLTWH(-width / 2, -length, width, length),
      Radius.circular(width / 2),
    ),
    paint,
  );
}

/// What stands out behind the body: ears, a tail, wings, gills. [fill] is
/// the paint of the body.
void paintSpeciesBehind(
  Canvas canvas,
  double u,
  double w,
  double h,
  CompanionKind kind,
  Species species,
  Paint fill,
  double wag,
) {
  final shade = Paint()..color = species.shade;
  switch (kind) {
    case CompanionKind.pebble ||
        CompanionKind.cloud ||
        CompanionKind.drop ||
        CompanionKind.ghost:
      break;
    case CompanionKind.cat:
      for (final side in const [-1.0, 1.0]) {
        _pointedEar(canvas, u, w, h, side, fill, turn: wag * 0.25);
      }
      _tail(canvas, u, w, h, wag, fill);
    case CompanionKind.fox:
      _tail(canvas, u, w, h, wag, fill, thick: 0.14, tip: _cream);
      for (final side in const [-1.0, 1.0]) {
        _pointedEar(
          canvas,
          u,
          w,
          h,
          side,
          fill,
          reach: 1.34,
          turn: wag * 0.2,
          tip: species.shade,
        );
      }
    case CompanionKind.bunny:
      // One ear stands, the other leans away.
      for (final (side, turn) in const [(-1.0, -0.08), (1.0, 0.55)]) {
        canvas
          ..save()
          ..translate(side * w * 0.20, -h * 0.84)
          ..rotate(turn + wag * 0.35)
          ..drawOval(
            Rect.fromLTWH(-w * 0.13, -h * 0.74, w * 0.26, h * 0.82),
            fill,
          )
          ..restore();
      }
    case CompanionKind.bear:
      for (final side in const [-1.0, 1.0]) {
        final at = Offset(side * w * 0.36, -h * 0.90);
        canvas
          ..drawCircle(at, w * 0.15, fill)
          ..drawCircle(at, w * 0.075, Paint()..color = species.light);
      }
    case CompanionKind.chick:
      _feet(canvas, u, w, _beak);
      // A tuft of three feathers.
      for (final (turn, length) in const [
        (-0.75, 0.15),
        (-0.1, 0.20),
        (0.55, 0.15),
      ]) {
        canvas
          ..save()
          ..translate(-w * 0.04, -h * 0.97)
          ..rotate(turn + wag * 0.5);
        _bar(canvas, w * 0.085, h * length, shade);
        canvas.restore();
      }
      for (final side in const [-1.0, 1.0]) {
        canvas
          ..save()
          ..translate(side * w * 0.46, -h * 0.38)
          ..rotate(side * (-0.30 - wag.abs() * 1.2))
          ..drawOval(
            Rect.fromCenter(
              center: Offset(side * w * 0.04, 0),
              width: w * 0.20,
              height: h * 0.32,
            ),
            shade,
          )
          ..restore();
      }
    case CompanionKind.puppy:
      break;
    case CompanionKind.penguin:
      _feet(canvas, u, w, _beak);
      for (final side in const [-1.0, 1.0]) {
        canvas
          ..save()
          ..translate(side * w * 0.46, -h * 0.56)
          ..rotate(side * (-0.26 - wag.abs() * 1.4))
          ..drawOval(Rect.fromLTWH(-w * 0.10, 0, w * 0.20, h * 0.38), shade)
          ..restore();
      }
    case CompanionKind.axolotl:
      // Three soft gills on each side of the head.
      for (final side in const [-1.0, 1.0]) {
        for (final (index, turn) in const [0.35, 0.95, 1.55].indexed) {
          canvas
            ..save()
            ..translate(side * w * 0.40, -h * (0.74 - index * 0.13))
            ..rotate(side * (turn + wag * (0.4 + index * 0.2)));
          _bar(canvas, u * 0.058, w * (0.27 - index * 0.025), shade);
          canvas.restore();
        }
      }
  }
}

/// What is painted on the body under the face.
void paintSpeciesMarkings(
  Canvas canvas,
  double u,
  double w,
  double h,
  CompanionKind kind,
  Species species,
  Path body,
) {
  switch (kind) {
    case CompanionKind.penguin:
      // A light belly.
      canvas
        ..save()
        ..clipPath(body)
        ..drawOval(
          Rect.fromCenter(
            center: Offset(w * species.gaze * 0.6, -h * 0.24),
            width: w * 0.70,
            height: h * 0.62,
          ),
          Paint()..color = species.light,
        )
        ..restore();
    case CompanionKind.drop:
      // A glint where the light catches it.
      canvas.drawPath(
        Path()
          ..moveTo(-w * 0.34, -h * 0.50)
          ..quadraticBezierTo(-w * 0.32, -h * 0.72, -w * 0.15, -h * 0.84),
        Paint()
          ..color = Colors.white.withValues(alpha: 0.55)
          ..style = PaintingStyle.stroke
          ..strokeWidth = u * 0.028
          ..strokeCap = StrokeCap.round,
      );
    default:
      break;
  }
}

/// The small things that come and go with age: a tuft on the head of a
/// little one, unless [isHeadCovered], and a light chest once it is grown.
void paintStageDetails(
  Canvas canvas,
  double u,
  double w,
  double h,
  CompanionKind kind,
  Species species,
  GrowthStage? stage,
  Path body, {
  required bool isHeadCovered,
}) {
  switch (stage) {
    // The chick has its feathers and the drop its tip already.
    case GrowthStage.baby
        when !isHeadCovered &&
            kind != CompanionKind.chick &&
            kind != CompanionKind.drop:
      final hair = Paint()
        ..color = species.shade
        ..style = PaintingStyle.stroke
        ..strokeWidth = u * 0.026
        ..strokeCap = StrokeCap.round;
      final root = Offset(w * species.top.dx, -h * species.top.dy + u * 0.01);
      for (final (side, length) in const [(-1.0, 0.055), (1.0, 0.08)]) {
        canvas.drawPath(
          Path()
            ..moveTo(root.dx, root.dy)
            ..quadraticBezierTo(
              root.dx + side * u * 0.005,
              root.dy - u * length,
              root.dx + side * u * length * 0.8,
              root.dy - u * length,
            ),
          hair,
        );
      }
    case GrowthStage.grown when kind == CompanionKind.penguin:
      // Its belly is light from the start; grown, it has specks on it.
      for (final (x, y) in const [(-0.10, 0.20), (0.02, 0.14), (0.13, 0.21)]) {
        canvas.drawCircle(
          Offset(w * x, -h * y),
          u * 0.012,
          Paint()..color = species.shade.withValues(alpha: 0.55),
        );
      }
    case GrowthStage.grown:
      canvas
        ..save()
        ..clipPath(body)
        ..drawOval(
          Rect.fromCenter(
            center: Offset(w * species.gaze * 0.6, -h * 0.04),
            width: w * 0.46,
            height: h * 0.32,
          ),
          Paint()..color = species.light.withValues(alpha: 0.5),
        )
        ..restore();
    default:
      break;
  }
}

/// What sits over the body: a beak, hanging ears.
void paintSpeciesFront(
  Canvas canvas,
  double u,
  double w,
  double h,
  CompanionKind kind,
  Species species,
  double wag,
) {
  void beak(double y) {
    final x = w * species.gaze;
    final path = Path()
      ..moveTo(x - u * 0.036, -h * y)
      ..lineTo(x + u * 0.036, -h * y)
      ..lineTo(x, -h * y + u * 0.042)
      ..close();
    _soft(canvas, path, Paint()..color = _beak, u * 0.014);
  }

  switch (kind) {
    case CompanionKind.chick:
      beak(species.eyeY - 0.15);
    case CompanionKind.penguin:
      beak(species.eyeY - 0.12);
    case CompanionKind.puppy:
      // Ears that hang down over the sides of the head.
      for (final side in const [-1.0, 1.0]) {
        canvas
          ..save()
          ..translate(side * w * 0.33, -h * 0.90)
          ..rotate(side * (2.45 + wag.abs() * 0.7));
        _bar(canvas, w * 0.26, h * 0.56, Paint()..color = species.shade);
        canvas.restore();
      }
    default:
      break;
  }
}
