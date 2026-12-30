import 'package:flutter/foundation.dart';

import '../../../../data/repositories/garden_repository.dart';
import '../../../../data/repositories/task_repository.dart';
import '../../../../domain/models/companion_mood.dart';
import '../../../../domain/models/plant.dart';
import '../../../../domain/models/task.dart';

class HomeViewModel extends ChangeNotifier {
  HomeViewModel({
    required TaskRepository taskRepository,
    required GardenRepository gardenRepository,
    DateTime Function() clock = DateTime.now,
  }) : _taskRepository = taskRepository,
       _gardenRepository = gardenRepository,
       _clock = clock;

  final TaskRepository _taskRepository;
  final GardenRepository _gardenRepository;
  final DateTime Function() _clock;

  List<TodayItem> _items = const [];
  Garden? _garden;
  int _celebrations = 0;
  bool _isLoading = true;
  bool _hasError = false;

  List<TodayItem> get items => _items;
  bool get isLoading => _isLoading;
  bool get hasError => _hasError;

  DateTime get today => _clock();

  /// The habits that come back every day, in the user's order.
  List<TodayItem> get habits => _of(TaskKind.habit);

  /// The one-off tasks, in the user's order.
  List<TodayItem> get todos => _of(TaskKind.todo);

  List<TodayItem> _of(TaskKind kind) => [
    for (final item in _items)
      if (item.task.kind == kind) item,
  ];

  int get total => _items.length;
  int get doneCount => _items.where((item) => item.isDone).length;
  CompanionMood get mood => moodFor(done: doneCount, total: total);

  /// Everything grown so far. Today's plant gains one step per finished item
  /// and per scroll skipped.
  Garden get garden => _garden ?? Garden(stepsByDay: const {}, today: today);
  DayPlant get plant => garden.todayPlant;

  /// Goes up each time the user finishes an item, so the companion can
  /// celebrate exactly once per finish.
  int get celebrations => _celebrations;

  Future<void> load() => _run(() async {});

  Future<void> add(
    String title,
    TaskKind kind, {
    int? reminderMinutes,
    String? icon,
  }) {
    final trimmed = title.trim();
    if (trimmed.isEmpty) return Future.value();
    return _run(
      () => _taskRepository.add(
        title: trimmed,
        kind: kind,
        reminderMinutes: reminderMinutes,
        icon: icon,
      ),
    );
  }

  /// Saves new values for [item]. A blank title changes nothing.
  Future<void> edit(
    TodayItem item, {
    required String title,
    required TaskKind kind,
    required int? reminderMinutes,
    required String? icon,
  }) {
    final trimmed = title.trim();
    if (trimmed.isEmpty) return Future.value();
    return _run(
      () => _taskRepository.update(
        item.task.edited(
          title: trimmed,
          kind: kind,
          reminderMinutes: reminderMinutes,
          icon: icon,
        ),
      ),
    );
  }

  /// Moves the item at [from] among the items of [kind] to [to], where
  /// both count positions before the move.
  Future<void> reorder(TaskKind kind, int from, int to) {
    final moved = _of(kind);
    moved.insert(to > from ? to - 1 : to, moved.removeAt(from));
    final rest = _of(kind == TaskKind.habit ? TaskKind.todo : TaskKind.habit);
    // Shown at once, so the item stays where the finger left it.
    _items = List.unmodifiable([...moved, ...rest]);
    notifyListeners();
    return _run(
      () => _taskRepository.reorder([for (final item in _items) item.task.id]),
    );
  }

  Future<void> toggle(TodayItem item) => _run(() async {
    await _taskRepository.setDone(
      taskId: item.task.id,
      day: _clock(),
      done: !item.isDone,
    );
    if (!item.isDone) _celebrations++;
  });

  Future<void> delete(TodayItem item) =>
      _run(() => _taskRepository.delete(item.task.id));

  /// Applies [change], then reloads today so the screen always shows what is
  /// stored.
  Future<void> _run(Future<void> Function() change) async {
    try {
      await change();
      final today = _clock();
      _items = List.unmodifiable(await _taskRepository.itemsFor(today));
      _garden = await _gardenRepository.load(today);
      _hasError = false;
    } on Exception catch (error, stackTrace) {
      debugPrint('HomeViewModel failed: $error\n$stackTrace');
      _hasError = true;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
