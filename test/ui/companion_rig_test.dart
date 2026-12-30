import 'dart:math' as math;

import 'package:companion/domain/models/companion_mood.dart';
import 'package:companion/ui/core/theme/app_theme.dart';
import 'package:companion/ui/core/widgets/companion_character.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  CompanionRig rig({
    CompanionMood mood = CompanionMood.waiting,
    double growth = 0,
    bool isBloomed = false,
  }) => CompanionRig(
    mood: mood,
    growth: growth,
    isBloomed: isBloomed,
    random: math.Random(1),
  );

  void run(CompanionRig rig, double seconds) {
    for (var i = 0; i < (seconds * 60).round(); i++) {
      rig.advance(1 / 60);
    }
  }

  group('CompanionRig', () {
    test(
      'throws petals once when the flower opens, not when it starts open',
      () {
        final opened = rig(growth: 1, isBloomed: true);
        run(opened, 0.3);
        expect(opened.pose.burst, 0);

        final growing = rig(growth: 0.75);
        run(growing, 0.3);
        growing
          ..growth = 1
          ..isBloomed = true;
        run(growing, 0.4);
        expect(growing.pose.burst, inExclusiveRange(0, 1));

        run(growing, 1.5);
        expect(growing.pose.burst, 0, reason: 'the petals are gone');
      },
    );

    test('starts in the resting face of its mood', () {
      expect(rig(mood: CompanionMood.waiting).pose.eyeOpen, 1);
      expect(rig(mood: CompanionMood.sleepy).pose.eyeOpen, 0);
      expect(rig(mood: CompanionMood.proud).pose.smile, 1);
    });

    test('a hop squashes first, leaves the ground, and lands again', () {
      final companion = rig();
      run(companion, 0.2);

      companion.cheer();
      run(companion, 0.08);
      expect(companion.pose.lift, 0, reason: 'still gathering itself');
      expect(companion.pose.stretch, lessThan(0.97));

      var highest = 0.0;
      for (var i = 0; i < 40; i++) {
        companion.advance(1 / 60);
        highest = math.max(highest, companion.pose.lift);
      }
      expect(highest, inInclusiveRange(0.12, 0.25));

      run(companion, 2);
      expect(companion.pose.lift, 0);
      expect(companion.pose.stretch, closeTo(1, 0.04));
    });

    test('the plant springs to a new size and comes to rest there', () {
      final companion = rig(growth: 0.25);

      companion.growth = 0.75;
      run(companion, 0.25);
      expect(companion.pose.growth, greaterThan(0.5));

      run(companion, 2);
      expect(companion.pose.growth, closeTo(0.75, 0.01));
    });

    test('a mood change eases the face instead of snapping', () {
      final companion = rig(mood: CompanionMood.waiting);

      companion.mood = CompanionMood.happy;
      companion.advance(1 / 60);
      expect(companion.pose.smile, inExclusiveRange(0, 1));

      run(companion, 1);
      expect(companion.pose.smile, closeTo(1, 0.01));
    });

    test('stays stable after a long pause between frames', () {
      final companion = rig();
      companion.cheer();

      companion.advance(30);
      run(companion, 3);

      expect(companion.pose.stretch, closeTo(1, 0.05));
      expect(companion.pose.lift, 0);
    });

    test('blinks on its own within a few seconds', () {
      final companion = rig();
      var closed = false;
      for (var i = 0; i < 60 * 8; i++) {
        companion.advance(1 / 60);
        closed = closed || companion.pose.eyeOpen < 0.3;
      }
      expect(closed, isTrue);
    });
  });

  group('CompanionCharacter', () {
    Widget host({required bool reduceMotion, int cheers = 0}) => MaterialApp(
      theme: AppTheme.light,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: reduceMotion),
        child: child!,
      ),
      home: Center(
        child: CompanionCharacter(
          mood: CompanionMood.happy,
          growth: 0.5,
          cheers: cheers,
          isInteractive: true,
        ),
      ),
    );

    testWidgets('holds still when the user asked for reduced motion', (
      tester,
    ) async {
      await tester.pumpWidget(host(reduceMotion: true));
      await tester.pumpWidget(host(reduceMotion: true, cheers: 1));
      await tester.tap(find.byType(CompanionCharacter));

      expect(tester.binding.hasScheduledFrame, isFalse);
    });

    testWidgets('keeps moving otherwise and survives taps and cheers', (
      tester,
    ) async {
      await tester.pumpWidget(host(reduceMotion: false));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpWidget(host(reduceMotion: false, cheers: 1));
      await tester.tap(find.byType(CompanionCharacter));
      await tester.pump(const Duration(seconds: 1));

      expect(tester.binding.hasScheduledFrame, isTrue);
      expect(tester.takeException(), isNull);
    });
  });
}
