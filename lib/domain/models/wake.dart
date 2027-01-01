import 'package:flutter/foundation.dart';

import 'alarm_mission.dart';

/// One alarm that rang and was answered.
@immutable
class Wake {
  const Wake({
    required this.taskId,
    required this.title,
    required this.rangAt,
    required this.seconds,
    required this.mission,
    required this.isEmergency,
  });

  final int taskId;

  /// What the alarm was for, as it was called then.
  final String title;
  final DateTime rangAt;

  /// How long it rang before it was quieted.
  final int seconds;
  final AlarmMission mission;

  /// Whether it was stopped by the emergency way out instead of getting up.
  final bool isEmergency;

  /// Up within a quarter of an hour, by doing what the alarm asked.
  bool get isOnTime => !isEmergency && seconds <= onTimeSeconds;

  static const onTimeSeconds = 15 * 60;
}
