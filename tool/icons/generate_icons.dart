// Draws the app icon from the same code that draws the companion in the app
// and writes every size Android and iOS need:
//   flutter test tool/icons/generate_icons.dart
// Set ICON_PREVIEW=<dir> to write large previews of the variants instead.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:companion/ui/core/widgets/companion_art.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const ink = Color(0xFF0F172A);
const cream = Color(0xFFFFFBEB);
const leaf = Color(0xFF34D399);
const leafOnLight = Color(0xFF059669);

/// The companion as a mark: eyes open, a two-leaf sprout, no shadow.
/// [extent] is how much of the canvas width its body takes.
void paintMark(
  Canvas canvas,
  double size, {
  required Color body,
  required Color face,
  required Color plant,
  required double extent,
  bool cutOutFace = false,
}) {
  // A short stem with only its first two leaves, drawn bold so it still
  // reads at 48 pixels.
  final pose = CompanionPose()
    ..growth = 0.15
    ..plantScale = 1.9;
  // paintCompanion draws a body 0.72 wide in its box.
  final box = size * extent / 0.72;
  // Body plus sprout is about 0.84 of the box tall and sits on its bottom.
  final top = (size - box * 0.84) / 2 - box * 0.10;
  canvas.save();
  canvas.translate((size - box) / 2, top);
  if (cutOutFace) canvas.saveLayer(null, Paint());
  paintCompanion(
    canvas,
    Size.square(box),
    pose,
    CompanionColors(
      body: body,
      face: face,
      plant: plant,
      flower: plant,
      muted: body,
      shadow: const Color(0x00000000),
    ),
    withShadow: false,
    faceBlendMode: cutOutFace ? BlendMode.clear : BlendMode.srcOver,
  );
  if (cutOutFace) canvas.restore();
  canvas.restore();
}

Future<void> _write(
  WidgetTester tester,
  String path,
  int size,
  void Function(Canvas canvas, double size) paint,
) async {
  final recorder = ui.PictureRecorder();
  paint(Canvas(recorder), size.toDouble());
  final picture = recorder.endRecording();
  await tester.runAsync(() async {
    final image = await picture.toImage(size, size);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    File(path)
      ..parent.createSync(recursive: true)
      ..writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

void _fullIcon(Canvas canvas, double size) {
  canvas.drawPaint(Paint()..color = ink);
  paintMark(canvas, size, body: cream, face: ink, plant: leaf, extent: 0.56);
}

void _roundIcon(Canvas canvas, double size) {
  canvas.drawCircle(Offset(size / 2, size / 2), size / 2, Paint()..color = ink);
  paintMark(canvas, size, body: cream, face: ink, plant: leaf, extent: 0.5);
}

// Adaptive layers are 108dp with only the middle 66dp always visible.
void _foreground(Canvas canvas, double size) =>
    paintMark(canvas, size, body: cream, face: ink, plant: leaf, extent: 0.36);

void _monochrome(Canvas canvas, double size) => paintMark(
  canvas,
  size,
  body: Colors.black,
  face: Colors.black,
  plant: Colors.black,
  extent: 0.36,
  cutOutFace: true,
);

void main() {
  final preview = Platform.environment['ICON_PREVIEW'];

  if (preview != null) {
    testWidgets('previews', (tester) async {
      await _write(tester, '$preview/icon_ink.png', 512, _fullIcon);
      await _write(tester, '$preview/icon_cream.png', 512, (canvas, size) {
        canvas.drawPaint(Paint()..color = cream);
        paintMark(
          canvas,
          size,
          body: ink,
          face: cream,
          plant: leafOnLight,
          extent: 0.56,
        );
      });
      await _write(tester, '$preview/icon_48.png', 48, _fullIcon);
      await _write(tester, '$preview/adaptive_masked.png', 512, (canvas, size) {
        // What a launcher shows: background plus foreground, cut to the
        // middle 72 of 108dp as a circle.
        canvas.drawPaint(Paint()..color = const Color(0xFF888888));
        final layer = size * 108 / 72;
        canvas.save();
        canvas.clipPath(Path()..addOval(Rect.fromLTWH(0, 0, size, size)));
        canvas.drawPaint(Paint()..color = ink);
        canvas.translate((size - layer) / 2, (size - layer) / 2);
        _foreground(canvas, layer);
        canvas.restore();
      });
      await _write(tester, '$preview/monochrome.png', 512, (canvas, size) {
        canvas.drawPaint(Paint()..color = const Color(0xFFBFD8FF));
        _monochrome(canvas, size);
      });
    });
    return;
  }

  testWidgets('android icons', (tester) async {
    const res = 'android/app/src/main/res';
    const densities = {
      'mdpi': 1.0,
      'hdpi': 1.5,
      'xhdpi': 2.0,
      'xxhdpi': 3.0,
      'xxxhdpi': 4.0,
    };
    for (final MapEntry(key: name, value: scale) in densities.entries) {
      final dir = '$res/mipmap-$name';
      final legacy = (48 * scale).round();
      final layer = (108 * scale).round();
      await _write(tester, '$dir/ic_launcher.png', legacy, _fullIcon);
      await _write(tester, '$dir/ic_launcher_round.png', legacy, _roundIcon);
      await _write(
        tester,
        '$dir/ic_launcher_foreground.png',
        layer,
        _foreground,
      );
      await _write(
        tester,
        '$dir/ic_launcher_monochrome.png',
        layer,
        _monochrome,
      );
    }
    // Store listing icon.
    await _write(tester, 'assets/brand/icon_512.png', 512, _fullIcon);
  });

  testWidgets('ios icons', (tester) async {
    const dir = 'ios/Runner/Assets.xcassets/AppIcon.appiconset';
    const sizes = {
      'Icon-App-20x20@1x': 20,
      'Icon-App-20x20@2x': 40,
      'Icon-App-20x20@3x': 60,
      'Icon-App-29x29@1x': 29,
      'Icon-App-29x29@2x': 58,
      'Icon-App-29x29@3x': 87,
      'Icon-App-40x40@1x': 40,
      'Icon-App-40x40@2x': 80,
      'Icon-App-40x40@3x': 120,
      'Icon-App-60x60@2x': 120,
      'Icon-App-60x60@3x': 180,
      'Icon-App-76x76@1x': 76,
      'Icon-App-76x76@2x': 152,
      'Icon-App-83.5x83.5@2x': 167,
      'Icon-App-1024x1024@1x': 1024,
    };
    for (final MapEntry(key: name, value: size) in sizes.entries) {
      await _write(tester, '$dir/$name.png', size, _fullIcon);
    }
  });
}
