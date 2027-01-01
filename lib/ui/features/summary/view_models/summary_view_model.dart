import 'package:flutter/foundation.dart';

import '../../../../data/repositories/blocker_repository.dart';
import '../../../../data/repositories/garden_repository.dart';
import '../../../../data/repositories/task_repository.dart';
import '../../../../domain/models/blocking.dart';
import '../../../../domain/models/companion_mood.dart';
import '../../../../domain/models/plant.dart';
import '../../../../domain/models/social_progress.dart';

/// How today went: what got done and how the user handled the urge to scroll.
class SummaryViewModel extends ChangeNotifier {
  SummaryViewModel({
    required TaskRepository taskRepository,
    required BlockerRepository blockerRepository,
    required GardenRepository gardenRepository,
    DateTime Function() clock = DateTime.now,
  }) : _taskRepository = taskRepository,
       _blockerRepository = blockerRepository,
       _gardenRepository = gardenRepository,
       _clock = clock;

  final TaskRepository _taskRepository;
  final BlockerRepository _blockerRepository;
  final GardenRepository _gardenRepository;
  final DateTime Function() _clock;

  int _done = 0;
  int _total = 0;
  InterceptCounts _counts = const InterceptCounts();
  SocialProgress _progress = const SocialProgress();
  Garden? _garden;
  bool _isLoading = true;
  bool _hasError = false;
  bool _isDisposed = false;

  int get done => _done;
  int get total => _total;
  InterceptCounts get counts => _counts;

  /// The paused apps: today, against yesterday, and over the last days.
  SocialProgress get progress => _progress;

  Future<Uint8List?> iconFor(String package) =>
      _blockerRepository.iconFor(package);

  /// The last four weeks of plants, oldest first; today is the last one.
  List<DayPlant> get plants => garden.recent(gardenDays);
  Garden get garden => _garden ?? Garden(stepsByDay: const {}, today: _clock());
  bool get isLoading => _isLoading;
  bool get hasError => _hasError;
  CompanionMood get mood => moodFor(done: _done, total: _total);

  Future<void> load() async {
    final today = _clock();
    try {
      final items = await _taskRepository.itemsFor(today);
      _total = items.length;
      _done = items.where((item) => item.isDone).length;
      _counts = await _blockerRepository.countsFor(today);
      _progress = await _blockerRepository.progress();
      _garden = await _gardenRepository.load(today);
      _hasError = false;
    } on Exception catch (error, stackTrace) {
      debugPrint('SummaryViewModel failed: $error\n$stackTrace');
      _hasError = true;
    } finally {
      _isLoading = false;
      // The user may have left before everything was read.
      if (!_isDisposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
