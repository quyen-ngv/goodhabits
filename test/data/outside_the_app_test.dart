import 'package:companion/data/repositories/blocker_repository.dart';
import 'package:companion/data/repositories/pet_repository.dart';
import 'package:companion/data/repositories/shield_content_publisher.dart';
import 'package:companion/data/repositories/surface_publisher.dart';
import 'package:companion/data/services/database_service.dart';
import 'package:companion/data/services/reminder_service.dart';
import 'package:companion/data/services/surface_service.dart';
import 'package:companion/domain/models/blocking.dart';
import 'package:companion/domain/models/schedule.dart';
import 'package:companion/domain/models/task.dart';
import 'package:companion/l10n/app_localizations.dart';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../fakes/fake_services.dart';
import '../fakes/in_memory_task_repository.dart';

class _Surfaces extends NoSurfaceService {
  WidgetContent? content;

  @override
  Future<void> updateWidget(WidgetContent content) async =>
      this.content = content;
}

class _SystemShield extends FakeBlockerService {
  ShieldContent? content;

  @override
  bool get usesSystemShield => true;

  @override
  Future<void> syncShieldContent(ShieldContent content) async =>
      this.content = content;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(sqfliteFfiInit);

  group('how hard the system pause screen holds', () {
    test('the wait grows with each opening and starts where the '
        'strictness says', () {
      final gentle = ShieldRules.of(
        strictness: Strictness.gentle,
        openedToday: 0,
      );
      expect(gentle.waits, Strictness.gentle.waits);
      expect(gentle.nextWait, 10);
      expect(gentle.isAtLimit, isFalse);

      final strict = ShieldRules.of(
        strictness: Strictness.strict,
        openedToday: 1,
      );
      expect(strict.waits.first, 30);
      expect(strict.nextWait, 60);
      // The ladder ends on its last step and stays there.
      expect(strict.waits.last, 300);
    });

    test('a used-up day is at its limit; gentle has none', () {
      expect(
        ShieldRules.of(
          strictness: Strictness.locked,
          openedToday: Strictness.locked.opens,
        ).isAtLimit,
        isTrue,
      );
      expect(
        ShieldRules.of(
          strictness: Strictness.gentle,
          openedToday: 99,
        ).isAtLimit,
        isFalse,
      );
    });

    test('a penalty makes waits longer, up to the ceiling', () {
      final rules = ShieldRules.of(
        strictness: Strictness.locked,
        openedToday: 0,
        penaltyFactor: 5,
      );
      expect(rules.waits.first, 300);
      expect(rules.waits.last, penaltyWaitCeiling);
      expect(rules.waits.every((wait) => wait <= penaltyWaitCeiling), isTrue);
    });

    test('the platform gets plain numbers, and 0 for no focus session', () {
      final until = DateTime(2027, 1, 15, 11);
      expect(const ShieldRules().toMap(), {
        'waits': <int>[],
        'opensLimit': 0,
        'openedToday': 0,
        'focusUntil': 0,
      });
      final map = ShieldRules.of(
        strictness: Strictness.balanced,
        openedToday: 2,
        focusUntil: until,
      ).toMap();
      expect(map['opensLimit'], 10);
      expect(map['openedToday'], 2);
      expect(map['focusUntil'], until.millisecondsSinceEpoch);
    });

    test('the publisher hands the rules over with the list', () async {
      final shield = _SystemShield();
      final tasks = InMemoryTaskRepository();
      await tasks.add(title: 'Water', kind: TaskKind.habit);
      await tasks.add(
        title: 'Run',
        kind: TaskKind.habit,
        reminderMinutes: 1050,
      );
      final now = DateTime(2027, 1, 15, 10);
      await ShieldContentPublisher(
        blockerService: shield,
        taskRepository: tasks,
        theme: () => 'dark',
        texts: () => {'limitReached': 'Used {count}'},
        time: (minutes) => '${minutes ~/ 60}:${minutes % 60}',
        rules: (today) async {
          expect(today, now);
          return ShieldRules.of(strictness: Strictness.strict, openedToday: 5);
        },
        clock: () => now,
      ).publish();

      final map = shield.content!.toMap();
      // What has a time comes first and says it.
      expect(map['items'], ['17:30 · Run', 'Water']);
      expect(map['theme'], 'dark');
      expect(map['opensLimit'], 5);
      expect(map['openedToday'], 5);
      expect((map['waits']! as List).first, 30);
      // The old keys stay for a pause screen that does not know the rules.
      expect(map['waitSeconds'], interceptWaitSeconds);
    });
  });

  group('today in the Dynamic Island', () {
    late DatabaseService databaseService;
    late InMemoryTaskRepository tasks;
    late _Surfaces surfaces;
    final now = DateTime(2027, 1, 15, 10);
    var isLive = true;
    String? journey;

    Future<SurfacePublisher> publisher() async {
      final garden = FakeGardenRepository(tasks: tasks);
      final blocker = BlockerRepository(
        blockerService: FakeBlockerService(),
        databaseService: databaseService,
        clock: () => now,
      );
      return SurfacePublisher(
        surfaceService: surfaces,
        taskRepository: tasks,
        gardenRepository: garden,
        blockerRepository: blocker,
        petRepository: PetRepository(
          preferences: await SharedPreferences.getInstance(),
          databaseService: databaseService,
          gardenRepository: garden,
          blockerRepository: blocker,
        ),
        l10n: () => lookupAppLocalizations(const Locale('en')),
        companionName: () => 'Momo',
        picture: (_, _) async => Uint8List(0),
        showsLiveDay: () => isLive,
        journeyLine: (_, _) => journey,
        clock: () => now,
      );
    }

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      databaseService = DatabaseService(
        factory: databaseFactoryFfi,
        path: inMemoryDatabasePath,
      );
      tasks = InMemoryTaskRepository();
      surfaces = _Surfaces();
      isLive = true;
      journey = null;
    });

    tearDown(() => databaseService.close());

    test('says how much is done, and whether to stay in sight', () async {
      final water = await tasks.add(title: 'Water', kind: TaskKind.habit);
      await tasks.add(title: 'Read', kind: TaskKind.habit);
      await tasks.setDone(taskId: water.id, day: now, done: true);

      await (await publisher()).publish();

      final map = surfaces.content!.toMap();
      expect(map['done'], 1);
      expect(map['total'], 2);
      expect(map['live'], isTrue);
      final labels = map['labels']! as Map<String, String>;
      expect(labels['tick'], 'Done');
      expect(labels['focusBody'], contains('Momo'));
      expect(labels['focusDone'], isNotEmpty);
    });

    test('is off unless the user asked for it', () async {
      isLive = false;
      await tasks.add(title: 'Water', kind: TaskKind.habit);

      await (await publisher()).publish();

      expect(surfaces.content!.toMap()['live'], isFalse);
    });

    test('a companion that is out says so on the widgets', () async {
      await tasks.add(title: 'Water', kind: TaskKind.habit);
      journey = 'Momo is out exploring';

      await (await publisher()).publish();

      expect(surfaces.content!.footer, 'Momo is out exploring');
    });
  });

  group('alarms the iPhone rings itself', () {
    ReminderTexts texts() => (
      body: 'b',
      channelName: 'c',
      alarmBody: 'ab',
      alarmChannelName: 'ac',
      awakeTitle: 'at',
      awakeBody: 'awb',
      awakeAction: 'aa',
      alarmStop: 'Stop',
      alarmOpen: 'Turn off in Socius',
    );

    test('an alarm is offered to the system with its days and words', () {
      final arguments = LocalNotificationReminderService.systemAlarmArguments(
        taskId: 7,
        title: 'Wake up',
        minutes: 6 * 60 + 30,
        // Monday and Wednesday.
        schedule: const Schedule(weekdays: 1 | 4, isAlarm: true),
        texts: texts(),
      );

      expect(arguments['taskId'], 7);
      expect(arguments['minutes'], 390);
      expect(arguments['weekdays'], [1, 3]);
      expect(arguments['hasSkipDays'], isFalse);
      expect(arguments['open'], 'Turn off in Socius');
      expect(arguments['stop'], 'Stop');
      expect(arguments['onDay'], isNull);
    });

    test('no chosen day means every day; skipped days and a single day '
        'are told apart', () {
      final day = DateTime(2027, 1, 16);
      final arguments = LocalNotificationReminderService.systemAlarmArguments(
        taskId: 1,
        title: 'Wake up',
        minutes: 0,
        schedule: const Schedule(
          weekdays: 0,
          skipDays: {'2027-01-20'},
          isAlarm: true,
        ),
        texts: texts(),
        onDay: day,
      );

      expect(arguments['weekdays'], [1, 2, 3, 4, 5, 6, 7]);
      expect(arguments['hasSkipDays'], isTrue);
      expect(arguments['onDay'], day.millisecondsSinceEpoch);
    });
  });
}
