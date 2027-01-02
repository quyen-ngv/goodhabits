import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../../domain/models/garden_story.dart';
import '../../../domain/models/pet.dart';
import '../../../domain/models/plant.dart';
import '../../../domain/models/scene.dart';
import 'scene_things.dart';

/// Where things stand, as parts of the width, so that none of them is behind
/// the companion or under the words of the screen.
enum WorldPlan {
  /// Leading a page: the companion on the left, numbers in the corner.
  lead(home: 0.60, lantern: 0.42, tree: 0.87, companion: 0.17, corner: 0.62),

  /// The same scene as a tall column: the companion in the middle.
  column(home: 0.22, lantern: 0.80, tree: 0.86, companion: 0.5, corner: 0.62),

  /// The companion's room: its home on the left, and the treats in the
  /// corner under it.
  room(home: 0.20, lantern: 0.40, tree: 0.88, companion: 0.625, corner: 0.28);

  const WorldPlan({
    required this.home,
    required this.lantern,
    required this.tree,
    required this.companion,
    required this.corner,
  });

  final double home;
  final double lantern;
  final double tree;
  final double companion;

  /// From here to the edge the front is kept free: to the left edge in the
  /// room, to the right one elsewhere.
  final double corner;

  bool isInCorner(double x) => this == room ? x < corner : x > corner;
}

/// What the user's good choices have brought to the scene: a flower for
/// every day that bloomed, today's plant, the homes earned, and what the
/// story of the garden has added.
@immutable
class SceneWorld {
  SceneWorld({
    required Garden garden,
    this.home,
    this.homes = const [],
    this.plan = WorldPlan.lead,
  }) : blooms = garden.blooms,
       today = garden.todayPlant;

  /// The flowers of the days before today, oldest first.
  final List<FlowerKind> blooms;
  final DayPlant today;

  /// The home the companion lives in, and the others it has, which make a
  /// small village further off.
  final HomeKind? home;
  final List<HomeKind> homes;
  final WorldPlan plan;

  GardenChapter get chapter =>
      GardenChapter.of(blooms.length + (today.isBloomed ? 1 : 0));

  bool has(GardenChapter other) => chapter.index >= other.index;
}

/// Places for flowers from the home outwards: how far across, and how near.
/// They are always the same, so a flower never moves once it is planted.
List<(double, double)> flowerPlaces(WorldPlan plan) =>
    _places[plan] ??= _findPlaces(plan);

final _places = <WorldPlan, List<(double, double)>>{};

/// No more flowers than this stand in the scene; after that the newest takes
/// the place of the oldest.
const mostFlowers = 64;

List<(double, double)> _findPlaces(WorldPlan plan) {
  final found = <(double, double)>[];
  // A tall scene has deep ground: flowers fit in front of the home there, and
  // would stand in rows if the strips beside it had to hold them all.
  final isColumn = plan == WorldPlan.column;
  for (var i = 1; found.length < mostFlowers && i < 400; i++) {
    // Evenly spread without looking like rows.
    final x = 0.02 + 0.96 * ((0.5 + i * 0.7548776662) % 1);
    final near = (0.5 + i * 0.5698402910) % 1;
    if ((x - plan.companion).abs() < 0.13 && near > 0.25) continue;
    // The way to the door stays open.
    final isInFront = isColumn && near > 0.70;
    if (!isInFront && (x - plan.home).abs() < (near < 0.58 ? 0.12 : 0.085)) {
      continue;
    }
    if (plan.isInCorner(x) && near > 0.60) continue;
    if (isColumn &&
        found.any(
          (other) =>
              (other.$1 - x).abs() < 0.06 && (other.$2 - near).abs() < 0.16,
        )) {
      continue;
    }
    found.add((x, near));
  }
  double far((double, double) place) =>
      (place.$1 - plan.home).abs() + 0.06 * place.$2;
  return found..sort((a, b) => far(a).compareTo(far(b)));
}

/// The light of [phase] on a thing that was painted in daylight, the same as
/// on the land. [part] is how much of it is felt.
ui.ColorFilter? lightOf(DayLight light, {double part = 1}) {
  final (:shade, :tint, :amount) = light;
  final t = amount * part;
  double by(double channel) => (1 + (channel - 1) * part) * (1 - t);
  return ColorFilter.matrix([
    by(shade.r), 0, 0, 0, tint.r * 255 * t, //
    0, by(shade.g), 0, 0, tint.g * 255 * t,
    0, 0, by(shade.b), 0, tint.b * 255 * t,
    0, 0, 0, 1, 0,
  ]);
}

/// What an hour does to a colour: darkens it to [shade], then mixes in some
/// [tint]. The same numbers are in `tool/paint_scenes.py`.
typedef DayLight = ({Color shade, Color tint, double amount});

/// Draws [world] on the ground of a scene that is [size] large, [t] seconds
/// after it appeared. [ground] is where the near land begins. [popped] is how
/// long ago today's plant grew, and [burst] whether it opened then.
void paintWorld(
  Canvas canvas,
  Size size,
  double t,
  SceneWorld world, {
  required DayLight light,
  required bool isDark,
  required SceneKind kind,
  required double ground,
  double popped = 10,
  bool burst = false,
}) {
  final w = size.width;
  final h = size.height;
  final plan = world.plan;
  final u = math.min(h, w * 0.62);
  final bottom = h * 0.975;
  final paint = Paint()
    ..filterQuality = FilterQuality.medium
    ..colorFilter = lightOf(light);

  double footOf(double near) => ui.lerpDouble(ground, bottom, near)!;
  double scaleOf(double near) => 0.70 + 0.34 * near;

  /// The wind comes over the land from the left, in gusts.
  double wind(double x) {
    final gust = math.max(0.0, math.sin(t * 0.55 - x * 3.2));
    return 0.035 * math.sin(t * 1.3 + x * 9) + 0.11 * math.pow(gust, 5);
  }

  void thing(
    String name,
    double x,
    double foot,
    double tall, {
    double lean = 0,
    double wide = 1,
    Paint? with_,
  }) {
    final image = SceneThings.of(name);
    if (image == null || tall <= 0) return;
    canvas
      ..save()
      ..translate(x, foot)
      ..skew(-lean, 0)
      ..drawImageRect(
        image,
        Offset.zero & Size(image.width.toDouble(), image.height.toDouble()),
        Rect.fromLTRB(-tall * wide / 2, -tall, tall * wide / 2, 0),
        with_ ?? paint,
      )
      ..restore();
  }

  /// A soft shadow that holds a thing to the ground.
  void shadow(double x, double foot, double wide) {
    final rect = Rect.fromCenter(
      center: Offset(x, foot),
      width: wide,
      height: wide * 0.20,
    );
    canvas.drawOval(
      rect,
      Paint()
        ..color = const Color(0x3A1E3A2A)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, wide * 0.045),
    );
  }

  void glow(Offset at, double radius, double strength) {
    canvas.drawCircle(
      at,
      radius,
      Paint()
        ..blendMode = BlendMode.plus
        ..shader = ui.Gradient.radial(
          at,
          radius,
          [
            Color.fromRGBO(255, 190, 96, 0.62 * strength),
            Color.fromRGBO(255, 160, 80, 0.20 * strength),
            const Color(0x00FFA050),
          ],
          const [0, 0.4, 1],
        ),
    );
  }

  /// A lamp behind the window of a home, a little restless.
  void window(HomeKind home, double x, double foot, double tall) {
    if (!isDark) return;
    final (dx, dy, r) = _windowOf(home);
    final flicker = 0.88 + 0.12 * math.sin(t * 2.1 + x);
    glow(
      Offset(x + (dx - 0.5) * tall, foot + (dy - 1) * tall),
      tall * r,
      flicker,
    );
  }

  // The village further off.
  final others = [
    for (final home in HomeKind.values)
      if (home != world.home && world.homes.contains(home)) home,
  ];
  for (final (index, home) in others.indexed) {
    const spots = [0.74, 0.34, 0.95, 0.06];
    final x = w * spots[index % spots.length];
    final foot = ground + u * (index.isEven ? 0.012 : 0.0);
    thing(homeThing(home), x, foot, u * 0.15);
    window(home, x, foot, u * 0.15);
  }

  // Everything nearer, drawn from far to near so that it overlaps rightly.
  final near = <(double, VoidCallback)>[];
  if (world.has(GardenChapter.fence)) {
    final tile = u * 0.21;
    near.add((
      -1,
      () {
        for (var i = -3; i <= 3; i++) {
          thing('fence', w * plan.home + i * tile * 0.985, footOf(0.06), tile);
        }
      },
    ));
  }
  if (world.has(GardenChapter.blossomTree)) {
    final tall = u * 0.50;
    near.add((
      0.10,
      () {
        final x = w * plan.tree;
        final foot = footOf(0.10);
        shadow(x, foot, tall * 0.6);
        thing('blossom', x, foot, tall, lean: wind(plan.tree) * 0.25);
        for (var i = 0; i < 5; i++) {
          final fall = (t * 0.07 + i * 0.37) % 1;
          _petal(
            canvas,
            Offset(
              x - tall * (0.35 - i * 0.16) - fall * tall * 0.5,
              foot - tall * 0.65 * (1 - fall),
            ),
            tall * 0.045,
            t * 1.4 + i,
            const Color(0xFFFFC4D6).withValues(alpha: math.sin(fall * math.pi)),
          );
        }
      },
    ));
  }
  if (world.home case final home?) {
    final tall = u * 0.38;
    near.add((
      0.34,
      () {
        final x = w * plan.home;
        final foot = footOf(0.34);
        shadow(x, foot, tall * 0.95);
        thing(homeThing(home), x, foot, tall);
        window(home, x, foot, tall);
        if (home == HomeKind.cabin) {
          _smoke(canvas, Offset(x + tall * 0.21, foot - tall * 0.88), tall, t);
        }
      },
    ));
  }
  if (world.has(GardenChapter.lantern)) {
    final tall = u * 0.30;
    near.add((
      0.30,
      () {
        final x = w * plan.lantern;
        final foot = footOf(0.30);
        thing('lantern', x, foot, tall, lean: wind(plan.lantern) * 0.12);
        if (isDark) {
          glow(
            Offset(x + tall * 0.16, foot - tall * 0.66),
            tall * 0.42,
            0.9 + 0.1 * math.sin(t * 1.7),
          );
        }
      },
    ));
  }
  if (kind != SceneKind.beach) {
    for (var i = 1; i <= 11; i++) {
      final x = (0.3 + i * 0.6180339887) % 1;
      final y = 0.15 + 0.85 * ((i * 0.37) % 1);
      near.add((
        y,
        () => thing(
          'grass',
          w * x,
          footOf(y),
          u * 0.085 * scaleOf(y),
          lean: wind(x) * 1.6,
        ),
      ));
    }
  }

  final places = flowerPlaces(plan);
  final blooms = world.blooms;
  final first = math.max(0, blooms.length + 1 - places.length);
  for (var i = first; i < blooms.length; i++) {
    final (x, y) = places[i % places.length];
    near.add((
      y,
      () => thing(
        blooms[i].name,
        w * x,
        footOf(y),
        // No two of them are quite the same height.
        u * (0.150 + 0.022 * math.sin(i * 2.4)) * scaleOf(y),
        lean: wind(x),
      ),
    ));
  }

  // Today's plant springs up when it has just grown.
  final today = world.today;
  final (todayX, todayY) = places[blooms.length % places.length];
  final spring = 1 - math.exp(-4.2 * popped) * math.cos(9 * popped);
  final full = u * 0.175 * scaleOf(todayY) * (today.steps == 1 ? 0.82 : 1);
  near.add((
    todayY + 0.001,
    () {
      final at = Offset(w * todayX, footOf(todayY));
      final name = plantThing(today.kind, today.steps);
      thing(name, at.dx, at.dy, full * spring, lean: wind(todayX));
      if (burst && popped < 1.6) {
        final out = popped / 1.6;
        for (var i = 0; i < 12; i++) {
          final angle = i * math.pi / 6 + 0.3;
          final reach =
              full * (0.5 + 0.25 * (i % 3)) * (1 - math.pow(1 - out, 2));
          _petal(
            canvas,
            at +
                Offset(
                  math.cos(angle) * reach,
                  -full * 0.72 +
                      math.sin(angle) * reach +
                      full * 0.7 * out * out,
                ),
            full * 0.13,
            angle + popped * 3,
            _petalColor(today.kind).withValues(alpha: 1 - out * out),
          );
        }
      }
    },
  ));
  // A stable order, or things at the same depth would flicker.
  for (final (_, draw)
      in near.indexed
          .toList()
          .map((entry) => (entry.$2.$1 + entry.$1 * 1e-7, entry.$2.$2))
          .toList()
        ..sort((a, b) => a.$1.compareTo(b.$1))) {
    draw();
  }

  if (!isDark && world.has(GardenChapter.butterflies)) {
    final count = switch (world.chapter) {
      GardenChapter.blossomTree => 4,
      GardenChapter.fence || GardenChapter.lantern => 3,
      _ => 2,
    };
    for (var i = 0; i < count; i++) {
      _butterfly(canvas, w, u, t + i * 31, i, plan, ground, light);
    }
  }
}

/// Where the lamp of a home is, and how far it reaches, in parts of its
/// height from the upper left corner.
(double, double, double) _windowOf(HomeKind home) => switch (home) {
  HomeKind.tent => (0.50, 0.88, 0.26),
  HomeKind.mushroom => (0.645, 0.72, 0.20),
  HomeKind.cabin => (0.65, 0.75, 0.28),
  HomeKind.treehouse => (0.41, 0.49, 0.22),
  HomeKind.igloo => (0.50, 0.90, 0.26),
};

Color _petalColor(FlowerKind kind) => switch (kind) {
  FlowerKind.daisy => const Color(0xFFFFF8EA),
  FlowerKind.cosmos => const Color(0xFFFF9CC8),
  FlowerKind.tulip => const Color(0xFFFF8C8C),
  FlowerKind.forgetMeNot => const Color(0xFF8CC0FF),
  FlowerKind.sunflower => const Color(0xFFFFCB3D),
  FlowerKind.moonflower => const Color(0xFFC3B2FF),
};

void _petal(Canvas canvas, Offset at, double long, double turn, Color color) =>
    paintScrap(canvas, 'petal_one', at, long, turn, color);

/// Draws one of the small white things in [color], turned round its middle.
void paintScrap(
  Canvas canvas,
  String name,
  Offset at,
  double long,
  double turn,
  Color color,
) {
  final image = SceneThings.of(name);
  if (image == null) return;
  canvas
    ..save()
    ..translate(at.dx, at.dy)
    ..rotate(turn)
    ..drawImageRect(
      image,
      Offset.zero & Size(image.width.toDouble(), image.height.toDouble()),
      Rect.fromCenter(center: Offset.zero, width: long, height: long),
      Paint()
        ..filterQuality = FilterQuality.medium
        ..colorFilter = ColorFilter.mode(color, BlendMode.modulate),
    )
    ..restore();
}

/// A soft dot of light, without an edge.
void paintGlow(Canvas canvas, Offset at, double radius, Color color) =>
    canvas.drawCircle(
      at,
      radius,
      Paint()
        ..shader = ui.Gradient.radial(
          at,
          radius,
          [
            color,
            color.withValues(alpha: color.a * 0.35),
            color.withValues(alpha: 0),
          ],
          const [0, 0.35, 1],
        ),
    );

void _smoke(Canvas canvas, Offset from, double tall, double t) {
  for (var i = 0; i < 4; i++) {
    final age = (t * 0.11 + i / 4) % 1;
    paintScrap(
      canvas,
      'puff',
      from +
          Offset(
            tall * (0.16 * age + 0.03 * math.sin(t * 0.8 + i * 2)),
            -tall * 0.42 * age,
          ),
      tall * (0.12 + 0.24 * age),
      i * 1.3,
      const Color(
        0xFFFFFFFF,
      ).withValues(alpha: 0.75 * math.min(1, age * 6) * (1 - age)),
    );
  }
}

/// A butterfly on its way from flower to flower, resting on each for a while.
void _butterfly(
  Canvas canvas,
  double w,
  double u,
  double t,
  int index,
  WorldPlan plan,
  double ground,
  DayLight light,
) {
  final image = SceneThings.of('butterfly');
  if (image == null) return;
  const leg = 7.0;
  final places = flowerPlaces(plan);
  final stop = t ~/ leg;
  Offset place(int n) {
    final (x, y) = places[(n * 5 + index * 2) % 9];
    return Offset(w * x, ground + u * (0.16 * y - 0.13));
  }

  // It flies for two thirds of the time and sits for the rest.
  final part = (t / leg - stop) / 0.66;
  final fly = part >= 1 ? 1.0 : Curves.easeInOut.transform(part);
  final from = place(stop);
  final to = place(stop + 1);
  final isFlying = part < 1;
  final air = isFlying ? math.sin(fly * math.pi) : 0.0;
  final at =
      Offset.lerp(from, to, fly)! +
      Offset(
        math.sin(t * 2.3 + index) * u * 0.03 * air,
        -air * u * 0.16 + math.sin(t * 5.1) * u * 0.014 * air,
      );
  final flap = isFlying
      ? 0.30 + 0.70 * math.sin(t * 15).abs()
      : 0.45 + 0.45 * math.sin(t * 1.9).abs();
  final size = u * (0.068 - 0.006 * index);
  canvas
    ..save()
    ..translate(at.dx, at.dy)
    ..rotate(isFlying ? (to.dx > from.dx ? 0.5 : -0.5) : 0.15)
    ..scale(flap, 1)
    ..drawImageRect(
      image,
      Offset.zero & Size(image.width.toDouble(), image.height.toDouble()),
      Rect.fromCenter(center: Offset.zero, width: size, height: size),
      Paint()
        ..filterQuality = FilterQuality.medium
        ..colorFilter = index.isOdd ? _blue : lightOf(light),
    )
    ..restore();
}

/// Turns the orange butterfly into a blue one.
const _blue = ColorFilter.matrix([
  0.10, 0.30, 0.55, 0, 0, //
  0.25, 0.65, 0.15, 0, 10,
  0.95, 0.10, 0.00, 0, 6,
  0, 0, 0, 1, 0,
]);
