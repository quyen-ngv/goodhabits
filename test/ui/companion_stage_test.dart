import 'dart:ui';

import 'package:companion/domain/models/journey.dart';
import 'package:companion/domain/models/pet.dart';
import 'package:companion/ui/core/widgets/companion_art.dart';
import 'package:companion/ui/core/widgets/companion_species.dart';
import 'package:companion/ui/core/widgets/day_scene.dart';
import 'package:companion/ui/core/widgets/season.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('without a stage a kind keeps its own shape', () {
    for (final kind in CompanionKind.values) {
      final species = Species.of(kind);
      expect(species.atStage(null), same(species));
      final baby = species.atStage(GrowthStage.baby);
      final grown = species.atStage(GrowthStage.grown);
      expect(baby.tall, lessThan(grown.tall));
      expect(baby.eyeSize, greaterThan(grown.eyeSize));
    }
  });

  test('every kind wears everything at every stage', () {
    for (final kind in CompanionKind.values) {
      for (final stage in GrowthStage.values) {
        for (final accessory in [null, ...Accessory.values]) {
          final recorder = PictureRecorder();
          paintCompanion(
            Canvas(recorder),
            const Size.square(200),
            CompanionPose()
              ..kind = kind
              ..stage = stage
              ..accessory = accessory,
            sceneCompanionColors(DayPhase.day),
          );
          recorder.endRecording().dispose();
        }
      }
    }
  });

  test('two looks of different age are not the same', () {
    expect(
      const PetLook(stage: GrowthStage.baby),
      isNot(const PetLook(stage: GrowthStage.grown)),
    );
  });

  test('every month has its own decoration, which can be drawn', () {
    final seasons = [
      for (var month = 1; month <= 12; month++)
        Season.of(DateTime(2027, month, 15)),
    ];
    expect(seasons.toSet(), hasLength(12));
    expect(seasons[11].motif, SeasonMotif.snow);
    expect(seasons[6].motif, SeasonMotif.fireflies);
    for (final season in seasons) {
      final recorder = PictureRecorder();
      paintSeason(Canvas(recorder), 300, 200, 4, season);
      recorder.endRecording().dispose();
    }
  });
}
