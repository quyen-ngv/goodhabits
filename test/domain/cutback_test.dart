import 'package:companion/domain/models/cutback.dart';
import 'package:companion/domain/models/day.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final cutback = Cutback(start: DateTime(2027, 3, 20), usual: 180, target: 60);

  /// The plan on day [number], with [used] for the days from the first on.
  CutbackPlan planOn(int number, List<int?> used, [Cutback? of]) {
    final plan = of ?? cutback;
    return CutbackPlan.of(
      plan,
      today: plan.dateOf(number).add(const Duration(hours: 9)),
      minutesByDay: {
        for (final (index, minutes) in used.indexed)
          dayKey(plan.dateOf(index + 1)): ?minutes,
      },
    );
  }

  List<int> week(int minutes) => List.filled(7, minutes);

  test('days are counted across a clock change', () {
    // Clocks go forward in much of Europe on 28 March 2027.
    expect(cutback.numberOf(DateTime(2027, 3, 20, 23)), 1);
    expect(cutback.numberOf(DateTime(2027, 3, 29)), 10);
    expect(cutback.dateOf(21), DateTime(2027, 4, 9));
  });

  test('there is a goal from the first day, one step below the usual day', () {
    final plan = planOn(1, [20]);

    expect(plan.today.goal, 165);
    expect(plan.today.left, 145);
    expect(plan.review, isNull);
    expect(
      [for (final week in plan.ahead) week.goal],
      [150, 135, 120, 105, 90, 75, 60],
    );
    expect(Cutback.weeksTo(180, 60), 8);
  });

  test('the goal goes down after a good week and waits after a mixed one', () {
    final good = planOn(8, week(160));
    expect(good.review, CutbackReview.down);
    expect(good.today.goal, 150);

    final mixed = planOn(8, [160, 160, 160, 200, 200, 200, 200]);
    expect(mixed.review, CutbackReview.stay);
    expect(mixed.today.goal, 165);
  });

  test('a week without a good day goes a step back, never above the start', () {
    final plan = planOn(15, [...week(160), ...week(170)]);
    expect(plan.review, CutbackReview.up);
    expect(plan.today.goal, 165);

    final top = planOn(15, [...week(300), ...week(300)]);
    expect(top.today.goal, 180);
    expect(top.review, isNull);
  });

  test('who is far below the goal goes down faster, three steps at most', () {
    expect(planOn(8, week(133)).today.goal, 135);
    expect(planOn(8, week(10)).today.goal, 120);
  });

  test('days nobody measured do not count against the user', () {
    expect(planOn(8, []).today.goal, 165);
    expect(planOn(8, [160, null, null, null]).today.goal, 150);
  });

  test('the target is kept to for good, and a slip is followed', () {
    final short = Cutback(start: DateTime(2027), usual: 60, target: 50);
    // 55, then 50 from the second week on.
    final there = planOn(15, [...week(55), ...week(50)], short);
    expect(there.isThere, isTrue);
    expect(there.weeksKept, 1);
    expect(there.isSettled, isFalse);
    expect(there.ahead, isEmpty);

    final kept = [...week(55), for (var i = 0; i < 5; i++) ...week(50)];
    final settled = planOn(43, kept, short);
    expect(settled.isSettled, isTrue);
    expect(settled.today.goal, 50);

    // A year on it is still looked after.
    final slipped = planOn(50, [...kept, ...week(90)], short);
    expect(slipped.today.goal, 55);
    expect(slipped.weeksKept, 0);
    expect(slipped.ahead.single.goal, 50);
  });

  test('a guess that was too low is set right on the fourth day', () {
    final guess = Cutback(
      start: DateTime(2027),
      usual: 60,
      target: 30,
      isGuess: true,
    );
    expect(planOn(3, [100, 100], guess).today.goal, 55);

    final plan = planOn(4, [100, 101, 102], guess);
    expect(plan.week.days.first.goal, 55);
    expect(plan.today.goal, 95);
    // What was measured beforehand is not second-guessed.
    final known = Cutback(start: DateTime(2027), usual: 60, target: 30);
    expect(planOn(4, [100, 101, 102], known).today.goal, 55);
  });

  test('a goal above the usual day is never made', () {
    final short = Cutback(start: DateTime(2027), usual: 10, target: 10);
    expect(Cutback.suggestedTarget(10), 10);
    expect(planOn(1, [], short).today.goal, 10);
    expect(planOn(8, week(40), short).today.goal, 10);
    expect(Cutback.suggestedTarget(130), 65);
  });

  test('today is past its goal at once, but only judged once it is over', () {
    final plan = planOn(2, [165, 166]);

    expect(plan.week.days.first.isMet, isTrue);
    expect(plan.today.isPastGoal, isTrue);
    expect(plan.today.left, 0);
    expect(plan.today.isMet, isNull);
  });

  test('a day is found by its date; a clock set back breaks nothing', () {
    final plan = planOn(8, week(160));
    expect(plan.dayOn(DateTime(2027, 3, 21))!.used, 160);
    expect(plan.dayOn(DateTime(2027, 3, 19)), isNull);
    expect(plan.dayOn(DateTime(2027, 6)), isNull);
    expect(planOn(-3, []).number, 1);
  });

  test('a plan is read back as it was written; rubbish is no plan', () {
    final read = Cutback.fromJson(
      Cutback(
        start: DateTime(2027),
        usual: 90,
        from: 70,
        target: 40,
        isGuess: true,
      ).toJson(),
    )!;

    expect((read.usual, read.from, read.target), (90, 70, 40));
    expect(read.isGuess, isTrue);
    expect(Cutback.fromJson({'start': 'soon'}), isNull);
    // The plan of 21 days that was there before had no target.
    expect(Cutback.fromJson({'start': '2027-01-02', 'steps': []}), isNull);
    expect(Cutback.fromJson(const [1]), isNull);
  });
}
