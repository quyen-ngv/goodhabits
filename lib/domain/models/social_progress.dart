import 'package:flutter/foundation.dart';

import 'blocking.dart';

/// Days the overview looks back on, today included.
const progressDays = 7;

/// One paused app today.
@immutable
class AppUse {
  const AppUse({
    required this.package,
    required this.label,
    this.seconds = 0,
    this.secondsBefore,
    this.walks = 0,
    this.opens = 0,
  });

  final String package;
  final String label;

  /// Seconds in front today.
  final int seconds;

  /// Seconds in front yesterday up to the same time of day; null where the
  /// system does not tell.
  final int? secondsBefore;

  /// Times the user walked away from it today.
  final int walks;

  /// Times the user opened it anyway today.
  final int opens;
}

/// How the user is doing with the paused apps: today, against yesterday,
/// and over the last days.
@immutable
class SocialProgress {
  const SocialProgress({
    this.hasTimes = false,
    this.seconds = 0,
    this.secondsBefore,
    this.week = const [],
    this.today = const InterceptCounts(),
    this.yesterday = const InterceptCounts(),
    this.waitedSeconds = 0,
    this.apps = const [],
  });

  /// Whether this phone tells how long apps were used.
  final bool hasTimes;

  /// Seconds on the paused apps today.
  final int seconds;

  /// The same for yesterday up to this time of day: a fair comparison at
  /// any hour. Null where the system does not tell.
  final int? secondsBefore;

  /// Seconds on each of the last [progressDays] days, oldest first; today
  /// is the last one.
  final List<int> week;

  final InterceptCounts today;

  /// The whole of yesterday.
  final InterceptCounts yesterday;

  /// Seconds spent waiting at the pause today.
  final int waitedSeconds;

  /// Most used first.
  final List<AppUse> apps;

  int get walks => today.resisted;
  int get opens => today.continued + today.emergency;

  /// One visit not made for each time walked away: an estimate.
  int get savedSeconds => walks * passMinutes * 60;

  /// Today against yesterday at this hour, in seconds; below zero is less.
  int? get change => secondsBefore == null ? null : seconds - secondsBefore!;

  /// Seconds a day over the days before today that have any; null when
  /// there are none yet.
  int? get averageSeconds {
    if (week.length < 2) return null;
    final used = week.take(week.length - 1).where((day) => day > 0).toList();
    if (used.isEmpty) return null;
    return used.reduce((a, b) => a + b) ~/ used.length;
  }
}

/// [seconds] as a short span, such as `23m` or `1h 5m`, with the given
/// unit signs.
String spanText(int seconds, {required String minute, required String hour}) {
  if (seconds > 0 && seconds < 60) return '<1$minute';
  final minutes = seconds ~/ 60;
  if (minutes < 60) return '$minutes$minute';
  final rest = minutes % 60;
  final hours = minutes ~/ 60;
  return rest == 0 ? '$hours$hour' : '$hours$hour $rest$minute';
}
