import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../../data/repositories/blocker_repository.dart';
import '../../../../data/repositories/cutback_repository.dart';
import '../../../../domain/models/cutback.dart';

/// The plan for using the paused apps less, as it stands today.
class CutbackViewModel extends ChangeNotifier {
  CutbackViewModel({
    required CutbackRepository cutbackRepository,
    required BlockerRepository blockerRepository,
  }) : _cutbackRepository = cutbackRepository,
       _blockerRepository = blockerRepository {
    _cutbackRepository.addListener(load);
  }

  final CutbackRepository _cutbackRepository;
  final BlockerRepository _blockerRepository;
  bool _isDisposed = false;

  CutbackPlan? _plan;
  bool _hasApps = false;
  int? _usual;
  int? _guess;
  int? _target;
  bool _isLoading = true;
  bool _hasError = false;

  /// Null when no plan is running.
  CutbackPlan? get plan => _plan;

  /// Whether there is an app to cut down; without one a plan has nothing to
  /// measure.
  bool get hasApps => _hasApps;
  bool get isLoading => _isLoading;
  bool get hasError => _hasError;

  /// What the usual day is offered as where the phone cannot tell, and how
  /// far it can be moved.
  static const firstGuess = 120;
  static const mostMinutes = 480;

  /// Whether the phone only tells roughly how long the apps were used.
  bool get isRough => _blockerRepository.usesSystemShield;

  /// Whether [usual] was measured; if not, the user says what they think.
  bool get isMeasured => _usual != null;

  /// Minutes of a usual day.
  int get usual => _usual ?? _guess ?? firstGuess;

  void setGuess(int minutes) {
    _guess = minutes;
    _target = null;
    notifyListeners();
  }

  /// Minutes a day to end up at.
  int get target => _target ?? Cutback.suggestedTarget(usual);

  void setTarget(int minutes) {
    _target = minutes;
    notifyListeners();
  }

  Future<void> load() async {
    try {
      final plan = await _cutbackRepository.load();
      final hasApps =
          (await _blockerRepository.blockedPackages()).isNotEmpty ||
          (await _blockerRepository.selection()).total > 0;
      // Only an offer needs to know; a running plan has it already.
      _usual = plan == null && hasApps
          ? await _blockerRepository.usualMinutes()
          : null;
      _plan = plan;
      _hasApps = hasApps;
      _hasError = false;
    } on Exception catch (error, stackTrace) {
      debugPrint('CutbackViewModel failed: $error\n$stackTrace');
      _hasError = true;
    }
    _isLoading = false;
    if (!_isDisposed) notifyListeners();
  }

  Future<void> start() => _cutbackRepository.start(
    usual: usual,
    target: target,
    isGuess: !isMeasured,
  );

  Future<void> changeTarget(int minutes) =>
      _cutbackRepository.changeTarget(minutes);

  Future<void> stop() => _cutbackRepository.stop();

  @override
  void dispose() {
    _isDisposed = true;
    _cutbackRepository.removeListener(load);
    super.dispose();
  }
}
