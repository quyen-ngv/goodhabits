import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';

import '../../domain/models/alarm_mission.dart';
import '../../domain/models/day.dart';
import '../../domain/models/event.dart';
import '../../domain/models/heads_up.dart';
import '../../domain/models/schedule.dart';
import '../../domain/models/task.dart';
import '../services/database_service.dart';
import '../services/reminder_service.dart';
import 'task_repository.dart';

class SqliteTaskRepository implements TaskRepository {
  SqliteTaskRepository({
    required DatabaseService databaseService,
    required ReminderService reminderService,
    HeadsUp? Function(Task task)? headsUp,
    DateTime Function() clock = DateTime.now,
  }) : _databaseService = databaseService,
       _reminderService = reminderService,
       _headsUp = headsUp,
       _clock = clock;

  static const _taskColumns = [
    'id',
    'title',
    'kind',
    'created_at',
    'reminder_minutes',
    'icon',
    'weekdays',
    'skip_days',
    'is_alarm',
    'alarm_mission',
    'alarm_code',
    'due_day',
    'bill_id',
    'heads_up',
  ];

  /// Reminders of dated to-dos share the events' numbers, far above any
  /// real event's.
  static const _datedReminderBase = 500000;

  final DatabaseService _databaseService;
  final ReminderService _reminderService;

  /// What the companion writes shortly before a to-do is due; null when
  /// the user does not want to hear from it.
  final HeadsUp? Function(Task task)? _headsUp;
  final DateTime Function() _clock;

  @override
  Future<List<TodayItem>> itemsFor(DateTime day) async {
    final db = await _databaseService.database;
    final key = dayKey(day);

    final taskRows = await db.query(
      'tasks',
      columns: _taskColumns,
      orderBy: 'sort_order ASC, id ASC',
    );
    final completionRows = await db.query(
      'completions',
      columns: ['task_id', 'day'],
      where: 'day <= ?',
      whereArgs: [key],
    );

    final doneDaysByTask = <int, Set<String>>{};
    for (final row in completionRows) {
      doneDaysByTask
          .putIfAbsent(row['task_id']! as int, () => <String>{})
          .add(row['day']! as String);
    }

    final items = <TodayItem>[];
    for (final row in taskRows) {
      final task = _toTask(row);
      final doneDays = doneDaysByTask[task.id] ?? const <String>{};
      final isDone = doneDays.contains(key);
      if (task.kind == TaskKind.todo) {
        final finishedEarlier = _isFinished(task, doneDays) && !isDone;
        if (finishedEarlier) continue;
        // One for a later day waits until that day.
        if (!task.isDueOn(day) && !isDone) continue;
        items.add(TodayItem(task: task, isDone: isDone));
      } else if (task.isDueOn(day) || isDone) {
        items.add(
          TodayItem(
            task: task,
            isDone: isDone,
            streak: currentStreak(doneDays, day, isDue: task.isDueOn),
          ),
        );
      }
    }
    return items;
  }

  @override
  Future<Task> add({
    required String title,
    required TaskKind kind,
    int? reminderMinutes,
    String? icon,
    Schedule schedule = const Schedule(),
    DateTime? dueDate,
    int? billId,
    String? headsUp,
  }) async {
    final db = await _databaseService.database;
    final due = kind == TaskKind.todo ? dueDate : null;
    final createdAt = _clock();
    final last = await db.rawQuery(
      'SELECT COALESCE(MAX(sort_order), 0) AS n FROM tasks',
    );
    final id = await db.insert('tasks', {
      'title': title,
      'kind': kind.name,
      'created_at': createdAt.millisecondsSinceEpoch,
      'reminder_minutes': reminderMinutes,
      'icon': icon,
      ..._scheduleRow(schedule),
      'due_day': due == null ? null : dayKey(due),
      'bill_id': billId,
      'heads_up': headsUp,
      'sort_order': (last.single['n']! as int) + 1,
    });
    final task = Task(
      id: id,
      title: title,
      kind: kind,
      createdAt: createdAt,
      reminderMinutes: reminderMinutes,
      icon: icon,
      schedule: schedule,
      dueDate: due,
      billId: billId,
      headsUp: headsUp,
    );
    await _scheduleReminder(task);
    return task;
  }

  @override
  Future<Task?> find(int id) async {
    final db = await _databaseService.database;
    final rows = await db.query(
      'tasks',
      columns: _taskColumns,
      where: 'id = ?',
      whereArgs: [id],
    );
    return rows.isEmpty ? null : _toTask(rows.single);
  }

  @override
  Future<void> silenceAlarm(int taskId, {bool asksAgain = false}) async {
    // Cancelling takes the ringing one away and every later one with it,
    // so the later ones are set again.
    await _cancelReminder(taskId);
    final task = await find(taskId);
    if (task == null) return;
    final db = await _databaseService.database;
    // A to-do that is ticked off already has nothing left to ring for.
    if (task.kind == TaskKind.todo && await _hasFinished(db, task)) return;
    await _scheduleReminder(task);
    if (!asksAgain) return;
    try {
      await _reminderService.scheduleAwakeCheck(taskId);
    } on Exception catch (error) {
      debugPrint('Could not set the awake check for task $taskId: $error');
    }
  }

  @override
  Future<void> syncReminders() async {
    final db = await _databaseService.database;
    // Setting an alarm again starts by cancelling it, and cancelling the
    // one that is ringing makes it quiet before the user has got up.
    int? ringing;
    try {
      ringing = await _reminderService.ringingAlarm();
    } on Exception catch (error) {
      debugPrint('Could not tell whether an alarm is ringing: $error');
    }
    final rows = await db.query(
      'tasks',
      columns: _taskColumns,
      where:
          'reminder_minutes IS NOT NULL '
          "AND (skip_days != '' OR due_day IS NOT NULL OR kind = 'todo')",
    );
    final doneDays = <int, Set<String>>{};
    for (final row in await db.query(
      'completions',
      columns: ['task_id', 'day'],
    )) {
      doneDays
          .putIfAbsent(row['task_id']! as int, () => <String>{})
          .add(row['day']! as String);
    }
    for (final row in rows) {
      final task = _toTask(row);
      if (task.id == ringing) continue;
      if (task.kind == TaskKind.todo &&
          _isFinished(task, doneDays[task.id] ?? const {})) {
        continue;
      }
      if (task.dueDate == null && task.schedule.skipDays.isEmpty) {
        // Its reminder repeats by itself; only the message is renewed.
        await _renewHeadsUp(task);
      } else {
        await _scheduleReminder(task);
      }
    }
  }

  /// Whether a to-do has been ticked off. A habit that became a to-do
  /// brings its old days along, and those do not finish it.
  bool _isFinished(Task task, Iterable<String> doneDays) {
    final since = dayKey(task.createdAt);
    return doneDays.any((day) => day.compareTo(since) >= 0);
  }

  Future<bool> _hasFinished(Database db, Task task) async {
    final rows = await db.query(
      'completions',
      columns: ['day'],
      where: 'task_id = ?',
      whereArgs: [task.id],
    );
    return _isFinished(task, [for (final row in rows) row['day']! as String]);
  }

  @override
  Future<void> update(Task edited) async {
    final db = await _databaseService.database;
    final before = await find(edited.id);
    // A habit turned into a to-do starts over as one: the days it was done
    // as a habit stay on record without counting as the to-do being done.
    final becomesTodo =
        before?.kind == TaskKind.habit && edited.kind == TaskKind.todo;
    final task = becomesTodo
        ? Task(
            id: edited.id,
            title: edited.title,
            kind: edited.kind,
            createdAt: _clock(),
            reminderMinutes: edited.reminderMinutes,
            icon: edited.icon,
            schedule: edited.schedule,
            dueDate: edited.dueDate,
            billId: edited.billId,
            headsUp: edited.headsUp,
          )
        : edited;
    await db.update(
      'tasks',
      {
        'title': task.title,
        'kind': task.kind.name,
        if (becomesTodo) 'created_at': task.createdAt.millisecondsSinceEpoch,
        'reminder_minutes': task.reminderMinutes,
        'icon': task.icon,
        ..._scheduleRow(task.schedule),
        'due_day': task.dueDate == null ? null : dayKey(task.dueDate!),
        'heads_up': task.headsUp,
      },
      where: 'id = ?',
      whereArgs: [task.id],
    );
    await _cancelReminder(task.id);
    // A to-do that is already finished needs no more nudges.
    if (task.kind == TaskKind.habit || !await _hasFinished(db, task)) {
      await _scheduleReminder(task);
    }
  }

  @override
  Future<void> reorder(List<int> taskIds) async {
    final db = await _databaseService.database;
    final batch = db.batch();
    for (final (index, id) in taskIds.indexed) {
      batch.update(
        'tasks',
        {'sort_order': index + 1},
        where: 'id = ?',
        whereArgs: [id],
      );
    }
    await batch.commit(noResult: true);
  }

  @override
  Future<void> setDone({
    required int taskId,
    required DateTime day,
    required bool done,
  }) async {
    final db = await _databaseService.database;
    final key = dayKey(day);
    if (done) {
      await db.insert('completions', {
        'task_id': taskId,
        'day': key,
      }, conflictAlgorithm: ConflictAlgorithm.ignore);
    } else {
      await db.delete(
        'completions',
        where: 'task_id = ? AND day = ?',
        whereArgs: [taskId, key],
      );
    }

    // A finished to-do needs no more nudges; reopening it brings them back.
    final rows = await db.query(
      'tasks',
      columns: _taskColumns,
      where: 'id = ?',
      whereArgs: [taskId],
    );
    if (rows.isEmpty) return;
    final task = _toTask(rows.single);
    if (task.kind != TaskKind.todo) return;
    if (task.billId case final billId?) {
      await _notePayment(db, task, billId, day: key, done: done);
    }
    if (done) {
      // The question "are you up?" that its alarm left behind still comes.
      await _cancelReminder(taskId, keepsCheck: true);
    } else {
      await _scheduleReminder(task);
    }
  }

  /// Notes the bill [billId] as paid on [day], once however often [task]
  /// is ticked, or takes that back.
  Future<void> _notePayment(
    Database db,
    Task task,
    int billId, {
    required String day,
    required bool done,
  }) => db.transaction((transaction) async {
    final bills = await transaction.query(
      'subscriptions',
      where: 'id = ?',
      whereArgs: [billId],
    );
    // Of a bill that was stopped, what was paid stays paid.
    if (bills.isEmpty) return;
    if (!done) {
      await transaction.delete(
        'expenses',
        where: 'task_id = ?',
        whereArgs: [task.id],
      );
      return;
    }
    final noted = await transaction.query(
      'expenses',
      columns: ['id'],
      where: 'task_id = ?',
      whereArgs: [task.id],
    );
    if (noted.isNotEmpty) return;
    await transaction.insert('expenses', {
      'amount': bills.single['amount'],
      'note': bills.single['name'],
      'category': bills.single['category'],
      'day': day,
      'created_at': _clock().millisecondsSinceEpoch,
      'bill_id': billId,
      'task_id': task.id,
    });
  });

  @override
  Future<void> delete(int taskId) async {
    final db = await _databaseService.database;
    // What was finished stays on record, so removing an item never takes
    // growth or flowers back out of the garden.
    final rows = await db.query('tasks', where: 'id = ?', whereArgs: [taskId]);
    _lastDeleted = rows.firstOrNull;
    await db.delete('tasks', where: 'id = ?', whereArgs: [taskId]);
    await _cancelReminder(taskId);
  }

  /// The row of the task deleted last, for [restore].
  Map<String, Object?>? _lastDeleted;

  @override
  Future<void> restore(int taskId) async {
    final row = _lastDeleted;
    if (row == null || row['id'] != taskId) return;
    _lastDeleted = null;
    final db = await _databaseService.database;
    await db.insert('tasks', row);
    final task = await find(taskId);
    if (task == null) return;
    if (task.kind == TaskKind.todo && await _hasFinished(db, task)) return;
    await _scheduleReminder(task);
  }

  /// A reminder that cannot be scheduled must not lose the task itself.
  Future<void> _scheduleReminder(Task task) async {
    final minutes = task.reminderMinutes;
    if (minutes == null) return;
    try {
      final due = task.dueDate;
      final isAhead = due != null && daysBetween(_clock(), due) > 0;
      // Both the reminder for its own day and the message before it.
      if (task.kind == TaskKind.todo) await _renewHeadsUp(task);
      if (isAhead && task.schedule.isAlarm) {
        // An alarm for a later day rings on that day, not as a quiet note.
        await _reminderService.scheduleDaily(
          taskId: task.id,
          title: task.title,
          minutes: minutes,
          schedule: task.schedule,
          onDay: due,
        );
        return;
      }
      if (isAhead) {
        // Its day is still to come: one reminder on that day. The daily one
        // takes over when the app is next opened on or after it.
        await _reminderService.scheduleEvent(
          eventId: _datedReminderBase + task.id,
          slot: 0,
          title: task.title,
          body: '',
          when: DateTime(
            due.year,
            due.month,
            due.day,
            minutes ~/ 60,
            minutes % 60,
          ),
        );
        return;
      }
      await _reminderService.scheduleDaily(
        taskId: task.id,
        title: task.title,
        minutes: minutes,
        schedule: task.schedule,
      );
    } on Exception catch (error) {
      debugPrint('Could not schedule reminder for task ${task.id}: $error');
    }
  }

  /// Sets the message the companion writes before the next time the to-do
  /// [task] is due, in place of everything set for a single day of it.
  Future<void> _renewHeadsUp(Task task) async {
    try {
      final eventId = _datedReminderBase + task.id;
      await _reminderService.cancelEvent(eventId);
      final minutes = task.reminderMinutes;
      if (minutes == null) return;
      final now = _clock();
      final due = task.dueDate;
      final day = due != null && due.isAfter(now) ? due : now;
      DateTime on(int ahead) => DateTime(
        day.year,
        day.month,
        day.day + ahead,
        minutes ~/ 60,
        minutes % 60,
      );
      final next = on(0).isAfter(now) ? on(0) : on(1);
      final at = headsUpAt(next, isAlarm: task.isAlarm);
      final message = _headsUp?.call(task);
      if (at == null || message == null || !at.isAfter(now)) return;
      await _reminderService.scheduleEvent(
        eventId: eventId,
        slot: 1,
        title: message.title,
        body: message.body,
        when: at,
      );
    } on Exception catch (error) {
      debugPrint('Could not set the message before task ${task.id}: $error');
    }
  }

  Future<void> _cancelReminder(int taskId, {bool keepsCheck = false}) async {
    try {
      await _reminderService.cancelEvent(_datedReminderBase + taskId);
      await _reminderService.cancel(taskId, keepsCheck: keepsCheck);
    } on Exception catch (error) {
      debugPrint('Could not cancel reminder for task $taskId: $error');
    }
  }

  Task _toTask(Map<String, Object?> row) => Task(
    id: row['id']! as int,
    title: row['title']! as String,
    kind: TaskKind.values.byName(row['kind']! as String),
    createdAt: DateTime.fromMillisecondsSinceEpoch(row['created_at']! as int),
    reminderMinutes: row['reminder_minutes'] as int?,
    icon: row['icon'] as String?,
    schedule: Schedule(
      weekdays: row['weekdays']! as int,
      skipDays: {
        for (final day in (row['skip_days']! as String).split(','))
          if (day.isNotEmpty) day,
      },
      isAlarm: row['is_alarm'] == 1,
      mission: AlarmMission.named(row['alarm_mission'] as String?),
      scanCode: row['alarm_code'] as String?,
    ),
    dueDate: switch (row['due_day']) {
      final String key when key.isNotEmpty => DateTime.tryParse(key),
      _ => null,
    },
    billId: row['bill_id'] as int?,
    headsUp: row['heads_up'] as String?,
  );

  Map<String, Object?> _scheduleRow(Schedule schedule) => {
    'weekdays': schedule.weekdays,
    'skip_days': (schedule.skipDays.toList()..sort()).join(','),
    'is_alarm': schedule.isAlarm ? 1 : 0,
    'alarm_mission': schedule.mission?.name,
    'alarm_code': schedule.scanCode,
  };
}
