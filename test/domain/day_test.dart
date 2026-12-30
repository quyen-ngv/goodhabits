import 'package:companion/domain/models/companion_mood.dart';
import 'package:companion/domain/models/day.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final today = DateTime(2026, 3, 10, 15, 30);

  group('dayKey', () {
    test('pads month and day', () {
      expect(dayKey(DateTime(2026, 3, 5)), '2026-03-05');
    });
  });

  group('previousDay', () {
    test('crosses a month boundary', () {
      expect(dayKey(previousDay(DateTime(2026, 3, 1))), '2026-02-28');
    });
  });

  group('currentStreak', () {
    test('is zero when nothing was done', () {
      expect(currentStreak({}, today), 0);
    });

    test('counts consecutive days ending today', () {
      final days = {'2026-03-10', '2026-03-09', '2026-03-08'};
      expect(currentStreak(days, today), 3);
    });

    test('stays alive when today is not done yet', () {
      expect(currentStreak({'2026-03-09', '2026-03-08'}, today), 2);
    });

    test('stops at the first missed day', () {
      final days = {'2026-03-10', '2026-03-08', '2026-03-07'};
      expect(currentStreak(days, today), 1);
    });

    test('is zero when the last done day is older than yesterday', () {
      expect(currentStreak({'2026-03-08'}, today), 0);
    });
  });

  group('moodFor', () {
    test('is sleepy with nothing planned', () {
      expect(moodFor(done: 0, total: 0), CompanionMood.sleepy);
    });

    test('is waiting before the first item is done', () {
      expect(moodFor(done: 0, total: 3), CompanionMood.waiting);
    });

    test('is happy part way through', () {
      expect(moodFor(done: 1, total: 3), CompanionMood.happy);
    });

    test('is proud when everything is done', () {
      expect(moodFor(done: 3, total: 3), CompanionMood.proud);
    });
  });
}
