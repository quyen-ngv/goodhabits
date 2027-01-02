import 'package:companion/data/repositories/blocker_repository.dart';
import 'package:companion/data/repositories/cutback_repository.dart';
import 'package:companion/data/repositories/garden_repository.dart';
import 'package:companion/data/repositories/pet_repository.dart';
import 'package:companion/data/repositories/sqlite_task_repository.dart';
import 'package:companion/data/services/database_service.dart';
import 'package:companion/domain/models/blocking.dart';
import 'package:companion/domain/models/day.dart';
import 'package:companion/domain/models/pet.dart';
import 'package:companion/domain/models/task.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../fakes/fake_services.dart';

void main() {
  const instagram = 'com.instagram.android';
  final tuesday = DateTime(2026, 3, 10, 9);
  late DateTime now;
  late DatabaseService databaseService;
  late SqliteTaskRepository tasks;
  late FakeBlockerService blockerService;
  late BlockerRepository blocker;
  late PetRepository pets;

  setUpAll(sqfliteFfiInit);

  setUp(() async {
    now = tuesday;
    SharedPreferences.setMockInitialValues({});
    databaseService = DatabaseService(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
    tasks = SqliteTaskRepository(
      databaseService: databaseService,
      reminderService: FakeReminderService(),
      clock: () => now,
    );
    blockerService = FakeBlockerService();
    blocker = BlockerRepository(
      blockerService: blockerService,
      databaseService: databaseService,
      clock: () => now,
    );
    pets = PetRepository(
      preferences: await SharedPreferences.getInstance(),
      databaseService: databaseService,
      gardenRepository: SqliteGardenRepository(
        databaseService: databaseService,
      ),
      blockerRepository: blocker,
    );
  });

  tearDown(() => databaseService.close());

  Gift gift(String id) => gifts.firstWhere((gift) => gift.id == id);

  /// Finishes [count] things on the day it is [now].
  Future<void> finish(int count) async {
    for (var i = 0; i < count; i++) {
      final task = await tasks.add(title: 'Read', kind: TaskKind.todo);
      await tasks.setDone(taskId: task.id, day: now, done: true);
    }
  }

  test('a new companion is a bare pebble with nothing earned', () async {
    final pet = await pets.load(now);

    expect(pet.look, const PetLook(stage: GrowthStage.baby));
    expect(pet.home, isNull);
    expect(pet.treats, 0);
    expect(pet.finished, isEmpty);
    expect(pet.owns(Accessory.scarf), isFalse);
  });

  test('the first mission is one thing done, and gives the scarf', () async {
    final before = await pets.load(now);
    expect(before.mission, isA<ItemsMission>().having((m) => m.target, 't', 1));
    expect(before.nextGift, gift('walk1'));

    await finish(1);
    final pet = await pets.load(now);

    expect(pet.mission.isDone, isTrue);
    expect(pet.missionsDone, 1);
    expect(pet.owns(Accessory.scarf), isTrue);
    expect(pet.treats, 1 + DailyMission.treats);
    expect(pet.unseen, 1);
    expect(pet.nextGift, gift('quiet1'));
  });

  test('a day counts once, also when looked at later', () async {
    await pets.load(now);
    await finish(2);
    await pets.load(now);
    await finish(1);
    expect((await pets.load(now)).bonusTreats, DailyMission.treats);

    // Done the next day, but not looked at before the day after.
    now = tuesday.add(const Duration(days: 1));
    await finish(1);
    now = tuesday.add(const Duration(days: 2));
    final pet = await pets.load(now);
    expect(pet.missionsDone, 2);
    expect(pet.bonusTreats, 2 * DailyMission.treats);
    expect(pet.mission.isDone, isFalse);
  });

  test('the mission gets harder with the missions done', () async {
    int target(int daysDone) => ItemsMission.after(daysDone, done: 0).target;
    expect([target(0), target(6), target(7), target(21)], [1, 1, 2, 3]);

    for (var day = 0; day < 7; day++) {
      now = tuesday.add(Duration(days: day));
      await finish(1);
      final pet = await pets.load(now);
      // The seventh makes the next one harder, not itself.
      expect(pet.mission.isDone, isTrue);
      expect(pet.missionsDone, day + 1);
    }
    now = tuesday.add(const Duration(days: 7));
    await finish(1);
    expect((await pets.load(now)).mission.isDone, isFalse);
  });

  test('with a plan the mission is to stay within the goal, told the day '
      'after', () async {
    blockerService.blocked = {instagram};
    blockerService.usageOf = (from, to) => {instagram: 60 * 60};
    final preferences = await SharedPreferences.getInstance();
    final cutback = CutbackRepository(
      preferences: preferences,
      blockerRepository: blocker,
      clock: () => now,
    );
    addTearDown(cutback.dispose);
    pets = PetRepository(
      preferences: preferences,
      databaseService: databaseService,
      gardenRepository: SqliteGardenRepository(
        databaseService: databaseService,
      ),
      blockerRepository: blocker,
      cutbackRepository: cutback,
    );
    await cutback.start(usual: 120, target: 60, isGuess: false);

    // Things done are no second mission.
    await finish(3);
    final today = await pets.load(now);
    expect(today.mission, isA<WithinMission>());
    expect(today.missionsDone, 0);

    now = tuesday.add(const Duration(days: 1));
    final next = await pets.load(now);
    expect(next.missionsDone, 1);
    expect(next.newMission, isA<WithinMission>());

    // Past the goal: no mission done, and nothing lost.
    blockerService.usageOf = (from, to) => {instagram: 200 * 60};
    now = tuesday.add(const Duration(days: 2));
    expect((await pets.load(now)).missionsDone, 1);
  });

  test('what was earned before there was one mission a day is kept', () async {
    SharedPreferences.setMockInitialValues({
      'pet_finished': ['walk1', 'done10', 'streak14'],
      'pet_bonus_treats': 7,
    });
    pets = PetRepository(
      preferences: await SharedPreferences.getInstance(),
      databaseService: databaseService,
      gardenRepository: SqliteGardenRepository(
        databaseService: databaseService,
      ),
      blockerRepository: blocker,
    );
    // A day long ago whose plant flowered, and a good day this week.
    now = tuesday.subtract(const Duration(days: 30));
    await finish(4);
    now = tuesday.subtract(const Duration(days: 2));
    await finish(1);
    now = tuesday;

    final pet = await pets.load(now);
    expect(pet.ownsHome(HomeKind.treehouse), isTrue);
    expect(pet.missionsDone, 2);
    expect(pet.bonusTreats, 7);
    expect(pet.nextGift, gift('quiet1'));
    expect((await pets.load(now)).missionsDone, 2);
  });

  test('every finished item is a treat, and feeding uses one up', () async {
    final task = await tasks.add(title: 'Read', kind: TaskKind.todo);
    await tasks.setDone(taskId: task.id, day: now, done: true);

    expect((await pets.load(now)).treats, 1 + DailyMission.treats);
    await pets.feed();

    final pet = await pets.load(now);
    expect(pet.fed, 1);
    expect(pet.treats, DailyMission.treats);
  });

  test('yesterday is remembered: what was done, skipped and opened', () async {
    expect((await pets.load(now)).yesterday.isEmpty, isTrue);

    final task = await tasks.add(title: 'Read', kind: TaskKind.todo);
    await tasks.setDone(taskId: task.id, day: now, done: true);
    await blocker.resist(instagram);
    now = now.add(const Duration(minutes: 20));
    await blocker.resist(instagram);
    await blocker.continueTo(instagram);
    now = tuesday.add(const Duration(days: 1));

    final recap = (await pets.load(now)).yesterday;
    expect(recap.done, 1);
    expect(recap.walkedAway, 2);
    expect(recap.opened, 1);
    expect(recap.bloomed, isFalse);
    expect(recap.wasQuiet, isFalse);
  });

  test('each time the app was opened today makes the wait longer', () {
    for (final level in Strictness.values) {
      for (var opened = 1; opened < level.waits.length; opened++) {
        expect(
          level.waitAfter(opened),
          greaterThan(level.waitAfter(opened - 1)),
        );
      }
      expect(level.waitAfter(50), level.waits.last);
      // Longer than five minutes nobody waits; they leave the app instead.
      expect(level.waits.last, lessThanOrEqualTo(300));
    }
  });

  test('quiet days only count once apps are chosen to pause', () async {
    now = tuesday.add(const Duration(days: 2));
    expect((await pets.load(now)).stats.quietDays, 0);

    blockerService
      ..enabled = true
      ..blocked = {instagram};
    // Counting starts on the day the companion is first seen ready.
    expect((await pets.load(now)).stats.quietDays, 0);

    // Day 1 after: opened anyway. Day 2 after: nothing opened.
    now = now.add(const Duration(days: 1));
    await blocker.continueTo(instagram);
    now = now.add(const Duration(days: 2));

    final pet = await pets.load(now);
    // The start day itself was quiet, the next was not, the one after was.
    expect(pet.stats.quietDays, 2);
  });

  test('a day with blocking switched off is not a quiet day', () async {
    blockerService
      ..enabled = true
      ..blocked = {instagram};
    now = tuesday.add(const Duration(hours: 12));
    await pets.load(now);
    await blocker.startBreak(const Duration(hours: 1));
    now = now.add(const Duration(days: 1));
    // Taken back at once: a slip of the finger.
    await blocker.startBreak(const Duration(hours: 1));
    now = now.add(const Duration(seconds: 5));
    await blocker.endBreak();
    now = now.add(const Duration(days: 1));

    expect((await pets.load(now)).stats.quietDays, 1);
  });

  test('the look and the home are remembered', () async {
    await pets.setKind(CompanionKind.cat);
    await pets.setAccessory(Accessory.scarf);
    await pets.setHome(HomeKind.cabin);

    final pet = await pets.load(now);
    expect(
      pet.look,
      const PetLook(
        kind: CompanionKind.cat,
        accessory: Accessory.scarf,
        stage: GrowthStage.baby,
      ),
    );
    expect(pet.home, HomeKind.cabin);

    await pets.setAccessory(null);
    expect(pets.look.accessory, isNull);
  });

  test('the first home earned stands on the land by itself, unless the user '
      'took it away', () async {
    Future<Pet> days(int from, int to) async {
      for (var day = from; day < to; day++) {
        now = tuesday.add(Duration(days: day));
        await finish(2);
        await pets.load(now);
      }
      return pets.load(now);
    }

    expect((await days(0, 2)).home, isNull);
    expect((await days(2, 3)).home, HomeKind.tent);

    await pets.setHome(null);
    final pet = await days(3, 14);
    expect(pet.ownsHome(HomeKind.mushroom), isTrue);
    expect(pet.home, isNull);
  });

  test('a mission done is new until the user has been shown', () async {
    await pets.load(now);
    await finish(1);
    expect((await pets.load(now)).newMission, isNotNull);
    final pet = await pets.load(now);
    expect(pet.newMission, isNotNull);

    await pets.markSeen(pet.finished);
    expect((await pets.load(now)).newMission, isNull);
  });

  test('the companion grows with the missions done', () async {
    expect(pets.look.stage, GrowthStage.baby);
    final preferences = await SharedPreferences.getInstance();
    await preferences.setInt('pet_missions_before', 2);
    expect(pets.look.stage, GrowthStage.baby);

    await pets.load(now);
    await finish(5);
    expect((await pets.load(now)).look.stage, GrowthStage.small);
    expect(GrowthStage.of(10), GrowthStage.big);
    expect(GrowthStage.of(400), GrowthStage.grown);
  });

  test('the stage last seen is remembered', () async {
    expect(pets.seenStage, isNull);
    await pets.setSeenStage(GrowthStage.small);
    expect(pets.seenStage, GrowthStage.small);
  });

  test('a plant grown by focus sessions counts as in flower', () async {
    final db = await databaseService.database;
    for (var session = 0; session < 4; session++) {
      await db.insert('focus_sessions', {
        'minutes': 25,
        'day': '2026-03-10',
        'created_at': now.millisecondsSinceEpoch,
      });
    }
    now = tuesday.add(const Duration(days: 1));
    final yesterday = (await pets.load(now)).yesterday;
    expect(yesterday.bloomed, isTrue);
    expect(yesterday.isEmpty, isFalse);
  });

  test('every outfit and every home is a gift, in order', () {
    const pet = Pet(look: PetLook());
    for (final accessory in Accessory.values) {
      expect(pet.giftFor(accessory: accessory), isNotNull);
    }
    for (final home in HomeKind.values) {
      expect(pet.giftFor(home: home), isNotNull);
    }
    expect({for (final gift in gifts) gift.id}, hasLength(gifts.length));
    final after = [for (final gift in gifts) gift.missions];
    expect(after, [...after.toSet()]..sort());
  });

  test('the decorations can be switched off', () async {
    expect(pets.showsSeasons, isTrue);
    await pets.setShowsSeasons(false);
    expect(pets.showsSeasons, isFalse);
  });

  test('a week starts on Monday', () {
    expect(weekStart(DateTime(2026, 3, 15, 23)), DateTime(2026, 3, 9));
    expect(weekStart(DateTime(2026, 3, 16)), DateTime(2026, 3, 16));
  });
}
