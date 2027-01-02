import 'package:flutter/foundation.dart';

import 'cutback.dart';

/// The shapes the companion can take. All of them are free to choose.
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

/// The one thing to do today. There is never more than one, and it gets a
/// little harder over the weeks.
@immutable
sealed class DailyMission {
  const DailyMission();

  /// Treats it gives.
  static const treats = 3;

  bool get isDone;
}

/// Finish [target] things on the list: the mission of someone who is not
/// cutting down on any app.
class ItemsMission extends DailyMission {
  const ItemsMission({required this.target, this.progress = 0});

  /// [daysDone] are the missions done before the day.
  factory ItemsMission.after(int daysDone, {required int done}) => ItemsMission(
    target: daysDone < 7
        ? 1
        : daysDone < 21
        ? 2
        : 3,
    progress: done,
  );

  final int target;
  final int progress;

  @override
  bool get isDone => progress >= target;
}

/// Stay within the day's goal on the paused apps. Only the end of the day
/// can tell.
class WithinMission extends DailyMission {
  const WithinMission(this.day);

  final CutbackDay day;

  @override
  bool get isDone => day.isMet ?? false;
}

/// What a number of missions done gives.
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

/// What the companion gets once [missions] daily missions are done. It is
/// kept for good.
@immutable
class Gift {
  const Gift(this.id, this.missions, this.reward);

  final String id;
  final int missions;
  final Reward reward;
}

/// Every gift there is, in the order they come: close together at first,
/// then further apart, for about three months. What was earned is kept by
/// id, so an id never changes; the names are from when each gift had a
/// mission of its own.
const gifts = <Gift>[
  Gift('walk1', 1, AccessoryReward(Accessory.scarf)),
  Gift('quiet1', 3, HomeReward(HomeKind.tent)),
  Gift('bloom1', 5, AccessoryReward(Accessory.bowTie)),
  Gift('done10', 7, TreatReward(5)),
  Gift('walk5', 10, AccessoryReward(Accessory.ribbon)),
  Gift('streak3', 12, TreatReward(5)),
  Gift('quiet3', 14, HomeReward(HomeKind.mushroom)),
  Gift('bloom3', 18, AccessoryReward(Accessory.glasses)),
  Gift('streak7', 21, TreatReward(10)),
  Gift('walk20', 25, AccessoryReward(Accessory.partyHat)),
  Gift('wake5', 30, AccessoryReward(Accessory.beanie)),
  Gift('done50', 33, TreatReward(10)),
  Gift('quiet7', 36, HomeReward(HomeKind.cabin)),
  Gift('bloom7', 42, AccessoryReward(Accessory.flowerCrown)),
  Gift('streak14', 50, HomeReward(HomeKind.treehouse)),
  Gift('done100', 60, AccessoryReward(Accessory.headphones)),
  Gift('bloom14', 70, AccessoryReward(Accessory.crown)),
  Gift('walk50', 80, AccessoryReward(Accessory.bandana)),
  Gift('quiet14', 90, HomeReward(HomeKind.igloo)),
];

/// What the user has done so far.
@immutable
class PetStats {
  const PetStats({
    this.walkAways = 0,
    this.quietDays = 0,
    this.blooms = 0,
    this.itemsDone = 0,
    this.steps = 0,
  });

  /// Times the user walked away from an app they want to use less.
  final int walkAways;

  /// Whole days on which no such app was opened at all.
  final int quietDays;

  /// Days whose plant flowered.
  final int blooms;

  /// Items finished.
  final int itemsDone;

  /// Every good choice ever made; each one is worth a treat.
  final int steps;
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

/// How grown-up the companion is. It grows with the missions done, not with
/// days in a row, so a few days off never shrink it.
enum GrowthStage {
  baby(0),
  small(3),
  big(10),
  grown(25);

  const GrowthStage(this.missions);

  /// The missions it takes to get here.
  final int missions;

  static GrowthStage of(int missions) =>
      values.lastWhere((stage) => missions >= stage.missions);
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
    this.mission = const ItemsMission(target: 1),
    this.missionsDone = 0,
    this.newMission,
    this.cutback,
    this.bonusTreats = 0,
  });

  /// The one mission of today.
  final DailyMission mission;

  /// Days whose mission was done, over all time.
  final int missionsDone;

  /// A mission done that the user has not been shown yet.
  final DailyMission? newMission;

  /// The plan for using the paused apps less, when one is running.
  final CutbackPlan? cutback;

  final PetLook look;
  final HomeKind? home;

  /// Treats eaten so far.
  final int fed;
  final PetStats stats;

  /// Ids of the gifts earned. What was earned is never taken back.
  final Set<String> finished;

  /// Ids of the gifts the user has already been shown.
  final Set<String> seen;

  /// The day before today, as the companion remembers it.
  final DayRecap yesterday;

  /// Treats the missions have given, over all time.
  final int bonusTreats;

  bool isEarned(Gift gift) => finished.contains(gift.id);

  /// The gift that comes next; null once all are earned.
  Gift? get nextGift => gifts.where((gift) => !isEarned(gift)).firstOrNull;

  bool owns(Accessory accessory) => gifts.any(
    (gift) =>
        isEarned(gift) &&
        gift.reward is AccessoryReward &&
        (gift.reward as AccessoryReward).accessory == accessory,
  );

  bool ownsHome(HomeKind home) => gifts.any(
    (gift) =>
        isEarned(gift) &&
        gift.reward is HomeReward &&
        (gift.reward as HomeReward).home == home,
  );

  /// Every home earned so far, in the order of [HomeKind].
  List<HomeKind> get homes => [
    for (final home in HomeKind.values)
      if (ownsHome(home)) home,
  ];

  /// The gift that is [accessory] or [home].
  Gift giftFor({Accessory? accessory, HomeKind? home}) => gifts.firstWhere(
    (gift) => switch (gift.reward) {
      AccessoryReward(accessory: final given) => given == accessory,
      HomeReward(home: final given) => given == home,
      TreatReward() => false,
    },
  );

  /// Treats left to give: one for every good choice, plus the ones missions
  /// and gifts gave, minus the ones eaten.
  int get treats {
    var total = stats.steps + bonusTreats;
    for (final gift in gifts) {
      final reward = gift.reward;
      if (isEarned(gift) && reward is TreatReward) total += reward.count;
    }
    return (total - fed).clamp(0, 1 << 30);
  }

  /// Gifts the user has not been shown yet.
  int get unseen => finished.difference(seen).length;
}
