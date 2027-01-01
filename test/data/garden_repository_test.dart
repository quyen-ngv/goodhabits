import 'package:companion/data/repositories/blocker_repository.dart';
import 'package:companion/data/repositories/garden_repository.dart';
import 'package:companion/data/repositories/sqlite_task_repository.dart';
import 'package:companion/data/services/database_service.dart';
import 'package:companion/domain/models/plant.dart';
import 'package:companion/domain/models/task.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../fakes/fake_services.dart';

void main() {
  const instagram = 'com.instagram.android';
  final tuesday = DateTime(2026, 3, 10, 9);
  late DateTime now;
  late DatabaseService databaseService;
  late SqliteTaskRepository tasks;
  late BlockerRepository blocker;
  late SqliteGardenRepository garden;

  setUpAll(sqfliteFfiInit);

  setUp(() {
    now = tuesday;
    databaseService = DatabaseService(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
    tasks = SqliteTaskRepository(
      databaseService: databaseService,
      reminderService: FakeReminderService(),
      clock: () => now,
    );
    blocker = BlockerRepository(
      blockerService: FakeBlockerService(),
      databaseService: databaseService,
      clock: () => now,
    );
    garden = SqliteGardenRepository(databaseService: databaseService);
  });

  tearDown(() => databaseService.close());

  test('an untouched garden is bare soil for every day asked for', () async {
    final plants = (await garden.load(tuesday)).recent(gardenDays);

    expect(plants, hasLength(gardenDays));
    expect(plants.every((plant) => plant.steps == 0), isTrue);
    expect(plants.last.day, DateTime(2026, 3, 10));
    expect(plants.first.day, DateTime(2026, 2, 11));
  });

  test('a day grows by finished items and skipped scrolls together', () async {
    final read = await tasks.add(title: 'Read', kind: TaskKind.habit);
    final walk = await tasks.add(title: 'Walk', kind: TaskKind.habit);
    await tasks.setDone(taskId: read.id, day: tuesday, done: true);
    await tasks.setDone(taskId: walk.id, day: tuesday, done: true);
    await blocker.resist(instagram);

    final today = (await garden.load(tuesday)).todayPlant;

    expect(today.steps, 3);
    expect(today.stepsLeft, 1);
    expect(today.isBloomed, isFalse);
  });

  test('opening the app anyway neither grows nor shrinks the plant', () async {
    await blocker.resist(instagram);
    await blocker.continueTo(instagram);

    expect((await garden.load(tuesday)).todayPlant.steps, 1);
  });

  test(
    'each day keeps its own plant, and a full one joins the collection',
    () async {
      final read = await tasks.add(title: 'Read', kind: TaskKind.habit);
      final monday = DateTime(2026, 3, 9, 9);
      await tasks.setDone(taskId: read.id, day: monday, done: true);
      now = monday;
      for (var i = 0; i < 3; i++) {
        await blocker.leave(instagram);
        // Skips close together count once, so these are spread out.
        now = now.add(const Duration(minutes: 20));
      }

      final grown = await garden.load(tuesday);

      expect(grown.recent(3).map((plant) => plant.steps), [0, 4, 0]);
      expect(grown.collection, {flowerFor(monday): 1});
      expect(grown.streak, 1, reason: 'yesterday still counts until midnight');
      expect(grown.isTodayNew, isFalse);
    },
  );

  test('removing an item does not take its growth back', () async {
    final read = await tasks.add(title: 'Read', kind: TaskKind.habit);
    await tasks.setDone(taskId: read.id, day: tuesday, done: true);

    await tasks.delete(read.id);

    expect(await tasks.itemsFor(tuesday), isEmpty);
    expect((await garden.load(tuesday)).todayPlant.steps, 1);
  });

  test('a streak ends after two days in a row without growth', () async {
    final read = await tasks.add(title: 'Read', kind: TaskKind.habit);
    for (final day in [10, 9, 6, 5]) {
      await tasks.setDone(
        taskId: read.id,
        day: DateTime(2026, 3, day),
        done: true,
      );
    }

    expect((await garden.load(tuesday)).streak, 2);
  });

  test('a streak forgives a single missed day', () async {
    final read = await tasks.add(title: 'Read', kind: TaskKind.habit);
    for (final day in [10, 9, 8, 6]) {
      await tasks.setDone(
        taskId: read.id,
        day: DateTime(2026, 3, day),
        done: true,
      );
    }

    expect(
      (await garden.load(tuesday)).streak,
      4,
      reason: 'one missed day in between is forgiven',
    );
  });

  test('every flower turns up within a year, the rare one least', () {
    final seen = <FlowerKind, int>{};
    for (var offset = 0; offset < 365; offset++) {
      final kind = flowerFor(DateTime(2026, 1, 1 + offset));
      seen[kind] = (seen[kind] ?? 0) + 1;
    }

    expect(seen.keys, containsAll(FlowerKind.values));
    expect(seen[FlowerKind.moonflower], lessThan(seen[FlowerKind.daisy]!));
    expect(flowerFor(tuesday), flowerFor(DateTime(2026, 3, 10, 23, 59)));
  });
}
