import 'package:companion/data/repositories/task_repository.dart';
import 'package:companion/domain/models/day.dart';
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
  }) async {
    final task = Task(
      id: _nextId++,
      title: title,
      kind: kind,
      createdAt: DateTime(2026, 1, 1),
      reminderMinutes: reminderMinutes,
      icon: icon,
    );
    _tasks.add(task);
    return task;
  }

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
    _tasks.removeWhere((task) => task.id == taskId);
    _doneDays.remove(taskId);
  }
}
