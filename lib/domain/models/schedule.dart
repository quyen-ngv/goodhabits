import 'package:flutter/foundation.dart';

import 'alarm_mission.dart';
import 'day.dart';

/// On which days an item is due and whether its time rings as an alarm.
@immutable
class Schedule {
  const Schedule({
    this.weekdays = everyDay,
    this.skipDays = const {},
    this.isAlarm = false,
    this.mission,
    this.scanCode,
  });

  /// All seven bits of [weekdays].
  static const everyDay = 127;

  /// One bit for each day of the week: bit 0 is Monday, bit 6 is Sunday.
  final int weekdays;

  /// Single dates, as day keys, on which the item rests.
  final Set<String> skipDays;

  /// Whether the phone rings at the item's time until a few puzzles are
  /// solved, instead of showing a quiet reminder.
  final bool isAlarm;

  /// What quiets this alarm, or null for the one chosen in the settings.
  final AlarmMission? mission;

  /// The barcode or QR code that quiets it, for [AlarmMission.scan].
  final String? scanCode;

  /// Nothing chosen means every day: an item due on no day is never meant.
  int get _days => weekdays & everyDay == 0 ? everyDay : weekdays & everyDay;

  bool get isEveryDay => _days == everyDay;

  /// Whether [weekday] is chosen, with Monday as 1 as in [DateTime.weekday].
  bool hasWeekday(int weekday) => _days & (1 << (weekday - 1)) != 0;

  /// Whether the item is due on [day].
  bool isOn(DateTime day) =>
      hasWeekday(day.weekday) && !skipDays.contains(dayKey(day));

  /// Whether a rest day is still ahead, seen from [today].
  bool hasSkipFrom(DateTime today) {
    final key = dayKey(today);
    return skipDays.any((day) => day.compareTo(key) >= 0);
  }

  /// Whether a rest day still ahead of [today] falls on [weekday].
  bool skipsWeekdayFrom(int weekday, DateTime today) {
    final key = dayKey(today);
    return skipDays.any(
      (day) =>
          day.compareTo(key) >= 0 && DateTime.parse(day).weekday == weekday,
    );
  }

  /// The same schedule with [weekday] switched on or off. The last day left
  /// cannot be switched off.
  Schedule toggleWeekday(int weekday) {
    final next = _days ^ (1 << (weekday - 1));
    return next == 0 ? this : copyWith(weekdays: next);
  }

  /// The same schedule with [day] as a rest day, or no longer one.
  Schedule toggleSkip(DateTime day) {
    final key = dayKey(day);
    return copyWith(
      skipDays: skipDays.contains(key)
          ? ({...skipDays}..remove(key))
          : {...skipDays, key},
    );
  }

  Schedule copyWith({int? weekdays, Set<String>? skipDays, bool? isAlarm}) =>
      Schedule(
        weekdays: weekdays ?? this.weekdays,
        skipDays: skipDays ?? this.skipDays,
        isAlarm: isAlarm ?? this.isAlarm,
        mission: mission,
        scanCode: scanCode,
      );

  /// The same schedule quieted by [mission]; null goes back to the one in
  /// the settings. [scanCode] is kept only for a mission that scans.
  Schedule withMission(AlarmMission? mission, {String? scanCode}) => Schedule(
    weekdays: weekdays,
    skipDays: skipDays,
    isAlarm: isAlarm,
    mission: mission,
    scanCode: mission == AlarmMission.scan ? scanCode : null,
  );

  @override
  bool operator ==(Object other) =>
      other is Schedule &&
      other._days == _days &&
      other.isAlarm == isAlarm &&
      other.mission == mission &&
      other.scanCode == scanCode &&
      setEquals(other.skipDays, skipDays);

  @override
  int get hashCode => Object.hash(_days, isAlarm, skipDays.length);
}
