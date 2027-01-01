import 'dart:math';

import 'package:companion/domain/models/day.dart';
import 'package:companion/domain/models/puzzle.dart';
import 'package:companion/domain/models/schedule.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final monday = DateTime(2026, 3, 9);
  final tuesday = DateTime(2026, 3, 10);

  group('Schedule', () {
    test('is due every day unless days are chosen', () {
      expect(const Schedule().isOn(monday), isTrue);
      expect(const Schedule(weekdays: 0).isEveryDay, isTrue);
    });

    test('rests on the weekdays that are switched off', () {
      final schedule = const Schedule().toggleWeekday(DateTime.tuesday);

      expect(schedule.isOn(monday), isTrue);
      expect(schedule.isOn(tuesday), isFalse);
    });

    test('the last day left cannot be switched off', () {
      const onlyMonday = Schedule(weekdays: 1);

      expect(onlyMonday.toggleWeekday(DateTime.monday), onlyMonday);
    });

    test('a rest date is skipped, and tapping it again brings it back', () {
      final rested = const Schedule().toggleSkip(tuesday);

      expect(rested.isOn(tuesday), isFalse);
      expect(rested.isOn(monday), isTrue);
      expect(rested.hasSkipFrom(monday), isTrue);
      expect(rested.hasSkipFrom(DateTime(2026, 3, 11)), isFalse);
      final tuesdayOff = const Schedule().copyWith(skipDays: {'2026-03-10'});
      expect(tuesdayOff.skipsWeekdayFrom(DateTime.tuesday, monday), isTrue);
      expect(tuesdayOff.skipsWeekdayFrom(DateTime.friday, monday), isFalse);
      expect(
        tuesdayOff.skipsWeekdayFrom(DateTime.tuesday, DateTime(2026, 3, 11)),
        isFalse,
      );
      expect(rested.toggleSkip(tuesday).isOn(tuesday), isTrue);
    });
  });

  test('a streak walks over rest days without counting or breaking', () {
    // Done on Monday and Wednesday; Tuesday is a rest day.
    final done = {'2026-03-09', '2026-03-11'};
    final wednesday = DateTime(2026, 3, 11);
    bool isDue(DateTime day) => day.weekday != DateTime.tuesday;

    expect(currentStreak(done, wednesday), 1);
    expect(currentStreak(done, wednesday, isDue: isDue), 2);
  });

  test(
    'every puzzle has four different options with the answer among them',
    () {
      final random = Random(7);
      for (var i = 0; i < 500; i++) {
        final puzzle = nextPuzzle(random);

        expect(puzzle.options, hasLength(4), reason: puzzle.question);
        expect(puzzle.options.toSet(), hasLength(4), reason: puzzle.question);
        expect(
          puzzle.options,
          contains(puzzle.answer),
          reason: puzzle.question,
        );
      }
    },
  );
}
