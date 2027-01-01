import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../../domain/models/journey.dart';
import '../../../domain/models/pet.dart';
import '../../../domain/models/plant.dart';
import 'companion_species.dart';
import 'scene_things.dart';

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
    this.light,
  });

  CompanionColors.of(ColorScheme scheme)
    : body = scheme.onSurface,
      face = scheme.surface,
      plant = scheme.secondary,
      flower = scheme.tertiary,
      muted = scheme.onSurfaceVariant,
      shadow = scheme.onSurface.withValues(alpha: 0.10),
      light = null;

  final Color body;
  final Color face;
  final Color plant;
  final Color flower;
  final Color muted;
  final Color shadow;

  /// The light of the hour around it, inside a scene.
  final ColorFilter? light;

  @override
  bool operator ==(Object other) =>
      other is CompanionColors &&
      other.body == body &&
      other.face == face &&
      other.plant == plant &&
      other.flower == flower &&
      other.muted == muted &&
      other.shadow == shadow &&
      other.light == light;

  @override
  int get hashCode =>
      Object.hash(body, face, plant, flower, muted, shadow, light);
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

  /// Which shape the companion has, and what it wears.
  CompanionKind kind = CompanionKind.pebble;
  Accessory? accessory;

  /// How grown it looks; null for the plain shape of its kind.
  GrowthStage? stage;

  /// Pink on the cheeks while it is being stroked, 0..1.
  double blush = 0;

  /// Swing of the tail and the ears, in radians.
  double wag = 0;

  /// Hearts rising from it.
  List<HeartParticle> hearts = const [];
}

/// One heart on its way up.
class HeartParticle {
  HeartParticle(this.x);

  /// Where it left the head, -1..1 across the body.
  final double x;

  /// 0 = just born, 1 = gone.
  double age = 0;
}

/// Draws the companion standing on the bottom of a square [size].
///
/// Each kind is drawn in its own colours. With [ownColors] off, the body and
/// the face take the colours of [colors] instead, as the app icon needs.
/// [withPlant] puts the day's plant on its head, which only the app icon
/// still does.
void paintCompanion(
  Canvas canvas,
  Size size,
  CompanionPose pose,
  CompanionColors colors, {
  bool withShadow = true,
  bool ownColors = true,
  bool withPlant = false,
  BlendMode faceBlendMode = BlendMode.srcOver,
}) {
  void draw() => _drawCompanion(
    canvas,
    size,
    pose,
    colors,
    withShadow: withShadow,
    ownColors: ownColors,
    withPlant: withPlant,
    faceBlendMode: faceBlendMode,
  );
  final strokes = SceneThings.of('strokes');
  final u = size.shortestSide;
  // On a tiny one the brush could not be seen.
  if (!ownColors || strokes == null || u < 44) return draw();

  // Drawn by itself first, then gone over with the brush the sceneries are
  // painted with, in the light of the hour.
  final bounds = (Offset.zero & size).inflate(u);
  final tile = u * 1.15 / strokes.width;
  canvas.saveLayer(bounds, Paint()..colorFilter = colors.light);
  draw();
  canvas
    ..drawRect(
      bounds,
      Paint()
        ..blendMode = BlendMode.srcATop
        ..shader = ImageShader(
          strokes,
          TileMode.mirror,
          TileMode.mirror,
          Matrix4.diagonal3Values(tile, tile, 1).storage,
          filterQuality: FilterQuality.medium,
        ),
    )
    // Sun on one shoulder, and the cool of the ground on the other side.
    ..drawRect(
      bounds,
      Paint()
        ..blendMode = BlendMode.srcATop
        ..shader = ui.Gradient.linear(
          Offset(size.width * 0.22, size.height * 0.35),
          Offset(size.width * 0.74, size.height * 0.98),
          const [Color(0x38FFF3D0), Color(0x00FFF3D0), Color(0x2E4B3F86)],
          const [0, 0.5, 1],
        ),
    )
    ..restore();
}

void _drawCompanion(
  Canvas canvas,
  Size size,
  CompanionPose pose,
  CompanionColors colors, {
  required bool withShadow,
  required bool ownColors,
  required bool withPlant,
  required BlendMode faceBlendMode,
}) {
  final species = Species.of(pose.kind).atStage(pose.stage);
  final bodyColor = ownColors ? species.body : colors.body;
  final faceColor = ownColors ? species.eye : colors.face;
  final u = size.shortestSide;
  final ground = size.height - u * 0.06;
  final centerX = size.width / 2;
  final stretch = pose.stretch.clamp(0.75, 1.3);
  final width = u * 0.72 * species.wide / stretch;
  final height = u * 0.56 * species.tall * stretch;

  if (withShadow) {
    final spread = (1 - pose.lift * 1.8).clamp(0.45, 1.0);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(centerX, ground),
        width: width * 0.86 * spread,
        height: u * 0.07 * spread,
      ),
      Paint()
        ..color = colors.shadow
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, u * 0.014),
    );
  }

  canvas.save();
  canvas.translate(centerX, ground - u * 0.012);
  if (pose.sleep > 0.02) _paintSleep(canvas, u, width, height, pose, colors);
  if (pose.sparkle > 0.02) {
    _paintSparkles(canvas, u, width, height, pose, colors);
  }

  if (pose.hearts.isNotEmpty) _paintHearts(canvas, u, width, height, pose);

  canvas.translate(0, -pose.lift * u);
  canvas.rotate(pose.tilt);
  final fill = ownColors
      ? speciesFill(bodyColor, width, height)
      : (Paint()..color = bodyColor);
  paintSpeciesBehind(
    canvas,
    u,
    width,
    height,
    pose.kind,
    species,
    fill,
    pose.wag,
  );

  // The plant goes first so the head covers the foot of its stem.
  if (withPlant) {
    paintPlant(
      canvas,
      Offset(width * species.top.dx, -height * species.top.dy + u * 0.012),
      u * pose.plantScale,
      growth: 0.16 + 0.84 * pose.growth,
      bloom: pose.bloom,
      sway: pose.sway,
      kind: pose.flower,
      plant: colors.plant,
      flower: colors.flower,
      flowerHeart: ownColors ? const Color(0xFFFFF4DC) : colors.face,
    );
  }

  final body = speciesBody(pose.kind, width, height, time: pose.time);
  canvas.drawPath(body, fill);
  if (ownColors) {
    paintSpeciesMarkings(canvas, u, width, height, pose.kind, species, body);
    paintStageDetails(
      canvas,
      u,
      width,
      height,
      pose.kind,
      species,
      pose.stage,
      body,
      isHeadCovered: switch (pose.accessory) {
        Accessory.crown ||
        Accessory.partyHat ||
        Accessory.beanie ||
        Accessory.flowerCrown ||
        Accessory.headphones => true,
        _ => false,
      },
    );
    paintGrain(canvas, u, body);
  }
  _paintFace(
    canvas,
    u,
    width,
    height,
    pose,
    species,
    faceColor,
    faceBlendMode,
    hasPupils: ownColors,
  );
  if (ownColors) {
    paintSpeciesFront(canvas, u, width, height, pose.kind, species, pose.wag);
  }
  // In its own colours it always has a little pink on the cheeks, and more
  // while it is stroked.
  final cheeks = ownColors
      ? 0.4 + 0.6 * pose.blush.clamp(0.0, 1.0)
      : pose.blush.clamp(0.0, 1.0);
  if (cheeks > 0.02) {
    final blush = Paint()
      ..color = const Color(0xFFFB7185).withValues(alpha: 0.6 * cheeks);
    for (final side in const [-1.0, 1.0]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(
            width * (species.gaze + side * (species.eyeGap + 0.15)),
            -height * (species.eyeY - 0.14),
          ),
          width: u * 0.10,
          height: u * 0.06,
        ),
        blush,
      );
    }
  }
  if (pose.accessory case final accessory?) {
    _paintAccessory(
      canvas,
      u,
      width,
      height,
      accessory,
      species,
      faceColor,
      body,
    );
  }
  if (pose.burst > 0 && pose.burst < 1) {
    _paintBurst(
      canvas,
      Offset(
        width * species.top.dx,
        -height * species.top.dy - u * 0.35 * pose.plantScale,
      ),
      u,
      pose.burst,
      flowerColor(pose.flower, colors.flower),
    );
  }
  canvas.restore();
}

/// Draws what the companion wears. Colours are either bright enough for
/// any body colour, or the face colour, which always stands out from it.
void _paintAccessory(
  Canvas canvas,
  double u,
  double width,
  double height,
  Accessory accessory,
  Species species,
  Color faceColor,
  Path body,
) {
  final neck = species.neck;

  /// A soft bow: two rounded loops, a knot, and with [tails] two ends
  /// hanging from it.
  void bow(
    Offset at,
    double scale,
    double turn,
    Color color, {
    bool tails = false,
  }) {
    final reach = u * 0.12 * scale;
    final half = u * 0.07 * scale;
    final dark = Color.lerp(color, Colors.black, 0.22)!;
    final light = Color.lerp(color, Colors.white, 0.35)!;
    canvas
      ..save()
      ..translate(at.dx, at.dy)
      ..rotate(turn);
    if (tails) {
      for (final side in const [-1.0, 1.0]) {
        canvas.drawPath(
          Path()
            ..moveTo(0, 0)
            ..lineTo(side * reach * 0.62, half * 2.0)
            ..lineTo(side * reach * 0.30, half * 1.75)
            ..lineTo(side * reach * 0.12, half * 2.1)
            ..close(),
          Paint()..color = dark,
        );
      }
    }
    for (final side in const [-1.0, 1.0]) {
      final loop = Path()
        ..moveTo(0, 0)
        ..cubicTo(
          side * reach * 0.35,
          -half * 1.5,
          side * reach * 1.1,
          -half * 1.25,
          side * reach,
          0,
        )
        ..cubicTo(
          side * reach * 1.1,
          half * 1.25,
          side * reach * 0.35,
          half * 1.5,
          0,
          0,
        )
        ..close();
      canvas
        ..drawPath(loop, Paint()..color = color)
        // The fold of the cloth, towards the knot.
        ..drawPath(
          Path()
            ..moveTo(side * reach * 0.18, 0)
            ..quadraticBezierTo(
              side * reach * 0.5,
              -half * 0.5,
              side * reach * 0.72,
              -half * 0.15,
            ),
          Paint()
            ..color = light
            ..style = PaintingStyle.stroke
            ..strokeCap = StrokeCap.round
            ..strokeWidth = u * 0.012 * scale,
        );
    }
    canvas
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset.zero,
            width: u * 0.055 * scale,
            height: u * 0.075 * scale,
          ),
          Radius.circular(u * 0.02 * scale),
        ),
        Paint()..color = dark,
      )
      ..restore();
  }

  switch (accessory) {
    case Accessory.scarf:
      const red = Color(0xFFEF4444);
      const deep = Color(0xFFC81E1E);
      const stripe = Color(0xFFFFF1E0);
      final top = -height * (neck + 0.085);
      final bottom = -height * (neck - 0.085);
      final sag = height * 0.045;
      // Wound round the neck: a band that hangs a little in the middle.
      final band = Path()
        ..moveTo(-width, top)
        ..quadraticBezierTo(0, top + sag * 2, width, top)
        ..lineTo(width, bottom)
        ..quadraticBezierTo(0, bottom + sag * 2, -width, bottom)
        ..close();
      // The two ends hang from the knot, the one behind a little darker.
      final knot = Offset(-width * 0.24, -height * (neck - 0.035));
      void end(double turn, double length, Color color) {
        final wide = u * 0.062;
        canvas
          ..save()
          ..translate(knot.dx, knot.dy)
          ..rotate(turn)
          ..drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTRB(-wide, 0, wide, length),
              Radius.circular(u * 0.022),
            ),
            Paint()..color = color,
          )
          ..drawRect(
            Rect.fromLTRB(-wide, length * 0.62, wide, length * 0.76),
            Paint()..color = stripe,
          );
        // A fringe of three short threads.
        for (final thread in const [-0.6, 0.0, 0.6]) {
          canvas.drawLine(
            Offset(wide * thread, length - u * 0.004),
            Offset(wide * thread, length + u * 0.03),
            Paint()
              ..color = color
              ..strokeCap = StrokeCap.round
              ..strokeWidth = u * 0.018,
          );
        }
        canvas.restore();
      }

      end(0.34, u * 0.19, deep);
      canvas
        ..save()
        ..clipPath(body)
        ..drawPath(band, Paint()..color = red)
        ..drawPath(
          Path()
            ..moveTo(-width, top + (bottom - top) * 0.5)
            ..quadraticBezierTo(
              0,
              top + (bottom - top) * 0.5 + sag * 2,
              width,
              top + (bottom - top) * 0.5,
            ),
          Paint()
            ..color = stripe
            ..style = PaintingStyle.stroke
            ..strokeWidth = u * 0.016,
        )
        ..restore();
      end(-0.12, u * 0.23, red);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: knot, width: u * 0.15, height: u * 0.105),
          Radius.circular(u * 0.04),
        ),
        Paint()..color = deep,
      );
    case Accessory.bowTie:
      bow(Offset(0, -height * (neck - 0.01)), 1, 0, const Color(0xFFF43F5E));
    case Accessory.ribbon:
      bow(
        Offset(width * species.ribbon.dx, -height * species.ribbon.dy),
        0.95,
        0.45,
        const Color(0xFFF472B6),
        tails: true,
      );
    case Accessory.glasses:
      final rim = Paint()
        ..color = faceColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = u * 0.02;
      // Wide enough apart for two lenses, whatever the eyes are.
      final gap = math.max(width * species.eyeGap, u * 0.09);
      final eyeY = -height * species.eyeY;
      final radius = u * 0.082;
      final middle = width * species.gaze;
      for (final side in const [-1.0, 1.0]) {
        final centre = Offset(middle + side * gap, eyeY);
        canvas
          ..drawCircle(
            centre,
            radius,
            Paint()..color = const Color(0xFFBFE9FF).withValues(alpha: 0.30),
          )
          // Light catching the glass.
          ..drawArc(
            Rect.fromCircle(center: centre, radius: radius * 0.66),
            math.pi * 1.05,
            math.pi * 0.38,
            false,
            Paint()
              ..color = Colors.white.withValues(alpha: 0.85)
              ..style = PaintingStyle.stroke
              ..strokeCap = StrokeCap.round
              ..strokeWidth = u * 0.014,
          )
          ..drawCircle(centre, radius, rim);
      }
      if (gap > radius) {
        canvas.drawArc(
          Rect.fromCenter(
            center: Offset(middle, eyeY + u * 0.004),
            width: (gap - radius) * 2,
            height: u * 0.05,
          ),
          math.pi,
          math.pi,
          false,
          rim,
        );
      }
    case Accessory.crown:
      final base = u * 0.125;
      final tall = u * 0.13;
      const gold = Color(0xFFFBBF24);
      const deepGold = Color(0xFFD98A0B);
      canvas
        ..save()
        ..translate(width * species.hat.dx, -height * species.hat.dy)
        ..rotate(-0.30)
        ..drawPath(
          Path()
            ..moveTo(-base, 0)
            ..lineTo(-base * 1.08, -tall)
            ..lineTo(-base * 0.5, -tall * 0.5)
            ..lineTo(0, -tall * 1.2)
            ..lineTo(base * 0.5, -tall * 0.5)
            ..lineTo(base * 1.08, -tall)
            ..lineTo(base, 0)
            ..close(),
          Paint()
            ..color = gold
            ..strokeJoin = StrokeJoin.round
            ..style = PaintingStyle.fill,
        )
        // The band it stands on.
        ..drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTRB(-base, -tall * 0.30, base, u * 0.012),
            Radius.circular(u * 0.012),
          ),
          Paint()..color = deepGold,
        );
      // A pearl on every point, three stones on the band.
      for (final (x, y) in [(-1.08, 1.0), (0.0, 1.2), (1.08, 1.0)]) {
        canvas.drawCircle(
          Offset(base * x, -tall * y),
          u * 0.024,
          Paint()..color = const Color(0xFFFFF4DC),
        );
      }
      for (final (x, color) in const [
        (-0.58, Color(0xFF38BDF8)),
        (0.0, Color(0xFFEF4444)),
        (0.58, Color(0xFF34D399)),
      ]) {
        canvas.drawCircle(
          Offset(base * x, -tall * 0.14),
          u * 0.02,
          Paint()..color = color,
        );
      }
      canvas.restore();
    case Accessory.partyHat:
      final base = u * 0.105;
      final tall = u * 0.25;
      final cone = Path()
        ..moveTo(-base, 0)
        ..lineTo(0, -tall)
        ..lineTo(base, 0)
        ..close();
      canvas
        ..save()
        ..translate(width * species.hat.dx, -height * (species.hat.dy - 0.01))
        ..rotate(-0.34)
        ..drawPath(cone, Paint()..color = const Color(0xFF8B5CF6))
        ..save()
        ..clipPath(cone);
      // Slanted stripes, like a paper hat.
      for (var stripe = 0; stripe < 4; stripe++) {
        final y = -tall * (0.10 + stripe * 0.27);
        canvas.drawLine(
          Offset(-base, y + base * 0.5),
          Offset(base, y - base * 0.5),
          Paint()
            ..color = const Color(0xFFFDE68A)
            ..strokeWidth = u * 0.026,
        );
      }
      canvas.restore();
      // A ruffle along the brim and a fluffy ball on the tip.
      for (var puff = 0; puff < 5; puff++) {
        canvas.drawCircle(
          Offset(-base + base * 0.5 * puff, 0),
          u * 0.03,
          Paint()..color = const Color(0xFFFFF4DC),
        );
      }
      canvas
        ..drawCircle(
          Offset(0, -tall),
          u * 0.042,
          Paint()..color = const Color(0xFFF472B6),
        )
        ..drawCircle(
          Offset(-u * 0.012, -tall - u * 0.012),
          u * 0.014,
          Paint()..color = Colors.white.withValues(alpha: 0.7),
        )
        ..restore();
    case Accessory.beanie:
      final base = u * 0.155;
      final tall = u * 0.17;
      const wool = Color(0xFF14B8A6);
      const cuff = Color(0xFF0F766E);
      final cap = Path()
        ..moveTo(-base, 0)
        ..cubicTo(-base, -tall * 1.25, base, -tall * 1.25, base, 0)
        ..close();
      canvas
        ..save()
        ..translate(width * species.hat.dx, -height * (species.hat.dy - 0.05))
        ..rotate(-0.22)
        ..drawPath(cap, Paint()..color = wool)
        ..save()
        ..clipPath(cap);
      // The ribs of the knitting, running together at the top.
      for (final rib in const [-0.66, -0.22, 0.22, 0.66]) {
        canvas.drawLine(
          Offset(base * rib, 0),
          Offset(base * rib * 0.35, -tall),
          Paint()
            ..color = cuff.withValues(alpha: 0.45)
            ..strokeWidth = u * 0.012,
        );
      }
      canvas
        ..restore()
        ..drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTRB(-base * 1.06, -u * 0.05, base * 1.06, u * 0.012),
            Radius.circular(u * 0.026),
          ),
          Paint()..color = cuff,
        )
        ..drawCircle(
          Offset(0, -tall * 0.98),
          u * 0.042,
          Paint()..color = const Color(0xFFFFF4DC),
        )
        ..restore();
    case Accessory.flowerCrown:
      // A vine laid over the head, with a flower at every step.
      final reach = u * 0.17;
      double sag(double x) => x * x * u * 0.055;
      canvas
        ..save()
        ..translate(width * species.hat.dx, -height * (species.hat.dy - 0.01))
        ..rotate(species.hat.dx * 1.4)
        ..drawPath(
          Path()
            ..moveTo(-reach, sag(1))
            ..quadraticBezierTo(0, -sag(1), reach, sag(1)),
          Paint()
            ..color = const Color(0xFF3F9D5A)
            ..style = PaintingStyle.stroke
            ..strokeCap = StrokeCap.round
            ..strokeWidth = u * 0.024,
        );
      for (final (x, kind) in const [
        (-1.0, FlowerKind.forgetMeNot),
        (1.0, FlowerKind.forgetMeNot),
        (-0.5, FlowerKind.cosmos),
        (0.5, FlowerKind.cosmos),
        (0.0, FlowerKind.daisy),
      ]) {
        paintFlower(
          canvas,
          Offset(reach * x, sag(x)),
          u,
          kind: kind,
          scale: x == 0 ? 0.72 : 0.58,
          daisy: const Color(0xFFFFFFFF),
          daisyHeart: const Color(0xFFFBBF24),
        );
      }
      canvas.restore();
    case Accessory.headphones:
      const shell = Color(0xFF38BDF8);
      const pad = Color(0xFF1E3A5F);
      // Over the top of the head and down to the eyes on both sides.
      final earY = -height * species.eyeY;
      final rise = height * (1.05 - species.eyeY);
      canvas.drawArc(
        Rect.fromCenter(
          center: Offset(0, earY),
          width: width * 1.02,
          height: rise * 2,
        ),
        math.pi,
        math.pi,
        false,
        Paint()
          ..color = pad
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = u * 0.034,
      );
      for (final side in const [-1.0, 1.0]) {
        for (final (out, wide, high, color) in const [
          (0.0, 0.085, 0.16, pad),
          (0.022, 0.065, 0.125, shell),
        ]) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(
                center: Offset(side * (width * 0.5 + u * out), earY),
                width: u * wide,
                height: u * high,
              ),
              Radius.circular(u * 0.032),
            ),
            Paint()..color = color,
          );
        }
      }
    case Accessory.bandana:
      const cloth = Color(0xFF2563EB);
      final top = -height * (neck + 0.07);
      final edge = height * 0.06;
      // Tied behind the neck, the point hanging in front.
      canvas
        ..save()
        ..clipPath(body)
        ..drawPath(
          Path()
            ..moveTo(-width, top - edge * 0.4)
            ..quadraticBezierTo(0, top + edge, width, top - edge * 0.4)
            ..lineTo(width, top + edge * 0.6)
            ..quadraticBezierTo(
              width * 0.26,
              top + edge * 1.6,
              0,
              math.min(top + height * 0.24, -u * 0.012),
            )
            ..quadraticBezierTo(
              -width * 0.26,
              top + edge * 1.6,
              -width,
              top + edge * 0.6,
            )
            ..close(),
          Paint()..color = cloth,
        );
      for (final (x, y) in const [
        (-0.32, 0.055),
        (-0.13, 0.075),
        (0.07, 0.07),
        (0.27, 0.06),
        (-0.02, 0.135),
      ]) {
        canvas.drawCircle(
          Offset(width * x, top + height * y),
          u * 0.011,
          Paint()..color = Colors.white,
        );
      }
      canvas.restore();
  }
}

/// Hearts drifting up from the head, swaying a little, fading at the end.
void _paintHearts(
  Canvas canvas,
  double u,
  double width,
  double height,
  CompanionPose pose,
) {
  for (final heart in pose.hearts) {
    final age = heart.age.clamp(0.0, 1.0);
    final at = Offset(
      heart.x * width * 0.5 + math.sin(age * 7 + heart.x * 9) * u * 0.03,
      -height * 0.95 - age * u * 0.42,
    );
    // Pops in, then shrinks away.
    final size = u * 0.05 * (age < 0.15 ? age / 0.15 : 1 - (age - 0.15) * 0.4);
    final fade = age < 0.6 ? 1.0 : 1 - (age - 0.6) / 0.4;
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
      Paint()..color = const Color(0xFFFB7185).withValues(alpha: fade),
    );
  }
}

void _paintFace(
  Canvas canvas,
  double u,
  double width,
  double height,
  CompanionPose pose,
  Species species,
  Color color,
  BlendMode blendMode, {
  required bool hasPupils,
}) {
  const white = Color(0xFFFFFFFF);
  const pupilColor = Color(0xFF241B3A);
  final shift = Offset(
    pose.look.dx * width * 0.05,
    pose.look.dy * height * 0.05,
  );
  final eyeY = -height * species.eyeY;
  final gap = width * species.eyeGap;
  final radius =
      u * (hasPupils ? 0.052 : 0.043) * species.eyeSize * pose.eyeScale;
  final open = pose.eyeOpen.clamp(0.0, 1.0);
  final stroke = Paint()
    ..blendMode = blendMode
    ..style = PaintingStyle.stroke
    ..strokeWidth = u * 0.03
    ..strokeCap = StrokeCap.round;

  for (final side in const [-1.0, 1.0]) {
    final eye = Offset(width * species.gaze + side * gap, eyeY) + shift;
    if (open > 0.03 && hasPupils) {
      // A white eye with a big dark pupil that looks around and catches
      // the light.
      final white_ = Rect.fromCenter(
        center: eye,
        width: radius * 2.1,
        height: radius * 2.5 * open,
      );
      final pupil = eye + Offset(pose.look.dx, pose.look.dy) * radius * 0.28;
      final pupilRadius = radius * 0.78;
      canvas
        ..drawOval(white_, Paint()..color = white)
        ..save()
        ..clipPath(Path()..addOval(white_))
        ..drawCircle(pupil, pupilRadius, Paint()..color = pupilColor)
        ..drawCircle(
          pupil + Offset(-pupilRadius * 0.34, -pupilRadius * 0.38),
          pupilRadius * 0.34,
          Paint()..color = white,
        )
        ..drawCircle(
          pupil + Offset(pupilRadius * 0.36, pupilRadius * 0.36),
          pupilRadius * 0.16,
          Paint()..color = white.withValues(alpha: 0.85),
        )
        ..restore();
    } else if (open > 0.03) {
      canvas.drawOval(
        Rect.fromCenter(
          center: eye,
          // Taller than wide: two soft upright ovals.
          width: radius * 1.75,
          height: radius * 2.7 * open,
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

  // With pupils it is never without at least a small smile.
  final smile = hasPupils
      ? 0.45 + 0.55 * pose.smile.clamp(0.0, 1.0)
      : pose.smile.clamp(0.0, 1.0);
  if (smile > 0.03) {
    final half = u * 0.036;
    final mouth =
        Offset(width * species.gaze, -height * species.mouthY) + shift * 0.6;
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
