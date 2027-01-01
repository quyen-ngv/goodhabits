import 'package:flutter/foundation.dart';

import 'schedule.dart';

/// What the companion is busy with while a window runs. Each comes with
/// hours that suit most people, so switching one on is enough.
enum BlockWindowKind {
  sleep(startMinutes: 22 * 60 + 30, endMinutes: 7 * 60, weekdays: 127),
  work(startMinutes: 9 * 60, endMinutes: 17 * 60, weekdays: 31),
  study(startMinutes: 19 * 60, endMinutes: 21 * 60, weekdays: 31);

  const BlockWindowKind({
    required this.startMinutes,
    required this.endMinutes,
    required this.weekdays,
  });

  final int startMinutes;
  final int endMinutes;
  final int weekdays;
}

/// Hours in which the paused apps stay shut by themselves, week after week.
@immutable
class BlockWindow {
  const BlockWindow({
    required this.kind,
    required this.startMinutes,
    required this.endMinutes,
    required this.weekdays,
    this.isOn = false,
  });

  /// The window as it is offered: switched off, with the usual hours.
  BlockWindow.suggested(this.kind)
    : startMinutes = kind.startMinutes,
      endMinutes = kind.endMinutes,
      weekdays = kind.weekdays,
      isOn = false;

  /// The shortest window there is: the system on iOS takes none shorter.
  static const minMinutes = 15;

  final BlockWindowKind kind;

  /// Minutes after midnight. An end that is not after the start is on the
  /// next day.
  final int startMinutes;
  final int endMinutes;

  /// The days it starts on, one bit each, as in [Schedule.weekdays].
  final int weekdays;
  final bool isOn;

  /// How long it runs, in minutes.
  int get length =>
      (endMinutes - startMinutes + Duration.minutesPerDay) %
      Duration.minutesPerDay;

  bool hasWeekday(int weekday) => weekdays & (1 << (weekday - 1)) != 0;

  /// When the window that runs at [now] began and when it ends, or null
  /// when none does.
  BlockSpan? spanAt(DateTime now) {
    if (!isOn || length < minMinutes) return null;
    // One that began yesterday may still be running.
    for (final back in const [0, 1]) {
      final day = DateTime(now.year, now.month, now.day - back);
      if (!hasWeekday(day.weekday)) continue;
      final start = _at(day, startMinutes);
      final end = _at(
        endMinutes > startMinutes
            ? day
            : DateTime(day.year, day.month, day.day + 1),
        endMinutes,
      );
      if (!now.isBefore(start) && now.isBefore(end)) {
        return BlockSpan(kind: kind, start: start, end: end);
      }
    }
    return null;
  }

  static DateTime _at(DateTime day, int minutes) =>
      DateTime(day.year, day.month, day.day, minutes ~/ 60, minutes % 60);

  BlockWindow copyWith({
    int? startMinutes,
    int? endMinutes,
    int? weekdays,
    bool? isOn,
  }) => BlockWindow(
    kind: kind,
    startMinutes: startMinutes ?? this.startMinutes,
    endMinutes: endMinutes ?? this.endMinutes,
    weekdays: weekdays ?? this.weekdays,
    isOn: isOn ?? this.isOn,
  );

  /// The same window with [weekday] on or off. The last day left stays.
  BlockWindow toggleWeekday(int weekday) {
    final next = weekdays ^ (1 << (weekday - 1));
    return next & Schedule.everyDay == 0 ? this : copyWith(weekdays: next);
  }

  Map<String, Object> toJson() => {
    'kind': kind.name,
    'start': startMinutes,
    'end': endMinutes,
    'weekdays': weekdays,
    'on': isOn,
  };

  /// Reads what [toJson] wrote, or null when it makes no sense.
  static BlockWindow? fromJson(Object? json) {
    if (json is! Map) return null;
    final kind = BlockWindowKind.values.asNameMap()[json['kind']];
    final start = json['start'];
    final end = json['end'];
    final weekdays = json['weekdays'];
    if (kind == null || start is! int || end is! int || weekdays is! int) {
      return null;
    }
    return BlockWindow(
      kind: kind,
      startMinutes: start % Duration.minutesPerDay,
      endMinutes: end % Duration.minutesPerDay,
      weekdays: weekdays & Schedule.everyDay,
      isOn: json['on'] == true,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is BlockWindow &&
      other.kind == kind &&
      other.startMinutes == startMinutes &&
      other.endMinutes == endMinutes &&
      other.weekdays == weekdays &&
      other.isOn == isOn;

  @override
  int get hashCode =>
      Object.hash(kind, startMinutes, endMinutes, weekdays, isOn);
}

/// One run of a [BlockWindow]: from when until when.
@immutable
class BlockSpan {
  const BlockSpan({required this.kind, required this.start, required this.end});

  final BlockWindowKind kind;
  final DateTime start;
  final DateTime end;
}

/// The run that holds the apps shut at [now]: of several at once, the one
/// that lasts longest. Null when none runs.
BlockSpan? activeSpan(Iterable<BlockWindow> windows, DateTime now) {
  BlockSpan? longest;
  for (final window in windows) {
    final span = window.spanAt(now);
    if (span == null) continue;
    if (longest == null || span.end.isAfter(longest.end)) longest = span;
  }
  return longest;
}
