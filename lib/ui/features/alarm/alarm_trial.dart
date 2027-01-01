import '../../../domain/models/alarm_mission.dart';

/// A try-out of an alarm: what it would be called and how it would be
/// turned off. Nothing rings and nothing is saved.
class AlarmTrial {
  const AlarmTrial({this.title = '', required this.mission, this.scanCode});

  final String title;
  final AlarmMission mission;
  final String? scanCode;
}
