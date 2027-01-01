import 'dart:math';

import 'package:flutter/foundation.dart';

import 'day.dart';
import 'pet.dart';

/// A side of the companion's character. Each grows a little with the
/// answers the user gives when it comes home.
enum Trait { curious, calm, playful, caring, brave }

/// How grown-up the companion is. It grows with the trips it has made,
/// not with days in a row, so a few days off never shrink it. Each stage
/// after the first brings something new it can do; see [JourneyBook].
enum GrowthStage {
  baby(0),
  small(3),
  big(10),
  grown(25);

  const GrowthStage(this.trips);

  /// The trips it takes to get here.
  final int trips;

  static GrowthStage of(int trips) =>
      values.lastWhere((stage) => trips >= stage.trips);

  /// The stage after this one, or null when fully grown.
  GrowthStage? get next => index + 1 < values.length ? values[index + 1] : null;
}

/// Where the companion is.
enum JourneyStatus {
  /// At home, with nothing to tell.
  home,

  /// Out on a trip.
  away,

  /// Back from a trip, with a story the user has not heard yet.
  back,
}

/// What the companion can come back with, by number. The texts live with
/// the translations.
abstract final class JourneyBook {
  /// Stories it can tell. What is saved refers to them by number, so new
  /// ones only ever go at the end: first [commonTales] that anyone can
  /// tell, then one for each [CompanionKind], then two for each stage after
  /// the first. The ones from [GrowthStage.big] on are the long ones.
  static const tales = 30;
  static const commonTales = 12;
  static const _kindTales = 12;
  static const _stageTales = 2;

  /// The numbers of the stories a companion can tell at [stage].
  static List<int> talesFor(GrowthStage stage, [CompanionKind? kind]) => [
    for (var tale = 0; tale < commonTales; tale++) tale,
    if (kind != null) commonTales + kind.index,
    for (var tale = 0; tale < stage.index * _stageTales; tale++)
      commonTales + _kindTales + tale,
  ];

  /// Things it can find. The first half turn up on any trip; the second
  /// half are far away, see [reachesFar].
  static const finds = 16;
  static const commonFinds = 8;

  /// Whether the trip after [trips] others reaches the far finds: always
  /// when it set off fed, and from [GrowthStage.small] on every third time
  /// even without a meal.
  static bool reachesFar(int trips, {required bool isFed}) =>
      isFed || (trips >= GrowthStage.small.trips && trips % 3 == 0);

  /// Whether the trip after [trips] others brings home two things: every
  /// other one once it is fully grown.
  static bool findsTwo(int trips) =>
      trips >= GrowthStage.grown.trips && trips.isOdd;

  /// The small things that happened to it at home, which it tells once and
  /// comes back to later. By number, like the stories; here in plain
  /// English for the chat model.
  static const situations = [
    'you knitted a scarf with one end twice as wide as the other and are '
        'very proud of it',
    'you waved at someone in a field for a long while, and it was a '
        'scarecrow',
    'you made up a joke: why did the snail carry a suitcase? It was moving '
        'house. No snail has laughed yet',
    'you made a crooked clay cup that leaks on the left, so you drink from '
        'the right',
    'you practised greeting the owl all day and then said "enjoy your meal"',
    'you said good morning to a bush every day for a week, and watered it, '
        'until it turned out to be a hedgehog',
  ];

  /// The trips it takes before each of them comes up.
  static const situationTrips = [1, 4, 7, 11, 16, 22];

  /// Questions it can ask; each has two answers.
  static const questions = 6;

  /// The side of its character each answer feeds: for question `q`, the
  /// first answer is at `2 * q` and the second at `2 * q + 1`.
  static const answerTraits = [
    Trait.curious, Trait.calm, //
    Trait.playful, Trait.caring,
    Trait.brave, Trait.calm,
    Trait.curious, Trait.playful,
    Trait.caring, Trait.brave,
    Trait.calm, Trait.playful,
  ];

  static int questionFor(int tale) => tale % questions;
}

/// Things it can have a taste for, by number, in plain English for the chat
/// model: six things to eat, six places, six kinds of weather.
const tasteThings = [
  'berries',
  'warm bread',
  'noodle soup',
  'honey',
  'pickles',
  'carrots',
  'quiet ponds',
  'high hills',
  'old libraries',
  'busy markets',
  'deep forests',
  'the seaside',
  'light rain',
  'fresh snow',
  'morning fog',
  'strong wind',
  'warm sun',
  'thunder',
];

/// What each kind likes (the first three) and does not like (the rest), in
/// the order it comes out.
const _tastes = <CompanionKind, List<int>>{
  CompanionKind.pebble: [1, 6, 16, 4, 9, 17],
  CompanionKind.cat: [2, 8, 16, 5, 6, 12],
  CompanionKind.bunny: [5, 10, 14, 4, 9, 17],
  CompanionKind.bear: [3, 10, 13, 5, 9, 15],
  CompanionKind.chick: [1, 7, 16, 4, 11, 13],
  CompanionKind.puppy: [2, 11, 15, 4, 8, 17],
  CompanionKind.fox: [0, 10, 13, 5, 9, 12],
  CompanionKind.penguin: [2, 11, 13, 3, 9, 16],
  CompanionKind.axolotl: [0, 6, 12, 1, 7, 16],
  CompanionKind.cloud: [1, 7, 15, 4, 8, 17],
  CompanionKind.ghost: [3, 8, 14, 5, 11, 16],
  CompanionKind.drop: [0, 6, 12, 4, 7, 15],
};

/// What a companion of [kind] has shown of its tastes after [trips] trips:
/// one thing after the first trip, and one more with every second trip.
({List<int> likes, List<int> dislikes}) tastesShown(
  CompanionKind kind,
  int trips,
) {
  final shown = _tastes[kind]!.take((trips + 1) ~/ 2);
  return (likes: [...shown.take(3)], dislikes: [...shown.skip(3)]);
}

/// The companion's life of its own: its trips, what it found, and the
/// character it has grown.
@immutable
class Journey {
  const Journey({
    this.trips = 0,
    this.leftAt,
    this.tale,
    this.find,
    this.secondFind,
    this.lastDay,
    this.finds = const {},
    this.traits = const {},
    this.energy = 0,
    this.told = const {},
    this.lastTold,
  });

  /// How long a trip takes.
  static const tripLength = Duration(hours: 3);

  /// Meals it can keep for the road.
  static const maxEnergy = 3;

  /// Trips it has come back from and told about.
  final int trips;

  /// When it set off on the trip that is under way or not yet told.
  final DateTime? leftAt;

  /// The story and the find of that trip.
  final int? tale;
  final int? find;

  /// The other thing it found, on the trips that bring home two.
  final int? secondFind;

  /// The day of its last departure: one trip a day.
  final String? lastDay;

  /// Everything it has found.
  final Set<int> finds;
  final Map<Trait, int> traits;

  /// Meals eaten for the next trip. A fed companion goes further and
  /// finds rarer things.
  final int energy;

  /// The [JourneyBook.situations] it has told about, in the order it told
  /// them, and the day it last did.
  final Set<int> told;
  final String? lastTold;

  GrowthStage get stage => GrowthStage.of(trips);

  /// Trips still to go until it grows again, or 0 when fully grown.
  int get tripsToGrow {
    final next = stage.next;
    return next == null ? 0 : next.trips - trips;
  }

  DateTime? get backAt => leftAt?.add(tripLength);

  JourneyStatus statusAt(DateTime now) {
    final back = backAt;
    if (back == null) return JourneyStatus.home;
    return now.isBefore(back) ? JourneyStatus.away : JourneyStatus.back;
  }

  /// The strongest side of its character, or null before any answer.
  Trait? get mainTrait {
    Trait? best;
    for (final trait in Trait.values) {
      final value = traits[trait] ?? 0;
      if (value > 0 && value > (traits[best] ?? 0)) best = trait;
    }
    return best;
  }

  /// Whether it can set off at [now]: at home, and not yet out today.
  bool canLeave(DateTime now) =>
      statusAt(now) == JourneyStatus.home && lastDay != dayKey(now);

  /// One more meal for the road, if there is room.
  Journey fed() => energy >= maxEnergy
      ? this
      : Journey(
          trips: trips,
          leftAt: leftAt,
          tale: tale,
          find: find,
          secondFind: secondFind,
          lastDay: lastDay,
          finds: finds,
          traits: traits,
          energy: energy + 1,
          told: told,
          lastTold: lastTold,
        );

  /// The next of [JourneyBook.situations] to tell at [now], or null: only
  /// at home, each of them once, and no more than one a day.
  int? situationAt(DateTime now) {
    if (statusAt(now) != JourneyStatus.home || lastTold == dayKey(now)) {
      return null;
    }
    for (final (index, needed) in JourneyBook.situationTrips.indexed) {
      if (trips >= needed && !told.contains(index)) return index;
    }
    return null;
  }

  /// [situation] has been told at [now].
  Journey toldAbout(int situation, DateTime now) => Journey(
    trips: trips,
    leftAt: leftAt,
    tale: tale,
    find: find,
    secondFind: secondFind,
    lastDay: lastDay,
    finds: finds,
    traits: traits,
    energy: energy,
    told: {...told, situation},
    lastTold: dayKey(now),
  );

  /// The one it comes back to in the story of this trip: every third trip,
  /// each in turn.
  int? get recalled => told.isEmpty || trips % 3 != 2
      ? null
      : told.elementAt(trips ~/ 3 % told.length);

  /// Something to bring home from the first [reach] finds, other than
  /// [besides]: a new one before one it already has.
  int _pick(int reach, Random random, {int? besides}) {
    final all = [
      for (var index = 0; index < reach; index++)
        if (index != besides) index,
    ];
    final fresh = [
      for (final index in all)
        if (!finds.contains(index)) index,
    ];
    final from = fresh.isEmpty ? all : fresh;
    return from[random.nextInt(from.length)];
  }

  /// Sets off at [now] as a companion of [kind]. Nothing changes when it
  /// cannot.
  Journey departed(DateTime now, Random random, {CompanionKind? kind}) {
    if (!canLeave(now)) return this;
    // Not the story it told last time.
    final stories = [
      for (final story in JourneyBook.talesFor(stage, kind))
        if (story != tale) story,
    ];
    final nextTale = stories[random.nextInt(stories.length)];
    final reach = JourneyBook.reachesFar(trips, isFed: energy > 0)
        ? JourneyBook.finds
        : JourneyBook.commonFinds;
    final nextFind = _pick(reach, random);
    return Journey(
      trips: trips,
      leftAt: now,
      tale: nextTale,
      find: nextFind,
      secondFind: JourneyBook.findsTwo(trips)
          ? _pick(reach, random, besides: nextFind)
          : null,
      lastDay: dayKey(now),
      finds: finds,
      traits: traits,
      energy: energy > 0 ? energy - 1 : 0,
      told: told,
      lastTold: lastTold,
    );
  }

  /// The story has been heard at [now]; [answer] is what the user said
  /// to its question (0 or 1), or null when they said nothing.
  Journey heard(DateTime now, {int? answer}) {
    final heardTale = tale;
    if (statusAt(now) != JourneyStatus.back || heardTale == null) return this;
    final next = {...traits};
    if (answer == 0 || answer == 1) {
      final trait = JourneyBook
          .answerTraits[2 * JourneyBook.questionFor(heardTale) + answer!];
      next[trait] = (next[trait] ?? 0) + 1;
    }
    return Journey(
      trips: trips + 1,
      // The story stays known, so the next one differs.
      tale: heardTale,
      lastDay: lastDay,
      finds: {...finds, ?find, ?secondFind},
      traits: next,
      energy: energy,
      told: told,
      lastTold: lastTold,
    );
  }

  Map<String, Object?> toJson() => {
    'trips': trips,
    'leftAt': leftAt?.millisecondsSinceEpoch,
    'tale': tale,
    'find': find,
    'secondFind': secondFind,
    'lastDay': lastDay,
    'finds': finds.toList()..sort(),
    'traits': {for (final entry in traits.entries) entry.key.name: entry.value},
    'energy': energy,
    'told': told.toList(),
    'lastTold': lastTold,
  };

  /// Reads what [toJson] wrote; anything unreadable counts as not there.
  factory Journey.fromJson(Map<String, Object?> json) {
    int? whole(Object? value) => value is num ? value.toInt() : null;
    final leftAt = whole(json['leftAt']);
    final traits = json['traits'];
    final names = Trait.values.asNameMap();
    return Journey(
      trips: max(0, whole(json['trips']) ?? 0),
      leftAt: leftAt == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(leftAt),
      tale: _within(whole(json['tale']), JourneyBook.tales),
      find: _within(whole(json['find']), JourneyBook.finds),
      secondFind: _within(whole(json['secondFind']), JourneyBook.finds),
      lastDay: json['lastDay'] as String?,
      finds: {
        if (json['finds'] case final List<Object?> list)
          for (final value in list) ?_within(whole(value), JourneyBook.finds),
      },
      traits: {
        if (traits is Map)
          for (final entry in traits.entries)
            if ((whole(entry.value) ?? 0) > 0)
              ?names[entry.key]: whole(entry.value)!,
      },
      energy: (whole(json['energy']) ?? 0).clamp(0, maxEnergy),
      told: {
        if (json['told'] case final List<Object?> list)
          for (final value in list)
            ?_within(whole(value), JourneyBook.situations.length),
      },
      lastTold: json['lastTold'] as String?,
    );
  }

  static int? _within(int? value, int count) =>
      value != null && value >= 0 && value < count ? value : null;
}

/// The companion's own life in plain English, for the chat model: how
/// grown it is, the character it has taken on, what it likes as far as a
/// companion of [kind] has shown it, what it has told about, and where it
/// is now.
String describeJourney(
  Journey journey,
  DateTime now, {
  CompanionKind? kind,
  bool isResting = false,
}) {
  final traits = [
    for (final trait in Trait.values)
      if ((journey.traits[trait] ?? 0) > 0) trait,
  ]..sort((a, b) => journey.traits[b]!.compareTo(journey.traits[a]!));
  final where = switch (journey.statusAt(now)) {
    JourneyStatus.home when isResting =>
      'you are resting at home while the user takes a few days off, which '
          'is fine with you',
    JourneyStatus.home => 'you are at home',
    JourneyStatus.away => 'you are out on your daily trip',
    JourneyStatus.back =>
      'you are back from a trip and have a story waiting in your room',
  };
  String names(List<int> things) =>
      [for (final thing in things) tasteThings[thing]].join(', ');
  final (:likes, :dislikes) = kind == null
      ? (likes: const <int>[], dislikes: const <int>[])
      : tastesShown(kind, journey.trips);
  final tastes = [
    if (likes.isNotEmpty) ' You like ${names(likes)}.',
    if (dislikes.isNotEmpty) ' You do not care for ${names(dislikes)}.',
  ].join();
  final told = journey.told.isEmpty
      ? ''
      : ' Small things you have already told the user about, to mention only '
            'when they fit: '
            '${journey.told.map((index) => JourneyBook.situations[index]).join('; ')}.';
  return 'About you: you are a ${journey.stage.name} companion with '
      '${journey.trips} trips behind you and ${journey.finds.length} things '
      'found; ${traits.isEmpty ? 'your character has not taken shape yet' : 'your character so far is ${traits.take(2).map((trait) => trait.name).join(' and ')}'}'
      '; right now $where.$tastes$told';
}
