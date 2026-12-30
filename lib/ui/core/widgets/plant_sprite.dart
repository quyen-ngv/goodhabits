import 'package:flutter/material.dart';

import '../../../domain/models/plant.dart';
import 'companion_art.dart';

/// One day's plant on its patch of soil, as shown in the garden. A day with
/// no good choices is bare soil.
class PlantSprite extends StatelessWidget {
  const PlantSprite({super.key, required this.plant, this.size = 40});

  final DayPlant plant;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      size: Size.square(size),
      painter: _PlantPainter(
        plant: plant,
        soil: scheme.outlineVariant,
        leaf: scheme.secondary,
        flower: scheme.tertiary,
        heart: scheme.surface,
      ),
    );
  }
}

class _PlantPainter extends CustomPainter {
  _PlantPainter({
    required this.plant,
    required this.soil,
    required this.leaf,
    required this.flower,
    required this.heart,
  });

  final DayPlant plant;
  final Color soil;
  final Color leaf;
  final Color flower;
  final Color heart;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final ground = size.height - s * 0.10;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(size.width / 2, ground),
          width: s * 0.62,
          height: s * 0.12,
        ),
        Radius.circular(s * 0.06),
      ),
      Paint()..color = soil,
    );
    if (plant.steps == 0) return;
    paintPlant(
      canvas,
      Offset(size.width / 2, ground - s * 0.05),
      // The plant is drawn at the proportions it has on the companion's
      // head, scaled so a flowering one fills the cell.
      s * 1.75,
      growth: 0.16 + 0.84 * plant.growth,
      bloom: plant.isBloomed ? 1 : 0,
      kind: plant.kind,
      plant: leaf,
      flower: flower,
      flowerHeart: heart,
    );
  }

  @override
  bool shouldRepaint(_PlantPainter old) =>
      old.plant.steps != plant.steps ||
      old.plant.kind != plant.kind ||
      old.soil != soil ||
      old.leaf != leaf ||
      old.flower != flower ||
      old.heart != heart;
}
