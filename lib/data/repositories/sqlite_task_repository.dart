import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';

import '../../domain/models/day.dart';
import '../../domain/models/task.dart';
import '../services/database_service.dart';
import '../services/reminder_service.dart';
import 'task_repository.dart';

class SqliteTaskRepository implements TaskRepository {
  SqliteTaskRepository({
    required DatabaseService databaseService,
    required ReminderService reminderService,
    DateTime Function() clock = DateTime.now,
  }) : _databaseService = databaseService,
       _reminderService = reminderService,
       _clock = clock;

  static const _taskColumns = [
    'id',
    'title',
    'kind',
    'created_at',
    'reminder_minutes',
    'icon',
  ];

  final DatabaseService _databaseService;
  final ReminderService _reminderService;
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
        final finishedEarlier = doneDays.isNotEmpty && !isDone;
        if (finishedEarlier) continue;
        items.add(TodayItem(task: task, isDone: isDone));
      } else {
        items.add(
          TodayItem(
            task: task,
            isDone: isDone,
            streak: currentStreak(doneDays, day),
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
  }) async {
    final db = await _databaseService.database;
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
      'sort_order': (last.single['n']! as int) + 1,
    });
    final task = Task(
      id: id,
      title: title,
      kind: kind,
      createdAt: createdAt,
      reminderMinutes: reminderMinutes,
      icon: icon,
    );
    await _scheduleReminder(task);
    return task;
  }

  @override
  Future<void> update(Task task) async {
    final db = await _databaseService.database;
    await db.update(
      'tasks',
      {
        'title': task.title,
        'kind': task.kind.name,
        'reminder_minutes': task.reminderMinutes,
        'icon': task.icon,
      },
      where: 'id = ?',
      whereArgs: [task.id],
    );
    await _cancelReminder(task.id);
    // A to-do that is already finished needs no more nudges.
    final finished = await db.query(
      'completions',
      columns: ['day'],
      where: 'task_id = ?',
      whereArgs: [task.id],
      limit: 1,
    );
    if (task.kind == TaskKind.habit || finished.isEmpty) {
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
    if (done) {
      await _cancelReminder(taskId);
    } else {
      await _scheduleReminder(task);
    }
  }

  @override
  Future<void> delete(int taskId) async {
    final db = await _databaseService.database;
    // What was finished stays on record, so removing an item never takes
    // growth or flowers back out of the garden.
    await db.delete('tasks', where: 'id = ?', whereArgs: [taskId]);
    await _cancelReminder(taskId);
  }

  /// A reminder that cannot be scheduled must not lose the task itself.
  Future<void> _scheduleReminder(Task task) async {
    final minutes = task.reminderMinutes;
    if (minutes == null) return;
    try {
      await _reminderService.scheduleDaily(
        taskId: task.id,
        title: task.title,
        minutes: minutes,
      );
    } on Exception catch (error) {
      debugPrint('Could not schedule reminder for task ${task.id}: $error');
    }
  }

  Future<void> _cancelReminder(int taskId) async {
    try {
      await _reminderService.cancel(taskId);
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
  );
}
