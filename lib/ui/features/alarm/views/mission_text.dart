import 'package:flutter/material.dart';

import '../../../../domain/models/alarm_mission.dart';
import '../../../../l10n/app_localizations.dart';

/// The picture, the name and the one-line explanation of each mission.
extension MissionText on AlarmMission {
  IconData get icon => switch (this) {
    AlarmMission.hold => Icons.touch_app_rounded,
    AlarmMission.shake => Icons.vibration_rounded,
    AlarmMission.steps => Icons.directions_walk_rounded,
    AlarmMission.match => Icons.category_rounded,
    AlarmMission.mathEasy ||
    AlarmMission.mathMedium ||
    AlarmMission.mathHard => Icons.calculate_rounded,
    AlarmMission.scan => Icons.qr_code_scanner_rounded,
  };

  String label(AppLocalizations l10n) => switch (this) {
    AlarmMission.hold => l10n.missionHold,
    AlarmMission.shake => l10n.missionShake,
    AlarmMission.steps => l10n.missionSteps,
    AlarmMission.match => l10n.missionMatch,
    AlarmMission.mathEasy => '${l10n.missionMath} · ${l10n.missionMathEasy}',
    AlarmMission.mathMedium =>
      '${l10n.missionMath} · ${l10n.missionMathMedium}',
    AlarmMission.mathHard => '${l10n.missionMath} · ${l10n.missionMathHard}',
    AlarmMission.scan => l10n.missionScan,
  };

  String body(AppLocalizations l10n) => switch (this) {
    AlarmMission.hold => l10n.missionHoldBody(AlarmGoal.holdSeconds),
    AlarmMission.shake => l10n.missionShakeBody(AlarmGoal.shakes),
    AlarmMission.steps => l10n.missionStepsBody(AlarmGoal.steps),
    AlarmMission.match => l10n.missionMatchBody(AlarmGoal.rounds),
    AlarmMission.mathEasy ||
    AlarmMission.mathMedium ||
    AlarmMission.mathHard => l10n.missionMathBody(AlarmGoal.rounds),
    AlarmMission.scan => l10n.missionScanBody,
  };

  /// What the ringing screen says to do.
  String hint(AppLocalizations l10n) => switch (this) {
    AlarmMission.hold => l10n.alarmHoldHint,
    AlarmMission.shake => l10n.alarmShakeHint,
    AlarmMission.steps => l10n.alarmStepsHint,
    AlarmMission.match => l10n.alarmMatchHint,
    AlarmMission.mathEasy ||
    AlarmMission.mathMedium ||
    AlarmMission.mathHard => l10n.alarmHint(AlarmGoal.rounds),
    AlarmMission.scan => l10n.alarmScanHint,
  };
}
