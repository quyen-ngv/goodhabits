import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../../domain/models/pet.dart';
import '../../../domain/models/plant.dart';

/// The picture of each thing painted by `tool/paint_things.py`.
String thingAsset(String name) => 'assets/things/$name.webp';
String homeThing(HomeKind kind) => 'home_${kind.name}';

/// What a plant looks like after [steps] good choices.
String plantThing(FlowerKind kind, int steps) => switch (steps) {
  <= 0 => 'soil',
  1 || 2 => 'sprout',
  < plantFullSteps => 'bud',
  _ => kind.name,
};

/// The painted things as pictures a canvas can draw, kept for as long as the
/// app runs: they are few and small, and every scene needs them.
abstract final class SceneThings {
  static final _images = <String, ui.Image>{};
  static Future<void>? _loading;

  static final _names = [
    for (final home in HomeKind.values) homeThing(home),
    for (final flower in FlowerKind.values) flower.name,
    ...const ['soil', 'sprout', 'bud', 'grass', 'fence', 'lantern', 'blossom'],
    ...const ['cloud', 'butterfly', 'puff', 'petal_one', 'leaf', 'flake'],
    'strokes',
  ];

  /// Turns true once everything can be drawn. Painters listen to it.
  static final ValueNotifier<bool> isReady = ValueNotifier(false);

  /// The picture called [name], or null while it is not there yet.
  static ui.Image? of(String name) => _images[name];

  static Future<void> load() => _loading ??= _load();

  static Future<void> _load() async {
    try {
      await Future.wait([
        for (final name in _names)
          () async {
            final data = await rootBundle.load(thingAsset(name));
            final codec = await ui.instantiateImageCodec(
              data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
            );
            _images[name] = (await codec.getNextFrame()).image;
            codec.dispose();
          }(),
      ]);
      isReady.value = true;
    } on Object catch (error) {
      // A scene without them is still a scene; the next one tries again.
      debugPrint('SceneThings failed: $error');
      _loading = null;
    }
  }
}

/// One painted thing standing by itself, outside a scene.
class ThingImage extends StatelessWidget {
  const ThingImage(this.name, {super.key, required this.size});

  final String name;
  final double size;

  @override
  Widget build(BuildContext context) => Image.asset(
    thingAsset(name),
    width: size,
    height: size,
    filterQuality: FilterQuality.medium,
    gaplessPlayback: true,
    excludeFromSemantics: true,
  );
}
