import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

import '../../../../domain/models/alarm_mission.dart';
import '../../../../l10n/app_localizations.dart';

/// The picture, the name and the one-line explanation of each mission.
extension MissionText on AlarmMission {
  IconData get icon => switch (this) {
    AlarmMission.hold => LucideIcons.pointer,
    AlarmMission.shake => LucideIcons.vibrate,
    AlarmMission.steps => LucideIcons.footprints,
    AlarmMission.match => LucideIcons.shapes,
    AlarmMission.mathEasy ||
    AlarmMission.mathMedium ||
    AlarmMission.mathHard => LucideIcons.calculator,
    AlarmMission.scan => LucideIcons.scan_qr_code,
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
