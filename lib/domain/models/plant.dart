import 'package:flutter/foundation.dart';

import 'day.dart';
import 'days_off.dart';

/// Good choices it takes for a day's plant to be fully grown and flower.
const plantFullSteps = 4;

/// How many past days the garden shows, in whole weeks.
const gardenDays = 28;

/// The flowers a day's seed can turn into, most common first. Which one a
/// day holds stays a surprise until its plant flowers.
enum FlowerKind { daisy, cosmos, tulip, forgetMeNot, sunflower, moonflower }

/// Chances out of 100, in the order of [FlowerKind.values].
const _flowerOdds = [24, 22, 20, 14, 12, 8];

/// The flower hidden in [day]'s seed. It depends only on the date, so it
/// needs no storage and never changes for a day.
FlowerKind flowerFor(DateTime day) {
  var hash = day.year * 372 + day.month * 31 + day.day;
  hash = (hash * 2654435761) & 0xFFFFFFFF;
  hash ^= hash >> 15;
  var roll = hash % 100;
  for (final kind in FlowerKind.values) {
    roll -= _flowerOdds[kind.index];
    if (roll < 0) return kind;
  }
  return FlowerKind.daisy;
}

/// The plant one day grew. It gains a step for every item finished and every
/// time the user chose not to scroll. It never shrinks as a punishment: a
/// day without good choices is simply bare soil.
@immutable
class DayPlant {
  const DayPlant({required this.day, required this.steps});

  final DateTime day;
  final int steps;

  /// 0 for bare soil up to 1 for fully grown.
  double get growth => steps.clamp(0, plantFullSteps) / plantFullSteps;

  bool get isBloomed => steps >= plantFullSteps;

  /// Steps still missing before it flowers.
  int get stepsLeft => (plantFullSteps - steps).clamp(0, plantFullSteps);

  FlowerKind get kind => flowerFor(day);
}

/// Everything the user has grown so far, seen from [today].
@immutable
class Garden {
  const Garden({
    required this.stepsByDay,
    required this.today,
    this.daysOff = const [],
  });

  /// Steps grown on each day that grew at all, keyed by [dayKey].
  final Map<String, int> stepsByDay;
  final DateTime today;

  /// The days the user took off, which leave the streak as it was.
  final List<DaysOff> daysOff;

  DayPlant plantOn(DateTime day) =>
      DayPlant(day: day, steps: stepsByDay[dayKey(day)] ?? 0);

  DayPlant get todayPlant => plantOn(today);

  /// One plant per day for the [days] days ending today, oldest first.
  List<DayPlant> recent(int days) => [
    for (var offset = days - 1; offset >= 0; offset--)
      plantOn(DateTime(today.year, today.month, today.day - offset)),
  ];

  /// Days with a growing plant in the current run. Today only has to join
  /// in by midnight, and a single missed day in between is forgiven.
  int get streak =>
      forgivingStreak(stepsByDay.keys.toSet(), today, isOff: _isOff);

  /// The day a break begins still counts if something grew on it, so that
  /// taking days off never lowers the number.
  bool _isOff(DateTime day) {
    final key = dayKey(day);
    return daysOff.any(
      (off) =>
          off.covers(day) && !(off.from == key && stepsByDay.containsKey(key)),
    );
  }

  /// The flower of every day before today that bloomed, oldest first.
  List<FlowerKind> get blooms {
    final now = dayKey(today);
    final days = [
      for (final MapEntry(key: day, value: steps) in stepsByDay.entries)
        if (steps >= plantFullSteps && day.compareTo(now) < 0) day,
    ]..sort();
    return [for (final day in days) flowerFor(DateTime.parse(day))];
  }

  /// How many times each flower has bloomed. Flowers never found are absent.
  Map<FlowerKind, int> get collection {
    final found = <FlowerKind, int>{};
    for (final MapEntry(key: day, value: steps) in stepsByDay.entries) {
      if (steps < plantFullSteps) continue;
      final kind = flowerFor(DateTime.parse(day));
      found[kind] = (found[kind] ?? 0) + 1;
    }
    return found;
  }

  /// Whether today's flower has just joined the collection.
  bool get isTodayNew =>
      todayPlant.isBloomed && collection[todayPlant.kind] == 1;
}
