import 'package:companion/data/repositories/task_repository.dart';
import 'package:companion/domain/models/day.dart';
import 'package:companion/domain/models/schedule.dart';
import 'package:companion/domain/models/task.dart';

/// In-memory stand-in for the database-backed repository.
class InMemoryTaskRepository implements TaskRepository {
  final _tasks = <Task>[];
  final _doneDays = <int, Set<String>>{};
  var _nextId = 1;
  bool failNext = false;

  @override
  Future<List<TodayItem>> itemsFor(DateTime day) async {
    if (failNext) {
      failNext = false;
      throw Exception('storage unavailable');
    }
    return [
      for (final task in _tasks)
        // Ticked ahead of its day, it is listed on the day of the tick.
        if (task.isDueOn(day) ||
            (_doneDays[task.id]?.contains(dayKey(day)) ?? false))
          TodayItem(
            task: task,
            isDone: _doneDays[task.id]?.contains(dayKey(day)) ?? false,
          ),
    ];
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
    final task = Task(
      id: _nextId++,
      title: title,
      kind: kind,
      createdAt: DateTime(2026, 1, 1),
      reminderMinutes: reminderMinutes,
      icon: icon,
      schedule: schedule,
      dueDate: dueDate,
      billId: billId,
      headsUp: headsUp,
    );
    _tasks.add(task);
    return task;
  }

  /// Ids of the tasks whose alarm was stopped.
  final silenced = <int>[];

  @override
  Future<Task?> find(int id) async {
    for (final task in _tasks) {
      if (task.id == id) return task;
    }
    return null;
  }

  @override
  Future<void> silenceAlarm(int taskId, {bool asksAgain = false}) async {
    silenced.add(taskId);
    if (asksAgain) askedAgain.add(taskId);
  }

  /// Ids of the tasks that asked for an "are you up?" afterwards.
  final askedAgain = <int>[];

  @override
  Future<void> syncReminders() async {}

  @override
  Future<void> update(Task task) async {
    _tasks[_tasks.indexWhere((old) => old.id == task.id)] = task;
  }

  @override
  Future<void> reorder(List<int> taskIds) async {
    _tasks.sort(
      (a, b) => taskIds.indexOf(a.id).compareTo(taskIds.indexOf(b.id)),
    );
  }

  @override
  Future<void> setDone({
    required int taskId,
    required DateTime day,
    required bool done,
  }) async {
    final days = _doneDays.putIfAbsent(taskId, () => <String>{});
    done ? days.add(dayKey(day)) : days.remove(dayKey(day));
  }

  @override
  Future<void> delete(int taskId) async {
    final index = _tasks.indexWhere((task) => task.id == taskId);
    if (index < 0) return;
    _lastDeleted = (index, _tasks.removeAt(index));
  }

  (int, Task)? _lastDeleted;

  @override
  Future<void> restore(int taskId) async {
    final last = _lastDeleted;
    if (last == null || last.$2.id != taskId) return;
    _lastDeleted = null;
    _tasks.insert(last.$1, last.$2);
  }
}
