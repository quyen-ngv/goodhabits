import 'package:companion/data/repositories/blocker_repository.dart';
import 'package:companion/data/repositories/expense_repository.dart';
import 'package:companion/data/repositories/pet_repository.dart';
import 'package:companion/data/repositories/surface_publisher.dart';
import 'package:companion/data/services/database_service.dart';
import 'package:companion/data/services/surface_service.dart';
import 'package:companion/domain/models/expense.dart';
import 'package:companion/domain/models/task.dart';
import 'package:companion/l10n/app_localizations.dart';
import 'package:companion/ui/core/launch_inbox.dart';
import 'package:companion/ui/core/widgets/day_scene.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(sqfliteFfiInit);

  group('what the widgets are given', () {
    late DatabaseService databaseService;
    late InMemoryTaskRepository tasks;
    late SqliteExpenseRepository expenses;
    late _Surfaces surfaces;
    late SurfacePublisher publisher;
    late BlockerRepository blocker;
    final now = DateTime(2027, 1, 15, 10);

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      databaseService = DatabaseService(
        factory: databaseFactoryFfi,
        path: inMemoryDatabasePath,
      );
      tasks = InMemoryTaskRepository();
      expenses = SqliteExpenseRepository(
        databaseService: databaseService,
        clock: () => now,
      );
      final garden = FakeGardenRepository(tasks: tasks);
      blocker = BlockerRepository(
        blockerService: FakeBlockerService(),
        databaseService: databaseService,
        clock: () => now,
      );
      surfaces = _Surfaces();
      publisher = SurfacePublisher(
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
        scenes: () async => {
          'day': Uint8List.fromList([1]),
        },
        expenseRepository: expenses,
        money: (amount) => '\$${amount.toStringAsFixed(0)}',
        clock: () => now,
      );
    });

    tearDown(() => databaseService.close());

    test('each open item comes with its task, so it can be ticked', () async {
      final water = await tasks.add(title: 'Water', kind: TaskKind.habit);
      final read = await tasks.add(title: 'Read', kind: TaskKind.habit);
      await tasks.setDone(taskId: water.id, day: now, done: true);

      await publisher.publish();

      final content = surfaces.content!;
      expect(content.items, ['Read']);
      expect(content.itemIds, [read.id]);
      // A title for none open and for one open, to count down with.
      expect(content.titles, hasLength(2));
      expect(content.titles.last, content.title);
      expect(content.scenes.keys, ['day']);
      expect(content.labels['expense'], 'Spending');
    });

    test(
      'the paused apps come first: walks, opens, waits, time saved',
      () async {
        await tasks.add(title: 'Water', kind: TaskKind.habit);
        await blocker.resist('com.instagram.android');
        await blocker.continueTo('com.instagram.android');
        await blocker.continueTo('com.instagram.android');

        await publisher.publish();

        final content = surfaces.content!;
        expect(content.guard, {
          'walks': 1,
          'opens': 2,
          // The first opening waited 15 seconds, the second 30.
          'waitedSeconds': 45,
          // One visit of five minutes not made.
          'savedMinutes': 5,
          'openItems': 1,
        });
        expect(content.labels['social'], 'Social media today');
        expect(content.labels['spent'], 'Spent');
        expect(content.labels['unitMin'], 'm');
      },
    );

    test('spending is summed for today and for the month', () async {
      Future<void> spend(double amount, DateTime day) => expenses.add(
        amount: amount,
        note: 'x',
        category: ExpenseCategory.values.first,
        day: day,
      );
      await spend(10, now);
      await spend(5, now);
      await spend(30, DateTime(2027, 1, 2));
      await spend(99, DateTime(2026, 12, 31));

      await publisher.publish();

      expect(surfaces.content!.spendToday, '\$15');
      expect(surfaces.content!.spendMonth, '\$45');
    });
  });

  group('opened from outside', () {
    const channel = MethodChannel('companion/surfaces');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

    tearDown(() => messenger.setMockMethodCallHandler(channel, null));

    test(
      'what the platform hands over is read; nonsense is left out',
      () async {
        messenger.setMockMethodCallHandler(
          channel,
          (call) async => switch (call.method) {
            'takeWidgetTicks' => [4, 'x', 9],
            'takeLaunchAction' => 'voice',
            _ => null,
          },
        );
        final service = MethodChannelSurfaceService();
        expect(await service.takeWidgetTicks(), [4, 9]);
        expect(await service.takeLaunchAction(), LaunchAction.voice);
        expect(LaunchAction.named('dance'), isNull);
        expect(LaunchAction.named(null), isNull);
      },
    );

    test('a button pressed while the app runs arrives as it happens', () async {
      final service = MethodChannelSurfaceService();
      final heard = <LaunchAction>[];
      final listening = service.launchActions.listen(heard.add);
      Future<void> press(String action) => messenger.handlePlatformMessage(
        channel.name,
        channel.codec.encodeMethodCall(MethodCall('onLaunchAction', action)),
        (_) {},
      );
      await press('expense');
      await press('nothing');
      await press('todo');
      await pumpEventQueue();
      expect(heard, [LaunchAction.expense, LaunchAction.todo]);
      await listening.cancel();
    });

    test('the inbox hands an action out once', () {
      final inbox = LaunchInbox();
      var told = 0;
      inbox.addListener(() => told++);
      inbox.put(LaunchAction.note);
      expect(told, 1);
      expect(inbox.take(), LaunchAction.note);
      expect(inbox.take(), isNull);
    });
  });

  test(
    'every land is drawn for every part of the day',
    () async {
      for (final kind in SceneKind.values) {
        for (final phase in DayPhase.values) {
          final png = await renderScenePng(phase, kind, width: 96, height: 48);
          // The first bytes of every PNG.
          expect(png.sublist(0, 4), [0x89, 0x50, 0x4E, 0x47], reason: '$kind');
        }
      }
      // Over a hundred pictures: slow when the whole suite runs at once.
    },
    timeout: const Timeout(Duration(minutes: 3)),
  );
}
