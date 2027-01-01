import 'package:flutter/foundation.dart';

import 'journey.dart';

/// The shapes the companion can take. All of them are free to choose. New
/// ones go at the end: [JourneyBook] numbers their stories by this order.
enum CompanionKind {
  pebble,
  cat,
  bunny,
  bear,
  chick,
  puppy,
  fox,
  penguin,
  axolotl,
  cloud,
  ghost,
  drop,
}

/// Something the companion wears. One at a time.
enum Accessory {
  scarf,
  bowTie,
  glasses,
  ribbon,
  crown,
  partyHat,
  beanie,
  flowerCrown,
  headphones,
  bandana,
}

/// The home that stands behind the companion in its room.
enum HomeKind { tent, mushroom, cabin, treehouse, igloo }

/// What a mission counts. Every one of them is something done away from
/// this app, so nothing here is earned by spending time in it.
enum MissionMetric {
  /// Times the user walked away from an app they want to use less.
  walkAways,

  /// Whole days on which no such app was opened at all.
  quietDays,

  /// Days whose plant flowered.
  blooms,

  /// Items finished.
  itemsDone,

  /// Days in the current run.
  streak,

  /// Mornings the user got up on time for the alarm.
  wakeUps,
}

/// Something to reach within one week, Monday to Sunday. It comes back
/// every week, and reaching it gives treats that are kept for good.
enum WeeklyGoal {
  items(12, 3),
  walkAways(5, 3),
  blooms(3, 5);

  const WeeklyGoal(this.target, this.treats);

  final int target;
  final int treats;
}

/// A small thing to reach today. It comes back every day and gives one
/// treat. Like everything here it happens by itself: nothing has to be
/// opened to collect it.
enum DailyGoal {
  items(3),
  walkAways(1),
  bloom(1);

  const DailyGoal(this.target);

  /// What each of them gives.
  static const treats = 1;

  final int target;
}

/// The Monday of the week [day] is in.
DateTime weekStart(DateTime day) =>
    DateTime(day.year, day.month, day.day - (day.weekday - 1));

/// What finishing a mission gives.
@immutable
sealed class Reward {
  const Reward();
}

class AccessoryReward extends Reward {
  const AccessoryReward(this.accessory);
  final Accessory accessory;
}

class HomeReward extends Reward {
  const HomeReward(this.home);
  final HomeKind home;
}

/// Treats to feed the companion.
class TreatReward extends Reward {
  const TreatReward(this.count);
  final int count;
}

/// Reach [target] on [metric] once, keep [reward] for good.
@immutable
class Mission {
  const Mission(this.id, this.metric, this.target, this.reward);

  final String id;
  final MissionMetric metric;
  final int target;
  final Reward reward;
}

/// Every mission there is; those that count the same thing are in order of
/// difficulty. What was earned is kept by id, so an id never changes.
const missions = <Mission>[
  Mission(
    'walk1',
    MissionMetric.walkAways,
    1,
    AccessoryReward(Accessory.scarf),
  ),
  Mission('bloom1', MissionMetric.blooms, 1, AccessoryReward(Accessory.bowTie)),
  Mission('quiet1', MissionMetric.quietDays, 1, HomeReward(HomeKind.tent)),
  Mission('done10', MissionMetric.itemsDone, 10, TreatReward(5)),
  Mission(
    'walk5',
    MissionMetric.walkAways,
    5,
    AccessoryReward(Accessory.ribbon),
  ),
  Mission('streak3', MissionMetric.streak, 3, TreatReward(5)),
  Mission(
    'bloom3',
    MissionMetric.blooms,
    3,
    AccessoryReward(Accessory.glasses),
  ),
  Mission('quiet3', MissionMetric.quietDays, 3, HomeReward(HomeKind.mushroom)),
  Mission(
    'walk20',
    MissionMetric.walkAways,
    20,
    AccessoryReward(Accessory.partyHat),
  ),
  Mission('streak7', MissionMetric.streak, 7, TreatReward(10)),
  Mission('done50', MissionMetric.itemsDone, 50, TreatReward(10)),
  Mission('quiet7', MissionMetric.quietDays, 7, HomeReward(HomeKind.cabin)),
  Mission(
    'bloom14',
    MissionMetric.blooms,
    14,
    AccessoryReward(Accessory.crown),
  ),
  Mission('wake5', MissionMetric.wakeUps, 5, AccessoryReward(Accessory.beanie)),
  Mission(
    'bloom7',
    MissionMetric.blooms,
    7,
    AccessoryReward(Accessory.flowerCrown),
  ),
  Mission('streak14', MissionMetric.streak, 14, HomeReward(HomeKind.treehouse)),
  Mission(
    'done100',
    MissionMetric.itemsDone,
    100,
    AccessoryReward(Accessory.headphones),
  ),
  Mission(
    'walk50',
    MissionMetric.walkAways,
    50,
    AccessoryReward(Accessory.bandana),
  ),
  Mission('quiet14', MissionMetric.quietDays, 14, HomeReward(HomeKind.igloo)),
];

/// What the user has done so far, as the missions count it.
@immutable
class PetStats {
  const PetStats({
    this.walkAways = 0,
    this.quietDays = 0,
    this.blooms = 0,
    this.itemsDone = 0,
    this.streak = 0,
    this.wakeUps = 0,
    this.steps = 0,
    this.countsQuietDays = false,
  });

  final int walkAways;
  final int quietDays;
  final int blooms;
  final int itemsDone;
  final int streak;
  final int wakeUps;

  /// Every good choice ever made; each one is worth a treat.
  final int steps;

  /// Whether quiet days can be counted at all: only once the companion is
  /// set up to step in front of apps.
  final bool countsQuietDays;

  int valueOf(MissionMetric metric) => switch (metric) {
    MissionMetric.walkAways => walkAways,
    MissionMetric.quietDays => quietDays,
    MissionMetric.blooms => blooms,
    MissionMetric.itemsDone => itemsDone,
    MissionMetric.streak => streak,
    MissionMetric.wakeUps => wakeUps,
  };
}

/// What happened on one finished day, to look back on.
@immutable
class DayRecap {
  const DayRecap({
    this.done = 0,
    this.walkedAway = 0,
    this.opened = 0,
    this.bloomed = false,
    this.wasQuiet = false,
  });

  /// Items finished.
  final int done;

  /// Times the user walked away from a paused app, and times they opened
  /// one anyway.
  final int walkedAway;
  final int opened;

  /// Whether the day's plant flowered.
  final bool bloomed;

  /// Whether the companion was on guard and no paused app was opened.
  final bool wasQuiet;

  /// Whether there is nothing to tell about the day.
  bool get isEmpty =>
      done == 0 && walkedAway == 0 && opened == 0 && !bloomed && !wasQuiet;
}

/// How the companion looks.
@immutable
class PetLook {
  const PetLook({this.kind = CompanionKind.pebble, this.accessory, this.stage});

  final CompanionKind kind;
  final Accessory? accessory;

  /// How grown it looks; null for the plain shape of its kind, as on the
  /// portraits.
  final GrowthStage? stage;

  @override
  bool operator ==(Object other) =>
      other is PetLook &&
      other.kind == kind &&
      other.accessory == accessory &&
      other.stage == stage;

  @override
  int get hashCode => Object.hash(kind, accessory, stage);
}

/// The companion's look, its home, and everything earned for it.
@immutable
class Pet {
  const Pet({
    this.look = const PetLook(),
    this.home,
    this.fed = 0,
    this.stats = const PetStats(),
    this.finished = const {},
    this.seen = const {},
    this.yesterday = const DayRecap(),
    this.week = const {},
    this.today = const {},
    this.bonusTreats = 0,
    this.newWeekly = const [],
  });

  /// Weekly goals reached that the user has not been shown yet.
  final List<WeeklyGoal> newWeekly;

  final PetLook look;
  final HomeKind? home;

  /// Treats eaten so far.
  final int fed;
  final PetStats stats;

  /// Ids of the missions done. A streak mission stays done after the run
  /// ends: what was earned is never taken back.
  final Set<String> finished;

  /// Ids of the finished missions the user has already been shown.
  final Set<String> seen;

  /// The day before today, as the companion remembers it.
  final DayRecap yesterday;

  /// How far each of this week's goals is.
  final Map<WeeklyGoal, int> week;

  /// How far each of today's goals is.
  final Map<DailyGoal, int> today;

  /// Treats the weekly and daily goals have given, over all time.
  final int bonusTreats;

  /// How far [goal] is this week, never past its target.
  int weekProgress(WeeklyGoal goal) => (week[goal] ?? 0).clamp(0, goal.target);

  /// How far [goal] is today, never past its target.
  int todayProgress(DailyGoal goal) => (today[goal] ?? 0).clamp(0, goal.target);

  bool isDone(Mission mission) => finished.contains(mission.id);

  /// How far [mission] is, never past its target.
  int progressOf(Mission mission) => isDone(mission)
      ? mission.target
      : stats.valueOf(mission.metric).clamp(0, mission.target);

  bool owns(Accessory accessory) => missions.any(
    (mission) =>
        isDone(mission) &&
        mission.reward is AccessoryReward &&
        (mission.reward as AccessoryReward).accessory == accessory,
  );

  bool ownsHome(HomeKind home) => missions.any(
    (mission) =>
        isDone(mission) &&
        mission.reward is HomeReward &&
        (mission.reward as HomeReward).home == home,
  );

  /// Every home earned so far, in the order of [HomeKind].
  List<HomeKind> get homes => [
    for (final home in HomeKind.values)
      if (ownsHome(home)) home,
  ];

  /// The mission that gives [accessory] or [home].
  Mission missionFor({Accessory? accessory, HomeKind? home}) =>
      missions.firstWhere((mission) {
        final reward = mission.reward;
        return switch (reward) {
          AccessoryReward() => reward.accessory == accessory,
          HomeReward() => reward.home == home,
          TreatReward() => false,
        };
      });

  /// Treats left to give: one for every good choice, plus the ones missions
  /// gave, minus the ones eaten.
  int get treats {
    var total = stats.steps + bonusTreats;
    for (final mission in missions) {
      final reward = mission.reward;
      if (isDone(mission) && reward is TreatReward) total += reward.count;
    }
    return (total - fed).clamp(0, 1 << 30);
  }

  /// Finished missions the user has not been shown yet.
  int get unseen => finished.difference(seen).length;

  /// The mission closest to done that walking away from an app moves
  /// forward, to mention on the pause screen. Null when none is left.
  Mission? get nextWalkMission {
    for (final mission in missions) {
      if (mission.metric == MissionMetric.walkAways && !isDone(mission)) {
        return mission;
      }
    }
    return null;
  }
}
