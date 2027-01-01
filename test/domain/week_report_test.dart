import 'package:companion/domain/models/week_report.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final monday = DateTime(2026, 3, 9);

  WeekReport report(
    WeekNumbers week, [
    WeekNumbers before = const WeekNumbers(),
  ]) => WeekReport(start: monday, week: week, before: before);

  test('the week ends on its Sunday', () {
    expect(report(const WeekNumbers()).end, DateTime(2026, 3, 15));
  });

  group('time regained', () {
    int? regained(int? now, int? then) => report(
      WeekNumbers(pausedSeconds: now),
      WeekNumbers(pausedSeconds: then),
    ).regainedSeconds;

    test('is what the week before had more', () {
      expect(regained(3600, 5400), 1800);
    });

    test('is not claimed when a week is unknown', () {
      expect(regained(null, 5400), isNull);
      expect(regained(3600, null), isNull);
    });

    test('is not claimed when there was no less, or hardly any', () {
      expect(regained(5400, 3600), isNull);
      expect(regained(3600, 3600), isNull);
      expect(regained(3600, 3630), isNull);
    });
  });

  test('the card shows the three most telling good numbers', () {
    final full = report(
      WeekNumbers(
        walkedAway: 9,
        pausedSeconds: 600,
        done: 12,
        bloomDays: [monday],
        focusMinutes: 50,
      ),
      const WeekNumbers(pausedSeconds: 1200),
    );

    expect(full.good, hasLength(5));
    expect(full.cardNumbers, [
      (WeekGood.regained, 600),
      (WeekGood.walkedAway, 9),
      (WeekGood.bloomed, 1),
    ]);
  });

  test('there is no card with nothing good, or one number alone', () {
    expect(report(const WeekNumbers(opened: 8)).cardNumbers, isEmpty);
    expect(report(const WeekNumbers(done: 3)).cardNumbers, isEmpty);
  });

  test('the next step follows from what happened', () {
    expect(report(const WeekNumbers(opened: 3)).nextStep, WeekStep.turnBack);
    expect(
      report(
        WeekNumbers(opened: 5, walkedAway: 9, bloomDays: [monday]),
        const WeekNumbers(opened: 2),
      ).nextStep,
      WeekStep.turnBack,
    );
    expect(report(const WeekNumbers(done: 3)).nextStep, WeekStep.growPlant);
    expect(
      report(WeekNumbers(done: 4, bloomDays: [monday])).nextStep,
      WeekStep.keepGoing,
    );
  });
}
