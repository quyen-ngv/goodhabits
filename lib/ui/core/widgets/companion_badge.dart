import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../domain/models/pet.dart';
import 'companion_art.dart';
import 'companion_species.dart';

const _cream = Color(0xFFFFF4DC);
const _ink = Color(0xFF1B1D26);

/// The portrait of a companion: it peeks, leaning a little, out of the bottom
/// of a bright disc ringed in its own colour, with the thing it likes best.
class CompanionBadge extends StatelessWidget {
  const CompanionBadge({super.key, required this.look, this.size = 64});

  final PetLook look;
  final double size;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      size: Size.square(size),
      painter: _BadgePainter(
        look,
        CompanionColors.of(Theme.of(context).colorScheme),
      ),
    ),
  );
}

class _BadgePainter extends CustomPainter {
  _BadgePainter(this.look, this.colors);

  final PetLook look;
  final CompanionColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    paintCompanionBadge(canvas, size.shortestSide, look, colors);
  }

  @override
  bool shouldRepaint(_BadgePainter old) =>
      old.look != look || old.colors != colors;
}

/// The two tones behind each character, light at the top. Each pair differs
/// from the character's body in hue and, above all, in brightness: a pale
/// body stands on a deep colour and a dark body on a pale one. Two colours
/// of the same brightness melt into each other at the size of an icon.
(Color, Color) backdropOf(CompanionKind kind) => switch (kind) {
  CompanionKind.pebble => (const Color(0xFFFFE9A8), const Color(0xFFFFC94D)),
  CompanionKind.cat => (const Color(0xFF12616E), const Color(0xFF0B3B4F)),
  CompanionKind.bunny => (const Color(0xFFA83279), const Color(0xFF6B1F57)),
  CompanionKind.bear => (const Color(0xFFD8F5C4), const Color(0xFF9BDD8A)),
  CompanionKind.chick => (const Color(0xFF3B5BDB), const Color(0xFF2438A8)),
  CompanionKind.puppy => (const Color(0xFFE3F8FF), const Color(0xFFA8E4FB)),
  CompanionKind.fox => (const Color(0xFFCFF5EE), const Color(0xFF8FE0D2)),
  CompanionKind.penguin => (const Color(0xFFFFD3C7), const Color(0xFFFF9E8C)),
  CompanionKind.axolotl => (const Color(0xFF0F7A80), const Color(0xFF0A4C5C)),
  CompanionKind.cloud => (const Color(0xFF4F46C8), const Color(0xFF2E2A86)),
  CompanionKind.ghost => (const Color(0xFF7A3B8F), const Color(0xFF46215F)),
  CompanionKind.drop => (const Color(0xFFD2502A), const Color(0xFF94301F)),
};

/// Where a kind sits in its disc, how far its foot sinks under the rim, and
/// where the thing it holds goes. Places are fractions of the disc, from its
/// centre.
typedef _Seat = ({
  double shift,
  double scale,
  double sink,
  Offset prop,
  double turn,
  double propSize,
});

_Seat _seatOf(CompanionKind kind) => switch (kind) {
  CompanionKind.pebble => (
    shift: -0.05,
    scale: 1.06,
    sink: 0.02,
    prop: const Offset(0.27, 0.31),
    turn: 0.22,
    propSize: 0.24,
  ),
  CompanionKind.cat => (
    shift: 0.04,
    scale: 0.9,
    sink: 0.02,
    prop: const Offset(-0.27, 0.31),
    turn: -0.12,
    propSize: 0.24,
  ),
  CompanionKind.bunny => (
    shift: -0.06,
    scale: 0.92,
    sink: 0.02,
    prop: const Offset(0.2, 0.32),
    turn: 0.1,
    propSize: 0.34,
  ),
  CompanionKind.bear => (
    shift: 0.05,
    scale: 1.0,
    sink: 0.02,
    prop: const Offset(-0.28, 0.3),
    turn: -0.2,
    propSize: 0.22,
  ),
  CompanionKind.chick => (
    shift: -0.06,
    scale: 1.02,
    sink: 0.02,
    prop: const Offset(0.28, 0.22),
    turn: 0.55,
    propSize: 0.4,
  ),
  CompanionKind.puppy => (
    shift: 0.05,
    scale: 0.98,
    sink: 0.02,
    prop: const Offset(-0.29, 0.31),
    turn: 0.3,
    propSize: 0.21,
  ),
  CompanionKind.fox => (
    shift: -0.04,
    scale: 0.88,
    sink: 0.02,
    prop: const Offset(0.28, 0.3),
    turn: 0.2,
    propSize: 0.25,
  ),
  CompanionKind.penguin => (
    shift: 0.05,
    scale: 0.98,
    sink: 0.02,
    prop: const Offset(-0.25, 0.31),
    turn: 0.16,
    propSize: 0.3,
  ),
  CompanionKind.axolotl => (
    shift: 0,
    scale: 0.96,
    sink: 0.02,
    prop: const Offset(0.25, -0.16),
    turn: 0.22,
    propSize: 0.19,
  ),
  CompanionKind.cloud => (
    shift: 0.03,
    scale: 1.0,
    sink: 0.02,
    prop: const Offset(-0.25, -0.25),
    turn: 0,
    propSize: 0.24,
  ),
  CompanionKind.ghost => (
    shift: -0.05,
    scale: 0.94,
    sink: -0.1,
    prop: const Offset(0.28, -0.27),
    turn: 0.3,
    propSize: 0.26,
  ),
  CompanionKind.drop => (
    shift: 0.06,
    scale: 1.0,
    sink: 0.02,
    prop: const Offset(-0.27, 0.31),
    turn: -0.2,
    propSize: 0.25,
  ),
};

/// Paints the portrait of [look] in a square of [size] at the origin.
void paintCompanionBadge(
  Canvas canvas,
  double size,
  PetLook look,
  CompanionColors colors,
) {
  final species = Species.of(look.kind);
  final seat = _seatOf(look.kind);
  final center = Offset(size / 2, size / 2);
  final ring = size * 0.04;
  final disc = Path()
    ..addOval(Rect.fromCircle(center: center, radius: size / 2 - ring * 0.5));
  final (light, deep) = backdropOf(look.kind);
  canvas.drawPath(
    disc,
    Paint()
      ..shader = LinearGradient(
        begin: const Alignment(-0.6, -1),
        end: const Alignment(0.6, 1),
        colors: [light, deep],
      ).createShader(Offset.zero & Size.square(size)),
  );

  final pose = CompanionPose()
    ..kind = look.kind
    ..accessory = look.accessory
    ..growth = 0.25;
  final box = size * 1.06 * seat.scale;
  canvas
    ..save()
    ..clipPath(disc)
    ..save()
    // Lean around the point where it comes up out of the rim.
    ..translate(size * (0.5 + seat.shift), size)
    ..rotate(species.lean)
    ..translate(-box / 2, size * seat.sink - box * 0.94);
  paintCompanion(canvas, Size.square(box), pose, colors, withShadow: false);
  canvas
    ..restore()
    ..translate(size * (0.5 + seat.prop.dx), size * (0.5 + seat.prop.dy))
    ..rotate(seat.turn);
  _paintProp(canvas, look.kind, size * seat.propSize);
  canvas
    ..restore()
    ..drawCircle(
      center,
      size / 2 - ring / 2,
      Paint()
        ..color = species.body
        ..style = PaintingStyle.stroke
        ..strokeWidth = ring,
    );
}

Paint _stroke(Color color, double width) => Paint()
  ..color = color
  ..style = PaintingStyle.stroke
  ..strokeWidth = width
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

/// The thing each kind likes best, about [p] across, around the origin.
void _paintProp(Canvas canvas, CompanionKind kind, double p) {
  switch (kind) {
    case CompanionKind.pebble:
      // A pad of notes with one thing ticked off.
      final sheet = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset.zero, width: p, height: p),
        Radius.circular(p * 0.10),
      );
      canvas
        ..drawRRect(
          sheet.shift(Offset(p * 0.07, p * 0.08)),
          Paint()..color = const Color(0xFFD6B43A),
        )
        ..drawRRect(sheet, Paint()..color = const Color(0xFFF8DE6B))
        ..drawPath(
          Path()
            ..moveTo(-p * 0.22, p * 0.02)
            ..lineTo(-p * 0.06, p * 0.18)
            ..lineTo(p * 0.24, -p * 0.17),
          _stroke(_ink, p * 0.10),
        );
    case CompanionKind.cat:
      // A mug, steaming.
      canvas
        ..drawCircle(
          Offset(p * 0.24, p * 0.04),
          p * 0.17,
          _stroke(_cream, p * 0.09),
        )
        ..drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTRB(-p * 0.36, -p * 0.26, p * 0.24, p * 0.36),
            Radius.circular(p * 0.10),
          ),
          Paint()..color = _cream,
        );
      for (final x in const [-0.18, 0.06]) {
        canvas.drawPath(
          Path()
            ..moveTo(p * x, -p * 0.36)
            ..quadraticBezierTo(p * (x - 0.09), -p * 0.46, p * x, -p * 0.56)
            ..quadraticBezierTo(p * (x + 0.09), -p * 0.66, p * x, -p * 0.74),
          _stroke(_cream.withValues(alpha: 0.6), p * 0.05),
        );
      }
    case CompanionKind.bunny:
      // An open book.
      for (final side in const [-1.0, 1.0]) {
        canvas.drawPath(
          Path()
            ..moveTo(0, -p * 0.16)
            ..lineTo(side * p * 0.5, -p * 0.26)
            ..lineTo(side * p * 0.5, p * 0.24)
            ..lineTo(0, p * 0.34)
            ..close(),
          Paint()..color = side < 0 ? _cream : const Color(0xFFF1E3C4),
        );
        for (final row in const [0.0, 0.12, 0.24]) {
          canvas.drawLine(
            Offset(side * p * 0.10, p * (-0.06 + row) - side * 0),
            Offset(side * p * 0.40, p * (-0.12 + row)),
            _stroke(const Color(0xFFBFB298), p * 0.03),
          );
        }
      }
    case CompanionKind.bear:
      // A cookie with a bite out of it.
      final cookie = Path.combine(
        PathOperation.difference,
        Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: p * 0.44)),
        Path()..addOval(
          Rect.fromCircle(
            center: Offset(p * 0.38, -p * 0.32),
            radius: p * 0.20,
          ),
        ),
      );
      canvas.drawPath(cookie, Paint()..color = const Color(0xFFE0AA62));
      for (final (x, y) in const [
        (-0.20, -0.14),
        (0.06, 0.02),
        (-0.10, 0.22),
        (0.22, 0.20),
        (-0.02, -0.28),
      ]) {
        canvas.drawCircle(
          Offset(p * x, p * y),
          p * 0.06,
          Paint()..color = const Color(0xFF6B4226),
        );
      }
    case CompanionKind.chick:
      // A pencil.
      final half = p * 0.09;
      canvas
        ..drawRect(
          Rect.fromLTRB(-half, -p * 0.30, half, p * 0.26),
          Paint()..color = const Color(0xFFF6C445),
        )
        ..drawRect(
          Rect.fromLTRB(-half, -p * 0.36, half, -p * 0.30),
          Paint()..color = const Color(0xFFD9DCE3),
        )
        ..drawRRect(
          RRect.fromRectAndCorners(
            Rect.fromLTRB(-half, -p * 0.48, half, -p * 0.36),
            topLeft: Radius.circular(half),
            topRight: Radius.circular(half),
          ),
          Paint()..color = const Color(0xFFF28FA8),
        )
        ..drawPath(
          Path()
            ..moveTo(-half, p * 0.26)
            ..lineTo(half, p * 0.26)
            ..lineTo(0, p * 0.48)
            ..close(),
          Paint()..color = const Color(0xFFF1D2A0),
        )
        ..drawPath(
          Path()
            ..moveTo(-half * 0.42, p * 0.39)
            ..lineTo(half * 0.42, p * 0.39)
            ..lineTo(0, p * 0.48)
            ..close(),
          Paint()..color = _ink,
        );
    case CompanionKind.puppy:
      // A ball.
      final ball = Rect.fromCircle(center: Offset.zero, radius: p * 0.42);
      canvas
        ..drawOval(ball, Paint()..color = const Color(0xFFD9E65A))
        ..save()
        ..clipPath(Path()..addOval(ball));
      for (final side in const [-1.0, 1.0]) {
        canvas.drawCircle(
          Offset(side * p * 0.62, 0),
          p * 0.42,
          _stroke(_cream, p * 0.06),
        );
      }
      canvas.restore();
    case CompanionKind.fox:
      // A star.
      final star = Path();
      for (var i = 0; i < 10; i++) {
        final reach = p * (i.isEven ? 0.44 : 0.21);
        final angle = -math.pi / 2 + i * math.pi / 5;
        final point = Offset(math.cos(angle), math.sin(angle)) * reach;
        i == 0
            ? star.moveTo(point.dx, point.dy)
            : star.lineTo(point.dx, point.dy);
      }
      star.close();
      const gold = Color(0xFFFFD24A);
      canvas
        ..drawPath(star, Paint()..color = gold)
        ..drawPath(star, _stroke(gold, p * 0.10));
    case CompanionKind.penguin:
      // A letter sealed with a heart.
      final letter = Rect.fromCenter(
        center: Offset.zero,
        width: p,
        height: p * 0.70,
      );
      canvas
        ..drawRRect(
          RRect.fromRectAndRadius(letter, Radius.circular(p * 0.08)),
          Paint()..color = _cream,
        )
        ..drawPath(
          Path()
            ..moveTo(letter.left + p * 0.05, letter.top + p * 0.05)
            ..lineTo(0, p * 0.06)
            ..lineTo(letter.right - p * 0.05, letter.top + p * 0.05),
          _stroke(const Color(0xFFCDBF9F), p * 0.045),
        );
      _heart(canvas, Offset(0, p * 0.07), p * 0.13);
    case CompanionKind.axolotl:
      _heart(canvas, Offset.zero, p * 0.40);
    case CompanionKind.cloud:
      // The sun coming out.
      const sun = Color(0xFFFFC857);
      canvas.drawCircle(Offset.zero, p * 0.5, Paint()..color = sun);
      for (var i = 0; i < 5; i++) {
        final angle = -0.25 + i * 0.52;
        final way = Offset(math.cos(angle), math.sin(angle));
        canvas.drawLine(way * p * 0.74, way * p * 1.0, _stroke(sun, p * 0.10));
      }
    case CompanionKind.ghost:
      // The moon and two stars.
      canvas.drawPath(
        Path.combine(
          PathOperation.difference,
          Path()
            ..addOval(Rect.fromCircle(center: Offset.zero, radius: p * 0.42)),
          Path()..addOval(
            Rect.fromCircle(
              center: Offset(p * 0.20, -p * 0.12),
              radius: p * 0.36,
            ),
          ),
        ),
        Paint()..color = _cream,
      );
      for (final (x, y, r) in const [(0.44, -0.40, 0.07), (0.62, 0.10, 0.05)]) {
        canvas.drawCircle(Offset(p * x, p * y), p * r, Paint()..color = _cream);
      }
    case CompanionKind.drop:
      // A flower.
      for (var i = 0; i < 5; i++) {
        final angle = -math.pi / 2 + i * 2 * math.pi / 5;
        canvas.drawCircle(
          Offset(math.cos(angle), math.sin(angle)) * p * 0.25,
          p * 0.20,
          Paint()..color = _cream,
        );
      }
      canvas.drawCircle(
        Offset.zero,
        p * 0.14,
        Paint()..color = const Color(0xFFFFC857),
      );
  }
}

void _heart(Canvas canvas, Offset at, double size) {
  canvas.drawPath(
    Path()
      ..moveTo(at.dx, at.dy + size * 0.9)
      ..cubicTo(
        at.dx - size * 1.3,
        at.dy + size * 0.1,
        at.dx - size * 0.65,
        at.dy - size * 1.0,
        at.dx,
        at.dy - size * 0.25,
      )
      ..cubicTo(
        at.dx + size * 0.65,
        at.dy - size * 1.0,
        at.dx + size * 1.3,
        at.dy + size * 0.1,
        at.dx,
        at.dy + size * 0.9,
      ),
    Paint()..color = const Color(0xFFF2546B),
  );
}
