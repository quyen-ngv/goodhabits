import 'package:flutter/foundation.dart';

import 'schedule.dart';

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
    this.schedule = const Schedule(),
    this.dueDate,
    this.billId,
    this.headsUp,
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

  /// The days it is due on, and whether its time rings as an alarm.
  final Schedule schedule;

  /// The day a to-do is for, or null for one that is simply open. It stays
  /// out of the list until that day and shows on it in the calendar.
  final DateTime? dueDate;

  /// The bill this to-do is a payment of. Ticking it off notes the expense.
  final int? billId;

  /// What the companion writes shortly before it is due, in words made for
  /// it in the chat; null for the usual ones.
  final String? headsUp;

  /// Whether the phone rings at [reminderMinutes] until puzzles are solved.
  bool get isAlarm => schedule.isAlarm && reminderMinutes != null;

  /// Whether it belongs in the list of [day]. A to-do stays until it is
  /// done, from its day on if it has one; a habit rests on the days its
  /// schedule leaves out.
  bool isDueOn(DateTime day) => switch (kind) {
    TaskKind.habit => schedule.isOn(day),
    TaskKind.todo => switch (dueDate) {
      null => true,
      final due => !DateTime(
        day.year,
        day.month,
        day.day,
      ).isBefore(DateTime(due.year, due.month, due.day)),
    },
  };

  /// Whether [day] is the day this to-do is for.
  bool isFor(DateTime day) => switch (dueDate) {
    null => false,
    final due =>
      due.year == day.year && due.month == day.month && due.day == day.day,
  };

  /// The same task for [dueDate]; null takes the day away.
  Task withDueDate(DateTime? dueDate) => Task(
    id: id,
    title: title,
    kind: kind,
    createdAt: createdAt,
    reminderMinutes: reminderMinutes,
    icon: icon,
    schedule: schedule,
    dueDate: dueDate,
    billId: billId,
    headsUp: headsUp,
  );

  /// The same task with what the user can edit replaced. Without
  /// [schedule] the days stay as they are. Words made for the old title do
  /// not fit a new one, so they go with it.
  Task edited({
    required String title,
    required TaskKind kind,
    required int? reminderMinutes,
    required String? icon,
    Schedule? schedule,
    String? headsUp,
  }) => Task(
    id: id,
    title: title,
    kind: kind,
    createdAt: createdAt,
    reminderMinutes: reminderMinutes,
    icon: icon,
    schedule: schedule ?? this.schedule,
    // A habit has no day of its own.
    dueDate: kind == TaskKind.todo ? dueDate : null,
    billId: billId,
    headsUp: headsUp ?? (title == this.title ? this.headsUp : null),
  );
}

/// The order of a day's list: what has a time first, earliest on top, then
/// the rest in the order given. Ticking something off changes nothing here,
/// so it stays where it is.
List<T> inDayOrder<T>(List<T> items, Task Function(T item) taskOf) {
  final timed = [
    for (final (index, item) in items.indexed)
      if (taskOf(item).reminderMinutes case final minutes?)
        (minutes: minutes, index: index, item: item),
  ];
  // Dart's sort is not stable, so equal times fall back to the old place.
  timed.sort((a, b) {
    final byTime = a.minutes.compareTo(b.minutes);
    return byTime != 0 ? byTime : a.index.compareTo(b.index);
  });
  return [
    for (final entry in timed) entry.item,
    for (final item in items)
      if (taskOf(item).reminderMinutes == null) item,
  ];
}

/// A task as it appears in one day's list.
@immutable
class TodayItem {
  const TodayItem({required this.task, required this.isDone, this.streak = 0});

  final Task task;
  final bool isDone;

  /// Consecutive days a habit was done, counting today if done. 0 for to-dos.
  final int streak;

  /// Whether it should have been done by [now], on the day it is for.
  bool isLateAt(DateTime now) {
    final minutes = task.reminderMinutes;
    return minutes != null && !isDone && now.hour * 60 + now.minute > minutes;
  }
}
