import 'package:companion/data/repositories/event_repository.dart';
import 'package:companion/data/repositories/sqlite_task_repository.dart';
import 'package:companion/data/services/database_service.dart';
import 'package:companion/domain/models/day.dart';
import 'package:companion/domain/models/event.dart';
import 'package:companion/domain/models/schedule.dart';
import 'package:companion/domain/models/task.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../fakes/fake_services.dart';

void main() {
  late DatabaseService databaseService;
  late FakeReminderService reminders;
  late SqliteTaskRepository repository;

  final monday = DateTime(2026, 3, 9, 9);
  final tuesday = DateTime(2026, 3, 10, 9);
  final wednesday = DateTime(2026, 3, 11, 9);

  setUpAll(sqfliteFfiInit);

  setUp(() {
    databaseService = DatabaseService(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
    reminders = FakeReminderService();
    repository = SqliteTaskRepository(
      databaseService: databaseService,
      reminderService: reminders,
      clock: () => monday,
    );
  });

  tearDown(() => databaseService.close());

  test('returns an empty list when nothing was added', () async {
    expect(await repository.itemsFor(monday), isEmpty);
  });

  test('added items appear open, in the order they were added', () async {
    await repository.add(title: 'Call mum', kind: TaskKind.todo);
    await repository.add(title: 'Read 10 pages', kind: TaskKind.habit);

    final items = await repository.itemsFor(monday);

    expect(items.map((item) => item.task.title), ['Call mum', 'Read 10 pages']);
    expect(items.every((item) => !item.isDone), isTrue);
  });

  test('marking done and undone only affects that day', () async {
    final task = await repository.add(title: 'Read', kind: TaskKind.habit);

    await repository.setDone(taskId: task.id, day: monday, done: true);
    expect((await repository.itemsFor(monday)).single.isDone, isTrue);
    expect((await repository.itemsFor(tuesday)).single.isDone, isFalse);

    await repository.setDone(taskId: task.id, day: monday, done: false);
    expect((await repository.itemsFor(monday)).single.isDone, isFalse);
  });

  test('marking done twice is harmless', () async {
    final task = await repository.add(title: 'Read', kind: TaskKind.habit);

    await repository.setDone(taskId: task.id, day: monday, done: true);
    await repository.setDone(taskId: task.id, day: monday, done: true);

    expect((await repository.itemsFor(monday)).single.streak, 1);
  });

  test('a deleted item comes back in its place with its past and its '
      'reminder', () async {
    final read = await repository.add(
      title: 'Read',
      kind: TaskKind.habit,
      reminderMinutes: 480,
    );
    await repository.add(title: 'Walk', kind: TaskKind.habit);
    await repository.setDone(taskId: read.id, day: monday, done: true);

    await repository.delete(read.id);
    expect(await repository.itemsFor(monday), hasLength(1));
    expect(reminders.scheduled, isNot(contains(read.id)));

    await repository.restore(read.id);

    final items = await repository.itemsFor(monday);
    expect(items.map((item) => item.task.title), ['Read', 'Walk']);
    expect(items.first.task.id, read.id);
    expect(items.first.isDone, isTrue);
    expect(reminders.scheduled[read.id], 480);
  });

  test('only the item deleted last can come back, and only once', () async {
    final read = await repository.add(title: 'Read', kind: TaskKind.habit);
    final walk = await repository.add(title: 'Walk', kind: TaskKind.habit);
    await repository.delete(read.id);
    await repository.delete(walk.id);

    await repository.restore(read.id);
    expect(await repository.itemsFor(monday), isEmpty);

    await repository.restore(walk.id);
    await repository.restore(walk.id);
    expect(await repository.itemsFor(monday), hasLength(1));
  });

  test('an open to-do carries over to the next day', () async {
    await repository.add(title: 'Call mum', kind: TaskKind.todo);

    expect(await repository.itemsFor(tuesday), hasLength(1));
  });

  test('a finished to-do stays that day and is gone the next', () async {
    final task = await repository.add(title: 'Call mum', kind: TaskKind.todo);
    await repository.setDone(taskId: task.id, day: monday, done: true);

    expect((await repository.itemsFor(monday)).single.isDone, isTrue);
    expect(await repository.itemsFor(tuesday), isEmpty);
  });

  test('a habit builds a streak across consecutive days', () async {
    final task = await repository.add(title: 'Read', kind: TaskKind.habit);
    await repository.setDone(taskId: task.id, day: monday, done: true);
    await repository.setDone(taskId: task.id, day: tuesday, done: true);

    expect((await repository.itemsFor(tuesday)).single.streak, 2);
    expect((await repository.itemsFor(wednesday)).single.streak, 2);
  });

  test('new items go to the end and keep the order they are given', () async {
    final read = await repository.add(title: 'Read', kind: TaskKind.habit);
    final walk = await repository.add(
      title: 'Walk',
      kind: TaskKind.habit,
      icon: 'walk',
    );
    final call = await repository.add(title: 'Call', kind: TaskKind.todo);

    await repository.reorder([call.id, walk.id, read.id]);
    await repository.add(title: 'Sleep', kind: TaskKind.habit);

    final items = await repository.itemsFor(monday);
    expect(items.map((item) => item.task.title), [
      'Call',
      'Walk',
      'Read',
      'Sleep',
    ]);
    expect(items[1].task.icon, 'walk');
  });

  test('editing keeps what was done and saves the new values', () async {
    final task = await repository.add(title: 'Read', kind: TaskKind.habit);
    await repository.setDone(taskId: task.id, day: monday, done: true);

    await repository.update(
      task.edited(
        title: 'Read a chapter',
        kind: TaskKind.habit,
        reminderMinutes: 8 * 60,
        icon: 'book',
      ),
    );

    final item = (await repository.itemsFor(monday)).single;
    expect(item.task.title, 'Read a chapter');
    expect(item.task.icon, 'book');
    expect(item.task.reminderMinutes, 8 * 60);
    expect(item.isDone, isTrue);
  });

  test('deleting removes the item but keeps what was finished', () async {
    final task = await repository.add(title: 'Read', kind: TaskKind.habit);
    await repository.setDone(taskId: task.id, day: monday, done: true);

    await repository.delete(task.id);

    expect(await repository.itemsFor(monday), isEmpty);
    final db = await databaseService.database;
    expect(
      await db.query('completions', columns: ['task_id']),
      hasLength(1),
      reason: 'the garden still counts that day',
    );
  });

  group('reminders', () {
    test('a task without a reminder schedules nothing', () async {
      await repository.add(title: 'Read', kind: TaskKind.habit);

      expect(reminders.scheduled, isEmpty);
    });

    test('a reminder time is stored and scheduled', () async {
      final task = await repository.add(
        title: 'Read',
        kind: TaskKind.habit,
        reminderMinutes: 18 * 60 + 30,
      );

      expect(reminders.scheduled, {task.id: 1110});
      final stored = (await repository.itemsFor(monday)).single.task;
      expect(stored.reminderMinutes, 1110);
    });

    test(
      'finishing a to-do cancels its reminder, reopening restores it',
      () async {
        final task = await repository.add(
          title: 'Call mum',
          kind: TaskKind.todo,
          reminderMinutes: 600,
        );

        await repository.setDone(taskId: task.id, day: monday, done: true);
        expect(reminders.scheduled, isEmpty);

        await repository.setDone(taskId: task.id, day: monday, done: false);
        expect(reminders.scheduled, {task.id: 600});
      },
    );

    test('finishing a habit keeps its daily reminder', () async {
      final task = await repository.add(
        title: 'Read',
        kind: TaskKind.habit,
        reminderMinutes: 600,
      );

      await repository.setDone(taskId: task.id, day: monday, done: true);

      expect(reminders.scheduled, {task.id: 600});
    });

    test('deleting a task cancels its reminder', () async {
      final task = await repository.add(
        title: 'Read',
        kind: TaskKind.habit,
        reminderMinutes: 600,
      );

      await repository.delete(task.id);

      expect(reminders.scheduled, isEmpty);
    });

    test('the task is still saved when scheduling fails', () async {
      reminders.failNext = true;

      await repository.add(
        title: 'Read',
        kind: TaskKind.habit,
        reminderMinutes: 600,
      );

      expect(await repository.itemsFor(monday), hasLength(1));
    });
  });

  test('a habit is hidden on its rest days and keeps its schedule', () async {
    await repository.add(
      title: 'Gym',
      kind: TaskKind.habit,
      reminderMinutes: 6 * 60,
      schedule: Schedule(
        // Monday and Wednesday.
        weekdays: 1 | 4,
        skipDays: {dayKey(wednesday)},
        isAlarm: true,
      ),
    );

    expect(await repository.itemsFor(monday), hasLength(1));
    expect(await repository.itemsFor(tuesday), isEmpty);
    expect(await repository.itemsFor(wednesday), isEmpty);
    final task = (await repository.itemsFor(monday)).single.task;
    expect(task.isAlarm, isTrue);
    expect(task.schedule.skipDays, {dayKey(wednesday)});
  });

  group('alarms', () {
    const rings = Schedule(isAlarm: true);

    test('renewing reminders leaves the alarm that is ringing alone', () async {
      final ringing = await repository.add(
        title: 'Up',
        kind: TaskKind.habit,
        reminderMinutes: 6 * 60,
        schedule: Schedule(isAlarm: true, skipDays: {dayKey(wednesday)}),
      );
      final other = await repository.add(
        title: 'Stretch',
        kind: TaskKind.habit,
        reminderMinutes: 7 * 60,
        schedule: Schedule(skipDays: {dayKey(wednesday)}),
      );
      reminders.setCalls.clear();
      reminders.ringing = ringing.id;

      await repository.syncReminders();

      expect(reminders.setCalls, [other.id]);
    });

    test('a to-do for a later day with an alarm rings on that day', () async {
      final task = await repository.add(
        title: 'Catch the train',
        kind: TaskKind.todo,
        reminderMinutes: 5 * 60,
        schedule: rings,
        dueDate: wednesday,
      );

      expect(reminders.schedules[task.id]?.isAlarm, isTrue);
      expect(reminders.singleDays[task.id], isNotNull);
      expect(dayKey(reminders.singleDays[task.id]!), dayKey(wednesday));
      expect(reminders.events, isEmpty);
    });

    test(
      'a to-do for a later day without an alarm gets a quiet note',
      () async {
        final task = await repository.add(
          title: 'Buy a card',
          kind: TaskKind.todo,
          reminderMinutes: 5 * 60,
          dueDate: wednesday,
        );

        expect(reminders.scheduled.containsKey(task.id), isFalse);
        expect(reminders.events.values.single, DateTime(2026, 3, 11, 5));
      },
    );

    test('ticking off a to-do keeps the question its alarm left', () async {
      final task = await repository.add(
        title: 'Up',
        kind: TaskKind.todo,
        reminderMinutes: 6 * 60,
        schedule: rings,
      );

      await repository.silenceAlarm(task.id, asksAgain: true);
      await repository.setDone(taskId: task.id, day: monday, done: true);

      expect(reminders.awakeChecks, [task.id]);
      expect(reminders.scheduled.containsKey(task.id), isFalse);
    });

    test(
      'silencing the alarm of a finished to-do sets nothing again',
      () async {
        final task = await repository.add(
          title: 'Up',
          kind: TaskKind.todo,
          reminderMinutes: 6 * 60,
          schedule: rings,
        );
        await repository.setDone(taskId: task.id, day: monday, done: true);

        await repository.silenceAlarm(task.id, asksAgain: true);

        expect(reminders.scheduled.containsKey(task.id), isFalse);
        expect(reminders.awakeChecks, isEmpty);
      },
    );
  });

  test('a habit with history that becomes a to-do stays on the list', () async {
    final task = await repository.add(
      title: 'Read',
      kind: TaskKind.habit,
      reminderMinutes: 20 * 60,
    );
    final sunday = DateTime(2026, 3, 8, 9);
    await repository.setDone(taskId: task.id, day: sunday, done: true);

    await repository.update(
      task.edited(
        title: 'Read',
        kind: TaskKind.todo,
        reminderMinutes: 20 * 60,
        icon: null,
      ),
    );

    final item = (await repository.itemsFor(monday)).single;
    expect(item.task.kind, TaskKind.todo);
    expect(item.isDone, isFalse);
    expect(reminders.scheduled[task.id], 20 * 60);

    // Ticked off as a to-do, it is gone the day after like any other.
    await repository.setDone(taskId: task.id, day: monday, done: true);
    expect(await repository.itemsFor(tuesday), isEmpty);
  });

  group('the message before something is due', () {
    late bool isOn;
    late DateTime now;
    late SqliteTaskRepository talking;

    setUp(() {
      isOn = true;
      now = monday;
      talking = SqliteTaskRepository(
        databaseService: databaseService,
        reminderService: reminders,
        headsUp: (task) => isOn
            ? (title: 'Momo', body: task.headsUp ?? '${task.title} soon')
            : null,
        clock: () => now,
      );
    });

    test(
      'comes a quarter of an hour ahead, in the words made for it',
      () async {
        await talking.add(
          title: 'Dentist',
          kind: TaskKind.todo,
          reminderMinutes: 15 * 60,
          headsUp: 'Teeth time, you got this',
        );

        expect(reminders.events.values.single, DateTime(2026, 3, 9, 14, 45));
        expect(reminders.bodies.values.single, 'Teeth time, you got this');
        final kept = (await talking.itemsFor(monday)).single.task;
        expect(kept.headsUp, 'Teeth time, you got this');
      },
    );

    test(
      'goes once the to-do is done, and with a new name its words',
      () async {
        final task = await talking.add(
          title: 'Dentist',
          kind: TaskKind.todo,
          reminderMinutes: 15 * 60,
          headsUp: 'Teeth time',
        );
        await talking.update(
          task.edited(
            title: 'Haircut',
            kind: task.kind,
            reminderMinutes: task.reminderMinutes,
            icon: null,
          ),
        );
        expect(reminders.bodies.values.single, 'Haircut soon');
        expect(reminders.events, hasLength(1));

        await talking.setDone(taskId: task.id, day: monday, done: true);
        expect(reminders.events, isEmpty);
      },
    );

    test(
      'is on the day of a later to-do, and an alarm there still rings',
      () async {
        final task = await talking.add(
          title: 'Flight',
          kind: TaskKind.todo,
          reminderMinutes: 15 * 60,
          dueDate: wednesday,
          schedule: const Schedule(isAlarm: true),
        );

        expect(reminders.events.values, [DateTime(2026, 3, 11, 14, 45)]);
        expect(reminders.schedules[task.id]!.isAlarm, isTrue);
        expect(dayKey(reminders.singleDays[task.id]!), dayKey(wednesday));
      },
    );

    test('is renewed each day, and not sent when switched off', () async {
      await talking.add(
        title: 'Dentist',
        kind: TaskKind.todo,
        reminderMinutes: 15 * 60,
      );
      now = tuesday;
      await talking.syncReminders();
      expect(reminders.events.values.single, DateTime(2026, 3, 10, 14, 45));

      isOn = false;
      await talking.syncReminders();
      expect(reminders.events, isEmpty);
    });

    test('is not written for a habit', () async {
      await talking.add(
        title: 'Read',
        kind: TaskKind.habit,
        reminderMinutes: 15 * 60,
      );
      expect(reminders.events, isEmpty);
    });

    test('comes an hour before an event with a time', () async {
      final events = EventRepository(
        databaseService: databaseService,
        reminderService: reminders,
        texts: () => (
          today: 'Today',
          inDays: (days) => 'In $days days',
          date: (event) => 'date',
        ),
        headsUp: (event) => (title: 'Momo', body: '${event.title} soon'),
        clock: () => monday,
      );
      await events.add(
        const LifeEvent(
          title: 'Lunch',
          calendar: EventCalendar.solar,
          day: 11,
          month: 3,
          year: 2026,
          minutes: 12 * 60,
          remindBefore: 0,
        ),
      );

      expect(reminders.events.values.single, DateTime(2026, 3, 11, 11));
      expect(reminders.bodies.values.single, 'Lunch soon');
    });
  });
}
