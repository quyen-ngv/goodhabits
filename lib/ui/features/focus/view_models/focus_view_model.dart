import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../data/repositories/craft_repository.dart';
import '../../../../data/repositories/focus_repository.dart';
import '../../../../data/services/surface_service.dart';
import '../../../../domain/models/craft.dart';

/// Where a focus session stands.
enum FocusStage {
  /// Choosing how long.
  idle,

  /// Counting down.
  running,

  /// Counted down to the end and saved.
  done,

  /// Ended early because the user went to another app. The minutes are not
  /// saved; the half-done thing waits for the next session.
  left,
}

/// A stretch of time with the phone put aside: the user picks how long, and
/// the companion keeps them company, making something by hand, until the
/// time is up.
class FocusViewModel extends ChangeNotifier {
  FocusViewModel({
    required FocusRepository focusRepository,
    CraftRepository? craftRepository,
    SurfaceService? surfaceService,
    SharedPreferences? preferences,
    Future<void> Function(DateTime? endsAt)? onEndChanged,
    DateTime Function() clock = DateTime.now,
  }) : _focusRepository = focusRepository,
       _crafts = craftRepository,
       _onEndChanged = onEndChanged,
       _surfaceService = surfaceService,
       _preferences = preferences,
       _clock = clock {
    _restore();
  }

  static const _endsKey = 'focus_ends_at';
  static const _minutesKey = 'focus_minutes';

  final SharedPreferences? _preferences;

  /// Told when a session will end, so a notice can say so with the app
  /// closed, and null when that no longer holds.
  final Future<void> Function(DateTime? endsAt)? _onEndChanged;

  void _announce(DateTime? endsAt) {
    _onEndChanged
        ?.call(endsAt)
        .catchError(
          (Object error) =>
              debugPrint('FocusViewModel: no notice of the end: $error'),
        );
  }

  /// Picks up the session that was running when the app was last closed:
  /// still running if its time is not up, and counted if it is. Without
  /// one, any lock left behind is let go.
  void _restore() {
    final ends = _preferences?.getInt(_endsKey);
    final minutes = _preferences?.getInt(_minutesKey);
    if (ends == null || minutes == null) {
      _lockUntil(null);
      return;
    }
    _minutes = minutes;
    _endsAt = DateTime.fromMillisecondsSinceEpoch(ends);
    _stage = FocusStage.running;
    // The thing in hand stays; only a session from before there were any
    // gets a new one.
    _crafts?.start();
    if (remaining > Duration.zero) {
      _lockUntil(_endsAt);
      _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    } else {
      _tick();
    }
  }

  final SurfaceService? _surfaceService;

  /// Keeps the paused apps shut until [until], or lets them go.
  Future<void> _lockUntil(DateTime? until) async {
    try {
      await _surfaceService?.setFocusUntil(until);
    } on Exception catch (error) {
      debugPrint('FocusViewModel: lock not set: $error');
    }
  }

  /// Time left while a session runs, or null. The pause screen waits this
  /// long before a paused app can be opened.
  Duration? get runningRemaining =>
      _stage == FocusStage.running ? remaining : null;

  /// The lengths offered, in minutes.
  static const choices = [15, 25, 45, 60];

  /// Being away this long with the screen on ends the session. Shorter
  /// than that is a glance at a notification.
  static const grace = Duration(seconds: 15);

  final FocusRepository _focusRepository;
  final CraftRepository? _crafts;
  final DateTime Function() _clock;

  Timer? _timer;
  FocusStage _stage = FocusStage.idle;
  int _minutes = 25;
  DateTime? _endsAt;
  DateTime? _leftAt;
  int _sessions = 0;
  int _minutesToday = 0;
  int? _finishedCraft;

  FocusStage get stage => _stage;

  /// What the companion has made so far, or null where nothing is made.
  CraftShelf? get shelf => _crafts?.shelf;

  /// The thing finished by the session that is done, until the next one.
  int? get finishedCraft => _finishedCraft;

  /// How far the thing in hand is, from 0 to 1.
  double get craftProgress =>
      shelf?.progress(_stage == FocusStage.running ? progress : 0) ?? 0;

  /// Length of the session, chosen or running.
  int get minutes => _minutes;

  /// Sessions finished today and their minutes together.
  int get sessions => _sessions;
  int get minutesToday => _minutesToday;

  /// Time left of the running session.
  Duration get remaining => _remainingAt(_clock());

  Duration _remainingAt(DateTime time) {
    final end = _endsAt;
    if (end == null) return Duration(minutes: _minutes);
    final left = end.difference(time);
    return left.isNegative ? Duration.zero : left;
  }

  /// How much of the session is behind, from 0 to 1.
  double get progress => _progressAt(_clock());

  double _progressAt(DateTime time) =>
      1 -
      _remainingAt(time).inMilliseconds /
          (_minutes * Duration.millisecondsPerMinute);

  Future<void> load() async {
    try {
      final totals = await _focusRepository.totalsFor(_clock());
      _sessions = totals.sessions;
      _minutesToday = totals.minutes;
    } on Exception catch (error) {
      debugPrint('FocusViewModel: no totals: $error');
    }
    notifyListeners();
  }

  void choose(int minutes) {
    if (_stage == FocusStage.running) return;
    _minutes = minutes;
    notifyListeners();
  }

  void start() {
    _stage = FocusStage.running;
    _finishedCraft = null;
    _crafts?.start();
    _endsAt = _clock().add(Duration(minutes: _minutes));
    _lockUntil(_endsAt);
    _announce(_endsAt);
    _preferences?.setInt(_endsKey, _endsAt!.millisecondsSinceEpoch);
    _preferences?.setInt(_minutesKey, _minutes);
    _leftAt = null;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    notifyListeners();
  }

  /// The user ended the session; it is not counted, and the thing in hand
  /// stays half done.
  void stop() {
    _putDown(_clock());
    _end(FocusStage.idle);
  }

  /// Leaves the thing in hand as far as it was at [time].
  void _putDown(DateTime time) {
    if (_stage == FocusStage.running) _crafts?.stop(_progressAt(time));
  }

  /// Back to choosing, after a session that finished or was left.
  void reset() {
    _finishedCraft = null;
    _end(FocusStage.idle);
  }

  /// The app went out of sight. [isScreenOn] tells a locked phone, which is
  /// just what a focus session wants, from a switch to another app.
  void onHidden({required bool isScreenOn}) {
    if (_stage != FocusStage.running) return;
    _leftAt = isScreenOn ? _clock() : null;
  }

  /// The app is in sight again.
  Future<void> onShown() async {
    final leftAt = _leftAt;
    _leftAt = null;
    if (_stage != FocusStage.running) return;
    if (leftAt != null && _clock().difference(leftAt) > grace) {
      _putDown(leftAt);
      _end(FocusStage.left);
      return;
    }
    await _tick();
  }

  Future<void> _tick() async {
    if (_stage != FocusStage.running) return;
    if (remaining > Duration.zero) {
      notifyListeners();
      return;
    }
    _finishedCraft = _crafts?.finish();
    _end(FocusStage.done);
    try {
      await _focusRepository.add(_minutes);
    } on Exception catch (error, stackTrace) {
      debugPrint('FocusViewModel: saving failed: $error\n$stackTrace');
    }
    await load();
  }

  void _end(FocusStage stage) {
    _timer?.cancel();
    _timer = null;
    _endsAt = null;
    _preferences?.remove(_endsKey);
    _preferences?.remove(_minutesKey);
    _lockUntil(null);
    // A session that ran to its end has said so already.
    if (stage != FocusStage.done) _announce(null);
    _stage = stage;
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
