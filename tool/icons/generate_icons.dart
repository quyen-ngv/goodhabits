// Draws the app icon from the same code that draws the companion in the app
// and writes every size Android and iOS need:
//   flutter test tool/icons/generate_icons.dart
// Set ICON_PREVIEW=<dir> to write large previews of the variants instead.
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:companion/domain/models/pet.dart';
import 'package:companion/ui/core/widgets/companion_art.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const ink = Color(0xFF0F172A);
const cream = Color(0xFFFFFBEB);
const leaf = Color(0xFF34D399);

/// The two tones behind each character, light at the top. Each pair differs
/// from the character's body in hue and, above all, in brightness: a pale
/// body stands on a deep colour and a dark body on a pale one. Two colours
/// of the same brightness melt into each other at the size of an icon.
(Color, Color) backdropOf(CompanionKind kind) => switch (kind) {
  CompanionKind.pebble => (const Color(0xFFFFE9A8), const Color(0xFFFFC94D)),
  CompanionKind.cat => (const Color(0xFF12616E), const Color(0xFF0B3B4F)),
  CompanionKind.bunny => (const Color(0xFFA83279), const Color(0xFF6B1F57)),
  CompanionKind.bear => (const Color(0xFFD8F5C4), const Color(0xFF9BDD8A)),
  CompanionKind.chick => (const Color(0xFF3B5BDB), const Color(0xFF2438A8)),
  CompanionKind.puppy => (const Color(0xFFE3F8FF), const Color(0xFFA8E4FB)),
  CompanionKind.fox => (const Color(0xFFCFF5EE), const Color(0xFF8FE0D2)),
  CompanionKind.penguin => (const Color(0xFFFFD3C7), const Color(0xFFFF9E8C)),
  CompanionKind.axolotl => (const Color(0xFF0F7A80), const Color(0xFF0A4C5C)),
  CompanionKind.cloud => (const Color(0xFF4F46C8), const Color(0xFF2E2A86)),
  CompanionKind.ghost => (const Color(0xFF7A3B8F), const Color(0xFF46215F)),
  CompanionKind.drop => (const Color(0xFFD2502A), const Color(0xFF94301F)),
};

/// The character as drawn in the app, in a unit box, with nothing growing
/// on its head: the icon is the character alone.
void _paintRaw(Canvas canvas, double box, CompanionKind kind) {
  final pose = CompanionPose()..kind = kind;
  paintCompanion(
    canvas,
    Size.square(box),
    pose,
    const CompanionColors(
      body: cream,
      face: ink,
      plant: leaf,
      flower: leaf,
      muted: cream,
      shadow: Color(0x00000000),
    ),
    withShadow: false,
    withPlant: false,
  );
}

/// Where the drawn pixels of each character are inside its unit box, so every
/// one can be centred and sized by what is seen, ears and tails included.
final _bounds = <CompanionKind, Rect>{};

Future<void> _measure(WidgetTester tester) async {
  const size = 320;
  for (final kind in CompanionKind.values) {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    // Drawn at half size in the middle, so nothing is cut by the edges.
    canvas.translate(size / 4, size / 4);
    _paintRaw(canvas, size / 2, kind);
    final picture = recorder.endRecording();
    await tester.runAsync(() async {
      final image = await picture.toImage(size, size);
      final data = (await image.toByteData())!;
      var left = size, top = size, right = 0, bottom = 0;
      for (var y = 0; y < size; y++) {
        for (var x = 0; x < size; x++) {
          if (data.getUint8((y * size + x) * 4 + 3) > 24) {
            left = math.min(left, x);
            right = math.max(right, x + 1);
            top = math.min(top, y);
            bottom = math.max(bottom, y + 1);
          }
        }
      }
      const half = size / 2;
      _bounds[kind] = Rect.fromLTRB(
        (left - size / 4) / half,
        (top - size / 4) / half,
        (right - size / 4) / half,
        (bottom - size / 4) / half,
      );
    });
  }
}

/// The character centred on [centre], its longer side [extent] of the canvas.
void paintKind(
  Canvas canvas,
  double size,
  CompanionKind kind, {
  required double extent,
  Offset centre = const Offset(0.5, 0.5),
  bool shadow = true,
}) {
  final bounds = _bounds[kind]!;
  final box = size * extent / math.max(bounds.width, bounds.height);
  final origin = Offset(
    size * centre.dx - bounds.center.dx * box,
    size * centre.dy - bounds.center.dy * box,
  );
  if (shadow) {
    // A soft patch of ground, so the character sits instead of floating.
    final (_, deep) = backdropOf(kind);
    final ground = Rect.fromCenter(
      center: Offset(size * centre.dx, origin.dy + bounds.bottom * box),
      width: bounds.width * box * 0.86,
      height: size * extent * 0.11,
    );
    canvas.drawOval(
      ground,
      Paint()
        ..color = Color.lerp(deep, ink, 0.45)!.withValues(alpha: 0.22)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, size * 0.012),
    );
  }
  canvas.save();
  canvas.translate(origin.dx, origin.dy);
  _paintRaw(canvas, box, kind);
  canvas.restore();
}

/// Two bright tones and one soft light behind the character that fades
/// evenly outwards. No ring: a bright rim around a darker middle reads as a
/// dent in the icon.
void paintBackdrop(Canvas canvas, double size, CompanionKind kind) {
  final (light, deep) = backdropOf(kind);
  final rect = Offset.zero & Size.square(size);
  canvas.drawRect(
    rect,
    Paint()
      ..shader = LinearGradient(
        begin: const Alignment(-0.6, -1),
        end: const Alignment(0.6, 1),
        colors: [light, deep],
      ).createShader(rect),
  );
  final centre = Offset(size / 2, size * 0.48);
  // A strong light would turn a deep colour milky behind a pale body.
  final glow = deep.computeLuminance() < 0.2 ? 0.14 : 0.30;
  canvas.drawCircle(
    centre,
    size * 0.4,
    Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.white.withValues(alpha: glow),
          Colors.white.withValues(alpha: 0),
        ],
      ).createShader(Rect.fromCircle(center: centre, radius: size * 0.4)),
  );
}

// Adaptive layers are 108dp; a launcher shows the middle 72dp and only the
// middle 66dp is always safe. 0.55 of the layer is about 59dp, most of what
// is shown.
const _layerExtent = 0.55;

// A whole icon with nothing cut off can fill more of its square.
const _fullExtent = 0.8;

void _fullIcon(Canvas canvas, double size, CompanionKind kind) {
  paintBackdrop(canvas, size, kind);
  paintKind(canvas, size, kind, extent: _fullExtent);
}

/// The default character as one flat shape with the eyes cut out, for themed
/// icons.
void _monochrome(Canvas canvas, double size) {
  canvas.saveLayer(null, Paint());
  paintKind(
    canvas,
    size,
    CompanionKind.pebble,
    extent: _layerExtent,
    shadow: false,
  );
  canvas.drawPaint(
    Paint()
      ..color = Colors.black
      ..blendMode = BlendMode.srcIn,
  );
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

/// What a launcher shows of an adaptive icon: the middle 72 of 108dp.
void _masked(
  Canvas canvas,
  Rect rect,
  CompanionKind kind, {
  bool round = true,
}) {
  final layer = rect.width * 108 / 72;
  canvas.save();
  canvas.clipPath(
    Path()..addRRect(
      RRect.fromRectAndRadius(
        rect,
        Radius.circular(rect.width * (round ? 0.5 : 0.26)),
      ),
    ),
  );
  canvas.translate(
    rect.left + (rect.width - layer) / 2,
    rect.top + (rect.height - layer) / 2,
  );
  paintBackdrop(canvas, layer, kind);
  paintKind(canvas, layer, kind, extent: _layerExtent);
  canvas.restore();
}

/// The file name of a character's icon. The first one is the icon the app
/// ships with.
String _name(CompanionKind kind) =>
    kind == CompanionKind.pebble ? 'ic_launcher' : 'ic_kind_${kind.name}';

void main() {
  final preview = Platform.environment['ICON_PREVIEW'];

  if (preview != null) {
    testWidgets('previews', (tester) async {
      await _measure(tester);
      await _write(tester, '$preview/kinds.png', 1024, (canvas, size) {
        canvas.drawPaint(Paint()..color = const Color(0xFF2A2F3A));
        final cell = size / 4;
        for (final (index, kind) in CompanionKind.values.indexed) {
          _masked(
            canvas,
            Rect.fromLTWH(
              (index % 4) * cell + 16,
              (index ~/ 4) * cell + 16,
              cell - 32,
              cell - 32,
            ),
            kind,
            // The last row shows the squircle some launchers use.
            round: index < 8,
          );
        }
        // How small they are on a home screen.
        for (final (index, kind) in CompanionKind.values.indexed) {
          _masked(
            canvas,
            Rect.fromLTWH(16 + index * 80, cell * 3 + 60, 60, 60),
            kind,
          );
        }
      });
      await _write(
        tester,
        '$preview/icon_full.png',
        512,
        (canvas, size) => _fullIcon(canvas, size, CompanionKind.pebble),
      );
      await _write(tester, '$preview/monochrome.png', 512, (canvas, size) {
        canvas.drawPaint(Paint()..color = const Color(0xFFBFD8FF));
        _monochrome(canvas, size);
      });
    });
    return;
  }

  testWidgets('android icons', (tester) async {
    await _measure(tester);
    const res = 'android/app/src/main/res';
    const densities = {
      'mdpi': 1.0,
      'hdpi': 1.5,
      'xhdpi': 2.0,
      'xxhdpi': 3.0,
      'xxxhdpi': 4.0,
    };
    for (final kind in CompanionKind.values) {
      final name = _name(kind);
      for (final MapEntry(key: density, value: scale) in densities.entries) {
        final dir = '$res/mipmap-$density';
        final legacy = (48 * scale).round();
        final layer = (108 * scale).round();
        // Launchers older than Android 8 show this file as it is.
        await _write(tester, '$dir/$name.png', legacy, (canvas, size) {
          canvas.clipRRect(
            RRect.fromRectAndRadius(
              Offset.zero & Size.square(size),
              Radius.circular(size * 0.22),
            ),
          );
          _fullIcon(canvas, size, kind);
        });
        await _write(
          tester,
          '$dir/${name}_background.png',
          layer,
          (canvas, size) => paintBackdrop(canvas, size, kind),
        );
        await _write(
          tester,
          '$dir/${name}_foreground.png',
          layer,
          (canvas, size) => paintKind(canvas, size, kind, extent: _layerExtent),
        );
        if (kind == CompanionKind.pebble) {
          await _write(tester, '$dir/ic_launcher_round.png', legacy, (
            canvas,
            size,
          ) {
            canvas.clipPath(Path()..addOval(Offset.zero & Size.square(size)));
            paintBackdrop(canvas, size, kind);
            paintKind(canvas, size, kind, extent: 0.72);
          });
          await _write(
            tester,
            '$dir/ic_launcher_monochrome.png',
            layer,
            _monochrome,
          );
        }
      }
      final adaptive =
          '<?xml version="1.0" encoding="utf-8"?>\n'
          '<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">\n'
          '    <background android:drawable="@mipmap/${name}_background" />\n'
          '    <foreground android:drawable="@mipmap/${name}_foreground" />\n'
          '    <monochrome android:drawable="@mipmap/ic_launcher_monochrome" />\n'
          '</adaptive-icon>\n';
      File('$res/mipmap-anydpi-v26/$name.xml').writeAsStringSync(adaptive);
      if (kind == CompanionKind.pebble) {
        File(
          '$res/mipmap-anydpi-v26/ic_launcher_round.xml',
        ).writeAsStringSync(adaptive);
      }
    }
    // Store listing icon.
    await _write(
      tester,
      'assets/brand/icon_512.png',
      512,
      (canvas, size) => _fullIcon(canvas, size, CompanionKind.pebble),
    );
  });

  testWidgets('ios icons', (tester) async {
    await _measure(tester);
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
      await _write(
        tester,
        '$dir/$name.png',
        size,
        (canvas, size) => _fullIcon(canvas, size, CompanionKind.pebble),
      );
    }
  });
}
