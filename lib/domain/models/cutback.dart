import 'package:flutter/foundation.dart';

import 'day.dart';

/// No goal is offered below this: it is about less, not about nothing.
const leastGoal = 15;

/// Roughly how many weeks the way down is spread over. Habits take about
/// two months to settle, so a shorter way would end before they have.
const _weeksDown = 8;

/// Weeks the target has to be kept before it counts as the new normal.
const _weeksToSettle = 4;

/// A guess of the usual day is set right after this many days.
const _guessDays = 3;

int _upToFive(num minutes) => (minutes / 5).ceil() * 5;

int _average(List<int> minutes) =>
    (minutes.reduce((a, b) => a + b) / minutes.length).round();

/// What is kept of a plan for using the paused apps less. The goal of every
/// day follows from this and from how the days went.
@immutable
class Cutback {
  const Cutback({
    required this.start,
    required this.usual,
    required this.target,
    int? from,
    this.isGuess = false,
  }) : from = from ?? usual;

  /// The first day, at midnight.
  final DateTime start;

  /// Minutes of a usual day before any of this, to look back on.
  final int usual;

  /// Minutes a day the way down begins from: [usual], or the goal at the
  /// time once the target was changed on the way.
  final int from;

  /// Minutes a day to end up at, and to keep to from then on.
  final int target;

  /// Whether [usual] is what the user thinks, because the phone could not
  /// tell. The first days measured then set it right.
  final bool isGuess;

  /// What to suggest to someone who uses the apps [usual] minutes a day.
  static int suggestedTarget(int usual) =>
      usual <= leastGoal ? usual : _upToFive(usual / 2).clamp(leastGoal, usual);

  /// How much the goal goes down in a week.
  static int notch(int from, int target) {
    final step = _upToFive((from - target) / _weeksDown);
    return step < 5 ? 5 : step;
  }

  /// Weeks from [from] to [target] when all goes well.
  static int weeksTo(int from, int target) =>
      from <= target ? 0 : ((from - target) / notch(from, target)).ceil();

  /// The goal of the first day: one step down, from day one.
  static int firstGoal(int from, int target) {
    final goal = from - notch(from, target);
    return goal < target ? target : goal;
  }

  /// The calendar day of day [number].
  DateTime dateOf(int number) =>
      DateTime(start.year, start.month, start.day + number - 1);

  /// Which day [date] is, the first being 1.
  int numberOf(DateTime date) =>
      DateTime.utc(
        date.year,
        date.month,
        date.day,
      ).difference(DateTime.utc(start.year, start.month, start.day)).inDays +
      1;

  Map<String, Object> toJson() => {
    'start': dayKey(start),
    'usual': usual,
    'from': from,
    'target': target,
    'guess': isGuess,
  };

  static Cutback? fromJson(Object? json) {
    if (json is! Map) return null;
    final start = DateTime.tryParse('${json['start']}');
    final usual = json['usual'];
    final target = json['target'];
    final from = json['from'];
    if (start == null || usual is! int || target is! int) return null;
    return Cutback(
      start: start,
      usual: usual,
      target: target,
      from: from is int ? from : null,
      isGuess: json['guess'] == true,
    );
  }
}

/// One day of the plan.
@immutable
class CutbackDay {
  const CutbackDay({
    required this.date,
    required this.goal,
    this.used,
    this.isOver = false,
  });

  final DateTime date;

  /// Minutes to stay within.
  final int goal;

  /// Minutes used; null when nobody knows, or the day is still to come.
  final int? used;

  /// Whether the day has passed.
  final bool isOver;

  bool get isPastGoal => used != null && used! > goal;

  /// Minutes left of the goal; null when nobody knows.
  int? get left => used == null ? null : (goal - used!).clamp(0, goal);

  /// Whether the day ended within its goal; null when that cannot be said.
  bool? get isMet => !isOver || used == null ? null : used! <= goal;
}

/// Seven days of the plan, or a week still to come.
@immutable
class CutbackWeek {
  const CutbackWeek({
    required this.number,
    required this.goal,
    this.days = const [],
  });

  final int number;

  /// The goal of its days; of its last ones, should a guess have been set
  /// right on the way.
  final int goal;

  /// Empty for a week still to come.
  final List<CutbackDay> days;

  int get met => days.where((day) => day.isMet ?? false).length;

  bool get isOver => days.isNotEmpty && days.last.isOver;
}

/// What a week did to the goal of the next one.
enum CutbackReview { down, stay, up }

/// A [Cutback] with the goal of every day worked out.
///
/// The goal goes down one step a week towards the target, and only after a
/// week that mostly went well. It waits after a mixed one and takes one step
/// back after one without a single good day. The same goes on for good once
/// the target is reached, so somebody who slips later is helped back down
/// from where they are instead of starting over.
@immutable
class CutbackPlan {
  const CutbackPlan._({
    required this.cutback,
    required this.number,
    required this.weeks,
    required this.ahead,
    required this.review,
    required this.weeksKept,
  });

  /// [minutesByDay] holds the minutes used, by day key; a day that is not in
  /// it was not measured.
  factory CutbackPlan.of(
    Cutback cutback, {
    required DateTime today,
    required Map<String, int> minutesByDay,
  }) {
    final counted = cutback.numberOf(today);
    // A clock set back does not take the plan away.
    final number = counted < 1 ? 1 : counted;
    final target = cutback.target;
    int? used(int day) =>
        day > number ? null : minutesByDay[dayKey(cutback.dateOf(day))];

    var from = cutback.from;
    var goal = Cutback.firstGoal(from, target);
    var review = CutbackReview.stay;
    var weeksKept = 0;
    final weeks = <CutbackWeek>[];
    for (var week = 1; (week - 1) * 7 < number; week++) {
      if (weeks.isNotEmpty) {
        final last = weeks.last;
        review = _reviewOf(last);
        final wasKept = review == CutbackReview.down && last.goal <= target;
        weeksKept = wasKept ? weeksKept + 1 : 0;
        goal = _next(last, review, from: from, target: target);
      }
      final days = <CutbackDay>[];
      for (var day = (week - 1) * 7 + 1; day <= week * 7; day++) {
        if (cutback.isGuess && day == _guessDays + 1 && number >= day) {
          final measured = [for (var d = 1; d <= _guessDays; d++) ?used(d)];
          // A usual day is longer than they thought: a goal made from the
          // guess could not be met.
          if (measured.length > 1 && _average(measured) > from) {
            from = _upToFive(_average(measured));
            goal = Cutback.firstGoal(from, target);
          }
        }
        days.add(
          CutbackDay(
            date: cutback.dateOf(day),
            goal: goal,
            used: used(day),
            isOver: day < number,
          ),
        );
      }
      weeks.add(CutbackWeek(number: week, goal: goal, days: days));
    }

    final notch = Cutback.notch(from, target);
    final ahead = <CutbackWeek>[];
    for (var next = goal; next > target;) {
      next = next - notch < target ? target : next - notch;
      ahead.add(
        CutbackWeek(number: weeks.length + ahead.length + 1, goal: next),
      );
    }
    return CutbackPlan._(
      cutback: cutback,
      number: number,
      weeks: weeks,
      ahead: ahead,
      // Already as high as it was at the start: there is no step to tell of.
      review:
          weeks.length < 2 ||
              (review == CutbackReview.up &&
                  weeks[weeks.length - 2].goal == goal)
          ? null
          : review,
      weeksKept: weeksKept,
    );
  }

  final Cutback cutback;

  /// Which day it is, the first being 1.
  final int number;

  /// Every week up to the running one, which is the last.
  final List<CutbackWeek> weeks;

  /// The weeks still to go until the target, should all go well.
  final List<CutbackWeek> ahead;

  /// What last week did to the goal; null in the first week, and when there
  /// was no step back left to take.
  final CutbackReview? review;

  /// Weeks in a row, up to last week, in which the target was kept.
  final int weeksKept;

  CutbackWeek get week => weeks.last;

  CutbackDay get today => week.days[(number - 1) % 7];

  /// Whether the goal has come down to the target.
  bool get isThere => today.goal <= cutback.target;

  /// Whether the target has been kept long enough to be the new normal.
  bool get isSettled => isThere && weeksKept >= _weeksToSettle;

  /// The day [date] is in the plan; null before it began or after this week.
  CutbackDay? dayOn(DateTime date) {
    final at = cutback.numberOf(date) - 1;
    if (at < 0 || at >= weeks.length * 7) return null;
    return weeks[at ~/ 7].days[at % 7];
  }

  static CutbackReview _reviewOf(CutbackWeek week) {
    final known = [for (final day in week.days) ?day.isMet];
    if (known.isEmpty) return CutbackReview.stay;
    if (week.met * 2 > known.length) return CutbackReview.down;
    return week.met == 0 ? CutbackReview.up : CutbackReview.stay;
  }

  static int _next(
    CutbackWeek last,
    CutbackReview review, {
    required int from,
    required int target,
  }) {
    final notch = Cutback.notch(from, target);
    final int goal;
    switch (review) {
      case CutbackReview.stay:
        return last.goal;
      case CutbackReview.up:
        goal = last.goal + notch;
      case CutbackReview.down:
        // Far below the goal already: one step down would ask for nothing.
        // No more than three at once, for the week may have been a holiday.
        final average = _upToFive(
          _average([for (final day in last.days) ?day.used]),
        );
        final least = last.goal - 3 * notch;
        final most = last.goal - notch;
        goal = average < least
            ? least
            : average > most
            ? most
            : average;
    }
    final most = from > target ? from : target;
    return goal < target
        ? target
        : goal > most
        ? most
        : goal;
  }
}
