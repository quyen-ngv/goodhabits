import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

import '../../../../domain/models/companion_mood.dart';
import '../../../../domain/models/pet.dart';
import '../../../core/widgets/companion_character.dart';
import '../../../core/widgets/day_scene.dart';
import '../view_models/plan_view_model.dart';
import 'plan_palette.dart';

/// Where the companion stands in a scene: in the middle, near the bottom.
const _stand = Alignment(0, 0.86);

/// How far down its feet are in a scene [height] tall, when it is [size]
/// across.
double _feet(double height, double size) =>
    (height - size) * (_stand.y + 1) / 2 + size;

/// The top of the plans: the companion in its scenery, showing how things
/// stand. On free days it is glad and sparkles; when they are over it sits
/// sleepy by a little sign; with a plan it wears a crown under confetti.
///
/// Everything moves once and then rests; with animations turned off on the
/// phone the last picture is shown at once.
class PlanHeroScene extends StatefulWidget {
  const PlanHeroScene({super.key, required this.status, this.height = 212});

  final PlanStatus status;
  final double height;

  @override
  State<PlanHeroScene> createState() => _PlanHeroSceneState();
}

class _PlanHeroSceneState extends State<PlanHeroScene>
    with SingleTickerProviderStateMixin {
  late final _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  )..addListener(_cheerOnce);
  late final _phase = DayPhase.at(DateTime.now());
  int _cheers = 0;

  /// A hop of joy a moment after the screen opens, unless there is nothing
  /// to be glad about.
  void _cheerOnce() {
    if (_cheers > 0 || !_intro.isAnimating || _intro.value < 0.2) return;
    if (widget.status == PlanStatus.expired) return;
    setState(() => _cheers = 1);
  }

  void _play() {
    if (MediaQuery.disableAnimationsOf(context)) {
      _intro.value = 1;
    } else if (!_intro.isAnimating) {
      _intro.forward(from: 0);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_intro.value == 0 || MediaQuery.disableAnimationsOf(context)) _play();
  }

  @override
  void didUpdateWidget(PlanHeroScene old) {
    super.didUpdateWidget(old);
    // A plan just bought is worth a second round.
    if (old.status != widget.status) {
      _cheers = 0;
      _play();
    }
  }

  @override
  void dispose() {
    _intro.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final status = widget.status;
    final chosen = PetLookScope.maybeOf(context) ?? const PetLook();
    final size = widget.height * 0.62;
    return SizedBox(
      height: widget.height,
      child: DayScene(
        phase: _phase,
        child: Stack(
          fit: StackFit.expand,
          children: [
            CustomPaint(
              painter: _HeroExtrasPainter(_intro, status, characterSize: size),
            ),
            Align(
              alignment: _stand,
              child: CompanionCharacter(
                mood: switch (status) {
                  PlanStatus.pro => CompanionMood.proud,
                  PlanStatus.trial => CompanionMood.happy,
                  PlanStatus.expired => CompanionMood.sleepy,
                },
                size: size,
                growth: status == PlanStatus.expired ? 0.2 : 0.8,
                isBloomed: status == PlanStatus.pro,
                cheers: _cheers,
                isInteractive: true,
                look: status == PlanStatus.pro
                    ? PetLook(kind: chosen.kind, accessory: Accessory.crown)
                    : chosen,
                colors: sceneCompanionColors(_phase),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// What stands around the companion on the plans: sparkles, a sign or
/// confetti.
class _HeroExtrasPainter extends CustomPainter {
  _HeroExtrasPainter(this.intro, this.status, {required this.characterSize})
    : super(repaint: intro);

  final Animation<double> intro;
  final PlanStatus status;
  final double characterSize;

  static const _confettiColors = [
    PlanPalette.block,
    PlanPalette.day,
    PlanPalette.money,
    PlanPalette.chat,
    PlanPalette.warm,
    Colors.white,
  ];

  /// Where each piece of confetti lands (as fractions of the scene), how it
  /// is turned and when it sets off. The same on every frame.
  static final _confetti = () {
    final random = math.Random(11);
    return [
      for (var piece = 0; piece < 34; piece++)
        (
          x: random.nextDouble(),
          y: 0.06 + random.nextDouble() * 0.8,
          turn: random.nextDouble() * math.pi,
          delay: random.nextDouble() * 0.35,
          sway: (random.nextDouble() - 0.5) * 0.12,
          size: 5 + random.nextDouble() * 5,
        ),
    ];
  }();

  @override
  void paint(Canvas canvas, Size size) {
    final t = intro.value;
    switch (status) {
      case PlanStatus.trial:
        _paintSparkles(canvas, size, t);
      case PlanStatus.expired:
        _paintSign(canvas, size, t);
      case PlanStatus.pro:
        _paintConfetti(canvas, size, t);
    }
  }

  void _paintSparkles(Canvas canvas, Size size, double t) {
    final center = Offset(size.width / 2, size.height * 0.56);
    final reach = characterSize * 0.78;
    const count = 7;
    for (var star = 0; star < count; star++) {
      // Each lights up a little after the one before and stays lit.
      final shown = Curves.easeOutBack.transform(
        ((t - star * 0.09) / 0.3).clamp(0, 1),
      );
      if (shown <= 0) continue;
      final angle = -math.pi * (0.08 + 0.84 * star / (count - 1));
      final at =
          center +
          Offset(math.cos(angle), math.sin(angle)) *
              (reach * (star.isEven ? 1 : 0.84));
      _paintStar(
        canvas,
        at,
        (star.isEven ? 7.0 : 4.5) * shown,
        star % 3 == 0 ? PlanPalette.warm : Colors.white,
      );
    }
  }

  void _paintStar(Canvas canvas, Offset at, double radius, Color color) {
    final path = Path();
    for (var point = 0; point < 8; point++) {
      final reach = point.isEven ? radius : radius * 0.38;
      final angle = point * math.pi / 4 - math.pi / 2;
      final x = at.dx + math.cos(angle) * reach;
      final y = at.dy + math.sin(angle) * reach;
      point == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
    }
    canvas.drawPath(path..close(), Paint()..color = color);
  }

  /// A small wooden sign with a pause on it, swinging to a stop.
  void _paintSign(Canvas canvas, Size size, double t) {
    final foot = Offset(
      size.width / 2 + characterSize * 0.66,
      _feet(size.height, characterSize),
    );
    final swing = Curves.elasticOut.transform(((t - 0.1) / 0.75).clamp(0, 1));
    final tall = characterSize * 0.62;
    canvas
      ..save()
      ..translate(foot.dx, foot.dy)
      ..rotate(0.08 + 0.7 * (1 - swing));
    final wood = Paint()..color = const Color(0xFF8B5A2B);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(-3, -tall, 6, tall),
        const Radius.circular(3),
      ),
      wood,
    );
    final board = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(0, -tall),
        width: tall * 0.86,
        height: tall * 0.6,
      ),
      const Radius.circular(8),
    );
    canvas
      ..drawRRect(board, Paint()..color = const Color(0xFFFFF4D6))
      ..drawRRect(
        board,
        Paint()
          ..color = const Color(0xFF8B5A2B)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
    final bar = Paint()..color = PlanPalette.block;
    for (final side in const [-1, 1]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(side * tall * 0.1, -tall),
            width: tall * 0.1,
            height: tall * 0.3,
          ),
          const Radius.circular(2),
        ),
        bar,
      );
    }
    canvas.restore();
  }

  void _paintConfetti(Canvas canvas, Size size, double t) {
    for (final (index, piece) in _confetti.indexed) {
      final fall = Curves.easeOutCubic.transform(
        ((t - piece.delay) / 0.65).clamp(0, 1),
      );
      if (fall <= 0) continue;
      final x =
          (piece.x + piece.sway * math.sin(fall * math.pi * 2)) * size.width;
      final y = -12 + (piece.y * size.height + 12) * fall;
      canvas
        ..save()
        ..translate(x, y)
        ..rotate(piece.turn + fall * 5);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset.zero,
            width: piece.size,
            height: piece.size * 0.55,
          ),
          const Radius.circular(1.5),
        ),
        Paint()
          ..color = _confettiColors[index % _confettiColors.length].withValues(
            alpha: 0.92,
          ),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_HeroExtrasPainter old) =>
      old.status != status || old.characterSize != characterSize;
}

/// The opening of the page that offers the free days: the companion in the
/// scenery of the home page raises a shield, a few apps fly at it and
/// bounce off, and a small plant beside it comes into flower.
///
/// [progress] runs from 0 to 1 once; at 1 the shield is up, the apps are
/// gone and the plant is in flower.
class GuardScene extends StatelessWidget {
  const GuardScene({
    super.key,
    required this.progress,
    required this.look,
    this.scene,
    this.cheers = 0,
    this.height = 224,
  });

  final Animation<double> progress;
  final PetLook look;

  /// The land to show; the user's choice when left out.
  final SceneKind? scene;

  /// Goes up to make the companion hop.
  final int cheers;
  final double height;

  /// The apps that fly in, as plain pictures of what they are for: videos,
  /// messages, photos. Where each comes from (as fractions of the scene,
  /// from its middle) and when it hits.
  static const _apps = [
    (
      icon: LucideIcons.circle_play,
      color: Color(0xFFE11D48),
      from: Offset(0.62, -0.5),
      hit: 0.34,
    ),
    (
      icon: LucideIcons.message_circle,
      color: PlanPalette.chat,
      from: Offset(-0.62, -0.3),
      hit: 0.48,
    ),
    (
      icon: LucideIcons.image,
      color: PlanPalette.money,
      from: Offset(0.62, 0.1),
      hit: 0.62,
    ),
  ];

  static const _tile = 34.0;

  @override
  Widget build(BuildContext context) {
    final phase = DayPhase.at(DateTime.now());
    final size = height * 0.6;
    return SizedBox(
      height: height,
      child: DayScene(
        phase: phase,
        kind: scene,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            // The middle of the companion, which the apps aim at, as the
            // place of a tile that is [_tile] across.
            final heart = Alignment(
              0,
              (_feet(height, size) - size / 2 - _tile / 2) /
                      (height - _tile) *
                      2 -
                  1,
            );
            return Stack(
              fit: StackFit.expand,
              clipBehavior: Clip.hardEdge,
              children: [
                CustomPaint(
                  painter: _GuardBackPainter(progress, characterSize: size),
                ),
                Align(
                  alignment: _stand,
                  child: CompanionCharacter(
                    mood: CompanionMood.happy,
                    size: size,
                    look: look,
                    cheers: cheers,
                    isInteractive: true,
                    colors: sceneCompanionColors(phase),
                  ),
                ),
                CustomPaint(
                  painter: _ShieldPainter(progress, characterSize: size),
                ),
                for (final app in _apps)
                  AnimatedBuilder(
                    animation: progress,
                    builder: (context, child) {
                      final t = progress.value;
                      const flight = 0.2;
                      const bounce = 0.3;
                      if (t <= app.hit - flight || t >= app.hit + bounce) {
                        return const SizedBox.shrink();
                      }
                      final from = Offset(
                        app.from.dx * width,
                        app.from.dy * height,
                      );
                      // Where it meets the dome around the companion.
                      final edge = from / from.distance * (size * 0.68);
                      final Offset at;
                      final double fade;
                      if (t < app.hit) {
                        final near = Curves.easeIn.transform(
                          (t - (app.hit - flight)) / flight,
                        );
                        at = Offset.lerp(from, edge, near)!;
                        fade = 1;
                      } else {
                        final away = (t - app.hit) / bounce;
                        // Thrown back the way it came, and falling.
                        at =
                            edge +
                            from / from.distance * (size * 0.9 * away) +
                            Offset(0, size * 0.7 * away * away);
                        fade = 1 - Curves.easeIn.transform(away);
                      }
                      return Align(
                        alignment: heart,
                        child: Transform.translate(
                          offset: at,
                          child: Transform.rotate(
                            angle: (t - app.hit) * 9 * app.from.dx.sign,
                            child: Opacity(opacity: fade, child: child),
                          ),
                        ),
                      );
                    },
                    child: Container(
                      width: _tile,
                      height: _tile,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.18),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Icon(app.icon, size: 22, color: app.color),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Behind the companion: the dome that flashes when an app hits it, and
/// the plant that grows at its side.
class _GuardBackPainter extends CustomPainter {
  _GuardBackPainter(this.progress, {required this.characterSize})
    : super(repaint: progress);

  final Animation<double> progress;
  final double characterSize;

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.value;
    final ground = _feet(size.height, characterSize);
    final heart = Offset(size.width / 2, ground - characterSize * 0.5);

    // The dome glows at each hit and fades again.
    var glow = 0.0;
    for (final app in GuardScene._apps) {
      final since = t - app.hit;
      if (since >= 0 && since < 0.16) {
        glow = math.max(glow, 1 - since / 0.16);
      }
    }
    if (glow > 0) {
      canvas.drawCircle(
        heart,
        characterSize * (0.66 + 0.05 * (1 - glow)),
        Paint()
          ..color = Colors.white.withValues(alpha: 0.75 * glow)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.5,
      );
      canvas.drawCircle(
        heart,
        characterSize * 0.66,
        Paint()..color = Colors.white.withValues(alpha: 0.12 * glow),
      );
    }

    _paintPlant(
      canvas,
      Offset(size.width / 2 - characterSize * 0.72, ground),
      grown: Curves.easeOutCubic.transform(((t - 0.5) / 0.3).clamp(0, 1)),
      open: Curves.easeOutBack.transform(((t - 0.74) / 0.26).clamp(0, 1)),
    );
  }

  void _paintPlant(
    Canvas canvas,
    Offset foot, {
    required double grown,
    required double open,
  }) {
    if (grown <= 0) return;
    final tall = characterSize * 0.42 * grown;
    final top = foot - Offset(0, tall);
    const green = Color(0xFF22C55E);
    canvas.drawLine(
      foot,
      top,
      Paint()
        ..color = const Color(0xFF15803D)
        ..strokeWidth = 3.5
        ..strokeCap = StrokeCap.round,
    );
    if (grown > 0.45) {
      final leaf = characterSize * 0.11 * ((grown - 0.45) / 0.55);
      for (final side in const [-1.0, 1.0]) {
        canvas
          ..save()
          ..translate(foot.dx, foot.dy - tall * 0.42)
          ..rotate(side * 0.9)
          ..drawOval(
            Rect.fromLTWH(-leaf * 0.32, -leaf, leaf * 0.64, leaf),
            Paint()..color = green,
          )
          ..restore();
      }
    }
    if (open <= 0) return;
    final petal = characterSize * 0.062 * open;
    final petals = Paint()..color = const Color(0xFFF9A8D4);
    for (var index = 0; index < 6; index++) {
      final angle = index * math.pi / 3;
      canvas.drawCircle(
        top + Offset(math.cos(angle), math.sin(angle)) * petal,
        petal * 0.72,
        petals,
      );
    }
    canvas.drawCircle(top, petal * 0.7, Paint()..color = PlanPalette.warm);
  }

  @override
  bool shouldRepaint(_GuardBackPainter old) =>
      old.characterSize != characterSize;
}

/// The shield the companion holds up in front of itself.
class _ShieldPainter extends CustomPainter {
  _ShieldPainter(this.progress, {required this.characterSize})
    : super(repaint: progress);

  final Animation<double> progress;
  final double characterSize;

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.value;
    final raised = Curves.easeOutBack.transform((t / 0.24).clamp(0, 1));
    if (raised <= 0) return;
    // It jolts a little each time something hits.
    var jolt = 0.0;
    for (final app in GuardScene._apps) {
      final since = t - app.hit;
      if (since >= 0 && since < 0.12) {
        jolt = math.max(jolt, math.sin(since / 0.12 * math.pi));
      }
    }
    final w = characterSize * 0.34;
    final h = characterSize * 0.4;
    final center = Offset(
      size.width / 2 + characterSize * 0.36,
      _feet(size.height, characterSize) -
          characterSize * 0.3 +
          (1 - raised) * h * 0.6,
    );
    canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..rotate(0.1)
      ..scale(raised * (1 + 0.1 * jolt));
    final shape = Path()
      ..moveTo(-w / 2, -h / 2 + h * 0.08)
      ..quadraticBezierTo(0, -h / 2 - h * 0.08, w / 2, -h / 2 + h * 0.08)
      ..lineTo(w / 2, 0)
      ..quadraticBezierTo(w / 2, h * 0.36, 0, h / 2)
      ..quadraticBezierTo(-w / 2, h * 0.36, -w / 2, 0)
      ..close();
    final bounds = Rect.fromCenter(center: Offset.zero, width: w, height: h);
    canvas
      ..drawShadow(shape, Colors.black, 3, true)
      ..drawPath(
        shape,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFA78BFA), PlanPalette.block],
          ).createShader(bounds),
      )
      ..drawPath(
        shape,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeJoin = StrokeJoin.round,
      )
      ..drawPath(
        Path()
          ..moveTo(-w * 0.2, 0)
          ..lineTo(-w * 0.04, h * 0.14)
          ..lineTo(w * 0.22, -h * 0.14),
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.5
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_ShieldPainter old) => old.characterSize != characterSize;
}
