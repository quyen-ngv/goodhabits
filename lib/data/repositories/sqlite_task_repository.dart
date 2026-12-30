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
      orderBy: 'created_at ASC, id ASC',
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
  }) async {
    final db = await _databaseService.database;
    final createdAt = _clock();
    final id = await db.insert('tasks', {
      'title': title,
      'kind': kind.name,
      'created_at': createdAt.millisecondsSinceEpoch,
      'reminder_minutes': reminderMinutes,
    });
    final task = Task(
      id: id,
      title: title,
      kind: kind,
      createdAt: createdAt,
      reminderMinutes: reminderMinutes,
    );
    await _scheduleReminder(task);
    return task;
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
  );
}
