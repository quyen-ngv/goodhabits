import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../domain/models/pet.dart';
import '../../../domain/models/scene.dart';
import '../../features/settings/view_models/settings_view_model.dart';
import 'companion_art.dart';
import 'companion_character.dart';
import 'scene_things.dart';
import 'scene_world.dart';
import 'season.dart';

export '../../../domain/models/scene.dart';
export 'scene_world.dart' show SceneWorld, WorldPlan;

/// The part of the day the companion's little world is in.
enum DayPhase {
  morning,
  day,
  evening,
  night;

  static DayPhase at(DateTime time) => switch (time.hour) {
    >= 5 && < 11 => morning,
    >= 11 && < 17 => day,
    >= 17 && < 21 => evening,
    _ => night,
  };
}

/// The scenery the user chose, or else the home of their companion.
SceneKind sceneOf(BuildContext context) {
  final companion = PetLookScope.maybeOf(context)?.kind;
  return context.watch<SettingsViewModel?>()?.scene ??
      SceneKind.homeOf(companion ?? const PetLook().kind);
}

/// What the sky looks like before its picture is there, and where the sun or
/// the moon stands, as a part of the height.
({Color sky, double light}) _lookOf(DayPhase phase) => switch (phase) {
  DayPhase.morning => (sky: const Color(0xFFB2DCF3), light: 0.34),
  DayPhase.day => (sky: const Color(0xFF8BD0F7), light: 0.27),
  DayPhase.evening => (sky: const Color(0xFFB07FD0), light: 0.40),
  DayPhase.night => (sky: const Color(0xFF3B58B2), light: 0.29),
};

/// What the hour does to the colours of everything on the land, and the
/// colour of its clouds; as in `tool/paint_scenes.py`.
DayLight _dayLight(DayPhase phase) => switch (phase) {
  DayPhase.morning => (
    shade: const Color(0xFFFFFAF0),
    tint: const Color(0xFFFFDCA6),
    amount: 0.10,
  ),
  DayPhase.day => (
    shade: const Color(0xFFFFFFFF),
    tint: const Color(0xFFFFF2A8),
    amount: 0.06,
  ),
  DayPhase.evening => (
    shade: const Color(0xFFE4CCDC),
    tint: const Color(0xFF7A5CB2),
    amount: 0.17,
  ),
  DayPhase.night => (
    shade: const Color(0xFFA6B6E8),
    tint: const Color(0xFF3F5FB0),
    amount: 0.25,
  ),
};

Color _cloudColor(DayPhase phase) => switch (phase) {
  DayPhase.morning => const Color(0xFFFFEFE6),
  DayPhase.day => const Color(0xFFFFFFFF),
  DayPhase.evening => const Color(0xFFFFCDB6),
  DayPhase.night => const Color(0xFF93A6DC),
};

/// Where the near land begins in a scene [w] wide and [h] tall, whose
/// picture is cut as [_crop] says.
double _groundOf(double w, double h) {
  final picture = math.max(w / 1440, h / 900) * 900;
  final top = (h - picture) * (_crop.y + 1) / 2;
  return math.min(top + picture * 0.815, h * 0.86);
}

/// The colours the companion wears inside the scene of [phase], whatever
/// the app theme is.
ColorFilter? sceneLight(DayPhase phase) => lightOf(_dayLight(phase));

CompanionColors sceneCompanionColors(DayPhase phase) => CompanionColors(
  body: const Color(0xFFFFFBEB),
  face: const Color(0xFF0F172A),
  plant: switch (phase) {
    DayPhase.morning || DayPhase.day => const Color(0xFF15803D),
    DayPhase.evening || DayPhase.night => const Color(0xFF86EFAC),
  },
  flower: const Color(0xFFFBBF24),
  muted: Colors.white.withValues(alpha: 0.85),
  shadow: Colors.black.withValues(alpha: 0.20),
  // Less than on the land, so that it stays what one looks at.
  light: lightOf(_dayLight(phase), part: 0.45),
);

/// The pictures a scene is put together from, painted by
/// `tool/paint_scenes.py`: the sky, the sun or the moon, and the land.
String _skyOf(DayPhase phase) => 'assets/scenes/sky_${phase.name}.webp';
String _lightOf(DayPhase phase) => 'assets/scenes/light_${phase.name}.webp';
String _landOf(DayPhase phase, SceneKind kind) =>
    'assets/scenes/${kind.name}_${phase.name}.webp';

/// Which part of a picture stays when the scene has another shape: more of
/// the land than of the sky, for the companion stands on it.
const _crop = Alignment(0, 0.35);

/// How large the picture of the light is; the disc itself is a little under
/// half of it. In a tall scene it goes by the width.
double _lightWidth(double w, double h) => math.min(h, w * 0.9) * 0.56;

/// The companion's little world: a painting of the land of [kind] under a
/// sky that follows the time of day, with a little life in the air. [child]
/// is laid over it.
///
/// Only the life in the air moves, slowly and while it is on screen; with
/// animations turned off on the phone it stands still.
class DayScene extends StatefulWidget {
  const DayScene({
    super.key,
    required this.phase,
    this.kind,
    this.borderRadius = const BorderRadius.all(Radius.circular(28)),
    this.lightX = 0.84,
    this.season,
    this.world,
    required this.child,
  });

  /// The decoration of the time of year; that of the [SeasonScope] around
  /// it, if any, when left out.
  final Season? season;

  /// What the user's good choices have brought here; an empty land when left
  /// out.
  final SceneWorld? world;

  /// How far across the sun or the moon stands, as a part of the width.
  final double lightX;

  final DayPhase phase;

  /// How round the corners are; zero where the scene fills the screen.
  final BorderRadius borderRadius;

  /// The land to show; the user's choice when left out.
  final SceneKind? kind;
  final Widget child;

  @override
  State<DayScene> createState() => _DaySceneState();
}

class _DaySceneState extends State<DayScene>
    with SingleTickerProviderStateMixin {
  /// Seconds since the scene appeared.
  final _time = ValueNotifier<double>(0);
  late final Ticker _ticker = createTicker(_onTick);

  /// Slow things need few frames: about 30 a second keeps the phone cool.
  static const _frame = Duration(milliseconds: 33);
  Duration _last = Duration.zero;

  void _onTick(Duration elapsed) {
    if (elapsed - _last < _frame) return;
    _last = elapsed;
    _time.value = elapsed.inMicroseconds / Duration.microsecondsPerSecond;
  }

  /// When today's plant last grew, and whether it opened then.
  double _poppedAt = -10;
  bool _opened = false;

  @override
  void initState() {
    super.initState();
    SceneThings.load();
  }

  @override
  void didUpdateWidget(DayScene old) {
    super.didUpdateWidget(old);
    final before = old.world?.today;
    final now = widget.world?.today;
    if (before == null || now == null || now.steps <= before.steps) return;
    if (!_ticker.isActive) return;
    _poppedAt = _time.value;
    _opened = now.isBloomed && !before.isBloomed;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final moves = !MediaQuery.disableAnimationsOf(context);
    if (moves && !_ticker.isActive) {
      _ticker.start();
    } else if (!moves && _ticker.isActive) {
      _ticker.stop();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final kind = widget.kind ?? sceneOf(context);
    return ClipRRect(
      borderRadius: widget.borderRadius,
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          // The paintings are drawn once; the clouds pass between the sky and
          // the land, and what lives there is in front of both.
          Positioned.fill(
            child: RepaintBoundary(
              child: _Painting(phase: widget.phase, lightX: widget.lightX),
            ),
          ),
          Positioned.fill(
            child: RepaintBoundary(
              child: CustomPaint(painter: _CloudPainter(widget.phase, _time)),
            ),
          ),
          Positioned.fill(
            child: RepaintBoundary(
              child: _Painting(phase: widget.phase, kind: kind),
            ),
          ),
          Positioned.fill(
            child: RepaintBoundary(
              child: CustomPaint(
                painter: _AirPainter(
                  widget.phase,
                  _time,
                  kind: kind,
                  season: widget.season ?? SeasonScope.maybeOf(context),
                  world: widget.world,
                  poppedAt: _poppedAt,
                  hasOpened: _opened,
                ),
              ),
            ),
          ),
          widget.child,
        ],
      ),
    );
  }
}

/// The sky with its light, or the land of [kind] when that is given.
class _Painting extends StatelessWidget {
  const _Painting({required this.phase, this.kind, this.lightX = 0});

  final DayPhase phase;
  final SceneKind? kind;
  final double lightX;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final w = box.maxWidth;
      final h = box.maxHeight;
      final look = _lookOf(phase);
      final light = _lightWidth(w, h);
      // A thumbnail does not need the whole picture in memory.
      final cacheWidth =
          math.max(w, h * 1.6) * MediaQuery.devicePixelRatioOf(context) < 560
          ? 560
          : null;
      Widget layer(String asset) => Image.asset(
        asset,
        fit: BoxFit.cover,
        alignment: _crop,
        cacheWidth: cacheWidth,
        gaplessPlayback: true,
        filterQuality: FilterQuality.medium,
        excludeFromSemantics: true,
      );
      if (kind case final kind?) return layer(_landOf(phase, kind));
      return ColoredBox(
        color: look.sky,
        child: Stack(
          fit: StackFit.expand,
          children: [
            layer(_skyOf(phase)),
            Positioned(
              left: w * lightX - light / 2,
              top: h * look.light - light / 2,
              width: light,
              height: light,
              child: Image.asset(
                _lightOf(phase),
                gaplessPlayback: true,
                filterQuality: FilterQuality.medium,
                excludeFromSemantics: true,
              ),
            ),
          ],
        ),
      );
    },
  );
}

/// Two clouds on their slow way across the sky.
class _CloudPainter extends CustomPainter {
  _CloudPainter(this.phase, this.time)
    : super(repaint: Listenable.merge([time, SceneThings.isReady]));

  final DayPhase phase;
  final ValueListenable<double> time;

  @override
  void paint(Canvas canvas, Size size) {
    final image = SceneThings.of('cloud');
    if (image == null) return;
    final w = size.width;
    final h = size.height;
    final u = math.min(h, w * 0.62);
    final paint = Paint()
      ..filterQuality = FilterQuality.medium
      ..colorFilter = ColorFilter.mode(
        _cloudColor(phase).withValues(alpha: 0.85),
        BlendMode.modulate,
      );
    for (final (start, y, wide, pace) in const [
      (0.20, 0.10, 0.52, 0.0062),
      (0.78, 0.26, 0.36, 0.0040),
    ]) {
      final width = u * wide;
      final x = (start + time.value * pace) % 1 * (w + width) - width;
      canvas.drawImageRect(
        image,
        Offset.zero & Size(image.width.toDouble(), image.height.toDouble()),
        Rect.fromLTWH(x, h * y, width, width * 0.72),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_CloudPainter old) => old.phase != phase;
}

/// What lives in front of the painting: the [world] the user has grown,
/// stars that twinkle and fireflies after dark, pollen by day, and the
/// decoration of the season.
class _AirPainter extends CustomPainter {
  _AirPainter(
    this.phase,
    this.time, {
    required this.kind,
    this.season,
    this.world,
    this.poppedAt = -10,
    this.hasOpened = false,
  }) : super(repaint: Listenable.merge([time, SceneThings.isReady]));

  final SceneKind kind;
  final SceneWorld? world;
  final double poppedAt;
  final bool hasOpened;

  final DayPhase phase;
  final ValueListenable<double> time;
  final Season? season;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final t = time.value;
    final isDark = phase == DayPhase.night || phase == DayPhase.evening;
    final random = math.Random(7);
    if (world case final world?) {
      paintWorld(
        canvas,
        size,
        t,
        world,
        light: _dayLight(phase),
        isDark: isDark,
        kind: kind,
        ground: _groundOf(w, h),
        popped: t - poppedAt,
        burst: hasOpened,
      );
    }
    if (isDark) {
      for (var star = 0; star < 9; star++) {
        final at = Offset(
          w * random.nextDouble(),
          h * (0.04 + random.nextDouble() * 0.34),
        );
        final pace = 0.5 + random.nextDouble();
        final glow = math.pow(0.5 + 0.5 * math.sin(t * pace + star * 2.3), 3);
        paintGlow(
          canvas,
          at,
          3.2,
          const Color(0xFFFFE6CC).withValues(alpha: 0.9 * glow),
        );
      }
    }
    for (var mote = 0; mote < 9; mote++) {
      final seed = random.nextDouble();
      final pace = 0.5 + random.nextDouble();
      final glow = 0.3 + 0.7 * (0.5 + 0.5 * math.sin(t * pace * 1.6 + mote));
      final at = Offset(
        w * ((seed * 5 + t * 0.005 * pace) % 1) +
            math.sin(t * 0.4 * pace + mote) * w * 0.02,
        h * (0.94 - (seed + t * 0.010 * pace) % 1 * 0.42),
      );
      paintGlow(
        canvas,
        at,
        isDark ? 6 : 3.4,
        (isDark ? const Color(0xFFFFDFA0) : const Color(0xFFFFF8E6)).withValues(
          alpha: glow * (isDark ? 0.75 : 0.6),
        ),
      );
    }
    if (season case final season?) paintSeason(canvas, w, h, t, season);
  }

  @override
  bool shouldRepaint(_AirPainter old) =>
      old.phase != phase ||
      old.season != season ||
      old.kind != kind ||
      old.world != world ||
      old.poppedAt != poppedAt;
}

/// The scenery of [kind] at [phase] as a PNG, standing still, for places
/// outside the app such as the widgets on the home screen.
Future<Uint8List> renderScenePng(
  DayPhase phase,
  SceneKind kind, {
  int width = 480,
  int height = 240,
  SceneWorld? world,
}) async {
  if (world != null) await SceneThings.load();
  final w = width.toDouble();
  final h = height.toDouble();
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  final light = _lightWidth(w, h);
  await _lay(canvas, _skyOf(phase), Offset.zero & Size(w, h));
  await _lay(
    canvas,
    _lightOf(phase),
    Rect.fromCenter(
      center: Offset(w * 0.84, h * _lookOf(phase).light),
      width: light,
      height: light,
    ),
  );
  await _lay(canvas, _landOf(phase, kind), Offset.zero & Size(w, h));
  if (world != null) {
    paintWorld(
      canvas,
      Size(w, h),
      0,
      world,
      light: _dayLight(phase),
      isDark: phase == DayPhase.evening || phase == DayPhase.night,
      kind: kind,
      ground: _groundOf(w, h),
    );
  }
  return pngOf(recorder.endRecording(), width, height);
}

/// Lays the picture [asset] over [rect].
Future<void> _lay(Canvas canvas, String asset, Rect rect) async {
  final data = await rootBundle.load(asset);
  final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
  final image = (await codec.getNextFrame()).image;
  codec.dispose();
  paintImage(
    canvas: canvas,
    rect: rect,
    image: image,
    fit: BoxFit.cover,
    alignment: _crop,
    filterQuality: FilterQuality.medium,
  );
  image.dispose();
}

/// The scenery of [kind] at [phase] on a tall screen: the sky fills it, and
/// the land keeps its own shape at the foot instead of being blown up.
Future<void> paintTallScene(
  Canvas canvas,
  Size size,
  DayPhase phase,
  SceneKind kind,
) async {
  final w = size.width;
  final h = size.height;
  final land = h * 0.55;
  final light = _lightWidth(w, land);
  await _lay(canvas, _skyOf(phase), Offset.zero & size);
  await _lay(
    canvas,
    _lightOf(phase),
    Rect.fromCenter(
      center: Offset(w * 0.80, h * 0.16),
      width: light,
      height: light,
    ),
  );
  await _lay(canvas, _landOf(phase, kind), Rect.fromLTWH(0, h - land, w, land));
}

/// [picture] as a PNG of [width] by [height] pixels.
Future<Uint8List> pngOf(ui.Picture picture, int width, int height) async {
  final image = await picture.toImage(width, height);
  picture.dispose();
  try {
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    return bytes!.buffer.asUint8List();
  } finally {
    image.dispose();
  }
}
