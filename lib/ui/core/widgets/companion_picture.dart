import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import '../../../domain/models/pet.dart';
import '../../../domain/models/plant.dart';
import 'companion_art.dart';
import 'day_scene.dart';
import 'scene_things.dart';

/// The companion as a PNG on a clear background, drawn on a square of [size]
/// pixels and cut to what was painted, for places outside the app such as the widget on
/// the home screen. It wears the colours of the scene at [phase].
Future<Uint8List> renderCompanionPng(
  PetLook look,
  DayPlant plant, {
  int size = 240,
  DayPhase phase = DayPhase.day,
}) async {
  await SceneThings.load();
  final recorder = ui.PictureRecorder();
  final pose = CompanionPose()
    ..kind = look.kind
    ..accessory = look.accessory
    ..stage = look.stage
    ..growth = plant.growth
    ..bloom = plant.isBloomed ? 1 : 0
    ..flower = plant.kind
    ..smile = 1
    ..eyeScale = 1.12;
  // A tail or a hat reaches outside the square: leave room on every side.
  final margin = size ~/ 2;
  final side = size + margin * 2;
  paintCompanion(
    ui.Canvas(recorder)..translate(margin.toDouble(), margin.toDouble()),
    ui.Size.square(size.toDouble()),
    pose,
    sceneCompanionColors(phase),
  );
  final image = await recorder.endRecording().toImage(side, side);
  try {
    final trimmed = await _trimmed(image);
    try {
      final bytes = await trimmed.toByteData(format: ui.ImageByteFormat.png);
      return bytes!.buffer.asUint8List();
    } finally {
      trimmed.dispose();
    }
  } finally {
    image.dispose();
  }
}

/// [image] without the empty space around what is painted on it.
Future<ui.Image> _trimmed(ui.Image image) async {
  final pixels = (await image.toByteData())!;
  var left = image.width, top = image.height, right = 0, bottom = 0;
  for (var y = 0; y < image.height; y++) {
    for (var x = 0; x < image.width; x++) {
      // Fainter than this is the edge of the shadow.
      if (pixels.getUint8((y * image.width + x) * 4 + 3) < 8) continue;
      left = math.min(left, x);
      right = math.max(right, x + 1);
      top = math.min(top, y);
      bottom = math.max(bottom, y + 1);
    }
  }
  if (right <= left) return image.clone();
  final recorder = ui.PictureRecorder();
  ui.Canvas(
    recorder,
  ).drawImage(image, ui.Offset(-left.toDouble(), -top.toDouble()), ui.Paint());
  return recorder.endRecording().toImage(right - left, bottom - top);
}
