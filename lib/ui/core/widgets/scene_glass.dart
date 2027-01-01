import 'package:flutter/material.dart';

/// Clear glass lying on a scene: a light rim, a shine along its upper edge
/// and a soft shadow. It does not blur what is behind it, as the scene
/// moves all the time and would have to be blurred again in every frame.
class SceneGlass extends StatelessWidget {
  const SceneGlass({super.key, required this.child});

  final Widget child;

  static const _radius = BorderRadius.all(Radius.circular(26));

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: const _GlassPainter(_radius),
    child: Material(
      type: MaterialType.transparency,
      borderRadius: _radius,
      clipBehavior: Clip.antiAlias,
      child: child,
    ),
  );
}

class _GlassPainter extends CustomPainter {
  const _GlassPainter(this.radius);

  final BorderRadius radius;

  @override
  void paint(Canvas canvas, Size size) {
    final box = Offset.zero & size;
    final shape = radius.toRRect(box);
    // Only around the glass: inside, the shadow would make it dull.
    canvas
      ..save()
      ..clipPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(box.inflate(24))
          ..addRRect(shape),
      )
      ..drawRRect(
        shape.shift(const Offset(0, 3)),
        Paint()
          ..color = const Color(0x3318204A)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
      )
      ..restore()
      ..drawRRect(
        shape,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0x73FFFFFF), Color(0x33FFFFFF), Color(0x4DFFFFFF)],
            stops: [0, 0.55, 1],
          ).createShader(box),
      )
      ..drawRRect(
        shape.deflate(0.6),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..shader = const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xE6FFFFFF), Color(0x40FFFFFF), Color(0xA6FFFFFF)],
          ).createShader(box),
      );
  }

  @override
  bool shouldRepaint(_GlassPainter old) => old.radius != radius;
}

/// A painted picture on glass that opens something.
class GlassIconButton extends StatelessWidget {
  const GlassIconButton({
    super.key,
    required this.tooltip,
    required this.onPressed,
    required this.child,
  });

  final String tooltip;
  final VoidCallback onPressed;
  final Widget child;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: tooltip,
    child: Tooltip(
      message: tooltip,
      excludeFromSemantics: true,
      child: InkWell(
        onTap: onPressed,
        child: SizedBox(width: 44, height: 48, child: Center(child: child)),
      ),
    ),
  );
}
