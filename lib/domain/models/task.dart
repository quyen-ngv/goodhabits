import 'package:flutter/foundation.dart';

/// A to-do is done once; a habit comes back every day.
enum TaskKind { todo, habit }

@immutable
class Task {
  const Task({
    required this.id,
    required this.title,
    required this.kind,
    required this.createdAt,
    this.reminderMinutes,
    this.icon,
  });

  final int id;
  final String title;
  final TaskKind kind;
  final DateTime createdAt;

  /// Daily reminder time as minutes after midnight, or null for none.
  final int? reminderMinutes;

  /// Name of the picture shown next to the title, or null for the default
  /// of its kind.
  final String? icon;

  /// The same task with what the user can edit replaced.
  Task edited({
    required String title,
    required TaskKind kind,
    required int? reminderMinutes,
    required String? icon,
  }) => Task(
    id: id,
    title: title,
    kind: kind,
    createdAt: createdAt,
    reminderMinutes: reminderMinutes,
    icon: icon,
  );
}

/// A task as it appears in one day's list.
@immutable
class TodayItem {
  const TodayItem({required this.task, required this.isDone, this.streak = 0});

  final Task task;
  final bool isDone;

  /// Consecutive days a habit was done, counting today if done. 0 for to-dos.
  final int streak;
}
