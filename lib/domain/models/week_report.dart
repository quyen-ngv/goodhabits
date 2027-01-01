import 'package:flutter/foundation.dart';

/// What one week, Monday to Sunday, added up to.
@immutable
class WeekNumbers {
  const WeekNumbers({
    this.walkedAway = 0,
    this.opened = 0,
    this.openedMinutes = 0,
    this.pausedSeconds,
    this.done = 0,
    this.bloomDays = const [],
    this.focusMinutes = 0,
  });

  /// Times the user walked away from a paused app, and times they opened
  /// one anyway.
  final int walkedAway;
  final int opened;

  /// Minutes of use asked for when opening, added up.
  final int openedMinutes;

  /// Seconds spent in the paused apps; null when that is not known well
  /// enough to speak about.
  final int? pausedSeconds;

  /// Items finished.
  final int done;

  /// The days whose plant flowered, oldest first.
  final List<DateTime> bloomDays;

  /// Minutes of finished focus sessions.
  final int focusMinutes;

  int get bloomed => bloomDays.length;

  /// Whether there is nothing to tell about the week.
  bool get isEmpty =>
      walkedAway == 0 &&
      opened == 0 &&
      (pausedSeconds ?? 0) == 0 &&
      done == 0 &&
      bloomDays.isEmpty &&
      focusMinutes == 0;
}

/// Something of the week worth showing to others.
enum WeekGood { regained, walkedAway, bloomed, done, focus }

/// The small next step the companion suggests.
enum WeekStep { turnBack, growPlant, keepGoing }

/// The last finished week beside the one before it. There is no score in
/// it: only what happened.
@immutable
class WeekReport {
  const WeekReport({
    required this.start,
    required this.week,
    required this.before,
  });

  /// The Monday of the last finished week.
  final DateTime start;
  final WeekNumbers week;
  final WeekNumbers before;

  /// The Sunday of that week.
  DateTime get end => DateTime(start.year, start.month, start.day + 6);

  bool get isEmpty => week.isEmpty;

  /// Whether there is a week before to compare with.
  bool get canCompare => !before.isEmpty;

  /// Seconds less in the paused apps than the week before. Null when one of
  /// the weeks is not known or there was no less; under a minute is no less.
  int? get regainedSeconds {
    final now = week.pausedSeconds;
    final then = before.pausedSeconds;
    if (now == null || then == null || then - now < 60) return null;
    return then - now;
  }

  /// The good numbers, most telling first, each with its amount (seconds
  /// for [WeekGood.regained]).
  List<(WeekGood, int)> get good => [
    if (regainedSeconds case final seconds?) (WeekGood.regained, seconds),
    if (week.walkedAway > 0) (WeekGood.walkedAway, week.walkedAway),
    if (week.bloomed > 0) (WeekGood.bloomed, week.bloomed),
    if (week.done > 0) (WeekGood.done, week.done),
    if (week.focusMinutes > 0) (WeekGood.focus, week.focusMinutes),
  ];

  /// What the card shows: two or three good numbers, or nothing when one
  /// would stand there alone.
  List<(WeekGood, int)> get cardNumbers =>
      good.length < 2 ? const [] : good.take(3).toList();

  WeekStep get nextStep {
    final usedMore =
        canCompare &&
        (week.opened > before.opened ||
            (week.pausedSeconds ?? 0) > (before.pausedSeconds ?? 0));
    if (usedMore || (week.opened > 0 && week.walkedAway == 0)) {
      return WeekStep.turnBack;
    }
    if (week.bloomed == 0 || week.bloomed < before.bloomed) {
      return WeekStep.growPlant;
    }
    return WeekStep.keepGoing;
  }
}
