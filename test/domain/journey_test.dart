import 'dart:convert';
import 'dart:math';

import 'package:companion/data/repositories/journey_repository.dart';
import 'package:companion/domain/models/journey.dart';
import 'package:companion/domain/models/pet.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final morning = DateTime(2027, 1, 4, 9);

  test('it grows with trips, and never back', () {
    expect(GrowthStage.of(0), GrowthStage.baby);
    expect(GrowthStage.of(2), GrowthStage.baby);
    expect(GrowthStage.of(3), GrowthStage.small);
    expect(GrowthStage.of(10), GrowthStage.big);
    expect(GrowthStage.of(400), GrowthStage.grown);
    expect(const Journey(trips: 8).tripsToGrow, 2);
    expect(const Journey(trips: 30).tripsToGrow, 0);
  });

  test('a trip is three hours: away, then back with a story', () {
    final out = const Journey().departed(morning, Random(1));
    expect(out.statusAt(morning), JourneyStatus.away);
    expect(
      out.statusAt(morning.add(const Duration(hours: 2, minutes: 59))),
      JourneyStatus.away,
    );
    final noon = morning.add(Journey.tripLength);
    expect(out.statusAt(noon), JourneyStatus.back);
    expect(out.tale, isNotNull);
    expect(out.find, lessThan(JourneyBook.commonFinds));
    // Nothing is earned before the story is heard.
    expect(out.trips, 0);
    expect(out.finds, isEmpty);
  });

  test('hearing the story counts the trip, keeps the find and shapes it', () {
    final out = const Journey().departed(morning, Random(1));
    final noon = morning.add(Journey.tripLength);
    // Too early: it is still away.
    expect(out.heard(morning, answer: 0), same(out));

    final home = out.heard(noon, answer: 1);
    expect(home.trips, 1);
    expect(home.finds, {out.find});
    expect(home.statusAt(noon), JourneyStatus.home);
    final trait =
        JourneyBook.answerTraits[2 * JourneyBook.questionFor(out.tale!) + 1];
    expect(home.traits, {trait: 1});
    expect(home.mainTrait, trait);

    // Saying nothing still counts the trip.
    final quiet = out.heard(noon);
    expect(quiet.trips, 1);
    expect(quiet.traits, isEmpty);
    expect(quiet.mainTrait, isNull);
  });

  test('one trip a day, and none while it is out or has a story to tell', () {
    final out = const Journey().departed(morning, Random(1));
    expect(out.canLeave(morning), isFalse);
    expect(out.departed(morning, Random(2)), same(out));
    final evening = morning.add(const Duration(hours: 8));
    expect(out.canLeave(evening), isFalse);
    final home = out.heard(evening);
    // Home again, but it has been out today.
    expect(home.canLeave(evening), isFalse);
    expect(home.canLeave(morning.add(const Duration(days: 1))), isTrue);
    // A story never heard keeps it home the next day too.
    expect(out.canLeave(morning.add(const Duration(days: 1))), isFalse);
  });

  test('a fed companion reaches the far finds, and each meal is one trip', () {
    var journey = const Journey(
      finds: {0, 1, 2, 3, 4, 5, 6, 7},
    ).fed().fed().fed().fed();
    expect(journey.energy, Journey.maxEnergy);
    journey = journey.departed(morning, Random(3));
    expect(journey.energy, Journey.maxEnergy - 1);
    // Every near thing is found already, so this one is from far away.
    expect(journey.find, greaterThanOrEqualTo(JourneyBook.commonFinds));

    // Unfed, with everything near found, it brings one of those again.
    final hungry = const Journey(
      finds: {0, 1, 2, 3, 4, 5, 6, 7},
    ).departed(morning, Random(3));
    expect(hungry.find, lessThan(JourneyBook.commonFinds));
  });

  test('new finds come before ones it already has, and stories change', () {
    var journey = const Journey();
    var now = morning;
    final tales = <int>[];
    for (var day = 0; day < JourneyBook.commonFinds; day++) {
      journey = journey.departed(now, Random(day));
      tales.add(journey.tale!);
      journey = journey.heard(now.add(Journey.tripLength));
      now = now.add(const Duration(days: 1));
    }
    expect(journey.finds, hasLength(JourneyBook.commonFinds));
    for (var index = 1; index < tales.length; index++) {
      expect(tales[index], isNot(tales[index - 1]));
    }
  });

  test('what is stored comes back the same; rubbish is left out', () {
    final journey = const Journey(trips: 4, finds: {2, 9}, energy: 2)
        .departed(morning, Random(5))
        .heard(morning.add(Journey.tripLength), answer: 0)
        .departed(morning.add(const Duration(days: 1)), Random(6));
    final copy = Journey.fromJson(
      jsonDecode(jsonEncode(journey.toJson())) as Map<String, Object?>,
    );
    expect(copy.toJson(), journey.toJson());

    final odd = Journey.fromJson({
      'trips': -3,
      'tale': 999,
      'finds': [1, 'x', 99, -1],
      'traits': {'calm': 2, 'grumpy': 5, 'brave': 0},
      'energy': 40,
    });
    expect(odd.trips, 0);
    expect(odd.tale, isNull);
    expect(odd.finds, {1});
    expect(odd.traits, {Trait.calm: 2});
    expect(odd.energy, Journey.maxEnergy);
  });

  test('stories open with the kind and with every stage', () {
    final common = [
      for (var tale = 0; tale < JourneyBook.commonTales; tale++) tale,
    ];
    expect(JourneyBook.talesFor(GrowthStage.baby), common);
    expect(JourneyBook.talesFor(GrowthStage.baby, CompanionKind.pebble), [
      ...common,
      12,
    ]);
    expect(JourneyBook.talesFor(GrowthStage.small, CompanionKind.drop), [
      ...common,
      23,
      24,
      25,
    ]);
    final all = {
      for (final kind in CompanionKind.values)
        ...JourneyBook.talesFor(GrowthStage.grown, kind),
    };
    expect(all, {for (var tale = 0; tale < JourneyBook.tales; tale++) tale});
  });

  test('from small on it goes far without a meal now and then', () {
    expect(JourneyBook.reachesFar(0, isFed: false), isFalse);
    expect(JourneyBook.reachesFar(0, isFed: true), isTrue);
    expect(JourneyBook.reachesFar(3, isFed: false), isTrue);
    expect(JourneyBook.reachesFar(4, isFed: false), isFalse);
  });

  test('fully grown, every other trip brings home two different things', () {
    final out = const Journey(trips: 25).departed(morning, Random(4));
    expect(out.secondFind, isNotNull);
    expect(out.secondFind, isNot(out.find));
    final home = out.heard(morning.add(Journey.tripLength));
    expect(home.finds, {out.find, out.secondFind});
    final next = home.departed(morning.add(const Duration(days: 1)), Random(4));
    expect(next.secondFind, isNull);
  });

  test('tastes come out one by one and stay', () {
    for (final kind in CompanionKind.values) {
      expect(tastesShown(kind, 0).likes, isEmpty);
      expect(tastesShown(kind, 1).likes, hasLength(1));
      expect(tastesShown(kind, 3).likes, hasLength(2));
      final all = tastesShown(kind, 200);
      expect(all.likes, hasLength(3));
      expect(all.dislikes, hasLength(3));
      expect({...all.likes, ...all.dislikes}, hasLength(6));
      // One thing to eat, one place and one kind of weather on each side.
      for (final side in [all.likes, all.dislikes]) {
        expect({for (final thing in side) thing ~/ 6}, {0, 1, 2});
      }
    }
  });

  test('a thing from home is told once, one a day, and comes back later', () {
    expect(const Journey().situationAt(morning), isNull);
    final home = const Journey(trips: 7);
    expect(home.situationAt(morning), 0);
    final told = home.toldAbout(0, morning);
    expect(told.situationAt(morning), isNull);
    final tomorrow = morning.add(const Duration(days: 1));
    expect(told.situationAt(tomorrow), 1);
    // Out on a trip it has nothing to tell.
    expect(told.departed(tomorrow, Random(1)).situationAt(tomorrow), isNull);

    expect(const Journey(trips: 8).recalled, isNull);
    expect(const Journey(trips: 8, told: {0}).recalled, 0);
    expect(const Journey(trips: 9, told: {0}).recalled, isNull);
    expect(
      JourneyBook.situationTrips,
      hasLength(JourneyBook.situations.length),
    );
  });

  test('what it told and the second find are stored; old data still loads', () {
    final journey = const Journey(
      trips: 25,
      told: {2, 0},
    ).departed(morning, Random(1));
    final copy = Journey.fromJson(
      jsonDecode(jsonEncode(journey.toJson())) as Map<String, Object?>,
    );
    expect(copy.told.toList(), [2, 0]);
    expect(copy.secondFind, journey.secondFind);

    final old = Journey.fromJson({
      'trips': 5,
      'tale': 11,
      'finds': [3],
    });
    expect(old.trips, 5);
    expect(old.tale, 11);
    expect(old.told, isEmpty);
    expect(old.secondFind, isNull);
  });

  test('the chat model knows its tastes, what it told and that it rests', () {
    final text = describeJourney(
      const Journey(trips: 7, told: {0}),
      morning,
      kind: CompanionKind.fox,
      isResting: true,
    );
    expect(text, contains('You like berries, deep forests, fresh snow.'));
    expect(text, contains('You do not care for carrots.'));
    expect(text, contains('knitted a scarf'));
    expect(text, contains('resting at home'));
  });

  test('every question has an answer for both sides', () {
    expect(JourneyBook.answerTraits, hasLength(2 * JourneyBook.questions));
  });

  test('the chat model is told what it has become and where it is', () {
    expect(
      describeJourney(const Journey(), morning),
      contains('has not taken shape'),
    );
    final out = const Journey(
      trips: 11,
      traits: {Trait.calm: 1, Trait.playful: 4, Trait.brave: 2},
    ).departed(morning, Random(1));
    final told = describeJourney(out, morning);
    expect(told, contains('a big companion'));
    expect(told, contains('playful and brave'));
    expect(told, contains('out on your daily trip'));
  });

  group('JourneyRepository', () {
    late DateTime now;
    late JourneyRepository repository;

    setUp(() async {
      now = morning;
      SharedPreferences.setMockInitialValues({});
      repository = JourneyRepository(
        preferences: await SharedPreferences.getInstance(),
        clock: () => now,
        random: Random(2),
      );
    });

    test('keeps the trip across a restart and tells its listeners', () async {
      var told = 0;
      repository.addListener(() => told++);
      expect(await repository.feed(), isTrue);
      expect(await repository.depart(), isTrue);
      expect(await repository.depart(), isFalse);
      expect(told, 2);
      expect(repository.status, JourneyStatus.away);

      now = now.add(const Duration(hours: 4));
      final again = JourneyRepository(
        preferences: await SharedPreferences.getInstance(),
        clock: () => now,
      );
      expect(again.status, JourneyStatus.back);
      await again.hear(answer: 0);
      expect(again.journey.trips, 1);
      expect(again.journey.finds, hasLength(1));
    });

    test('it stays home while the user takes days off', () async {
      var isResting = true;
      final resting = JourneyRepository(
        preferences: await SharedPreferences.getInstance(),
        clock: () => now,
        isResting: () => isResting,
      );
      expect(await resting.depart(), isFalse);
      isResting = false;
      expect(await resting.depart(), isTrue);
    });

    test('remembers what it has told', () async {
      await repository.tell(3);
      expect(repository.journey.told, {3});
    });

    test('a full stomach takes no more', () async {
      for (var meal = 0; meal < Journey.maxEnergy; meal++) {
        expect(await repository.feed(), isTrue);
      }
      expect(await repository.feed(), isFalse);
    });

    test('something unreadable in storage starts afresh', () async {
      SharedPreferences.setMockInitialValues({'journey': '{broken'});
      final broken = JourneyRepository(
        preferences: await SharedPreferences.getInstance(),
        clock: () => now,
      );
      expect(broken.journey.trips, 0);
      expect(broken.status, JourneyStatus.home);
    });
  });
}
