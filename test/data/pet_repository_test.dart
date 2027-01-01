import 'package:companion/data/repositories/blocker_repository.dart';
import 'package:companion/data/repositories/garden_repository.dart';
import 'package:companion/data/repositories/pet_repository.dart';
import 'package:companion/data/repositories/sqlite_task_repository.dart';
import 'package:companion/data/repositories/wake_repository.dart';
import 'package:companion/data/services/database_service.dart';
import 'package:companion/domain/models/alarm_mission.dart';
import 'package:companion/domain/models/blocking.dart';
import 'package:companion/domain/models/journey.dart';
import 'package:companion/domain/models/pet.dart';
import 'package:companion/domain/models/task.dart';
import 'package:companion/domain/models/wake.dart';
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

  Mission mission(String id) => missions.firstWhere((m) => m.id == id);

  test('a new companion is a bare pebble with nothing earned', () async {
    final pet = await pets.load(now);

    expect(pet.look, const PetLook());
    expect(pet.home, isNull);
    expect(pet.treats, 0);
    expect(pet.finished, isEmpty);
    expect(pet.owns(Accessory.scarf), isFalse);
  });

  test('walking away once earns the scarf, a treat and the small goal of '
      'the day', () async {
    await blocker.resist(instagram);

    final pet = await pets.load(now);

    expect(pet.isDone(mission('walk1')), isTrue);
    expect(pet.owns(Accessory.scarf), isTrue);
    expect(pet.treats, 1 + DailyGoal.treats);
    expect(pet.unseen, 1);
    expect(pet.nextWalkMission, mission('walk5'));
  });

  test('every finished item is a treat, and feeding uses one up', () async {
    final task = await tasks.add(title: 'Read', kind: TaskKind.todo);
    await tasks.setDone(taskId: task.id, day: now, done: true);

    expect((await pets.load(now)).treats, 1);
    await pets.feed();

    final pet = await pets.load(now);
    expect(pet.fed, 1);
    expect(pet.treats, 0);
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
    expect((await pets.load(now)).stats.countsQuietDays, isFalse);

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
    expect(pet.ownsHome(HomeKind.tent), isTrue);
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

  test('what was earned stays after the streak that earned it ends', () async {
    final task = await tasks.add(title: 'Walk', kind: TaskKind.habit);
    for (var day = 0; day < 3; day++) {
      now = tuesday.add(Duration(days: day));
      await tasks.setDone(taskId: task.id, day: now, done: true);
    }
    expect((await pets.load(now)).isDone(mission('streak3')), isTrue);

    now = tuesday.add(const Duration(days: 30));
    final pet = await pets.load(now);
    expect(pet.stats.streak, 0);
    expect(pet.isDone(mission('streak3')), isTrue);
  });

  test('the look and the home are remembered', () async {
    await pets.setKind(CompanionKind.cat);
    await pets.setAccessory(Accessory.scarf);
    await pets.setHome(HomeKind.cabin);

    final pet = await pets.load(now);
    expect(
      pet.look,
      const PetLook(kind: CompanionKind.cat, accessory: Accessory.scarf),
    );
    expect(pet.home, HomeKind.cabin);

    await pets.setAccessory(null);
    expect(pets.look.accessory, isNull);
  });

  test('the first home earned stands on the land by itself, unless the user '
      'took it away', () async {
    blockerService
      ..enabled = true
      ..blocked = {instagram};
    expect((await pets.load(now)).home, isNull);

    now = tuesday.add(const Duration(days: 1));
    expect((await pets.load(now)).home, HomeKind.tent);

    await pets.setHome(null);
    now = tuesday.add(const Duration(days: 4));
    final pet = await pets.load(now);
    expect(pet.ownsHome(HomeKind.mushroom), isTrue);
    expect(pet.home, isNull);
  });

  test('a weekly goal gives its treats once and returns next week', () async {
    // So many walks in one day also reach two goals of that day: walking
    // away, and the plant in flower.
    final each = WeeklyGoal.walkAways.treats + 2 * DailyGoal.treats;
    // Walking away again within minutes is one decision, so space them.
    Future<void> walks() async {
      for (var walk = 0; walk < WeeklyGoal.walkAways.target; walk++) {
        await blocker.resist(instagram);
        now = now.add(const Duration(hours: 1));
      }
    }

    await walks();
    final pet = await pets.load(now);
    expect(pet.weekProgress(WeeklyGoal.walkAways), WeeklyGoal.walkAways.target);
    expect(pet.bonusTreats, each);
    // Loading again gives nothing more.
    expect((await pets.load(now)).treats, pet.treats);

    // Monday: the week starts again, what was earned stays.
    now = DateTime(2026, 3, 16, 9);
    final monday = await pets.load(now);
    expect(monday.weekProgress(WeeklyGoal.walkAways), 0);
    expect(monday.bonusTreats, each);

    await walks();
    expect((await pets.load(now)).bonusTreats, 2 * each);
  });

  test('a weekly goal reached is new until the user has been shown', () async {
    for (var walk = 0; walk < WeeklyGoal.walkAways.target; walk++) {
      await blocker.resist('app');
      now = now.add(const Duration(hours: 1));
    }

    expect((await pets.load(now)).newWeekly, [WeeklyGoal.walkAways]);
    // Still new on the next look: nobody has been told yet.
    final pet = await pets.load(now);
    expect(pet.newWeekly, [WeeklyGoal.walkAways]);

    await pets.markSeen(pet.finished);

    expect((await pets.load(now)).newWeekly, isEmpty);
  });

  test('the stage last seen is remembered', () async {
    expect(pets.seenStage, isNull);
    await pets.setSeenStage(GrowthStage.small);
    expect(pets.seenStage, GrowthStage.small);
  });

  test('a small goal gives one treat a day, even when looked at later, and '
      'never twice', () async {
    final task = await tasks.add(title: 'Read', kind: TaskKind.habit);
    final others = [
      for (final title in ['Walk', 'Water'])
        await tasks.add(title: title, kind: TaskKind.habit),
    ];
    Future<void> doAll() async {
      for (final item in [task, ...others]) {
        await tasks.setDone(taskId: item.id, day: now, done: true);
      }
    }

    await doAll();
    final pet = await pets.load(now);
    expect(pet.todayProgress(DailyGoal.items), DailyGoal.items.target);
    expect(pet.todayProgress(DailyGoal.walkAways), 0);
    expect(pet.bonusTreats, DailyGoal.treats);

    // Taken back and done again on the same day: still one treat.
    await tasks.setDone(taskId: task.id, day: now, done: false);
    await pets.load(now);
    await tasks.setDone(taskId: task.id, day: now, done: true);
    expect((await pets.load(now)).bonusTreats, DailyGoal.treats);

    // Done the next day, but not looked at before the day after.
    now = tuesday.add(const Duration(days: 1));
    await doAll();
    now = tuesday.add(const Duration(days: 2));
    final later = await pets.load(now);
    expect(later.todayProgress(DailyGoal.items), 0);
    expect(later.bonusTreats, 2 * DailyGoal.treats);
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
    final pet = await pets.load(now);
    expect(pet.todayProgress(DailyGoal.bloom), 1);
    expect(pet.weekProgress(WeeklyGoal.blooms), 1);

    now = tuesday.add(const Duration(days: 1));
    final yesterday = (await pets.load(now)).yesterday;
    expect(yesterday.bloomed, isTrue);
    expect(yesterday.isEmpty, isFalse);
  });

  test('mornings up on time earn the beanie', () async {
    final wakes = WakeRepository(databaseService: databaseService);
    Future<void> wake(int day, {int seconds = 40, bool isEmergency = false}) =>
        wakes.add(
          Wake(
            taskId: 1,
            title: 'Get up',
            rangAt: DateTime(2026, 3, day, 6, 30),
            seconds: seconds,
            mission: AlarmMission.match,
            isEmergency: isEmergency,
          ),
        );

    await wake(1);
    await wake(1);
    await wake(2, seconds: Wake.onTimeSeconds + 1);
    await wake(3, isEmergency: true);
    expect((await pets.load(now)).stats.wakeUps, 1);

    for (var day = 4; day < 8; day++) {
      await wake(day);
    }
    final pet = await pets.load(now);
    expect(pet.stats.wakeUps, 5);
    expect(pet.owns(Accessory.beanie), isTrue);
  });

  test('every outfit and every home is earned by a mission', () {
    const pet = Pet(look: PetLook());
    for (final accessory in Accessory.values) {
      expect(pet.missionFor(accessory: accessory), isNotNull);
    }
    for (final home in HomeKind.values) {
      expect(pet.missionFor(home: home), isNotNull);
    }
    expect({for (final m in missions) m.id}, hasLength(missions.length));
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
