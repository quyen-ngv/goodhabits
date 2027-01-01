import 'package:flutter/material.dart';

import '../../../domain/models/pet.dart';
import 'companion_species.dart';

/// The egg a companion hatches from: a pale shell with spots in the colour
/// of what is inside. [cracks] splits it further, from 0 to 3.
class Egg extends StatelessWidget {
  const Egg({super.key, required this.kind, this.cracks = 0});

  final CompanionKind kind;
  final int cracks;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _EggPainter(Species.of(kind).body, cracks),
    child: const SizedBox.expand(),
  );
}

class _EggPainter extends CustomPainter {
  _EggPainter(this.color, this.cracks);

  final Color color;
  final int cracks;

  @override
  void paint(Canvas canvas, Size size) {
    // The egg is 0.8 as wide as it is tall and stands in the middle.
    final h = size.height < size.width / 0.8 ? size.height : size.width / 0.8;
    final w = h * 0.8;
    canvas
      ..save()
      ..translate(size.width / 2, (size.height + h) / 2);

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(0, -h * 0.02),
        width: w * 0.8,
        height: h * 0.07,
      ),
      Paint()..color = Colors.black.withValues(alpha: 0.10),
    );
    final shell = Path()
      ..moveTo(0, -h)
      ..cubicTo(w * 0.30, -h, w * 0.50, -h * 0.62, w * 0.50, -h * 0.36)
      ..cubicTo(w * 0.50, -h * 0.14, w * 0.30, -h * 0.03, 0, -h * 0.03)
      ..cubicTo(
        -w * 0.30,
        -h * 0.03,
        -w * 0.50,
        -h * 0.14,
        -w * 0.50,
        -h * 0.36,
      )
      ..cubicTo(-w * 0.50, -h * 0.62, -w * 0.30, -h, 0, -h)
      ..close();
    canvas
      ..drawPath(shell, Paint()..color = Color.lerp(color, Colors.white, 0.52)!)
      ..save()
      ..clipPath(shell);
    final spot = Paint()..color = color;
    for (final (x, y, across, tall, turn) in const [
      (0.16, 0.76, 0.26, 0.20, 0.5),
      (-0.22, 0.44, 0.34, 0.24, -0.3),
      (0.30, 0.20, 0.24, 0.15, 0.2),
      (-0.44, 0.80, 0.20, 0.14, 0.9),
      (0.46, 0.52, 0.16, 0.20, 0.0),
    ]) {
      canvas
        ..save()
        ..translate(w * x, -h * y)
        ..rotate(turn)
        ..drawOval(
          Rect.fromCenter(
            center: Offset.zero,
            width: w * across,
            height: h * tall,
          ),
          spot,
        )
        ..restore();
    }
    canvas.restore();

    if (cracks > 0) {
      // A jagged split that runs further down with every crack.
      const points = [
        (-0.02, 1.0),
        (0.14, 0.86),
        (-0.06, 0.74),
        (0.12, 0.62),
        (-0.04, 0.50),
        (0.10, 0.38),
        (0.00, 0.26),
      ];
      final count = (1 + cracks * 2).clamp(2, points.length);
      final crack = Path()..moveTo(w * points.first.$1, -h * points.first.$2);
      for (final (x, y) in points.take(count).skip(1)) {
        crack.lineTo(w * x, -h * y);
      }
      canvas.drawPath(
        crack,
        Paint()
          ..color = const Color(0xFF28323F)
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * 0.045
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_EggPainter old) =>
      old.color != color || old.cracks != cracks;
}
