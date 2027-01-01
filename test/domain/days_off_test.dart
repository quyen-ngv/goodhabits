import 'package:companion/data/repositories/days_off_repository.dart';
import 'package:companion/domain/models/days_off.dart';
import 'package:companion/domain/models/plant.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final tuesday = DateTime(2026, 3, 10, 9);

  group('DaysOff', () {
    test('covers its first and last day, and everything while it goes on', () {
      const over = DaysOff('2026-03-08', '2026-03-10');
      expect(over.covers(DateTime(2026, 3, 7)), isFalse);
      expect(over.covers(DateTime(2026, 3, 8)), isTrue);
      expect(over.covers(tuesday), isTrue);
      expect(over.covers(DateTime(2026, 3, 11)), isFalse);
      expect(const DaysOff('2026-03-08').covers(DateTime(2027)), isTrue);
    });

    test('is stored as text and read back; rubbish is not', () {
      for (final off in const [
        DaysOff('2026-03-08'),
        DaysOff('2026-03-08', '2026-03-10'),
      ]) {
        expect(DaysOff.parse('$off'), off);
      }
      expect(DaysOff.parse('soon'), isNull);
      expect(DaysOff.parse(''), isNull);
    });
  });

  group('the streak', () {
    Garden garden(List<String> days, List<DaysOff> off) => Garden(
      stepsByDay: {for (final day in days) day: 1},
      today: tuesday,
      daysOff: off,
    );

    test('stands still over days off, however many', () {
      const days = ['2026-02-27', '2026-02-28', '2026-03-01'];
      expect(garden(days, const []).streak, 0);
      expect(garden(days, const [DaysOff('2026-03-02')]).streak, 3);
      // Back today, nothing done yet; then something is.
      const over = [DaysOff('2026-03-02', '2026-03-09')];
      expect(garden(days, over).streak, 3);
      expect(garden([...days, '2026-03-10'], over).streak, 4);
    });

    test('does not count what is done on a day off', () {
      expect(
        garden(
          const ['2026-03-01', '2026-03-05'],
          const [DaysOff('2026-03-02', '2026-03-09')],
        ).streak,
        1,
      );
    });

    test('keeps the day the break began when something grew on it', () {
      expect(
        garden(
          const ['2026-03-09', '2026-03-10'],
          const [DaysOff('2026-03-10')],
        ).streak,
        2,
      );
    });

    test('a break does not use up the one missed day', () {
      expect(
        garden(
          const ['2026-03-04', '2026-03-05', '2026-03-10'],
          // The 6th is missed, the 7th to the 9th are off.
          const [DaysOff('2026-03-07', '2026-03-09')],
        ).streak,
        3,
      );
    });
  });

  group('DaysOffRepository', () {
    late DateTime now;
    late DaysOffRepository daysOff;

    setUp(() async {
      now = tuesday;
      SharedPreferences.setMockInitialValues({});
      daysOff = DaysOffRepository(
        preferences: await SharedPreferences.getInstance(),
        clock: () => now,
      );
    });

    test('starts today and ends the day before the user is back', () async {
      expect(daysOff.isResting, isFalse);
      await daysOff.start();
      await daysOff.start();
      expect(daysOff.isResting, isTrue);
      expect(daysOff.all, const [DaysOff('2026-03-10')]);

      now = tuesday.add(const Duration(days: 4));
      await daysOff.end();
      await daysOff.end();
      expect(daysOff.isResting, isFalse);
      expect(daysOff.all, const [DaysOff('2026-03-10', '2026-03-13')]);
    });

    test('ended on the same day, it never was', () async {
      await daysOff.start();
      await daysOff.end();
      expect(daysOff.all, isEmpty);
    });
  });
}
