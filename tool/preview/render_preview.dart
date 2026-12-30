// Renders contact sheets of the companion so its art and motion can be
// judged frame by frame:
//   PREVIEW_OUT=<dir> flutter test tool/preview/render_preview.dart
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:companion/domain/models/companion_mood.dart';
import 'package:companion/domain/models/plant.dart';
import 'package:companion/ui/core/theme/app_theme.dart';
import 'package:companion/ui/core/widgets/companion_art.dart';
import 'package:companion/ui/core/widgets/companion_character.dart';
import 'package:companion/ui/core/widgets/day_scene.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

const _cell = 240.0;

void main() {
  final out = Directory(Platform.environment['PREVIEW_OUT'] ?? 'build/preview')
    ..createSync(recursive: true);

  Future<void> sheet(
    WidgetTester tester,
    String name,
    int columns,
    int rows,
    Color background,
    void Function(Canvas canvas, int column, int row) cell,
  ) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.drawPaint(Paint()..color = background);
    for (var row = 0; row < rows; row++) {
      for (var column = 0; column < columns; column++) {
        canvas.save();
        canvas.translate(column * _cell, row * _cell);
        cell(canvas, column, row);
        canvas.restore();
      }
    }
    final picture = recorder.endRecording();
    await tester.runAsync(() async {
      final image = await picture.toImage(
        (columns * _cell).round(),
        (rows * _cell).round(),
      );
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      File(
        '${out.path}/$name.png',
      ).writeAsBytesSync(bytes!.buffer.asUint8List());
    });
  }

  void draw(Canvas canvas, CompanionPose pose, CompanionColors colors) {
    canvas.save();
    canvas.translate(_cell * 0.15, _cell * 0.25);
    paintCompanion(canvas, const Size.square(_cell * 0.7), pose, colors);
    canvas.restore();
  }

  for (final theme in [AppTheme.light, AppTheme.dark]) {
    final label = theme.brightness.name;
    final colors = CompanionColors.of(theme.colorScheme);

    testWidgets('moods $label', (tester) async {
      await sheet(tester, 'moods_$label', 4, 2, theme.colorScheme.surface, (
        canvas,
        column,
        row,
      ) {
        final rig = CompanionRig(
          mood: CompanionMood.values[column],
          growth: row == 0 ? column / 4 : 1,
          isBloomed: row == 1,
          random: math.Random(7),
        );
        rig.pose.time = 1.1 + column;
        draw(canvas, rig.pose, colors);
      });
    });

    testWidgets('growth $label', (tester) async {
      await sheet(tester, 'growth_$label', 6, 1, theme.colorScheme.surface, (
        canvas,
        column,
        row,
      ) {
        final rig = CompanionRig(
          mood: CompanionMood.waiting,
          growth: math.min(column, 4) / 4,
          isBloomed: column == 5,
          random: math.Random(7),
        );
        draw(canvas, rig.pose, colors);
      });
    });

    testWidgets('flowers $label', (tester) async {
      await sheet(tester, 'flowers_$label', 6, 2, theme.colorScheme.surface, (
        canvas,
        column,
        row,
      ) {
        final rig = CompanionRig(
          mood: row == 0 ? CompanionMood.happy : CompanionMood.proud,
          growth: 1,
          isBloomed: true,
          random: math.Random(7),
        );
        rig.pose
          ..flower = FlowerKind.values[column]
          ..burst = row == 0 ? 0 : 0.15 + column * 0.15;
        draw(canvas, rig.pose, colors);
      });
    });
  }

  testWidgets('scenes', (tester) async {
    final key = GlobalKey();
    await tester.binding.setSurfaceSize(const Size(720, 620));
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: RepaintBoundary(
            key: key,
            child: ColoredBox(
              color: AppTheme.light.colorScheme.surface,
              child: Wrap(
                children: [
                  for (final phase in DayPhase.values)
                    Padding(
                      padding: const EdgeInsets.all(10),
                      child: SizedBox(
                        width: 340,
                        height: 290,
                        child: DayScene(
                          phase: phase,
                          child: Align(
                            alignment: const Alignment(0, 0.55),
                            child: CompanionCharacter(
                              mood: CompanionMood.happy,
                              size: 150,
                              growth: 1,
                              isBloomed: phase.index.isOdd,
                              flower: FlowerKind.values[phase.index + 1],
                              colors: sceneCompanionColors(phase),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.runAsync(() async {
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage();
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      File(
        '${out.path}/scenes.png',
      ).writeAsBytesSync(bytes!.buffer.asUint8List());
    });
  });

  testWidgets('hop filmstrip', (tester) async {
    final theme = AppTheme.light;
    final colors = CompanionColors.of(theme.colorScheme);
    final rig = CompanionRig(
      mood: CompanionMood.happy,
      growth: 0.5,
      isBloomed: false,
      random: math.Random(3),
    );
    // Blinks and glances are pushed out of the way of the strip.
    for (var i = 0; i < 30; i++) {
      rig.advance(1 / 60);
    }
    rig.cheer();
    final frames = <CompanionPose>[];
    for (var i = 0; i < 16; i++) {
      for (var step = 0; step < 4; step++) {
        rig.advance(1 / 60);
      }
      frames.add(
        CompanionPose()
          ..stretch = rig.pose.stretch
          ..lift = rig.pose.lift
          ..tilt = rig.pose.tilt
          ..eyeOpen = rig.pose.eyeOpen
          ..eyeScale = rig.pose.eyeScale
          ..lidCurve = rig.pose.lidCurve
          ..smile = rig.pose.smile
          ..look = rig.pose.look
          ..growth = rig.pose.growth
          ..bloom = rig.pose.bloom
          ..sway = rig.pose.sway,
      );
    }
    await sheet(tester, 'hop', 8, 2, theme.colorScheme.surface, (
      canvas,
      column,
      row,
    ) {
      draw(canvas, frames[row * 8 + column], colors);
    });
  });
}
