import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../domain/models/craft.dart';
import '../../../../l10n/app_localizations.dart';

/// The name of [thing], as in the middle of a sentence.
String craftName(AppLocalizations l10n, int thing) =>
    _part(l10n.craftNames, CraftBook.kindOf(thing));

/// The name of [thing] with the colour of its wool, which tells two of a
/// kind apart.
String craftFullName(AppLocalizations l10n, int thing) =>
    '${craftName(l10n, thing)}, '
    '${_part(l10n.craftColours, CraftBook.woolOf(thing))}';

String _part(String parts, int index) {
  final all = parts.split('|');
  return all[index % all.length];
}

/// A picture for each kind of thing, in the order of their names.
const craftIcons = <IconData>[
  Icons.coffee_rounded,
  Icons.emoji_food_beverage_rounded,
  Icons.back_hand_rounded,
  Icons.dry_cleaning_rounded,
  Icons.shopping_bag_rounded,
  Icons.umbrella_rounded,
  Icons.king_bed_rounded,
  Icons.weekend_rounded,
  Icons.light_rounded,
  Icons.sailing_rounded,
  Icons.notifications_rounded,
  Icons.key_rounded,
  Icons.cake_rounded,
  Icons.directions_car_rounded,
  Icons.rocket_launch_rounded,
  Icons.watch_rounded,
  Icons.menu_book_rounded,
  Icons.military_tech_rounded,
  Icons.cottage_rounded,
  Icons.smart_toy_rounded,
];

/// The wools, each with the darker thread it is sewn with.
const _wools = <({Color wool, Color thread})>[
  (wool: Color(0xFFF2A0AE), thread: Color(0xFF7A2138)),
  (wool: Color(0xFFF6CF72), thread: Color(0xFF6B4300)),
  (wool: Color(0xFFA9CFA4), thread: Color(0xFF23512B)),
  (wool: Color(0xFFA3C4F0), thread: Color(0xFF1D3F78)),
];

/// How far [thing] leans, in radians: 3 to 8 degrees, never straight. The
/// companion is not good at this.
double craftTilt(int thing) =>
    (3 + thing * 5 % 6) * (thing.isEven ? 1 : -1) * math.pi / 180;

/// One handmade thing: a patch of wool with a stitched border and its
/// picture. With [progress] below 1 it is filled from below only that far,
/// and the rest is a faint outline. Says nothing to screen readers.
class CraftPatch extends StatelessWidget {
  const CraftPatch({
    super.key,
    required this.thing,
    this.size = 56,
    this.progress = 1,
    this.outline = const Color(0xB3FFFFFF),
    this.isKnown = true,
  });

  final int thing;
  final double size;
  final double progress;

  /// Colour of what is not made yet, to stand out from what is behind it.
  final Color outline;

  /// Whether the picture shows through the outline.
  final bool isKnown;

  @override
  Widget build(BuildContext context) {
    final (:wool, :thread) = _wools[CraftBook.woolOf(thing)];
    final isRound = CraftBook.kindOf(thing).isEven;
    Widget layer({required Color line, Color? fill, required bool hasIcon}) =>
        CustomPaint(
          size: Size.square(size),
          painter: _PatchPainter(isRound: isRound, line: line, fill: fill),
          child: SizedBox.square(
            dimension: size,
            child: hasIcon
                ? Icon(
                    craftIcons[CraftBook.kindOf(thing)],
                    size: size * 0.46,
                    color: line,
                  )
                : null,
          ),
        );
    return ExcludeSemantics(
      child: Transform.rotate(
        angle: craftTilt(thing),
        child: Stack(
          children: [
            if (progress < 1) layer(line: outline, hasIcon: isKnown),
            if (progress > 0)
              ClipRect(
                clipper: _FromBelow(progress),
                child: layer(line: thread, fill: wool, hasIcon: true),
              ),
          ],
        ),
      ),
    );
  }
}

/// Shows the lowest [part] of what it clips.
class _FromBelow extends CustomClipper<Rect> {
  const _FromBelow(this.part);

  final double part;

  @override
  Rect getClip(Size size) => Rect.fromLTRB(
    0,
    size.height * (1 - part.clamp(0.0, 1.0)),
    size.width,
    size.height,
  );

  @override
  bool shouldReclip(_FromBelow old) => old.part != part;
}

class _PatchPainter extends CustomPainter {
  const _PatchPainter({required this.isRound, required this.line, this.fill});

  final bool isRound;
  final Color line;

  /// The wool, or null for the outline alone.
  final Color? fill;

  @override
  void paint(Canvas canvas, Size size) {
    final unit = size.shortestSide;
    RRect edge(double inset) => RRect.fromRectAndRadius(
      (Offset.zero & size).deflate(unit * inset),
      Radius.circular(unit * ((isRound ? 0.5 : 0.28) - inset)),
    );

    if (fill case final wool?) {
      final cloth = edge(0.02);
      canvas.drawRRect(cloth, Paint()..color = wool);
      // Rows of knitting: a small v for every stitch.
      final knit = Path();
      final step = unit / 9;
      for (var y = step; y < size.height; y += step) {
        for (var x = step / 2; x < size.width; x += step) {
          knit
            ..moveTo(x - step * 0.3, y - step * 0.25)
            ..lineTo(x, y + step * 0.2)
            ..lineTo(x + step * 0.3, y - step * 0.25);
        }
      }
      canvas
        ..save()
        ..clipRRect(cloth)
        ..drawPath(
          knit,
          Paint()
            ..color = line.withValues(alpha: 0.13)
            ..style = PaintingStyle.stroke
            ..strokeWidth = unit * 0.02,
        )
        ..restore();
    }

    final stitch = Paint()
      ..color = line
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = math.max(1, unit * 0.03);
    final dash = unit * 0.085;
    final border = Path()..addRRect(edge(0.09));
    for (final metric in border.computeMetrics()) {
      for (var at = 0.0; at < metric.length; at += dash * 1.9) {
        canvas.drawPath(metric.extractPath(at, at + dash), stitch);
      }
    }
  }

  @override
  bool shouldRepaint(_PatchPainter old) =>
      old.isRound != isRound || old.line != line || old.fill != fill;
}
