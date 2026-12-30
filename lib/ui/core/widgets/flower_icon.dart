import 'package:flutter/material.dart';

import '../../../domain/models/plant.dart';
import '../../../l10n/app_localizations.dart';
import 'companion_art.dart';

/// The name of [kind] in the user's language.
String flowerName(AppLocalizations l10n, FlowerKind kind) => switch (kind) {
  FlowerKind.daisy => l10n.flowerDaisy,
  FlowerKind.cosmos => l10n.flowerCosmos,
  FlowerKind.tulip => l10n.flowerTulip,
  FlowerKind.forgetMeNot => l10n.flowerForgetMeNot,
  FlowerKind.sunflower => l10n.flowerSunflower,
  FlowerKind.moonflower => l10n.flowerMoonflower,
};

/// The head of one flower, or a seed with a question mark while [kind] is
/// still unknown.
class FlowerIcon extends StatelessWidget {
  const FlowerIcon({super.key, required this.kind, this.size = 40});

  final FlowerKind? kind;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: CustomPaint(
        size: Size.square(size),
        painter: _FlowerPainter(
          kind: kind,
          daisy: scheme.tertiary,
          heart: scheme.surfaceContainer,
          seed: scheme.outlineVariant,
          mark: scheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _FlowerPainter extends CustomPainter {
  _FlowerPainter({
    required this.kind,
    required this.daisy,
    required this.heart,
    required this.seed,
    required this.mark,
  });

  final FlowerKind? kind;
  final Color daisy;
  final Color heart;
  final Color seed;
  final Color mark;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final center = size.center(Offset.zero);
    final kind = this.kind;
    if (kind != null) {
      paintFlower(
        canvas,
        center,
        s * 4.3,
        kind: kind,
        daisy: daisy,
        daisyHeart: heart,
      );
      return;
    }
    // A seed: round at the bottom, pointed at the top.
    final top = center + Offset(0, -s * 0.44);
    final bottom = center + Offset(0, s * 0.44);
    canvas.drawPath(
      Path()
        ..moveTo(top.dx, top.dy)
        ..cubicTo(
          center.dx + s * 0.50,
          center.dy - s * 0.10,
          center.dx + s * 0.42,
          bottom.dy,
          bottom.dx,
          bottom.dy,
        )
        ..cubicTo(
          center.dx - s * 0.42,
          bottom.dy,
          center.dx - s * 0.50,
          center.dy - s * 0.10,
          top.dx,
          top.dy,
        ),
      Paint()..color = seed,
    );
    final text = TextPainter(
      text: TextSpan(
        text: '?',
        style: TextStyle(
          color: mark,
          fontSize: s * 0.42,
          fontWeight: FontWeight.w700,
          height: 1,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    text.paint(
      canvas,
      center + Offset(-text.width / 2, s * 0.10 - text.height / 2),
    );
    text.dispose();
  }

  @override
  bool shouldRepaint(_FlowerPainter old) =>
      old.kind != kind ||
      old.daisy != daisy ||
      old.heart != heart ||
      old.seed != seed ||
      old.mark != mark;
}
