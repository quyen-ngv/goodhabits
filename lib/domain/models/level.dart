import 'package:flutter/foundation.dart';

import 'plant.dart';

/// Experience earned for each good choice: an item finished or a scroll
/// skipped.
const xpPerStep = 10;

/// Extra experience for the choice that makes a day's plant flower.
const xpPerBloom = 20;

/// How far the user has come, counted from everything they ever grew. It
/// only goes up: a quiet day adds nothing, and nothing is ever taken away.
@immutable
class GardenLevel {
  const GardenLevel._({
    required this.level,
    required this.xp,
    required this.xpIntoLevel,
    required this.xpForLevel,
  });

  /// Experience for all of [garden].
  factory GardenLevel.of(Garden garden) {
    var xp = 0;
    for (final steps in garden.stepsByDay.values) {
      xp += steps * xpPerStep;
      if (steps >= plantFullSteps) xp += xpPerBloom;
    }
    return GardenLevel.fromXp(xp);
  }

  factory GardenLevel.fromXp(int xp) {
    var level = 1;
    var floor = 0;
    // Each level takes a little longer than the one before.
    while (xp >= floor + _cost(level)) {
      floor += _cost(level);
      level++;
    }
    return GardenLevel._(
      level: level,
      xp: xp,
      xpIntoLevel: xp - floor,
      xpForLevel: _cost(level),
    );
  }

  static int _cost(int level) => 40 + level * 20;

  final int level;
  final int xp;

  /// Experience earned since [level] was reached.
  final int xpIntoLevel;

  /// Experience [level] takes from start to finish.
  final int xpForLevel;

  double get fraction => xpIntoLevel / xpForLevel;

  /// Which of the five ranks [level] belongs to, from 0.
  int get rank => switch (level) {
    < 3 => 0,
    < 5 => 1,
    < 8 => 2,
    < 12 => 3,
    _ => 4,
  };
}
