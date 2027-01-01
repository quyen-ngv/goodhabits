import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/models/day.dart';
import '../../domain/models/days_off.dart';

/// The days off the user has taken, kept on the phone.
class DaysOffRepository {
  DaysOffRepository({
    required SharedPreferences preferences,
    DateTime Function() clock = DateTime.now,
  }) : _preferences = preferences,
       _clock = clock;

  static const _key = 'days_off';

  final SharedPreferences _preferences;
  final DateTime Function() _clock;

  /// Every stretch of days off, oldest first.
  List<DaysOff> get all => [
    for (final text in _preferences.getStringList(_key) ?? const <String>[])
      ?DaysOff.parse(text),
  ];

  /// Whether the user is taking days off right now.
  bool get isResting {
    final list = all;
    return list.isNotEmpty && list.last.until == null;
  }

  /// Days off from today on, until [end].
  Future<void> start() async {
    if (isResting) return;
    await _save([...all, DaysOff(dayKey(_clock()))]);
  }

  /// Back again: today is an ordinary day.
  Future<void> end() async {
    if (!isResting) return;
    final list = all;
    final current = list.removeLast();
    final yesterday = dayKey(previousDay(_clock()));
    // Ended on the day it began, there was no day off at all.
    if (yesterday.compareTo(current.from) >= 0) {
      list.add(DaysOff(current.from, yesterday));
    }
    await _save(list);
  }

  Future<void> _save(List<DaysOff> list) =>
      _preferences.setStringList(_key, [for (final off in list) '$off']);
}
