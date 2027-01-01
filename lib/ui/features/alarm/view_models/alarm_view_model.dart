import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../../../data/repositories/task_repository.dart';
import '../../../../data/repositories/wake_repository.dart';
import '../../../../domain/models/alarm_mission.dart';
import '../../../../domain/models/puzzle.dart';
import '../../../../domain/models/wake.dart';

/// An alarm that is ringing. It goes quiet once its [mission] is done: a
/// button held, the phone shaken, a few steps walked, pictures matched,
/// sums worked out, or a code scanned.
class AlarmViewModel extends ChangeNotifier {
  AlarmViewModel({
    required this.taskId,
    required TaskRepository taskRepository,
    WakeRepository? wakeRepository,
    AlarmMission mission = AlarmMission.standard,
    String? scanCode,
    DateTime Function() clock = DateTime.now,
    Random? random,
    this.isTest = false,
    bool asksAwake = false,
    String title = '',
  }) : _title = title,
       _asksAwake = asksAwake,
       _taskRepository = taskRepository,
       _wakeRepository = wakeRepository,
       _clock = clock,
       _random = random ?? Random(),
       _fallback = mission,
       _mission = mission,
       _scanCode = scanCode,
       _rangAt = clock() {
    _start();
  }

  final int taskId;

  /// A try-out from the item sheet: the same mission, nothing rings and
  /// nothing is saved.
  final bool isTest;
  final bool _asksAwake;
  bool _wasEmergency = false;

  /// Whether the user will be asked in a few minutes if they are up.
  bool get asksAgain => _asksAwake && !isTest && !_wasEmergency;

  final TaskRepository _taskRepository;
  final WakeRepository? _wakeRepository;
  final DateTime Function() _clock;
  final Random _random;
  final DateTime _rangAt;

  /// The mission from the settings, for an alarm that names none.
  final AlarmMission _fallback;

  AlarmMission _mission;
  String? _scanCode;
  PuzzleLevel _level = PuzzleLevel.hard;
  int _matchCount = _matchMost;
  Puzzle? _puzzle;
  MatchRound? _match;
  String _title;
  int _progress = 0;
  int _wrongs = 0;
  bool _wasWrong = false;
  bool _wasEased = false;
  bool _isFinished = false;
  bool _isBusy = false;

  static const _matchMost = 6;
  static const _matchFewest = 3;

  /// What the alarm is for; empty until loaded.
  String get title => _title;

  AlarmMission get mission => _mission;

  /// The sum on screen, for a mission of sums.
  Puzzle? get puzzle => _puzzle;

  /// The pictures on screen, for the matching mission.
  MatchRound? get match => _match;

  /// How much of the mission is done: right answers, shakes or steps.
  int get progress => _progress;

  /// How much of it there is to do.
  int get goal => AlarmGoal.of(_mission);

  /// Whether the last answer was wrong. What was done so far stays.
  bool get wasWrong => _wasWrong;

  /// Whether the questions were just made easier after wrong answers.
  bool get wasEased => _wasEased;

  /// Whether the alarm has been turned off.
  bool get isFinished => _isFinished;

  /// Whether it was turned off without doing what it asked for.
  bool get wasEmergency => _wasEmergency;

  DateTime get now => _clock();

  /// Sets up what [_mission] shows first.
  void _start() {
    _progress = 0;
    _wrongs = 0;
    _wasWrong = false;
    _wasEased = false;
    _level = switch (_mission) {
      AlarmMission.mathEasy => PuzzleLevel.easy,
      AlarmMission.mathMedium => PuzzleLevel.medium,
      _ => PuzzleLevel.hard,
    };
    _matchCount = _matchMost;
    _next();
  }

  void _next() {
    _puzzle = _mission.isMath ? nextPuzzle(_random, level: _level) : null;
    _match = _mission == AlarmMission.match
        ? nextMatch(_random, count: _matchCount)
        : null;
  }

  Future<void> load() async {
    if (isTest) return;
    try {
      final task = await _taskRepository.find(taskId);
      if (task != null) {
        _title = task.title;
        final mission = task.schedule.mission ?? _fallback;
        _scanCode = task.schedule.scanCode;
        // A scan with no code to scan for could never be done.
        final usable = mission == AlarmMission.scan && _scanCode == null
            ? AlarmMission.standard
            : mission;
        if (usable != _mission && _progress == 0) {
          _mission = usable;
          _start();
        }
      }
    } on Exception catch (error) {
      debugPrint('AlarmViewModel: no task: $error');
    }
    notifyListeners();
  }

  /// Takes [option] as the answer to the sum or the pictures on screen.
  /// A wrong one costs nothing that was done; two in a row make the next
  /// question easier.
  Future<void> answer(int option) async {
    if (_isFinished || _isBusy || !_mission.hasRounds) return;
    final right = _mission.isMath ? _puzzle!.answer : _match!.target;
    _wasEased = false;
    if (option != right) {
      _wasWrong = true;
      _wrongs++;
      if (_wrongs >= AlarmGoal.wrongsToEase) {
        _wrongs = 0;
        _wasEased = _ease();
      }
      _next();
      notifyListeners();
      return;
    }
    _wasWrong = false;
    _wrongs = 0;
    await _advance();
  }

  /// One step easier. False when it is as easy as it gets.
  bool _ease() {
    if (_mission.isMath) {
      if (_level == PuzzleLevel.easy) return false;
      _level = _level.easier;
      return true;
    }
    if (_matchCount <= _matchFewest) return false;
    _matchCount--;
    return true;
  }

  /// One shake or one step, as the phone felt it.
  Future<void> addMotion() async {
    if (_mission != AlarmMission.shake && _mission != AlarmMission.steps) {
      return;
    }
    await _advance();
  }

  /// The button was held for as long as it asks.
  Future<void> holdDone() async {
    if (_mission == AlarmMission.hold) await _advance();
  }

  /// A code the camera read. Only the one chosen for this alarm counts.
  Future<void> scanned(String code) async {
    if (_mission != AlarmMission.scan || _isFinished || _isBusy) return;
    if (code != _scanCode) {
      if (!_wasWrong) {
        _wasWrong = true;
        notifyListeners();
      }
      return;
    }
    _wasWrong = false;
    await _advance();
  }

  /// Changes to matching pictures, for a phone that cannot feel motion or
  /// may not use the camera, and for a code that is not at hand.
  void fallBack() {
    if (_isFinished || _isBusy || !_mission.needsHardware) return;
    _mission = AlarmMission.match;
    _start();
    notifyListeners();
  }

  Future<void> _advance() async {
    if (_isFinished || _isBusy) return;
    _progress++;
    if (_progress < goal) {
      _next();
      notifyListeners();
      return;
    }
    _isBusy = true;
    notifyListeners();
    if (!isTest) {
      try {
        await _taskRepository.silenceAlarm(taskId, asksAgain: _asksAwake);
        // Getting up for it is the thing the item asked for.
        await _taskRepository.setDone(
          taskId: taskId,
          day: _clock(),
          done: true,
        );
      } on Exception catch (error, stackTrace) {
        debugPrint('AlarmViewModel: stopping failed: $error\n$stackTrace');
      }
      await _record(isEmergency: false);
    }
    _isFinished = true;
    notifyListeners();
  }

  /// The way out for a real emergency: the ringing stops, the item stays
  /// open and nobody asks again.
  Future<void> dismiss() async {
    if (_isFinished || _isBusy) return;
    _isBusy = true;
    _wasEmergency = true;
    if (!isTest) {
      try {
        await _taskRepository.silenceAlarm(taskId);
      } on Exception catch (error, stackTrace) {
        debugPrint('AlarmViewModel: dismissing failed: $error\n$stackTrace');
      }
      await _record(isEmergency: true);
    }
    _isFinished = true;
    notifyListeners();
  }

  Future<void> _record({required bool isEmergency}) async {
    try {
      await _wakeRepository?.add(
        Wake(
          taskId: taskId,
          title: _title,
          rangAt: _rangAt,
          seconds: _clock().difference(_rangAt).inSeconds.clamp(0, 86400),
          mission: _mission,
          isEmergency: isEmergency,
        ),
      );
    } on Exception catch (error) {
      debugPrint('AlarmViewModel: the wake was not noted: $error');
    }
  }
}
