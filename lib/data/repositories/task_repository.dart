import '../../domain/models/task.dart';

/// Single source of truth for to-dos, habits and what was done on which day.
abstract interface class TaskRepository {
  /// Everything that belongs in [day]'s list, in the user's own order: all
  /// habits, plus to-dos that are still open or were finished on that day.
  Future<List<TodayItem>> itemsFor(DateTime day);

  /// Adds a task at the end of the list. With [reminderMinutes] (minutes
  /// after midnight) it also gets a daily reminder.
  Future<Task> add({
    required String title,
    required TaskKind kind,
    int? reminderMinutes,
    String? icon,
  });

  /// Saves the edited [task] and moves its reminder along with it.
  Future<void> update(Task task);

  /// Puts the tasks in the order of [taskIds].
  Future<void> reorder(List<int> taskIds);

  Future<void> setDone({
    required int taskId,
    required DateTime day,
    required bool done,
  });

  Future<void> delete(int taskId);
}
