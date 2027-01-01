import 'package:shared_preferences/shared_preferences.dart';

/// Catches the way around a pause: taking an app off the list, using it,
/// and putting it back. Each time that happens the waits get longer for a
/// day.
class PenaltyRepository {
  PenaltyRepository(
    this._preferences, {
    DateTime Function() clock = DateTime.now,
  }) : _clock = clock;

  static const _factorKey = 'penalty_factor';
  static const _untilKey = 'penalty_until';

  /// Putting an app back sooner than this is undoing a slip of the finger.
  /// Kept short, so that it cannot be used to slip into the app and back.
  static const undoWindow = Duration(seconds: 30);

  /// Putting an app back within this long of taking it off counts, and a
  /// penalty lasts this long.
  static const window = Duration(hours: 24);

  /// The waits never get longer than this many times the usual.
  static const maxFactor = 4;

  final SharedPreferences _preferences;
  final DateTime Function() _clock;

  /// How many times longer the waits are now: 1 when there is no penalty.
  int get factor {
    final until = _preferences.getInt(_untilKey) ?? 0;
    if (_clock().millisecondsSinceEpoch >= until) return 1;
    return (_preferences.getInt(_factorKey) ?? 1).clamp(1, maxFactor);
  }

  /// When the penalty ends, or null when there is none.
  DateTime? get until => factor > 1
      ? DateTime.fromMillisecondsSinceEpoch(_preferences.getInt(_untilKey)!)
      : null;

  /// Call when an app is put on the list that was taken off it at
  /// [removedAt], as the history of the list says. Returns the new factor
  /// when this was the way around a pause, or null when it was not.
  Future<int?> judge(DateTime? removedAt) async {
    if (removedAt == null) return null;
    final away = _clock().difference(removedAt);
    if (away < undoWindow || away > window) return null;
    final next = (factor * 2).clamp(2, maxFactor);
    await _preferences.setInt(_factorKey, next);
    await _preferences.setInt(
      _untilKey,
      _clock().add(window).millisecondsSinceEpoch,
    );
    return next;
  }
}
