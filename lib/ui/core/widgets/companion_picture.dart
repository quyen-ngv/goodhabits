import 'dart:typed_data';
import 'dart:ui' as ui;

import '../../../domain/models/pet.dart';
import '../../../domain/models/plant.dart';
import 'companion_art.dart';
import 'day_scene.dart';
import 'scene_things.dart';

/// The companion with [plant] on its head as a square PNG of [size] pixels
/// on a clear background, for places outside the app such as the widget on
/// the home screen. It wears the colours of the daytime scene.
Future<Uint8List> renderCompanionPng(
  PetLook look,
  DayPlant plant, {
  int size = 240,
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
  paintCompanion(
    ui.Canvas(recorder),
    ui.Size.square(size.toDouble()),
    pose,
    sceneCompanionColors(DayPhase.day),
  );
  final image = await recorder.endRecording().toImage(size, size);
  try {
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    return bytes!.buffer.asUint8List();
  } finally {
    image.dispose();
  }
}
