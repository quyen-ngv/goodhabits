import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../../data/repositories/blocker_repository.dart';
import '../../../../data/repositories/garden_repository.dart';
import '../../../../data/repositories/task_repository.dart';
import '../../../../domain/models/blocking.dart';
import '../../../../domain/models/plant.dart';
import '../../../../domain/models/task.dart';

/// The moment the companion steps in front of an app the user wants to use
/// less: offer something from the list, and make "open anyway" wait.
class InterceptViewModel extends ChangeNotifier {
  InterceptViewModel({
    required this.package,
    required BlockerRepository blockerRepository,
    required TaskRepository taskRepository,
    required GardenRepository gardenRepository,
    DateTime Function() clock = DateTime.now,
  }) : _blockerRepository = blockerRepository,
       _taskRepository = taskRepository,
       _gardenRepository = gardenRepository,
       _clock = clock;

  static const _maxSuggestions = 3;

  final String package;
  final BlockerRepository _blockerRepository;
  final TaskRepository _taskRepository;
  final GardenRepository _gardenRepository;
  final DateTime Function() _clock;

  Timer? _timer;
  String _appLabel = '';
  List<TodayItem> _suggestions = const [];
  int _steps = 0;
  int _secondsLeft = interceptWaitSeconds;
  bool _isBusy = false;
  bool _isDisposed = false;

  /// Display name of the app; empty until loaded.
  String get appLabel => _appLabel;

  /// Open items from today's list the user could do instead.
  List<TodayItem> get suggestions => _suggestions;

  /// Today's plant as it is now; walking away adds a step to it.
  DayPlant get plant => DayPlant(day: _clock(), steps: _steps);

  int get secondsLeft => _secondsLeft;
  bool get canContinue => _secondsLeft == 0 && !_isBusy;

  Future<void> load() async {
    _startCountdown();
    try {
      _appLabel = await _blockerRepository.labelFor(package);
      final today = _clock();
      final items = await _taskRepository.itemsFor(today);
      _steps = (await _gardenRepository.load(today)).todayPlant.steps;
      _suggestions = List.unmodifiable(
        items.where((item) => !item.isDone).take(_maxSuggestions),
      );
    } on Exception catch (error, stackTrace) {
      // The screen still works without a name or suggestions.
      debugPrint('InterceptViewModel failed: $error\n$stackTrace');
      if (_appLabel.isEmpty) _appLabel = package;
    }
    // The user may already have chosen and left while this was loading.
    if (!_isDisposed) notifyListeners();
  }

  /// The user picked something from the list instead.
  Future<void> resist() => _once(() => _blockerRepository.resist(package));

  /// The user walks away without opening the app.
  Future<void> leave() => _once(() => _blockerRepository.leave(package));

  /// The user opens the app anyway for a few minutes.
  Future<void> continueAnyway() =>
      _once(() => _blockerRepository.continueTo(package));

  /// Guards against a double tap recording the same choice twice.
  Future<void> _once(Future<void> Function() choice) async {
    if (_isBusy) return;
    _isBusy = true;
    _timer?.cancel();
    notifyListeners();
    await choice();
  }

  void _startCountdown() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _secondsLeft--;
      if (_secondsLeft <= 0) {
        _secondsLeft = 0;
        timer.cancel();
      }
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _isDisposed = true;
    _timer?.cancel();
    super.dispose();
  }
}
