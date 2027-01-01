import 'package:companion/domain/models/day.dart';
import 'package:companion/domain/models/garden_story.dart';
import 'package:companion/domain/models/plant.dart';
import 'package:companion/ui/core/widgets/scene_world.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('each chapter begins with its flower and not before', () {
    for (final chapter in GardenChapter.values) {
      expect(GardenChapter.of(chapter.blooms), chapter);
      if (chapter.next case final next?) {
        expect(GardenChapter.of(next.blooms - 1), chapter);
      }
    }
    expect(GardenChapter.of(500), GardenChapter.blossomTree);
    expect(GardenChapter.blossomTree.next, isNull);
  });

  test('the scene holds a flower for each day that bloomed, oldest first', () {
    final today = DateTime(2026, 3, 10);
    final garden = Garden(
      today: today,
      stepsByDay: {
        dayKey(DateTime(2026, 3, 9)): plantFullSteps,
        dayKey(DateTime(2026, 3, 8)): 2,
        dayKey(DateTime(2026, 3, 5)): plantFullSteps + 3,
        dayKey(today): plantFullSteps,
      },
    );

    expect(garden.blooms, [
      flowerFor(DateTime(2026, 3, 5)),
      flowerFor(DateTime(2026, 3, 9)),
    ]);
    // Today's flower is drawn by itself, and counts for the story.
    expect(SceneWorld(garden: garden).chapter, GardenChapter.butterflies);
  });

  for (final plan in WorldPlan.values) {
    test('no flower hides the companion or the door: ${plan.name}', () {
      final places = flowerPlaces(plan);

      // Room for more flowers than the story is long.
      expect(places.length, greaterThanOrEqualTo(30));
      expect(places.toSet(), hasLength(places.length));
      for (final (x, near) in places) {
        expect(x, inInclusiveRange(0, 1));
        if (near > 0.25) {
          expect((x - plan.companion).abs(), greaterThanOrEqualTo(0.13));
        }
        if (near <= 0.70) {
          expect((x - plan.home).abs(), greaterThanOrEqualTo(0.085));
        }
      }
    });
  }
}
