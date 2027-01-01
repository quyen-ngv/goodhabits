import '../../domain/models/schedule.dart';
import '../../domain/models/task.dart';

/// Single source of truth for to-dos, habits and what was done on which day.
abstract interface class TaskRepository {
  /// Everything that belongs in [day]'s list, in the user's own order: the
  /// habits due on that day, plus to-dos that are still open or were
  /// finished on that day.
  Future<List<TodayItem>> itemsFor(DateTime day);

  /// Adds a task at the end of the list. With [reminderMinutes] (minutes
  /// after midnight) it also gets a daily reminder. A to-do with a
  /// [dueDate] waits out of sight until that day. [billId] is the bill it is
  /// a payment of, and [headsUp] what the companion writes shortly before
  /// it is due.
  Future<Task> add({
    required String title,
    required TaskKind kind,
    int? reminderMinutes,
    String? icon,
    Schedule schedule,
    DateTime? dueDate,
    int? billId,
    String? headsUp,
  });

  /// The task with [id], or null when it is gone.
  Future<Task?> find(int id);

  /// Stops the alarm of [taskId] that is ringing and keeps its next ones.
  /// With [asksAgain] the user is asked a little later whether they are
  /// really up.
  Future<void> silenceAlarm(int taskId, {bool asksAgain = false});

  /// Brings the reminders that depend on the date up to date: those with
  /// rest days are set a few days ahead only, and the companion writes
  /// about one day at a time.
  Future<void> syncReminders();

  /// Saves the edited [task] and moves its reminder along with it.
  Future<void> update(Task task);

  /// Puts the tasks in the order of [taskIds].
  Future<void> reorder(List<int> taskIds);

  /// Ticks the task off or opens it again. The payment of a bill is noted
  /// as an expense with it, and taken back with it.
  Future<void> setDone({
    required int taskId,
    required DateTime day,
    required bool done,
  });

  Future<void> delete(int taskId);

  /// Brings back the task [taskId] as it was before it was deleted, with
  /// its place, its reminder and the days it was done. Only the last one
  /// deleted can come back; does nothing for any other.
  Future<void> restore(int taskId);
}
