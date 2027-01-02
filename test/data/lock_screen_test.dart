import 'dart:ui' show PictureRecorder;

import 'package:companion/data/repositories/blocker_repository.dart';
import 'package:companion/data/repositories/lock_screen_repository.dart';
import 'package:companion/data/repositories/pet_repository.dart';
import 'package:companion/data/services/database_service.dart';
import 'package:companion/data/services/lock_screen_service.dart';
import 'package:companion/domain/models/blocking.dart';
import 'package:companion/domain/models/event.dart';
import 'package:companion/domain/models/lock_screen.dart';
import 'package:companion/domain/models/pet.dart';
import 'package:companion/domain/models/task.dart';
import 'package:companion/l10n/app_localizations.dart';
import 'package:companion/ui/core/widgets/day_scene.dart';
import 'package:companion/ui/core/widgets/lock_picture.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../fakes/fake_services.dart';
import '../fakes/in_memory_task_repository.dart';

class _Lock implements LockScreenService {
  final saved = <LockPictures>[];
  int cleared = 0;
  bool allows = true;

  @override
  Future<bool> canSet() async => allows;

  @override
  Future<bool> save(LockPictures pictures) async {
    if (allows) saved.add(pictures);
    return allows;
  }

  @override
  Future<void> clear() async => cleared++;
}

class _Painter implements LockPainter {
  final scenes = <SceneKind>[];
  final written = <LockContent>[];

  @override
  ({int width, int height}) get size => (width: 100, height: 200);

  @override
  Future<Map<String, Uint8List>> backs(SceneKind kind, {String? only}) async {
    scenes.add(kind);
    return {only ?? 'day': Uint8List(1)};
  }

  @override
  Future<Map<String, Uint8List>> companions(
    PetLook look, {
    String? only,
  }) async => {only ?? 'day': Uint8List(1)};

  @override
  Future<Uint8List> words(LockContent content) async {
    written.add(content);
    return Uint8List(1);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    sqfliteFfiInit();
    // The app does this when its first screen is built.
    await initializeDateFormatting();
  });

  late DatabaseService databaseService;
  late InMemoryTaskRepository tasks;
  late InMemoryEventRepository events;
  late FakeBlockerService blockerService;
  late BlockerRepository blocker;
  late _Lock service;
  late _Painter painter;
  late LockScreenRepository lock;
  late SceneKind scene;
  // A Saturday; its week runs from Monday 23 to Sunday 29.
  final now = DateTime(2026, 11, 28, 9, 41);
  final today = DateTime(2026, 11, 28);

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    databaseService = DatabaseService(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
    tasks = InMemoryTaskRepository();
    events = InMemoryEventRepository();
    blockerService = FakeBlockerService(
      enabled: true,
      installed: [
        for (final name in ['TikTok', 'Instagram', 'a', 'b', 'c', 'd', 'e'])
          BlockTarget(package: name, label: name),
      ],
    );
    blocker = BlockerRepository(
      blockerService: blockerService,
      databaseService: databaseService,
      clock: () => now,
    );
    service = _Lock();
    painter = _Painter();
    scene = SceneKind.fuji;
    lock = LockScreenRepository(
      service: service,
      preferences: preferences,
      taskRepository: tasks,
      eventRepository: events,
      blockerRepository: blocker,
      petRepository: PetRepository(
        preferences: preferences,
        databaseService: databaseService,
        gardenRepository: FakeGardenRepository(tasks: tasks),
        blockerRepository: blocker,
      ),
      painter: painter,
      scene: () => scene,
      clockText: (minutes) => '${minutes ~/ 60}:${minutes % 60}',
      language: () => 'en',
      clock: () => now,
    );
  });

  tearDown(() => databaseService.close());

  test('the list has what is open, with its time, and says how many more '
      'there are', () async {
    final done = await tasks.add(title: 'Done', kind: TaskKind.todo);
    await tasks.setDone(taskId: done.id, day: now, done: true);
    for (final (title, minutes) in [
      ('Late', 1260),
      ('Early', 600),
      ('Some time', null),
      ('Noon', 720),
      ('Another', null),
    ]) {
      await tasks.add(
        title: title,
        kind: TaskKind.todo,
        reminderMinutes: minutes,
      );
    }

    final content = await lock.contentFor(today);

    expect(
      [for (final todo in content.todos) (todo.title, todo.time)],
      [
        ('Early', '10:0'),
        ('Noon', '12:0'),
        ('Late', '21:0'),
        ('Some time', null),
      ],
    );
    expect(content.more, 1);
  });

  test('the week runs from Monday to Sunday and has habits, to-dos for a day '
      'and events', () async {
    await tasks.add(
      title: 'Workout',
      kind: TaskKind.habit,
      reminderMinutes: 1080,
    );
    await tasks.add(
      title: 'Movie',
      kind: TaskKind.todo,
      reminderMinutes: 1260,
      dueDate: DateTime(2026, 11, 29),
    );
    await tasks.add(title: 'Any day', kind: TaskKind.todo);
    await events.add(
      const LifeEvent(
        title: 'Birthday',
        calendar: EventCalendar.solar,
        day: 24,
        month: 11,
        repeatsYearly: true,
      ),
    );

    final week = (await lock.contentFor(today)).week;

    expect([for (final day in week) day.day.day], [23, 24, 25, 26, 27, 28, 29]);
    expect([for (final chip in week[0].chips) chip.title], ['Workout']);
    expect(
      [for (final chip in week[1].chips) chip.title],
      ['Workout', 'Birthday'],
    );
    expect(
      [for (final chip in week[6].chips) (chip.title, chip.isHabit)],
      [('Workout', true), ('Movie', false)],
    );
  });

  test('what happens once is not pushed out by the habits', () async {
    for (var hour = 6; hour < 12; hour++) {
      await tasks.add(
        title: 'Habit $hour',
        kind: TaskKind.habit,
        reminderMinutes: hour * 60,
      );
    }
    await tasks.add(
      title: 'Dentist',
      kind: TaskKind.todo,
      reminderMinutes: 900,
      dueDate: today,
    );
    final chips = (await lock.contentFor(today)).week[5].chips;
    expect(
      [for (final chip in chips) chip.title],
      ['Habit 6', 'Habit 7', 'Habit 8', 'Dentist'],
    );
  });

  group('the blocked apps', () {
    test('are listed by name', () async {
      await blocker.setBlockedPackages({'TikTok', 'Instagram'});
      final content = await lock.contentFor(today);
      expect(
        [for (final app in content.apps) app.name],
        ['Instagram', 'TikTok'],
      );
      expect(content.hiddenApps, 0);
    });

    test('leave their last place for the rest when they are many', () async {
      await blocker.setBlockedPackages({
        'TikTok',
        'Instagram',
        'a',
        'b',
        'c',
        'd',
        'e',
      });
      final content = await lock.contentFor(today);
      expect(content.apps, hasLength(LockContent.maxApps - 1));
      expect(content.hiddenApps, 2);
    });

    test('are not there while nothing is kept shut', () async {
      await blocker.setBlockedPackages({'TikTok'});
      await blocker.setSuspended(true);
      expect((await lock.contentFor(today)).apps, isEmpty);
      await blocker.setSuspended(false);
      blockerService.enabled = false;
      expect((await lock.contentFor(today)).apps, isEmpty);
    });
  });

  test('nothing is drawn until it is switched on', () async {
    await lock.publish();
    expect(lock.isOn, isFalse);
    expect(service.saved, isEmpty);
  });

  test('switched on, it has words for today and the days after', () async {
    expect(await lock.setOn(true), isTrue);
    expect(service.saved.single.days.keys, [
      '2026-11-28',
      '2026-11-29',
      '2026-11-30',
      '2026-12-01',
    ]);
    expect(service.saved.single.backs, isNotEmpty);
  });

  test('only what changed is drawn again', () async {
    await lock.setOn(true);
    await lock.publish();
    expect(service.saved, hasLength(1));

    await tasks.add(title: 'New', kind: TaskKind.todo);
    await lock.publish();
    expect(service.saved, hasLength(2));
    expect(service.saved.last.backs, isEmpty);
    expect(painter.scenes, [SceneKind.fuji]);

    scene = SceneKind.hanok;
    await lock.publish();
    expect(service.saved.last.backs, isNotEmpty);
    expect(painter.scenes.last, SceneKind.hanok);
  });

  test('a phone that does not let it is left off', () async {
    service.allows = false;
    expect(await lock.setOn(true), isFalse);
    expect(lock.isOn, isFalse);
  });

  test('switched off it is taken away, and on again drawn in full', () async {
    await lock.setOn(true);
    await lock.setOn(false);
    expect(service.cleared, 1);
    expect(lock.isOn, isFalse);
    await lock.setOn(true);
    expect(service.saved.last.backs, isNotEmpty);
  });

  test('the words are drawn in every language, on any shape of screen', () {
    for (final locale in AppLocalizations.supportedLocales) {
      final content = LockContent(
        day: today,
        todos: const [LockChip(title: 'Call grandma', time: '9:00 PM')],
        more: 3,
        week: [
          for (var day = 23; day <= 29; day++)
            LockDay(
              day: DateTime(2026, 11, day),
              chips: const [
                LockChip(title: 'Workout', time: '6:00 PM', isHabit: true),
                LockChip(title: 'Birthday'),
              ],
            ),
        ],
        apps: const [
          LockApp(name: 'Instagram'),
          LockApp(name: ''),
        ],
        hiddenApps: 2,
      );
      for (final size in const [Size(1080, 2400), Size(1600, 1800)]) {
        final recorder = PictureRecorder();
        paintLockWords(
          Canvas(recorder),
          size,
          content,
          l10n: lookupAppLocalizations(locale),
        );
        recorder.endRecording().dispose();
      }
    }
  });

  test('the scenery fills a tall screen', () async {
    final png = await renderLockBack(
      DayPhase.night,
      SceneKind.hills,
      width: 90,
      height: 195,
    );
    expect(png.sublist(0, 4), [0x89, 0x50, 0x4E, 0x47]);
  });
}
