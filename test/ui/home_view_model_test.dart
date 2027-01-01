import 'package:companion/data/repositories/journey_repository.dart';
import 'package:companion/domain/models/companion_mood.dart';
import 'package:companion/domain/models/day.dart';
import 'package:companion/domain/models/journey.dart';
import 'package:companion/domain/models/plant.dart';
import 'package:companion/domain/models/task.dart';
import 'package:companion/ui/features/home/view_models/home_view_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../fakes/fake_services.dart';
import '../fakes/in_memory_task_repository.dart';

void main() {
  late InMemoryTaskRepository repository;
  late FakeGardenRepository garden;
  late HomeViewModel viewModel;

  setUp(() {
    repository = InMemoryTaskRepository();
    garden = FakeGardenRepository(tasks: repository);
    viewModel = HomeViewModel(
      taskRepository: repository,
      gardenRepository: garden,
      expenseRepository: InMemoryExpenseRepository(),
      clock: () => DateTime(2026, 3, 10, 9),
    );
  });

  test('starts loading, then shows an empty sleepy day', () async {
    expect(viewModel.isLoading, isTrue);

    await viewModel.load();

    expect(viewModel.isLoading, isFalse);
    expect(viewModel.items, isEmpty);
    expect(viewModel.mood, CompanionMood.sleepy);
  });

  test('adding trims the title and updates the list', () async {
    await viewModel.add('  Call mum  ', TaskKind.todo);

    expect(viewModel.items.single.task.title, 'Call mum');
    expect(viewModel.mood, CompanionMood.waiting);
  });

  test('a blank title adds nothing', () async {
    await viewModel.add('   ', TaskKind.todo);

    expect(viewModel.items, isEmpty);
  });

  test('toggling moves the mood from waiting to happy to proud', () async {
    await viewModel.add('Call mum', TaskKind.todo);
    await viewModel.add('Read', TaskKind.habit);

    await viewModel.toggle(viewModel.items.first);
    expect(viewModel.doneCount, 1);
    expect(viewModel.mood, CompanionMood.happy);

    await viewModel.toggle(viewModel.items.last);
    expect(viewModel.mood, CompanionMood.proud);

    await viewModel.toggle(viewModel.items.last);
    expect(viewModel.mood, CompanionMood.happy);
  });

  test('deleting removes the item', () async {
    await viewModel.add('Call mum', TaskKind.todo);

    await viewModel.delete(viewModel.items.single);

    expect(viewModel.items, isEmpty);
  });

  test('a storage failure sets the error flag and a retry clears it', () async {
    repository.failNext = true;

    await viewModel.load();
    expect(viewModel.hasError, isTrue);

    await viewModel.load();
    expect(viewModel.hasError, isFalse);
  });

  test('notifies listeners after each change', () async {
    var notifications = 0;
    viewModel.addListener(() => notifications++);

    await viewModel.load();
    await viewModel.add('Read', TaskKind.habit);

    expect(notifications, 2);
  });

  group("today's plant", () {
    test('is bare soil before anything good happened', () async {
      await viewModel.add('Read', TaskKind.habit);

      expect(viewModel.plant.steps, 0);
      expect(viewModel.plant.isBloomed, isFalse);
    });

    test('grows a step per finished item and per scroll skipped', () async {
      await viewModel.add('Read', TaskKind.habit);
      garden.resisted = 2;

      await viewModel.toggle(viewModel.items.single);

      expect(viewModel.plant.steps, 3);
      expect(viewModel.plant.growth, 0.75);
    });

    test('flowers at four steps and stays fully grown beyond', () async {
      garden.resisted = 6;

      await viewModel.load();

      expect(viewModel.plant.isBloomed, isTrue);
      expect(viewModel.plant.growth, 1);
    });

    test('loses the step again when an item is reopened', () async {
      await viewModel.add('Read', TaskKind.habit);
      await viewModel.toggle(viewModel.items.single);

      await viewModel.toggle(viewModel.items.single);

      expect(viewModel.plant.steps, 0);
    });
  });

  group('celebrations', () {
    test('count each finish once, not reopening or reloading', () async {
      await viewModel.add('Read', TaskKind.habit);
      expect(viewModel.celebrations, 0);

      await viewModel.toggle(viewModel.items.single);
      expect(viewModel.celebrations, 1);

      await viewModel.toggle(viewModel.items.single);
      await viewModel.load();
      expect(viewModel.celebrations, 1);
    });
  });

  group('the trip', () {
    late JourneyRepository journeys;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      DateTime clock() => DateTime(2026, 3, 10, 9);
      journeys = JourneyRepository(
        preferences: await SharedPreferences.getInstance(),
        clock: clock,
      );
      viewModel = HomeViewModel(
        taskRepository: repository,
        gardenRepository: garden,
        expenseRepository: InMemoryExpenseRepository(),
        journeyRepository: journeys,
        clock: clock,
      );
      await viewModel.add('Read', TaskKind.habit);
      await viewModel.add('Walk', TaskKind.habit);
    });

    test('starts when the plant blooms, though the list is not done', () async {
      garden.resisted = 3;

      await viewModel.toggle(viewModel.items.first);

      expect(viewModel.plant.isBloomed, isTrue);
      expect(viewModel.doneCount, 1);
      expect(journeys.status, JourneyStatus.away);
    });

    test('waits while neither the plant nor the list is there yet', () async {
      garden.resisted = 2;

      await viewModel.toggle(viewModel.items.first);

      expect(viewModel.plant.isBloomed, isFalse);
      expect(journeys.status, JourneyStatus.home);
    });
  });

  group('the garden', () {
    test('counts the days in a row, today included once it grew', () async {
      garden.earlier = {'2026-03-09': 1, '2026-03-08': 4, '2026-03-06': 2};

      await viewModel.load();
      expect(viewModel.garden.streak, 3, reason: 'the 7th is forgiven');

      garden.resisted = 1;
      await viewModel.load();
      expect(viewModel.garden.streak, 4);
    });

    test("marks today's flower as new only the first time it blooms", () async {
      garden.resisted = 4;

      await viewModel.load();
      expect(viewModel.garden.isTodayNew, isTrue);

      // The same flower bloomed a year earlier too.
      garden.earlier = {
        for (var year = 2000; year < 2026; year++)
          for (var day = 1; day <= 28; day++)
            if (flowerFor(DateTime(year, 3, day)) == viewModel.plant.kind)
              dayKey(DateTime(year, 3, day)): 4,
      };
      await viewModel.load();
      expect(viewModel.garden.isTodayNew, isFalse);
    });
  });

  group('arranging the list', () {
    test('editing changes the title, picture, kind and reminder', () async {
      await viewModel.add('Read', TaskKind.todo);

      await viewModel.edit(
        viewModel.items.single,
        title: ' Read a chapter ',
        kind: TaskKind.habit,
        reminderMinutes: 21 * 60,
        icon: 'book',
      );

      final task = viewModel.items.single.task;
      expect(task.title, 'Read a chapter');
      expect(task.icon, 'book');
      expect(task.reminderMinutes, 21 * 60);
    });

    test('a blank title leaves the item as it was', () async {
      await viewModel.add('Read', TaskKind.todo);

      await viewModel.edit(
        viewModel.items.single,
        title: '  ',
        kind: TaskKind.todo,
        reminderMinutes: null,
        icon: null,
      );

      expect(viewModel.items.single.task.title, 'Read');
    });

    test('only items without a time change places, and it is kept', () async {
      await viewModel.add('Standup', TaskKind.todo, reminderMinutes: 9 * 60);
      await viewModel.add('Water', TaskKind.habit);
      await viewModel.add('Call mum', TaskKind.todo);
      await viewModel.add('Read', TaskKind.habit);

      // Drag "Read" above "Water".
      await viewModel.reorder(2, 0);

      List<String> titles() => [
        for (final item in viewModel.items) item.task.title,
      ];
      expect(titles(), ['Standup', 'Read', 'Water', 'Call mum']);

      await viewModel.load();
      expect(titles(), ['Standup', 'Read', 'Water', 'Call mum']);
    });

    test(
      'one list: timed items by the clock, then the rest as added',
      () async {
        await viewModel.add('Call mum', TaskKind.todo);
        await viewModel.add('Read', TaskKind.habit, reminderMinutes: 21 * 60);
        await viewModel.add('Walk', TaskKind.habit);
        await viewModel.add('Standup', TaskKind.todo, reminderMinutes: 9 * 60);

        expect(
          [for (final item in viewModel.items) item.task.title],
          ['Standup', 'Read', 'Call mum', 'Walk'],
        );
      },
    );
  });
}
