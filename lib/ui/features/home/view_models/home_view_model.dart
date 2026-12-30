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

  Future<void> add(String title, TaskKind kind, {int? reminderMinutes}) {
    final trimmed = title.trim();
    if (trimmed.isEmpty) return Future.value();
    return _run(
      () => _taskRepository.add(
        title: trimmed,
        kind: kind,
        reminderMinutes: reminderMinutes,
      ),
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
