import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../../../domain/models/pet.dart';
import '../../../../domain/models/plant.dart';
import '../../../core/widgets/companion_art.dart';
import '../../../core/widgets/day_scene.dart';

/// What the picture to share says. It leaves the phone, so there is
/// nothing private in it: no titles, no apps, no money.
@immutable
class WeekCardContent {
  const WeekCardContent({
    required this.title,
    required this.stats,
    required this.appName,
    required this.look,
    required this.flower,
    required this.scene,
  });

  final String title;

  /// Two or three numbers, each with what it counts.
  final List<({String value, String label})> stats;
  final String appName;
  final PetLook look;
  final FlowerKind flower;
  final SceneKind scene;

  /// The picture in words, for those who cannot see it.
  String get spoken => [
    title,
    for (final stat in stats) '${stat.value} ${stat.label}',
  ].join(', ');
}

const weekCardWidth = 1080;
const weekCardHeight = 1350;

const _ink = Color(0xFF1C1A2E);
const _quietInk = Color(0xFF57536B);

/// The card as a PNG of [weekCardWidth] by [weekCardHeight]: the companion
/// and a flowering plant in their scenery, over a sheet with the numbers.
/// It looks the same on every phone, whatever its theme and text size.
Future<Uint8List> renderWeekCardPng(WeekCardContent content) async {
  const width = 1080.0;
  const height = 1350.0;
  const margin = 72.0;
  const gap = 32.0;
  const corner = 64.0;

  final count = content.stats.length;
  final column = (width - 2 * margin - gap * (count - 1)) / count;
  final title = _text(
    content.title,
    size: 68,
    weight: FontWeight.w900,
    color: _ink,
    // Clear of the sun in the right corner.
    maxWidth: 700,
    maxLines: 2,
  );
  final values = [
    for (final stat in content.stats)
      _text(
        stat.value,
        size: 92,
        weight: FontWeight.w900,
        color: _ink,
        maxWidth: column,
      ),
  ];
  final labels = [
    for (final stat in content.stats)
      _text(
        stat.label,
        size: 36,
        weight: FontWeight.w700,
        color: _quietInk,
        maxWidth: column,
        maxLines: 3,
      ),
  ];
  final name = _text(
    content.appName,
    size: 40,
    weight: FontWeight.w900,
    color: const Color(0xFF5F47FF),
    maxWidth: width - 2 * margin,
  );

  double tallest(List<TextPainter> texts) =>
      texts.fold(0, (most, text) => text.height > most ? text.height : most);
  final valueHeight = tallest(values);
  final nameTop = height - 48 - name.height;
  final labelTop = nameTop - 36 - tallest(labels);
  final valueTop = labelTop - 4 - valueHeight;
  final sheetTop = valueTop - 48;

  // The land reaches under the round corners of the sheet.
  final sceneHeight = (sheetTop + corner).round();
  final scene = await decodeImageFromList(
    await renderScenePng(
      DayPhase.day,
      content.scene,
      width: weekCardWidth,
      height: sceneHeight,
    ),
  );

  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder)
    ..drawColor(Colors.white, BlendMode.src)
    ..drawImage(scene, Offset.zero, Paint());

  const companion = 560.0;
  final colors = sceneCompanionColors(DayPhase.day);
  final feet = sheetTop - 48;
  paintPlant(
    canvas,
    Offset(width / 2 + 330, feet),
    620,
    growth: 1,
    bloom: 1,
    kind: content.flower,
    plant: colors.plant,
    flower: colors.flower,
    flowerHeart: const Color(0xFFFFF4DC),
  );
  canvas
    ..save()
    // It stands a little above the bottom of the square it is drawn in.
    ..translate((width - companion) / 2, feet - companion * 0.94);
  paintCompanion(
    canvas,
    const Size.square(companion),
    CompanionPose()
      ..kind = content.look.kind
      ..accessory = content.look.accessory
      ..smile = 1
      ..eyeScale = 1.12,
    colors,
  );
  canvas
    ..restore()
    ..drawRRect(
      RRect.fromRectAndCorners(
        Rect.fromLTRB(0, sheetTop, width, height),
        topLeft: const Radius.circular(corner),
        topRight: const Radius.circular(corner),
      ),
      Paint()..color = Colors.white,
    );

  title.paint(canvas, const Offset(margin, margin));
  for (var index = 0; index < count; index++) {
    final left = margin + index * (column + gap);
    values[index].paint(
      canvas,
      // A number that had to shrink keeps the line of the others.
      Offset(left, valueTop + valueHeight - values[index].height),
    );
    labels[index].paint(canvas, Offset(left, labelTop));
  }
  name.paint(canvas, Offset(margin, nameTop));

  final picture = recorder.endRecording();
  final image = await picture.toImage(weekCardWidth, weekCardHeight);
  try {
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    return bytes!.buffer.asUint8List();
  } finally {
    image.dispose();
    picture.dispose();
    scene.dispose();
    for (final text in [title, ...values, ...labels, name]) {
      text.dispose();
    }
  }
}

/// [text] laid out in [maxWidth], made smaller until no word is cut: the
/// languages differ a lot in length.
TextPainter _text(
  String text, {
  required double size,
  required FontWeight weight,
  required Color color,
  required double maxWidth,
  int maxLines = 1,
}) {
  for (var fontSize = size; ; fontSize -= 4) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: 'Nunito',
          fontSize: fontSize,
          fontWeight: weight,
          color: color,
          height: 1.2,
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: maxLines,
      ellipsis: '…',
    )..layout(maxWidth: maxWidth);
    final fits =
        !painter.didExceedMaxLines && painter.minIntrinsicWidth <= maxWidth;
    if (fits || fontSize <= 24) return painter;
    painter.dispose();
  }
}
