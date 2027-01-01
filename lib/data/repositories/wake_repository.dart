import '../../domain/models/alarm_mission.dart';
import '../../domain/models/day.dart';
import '../../domain/models/wake.dart';
import '../services/database_service.dart';

/// The alarms that rang and how each was answered, kept on the device.
class WakeRepository {
  WakeRepository({required DatabaseService databaseService})
    : _databaseService = databaseService;

  final DatabaseService _databaseService;

  Future<void> add(Wake wake) async {
    final db = await _databaseService.database;
    await db.insert('alarm_wakes', {
      'task_id': wake.taskId,
      'title': wake.title,
      'day': dayKey(wake.rangAt),
      'rang_at': wake.rangAt.millisecondsSinceEpoch,
      'seconds': wake.seconds,
      'mission': wake.mission.name,
      'outcome': wake.isEmergency ? 'emergency' : 'up',
    });
  }

  /// The latest wakes, newest first.
  Future<List<Wake>> recent({int limit = 30}) async {
    final db = await _databaseService.database;
    final rows = await db.query(
      'alarm_wakes',
      columns: ['task_id', 'title', 'rang_at', 'seconds', 'mission', 'outcome'],
      orderBy: 'rang_at DESC',
      limit: limit,
    );
    return [
      for (final row in rows)
        Wake(
          taskId: row['task_id']! as int,
          title: row['title']! as String,
          rangAt: DateTime.fromMillisecondsSinceEpoch(row['rang_at']! as int),
          seconds: row['seconds']! as int,
          mission:
              AlarmMission.named(row['mission'] as String?) ??
              AlarmMission.standard,
          isEmergency: row['outcome'] == 'emergency',
        ),
    ];
  }

  /// Days in a row, up to [today], on which the user got up on time for an
  /// alarm. A day with no alarm at all neither adds to the row nor breaks
  /// it; a day whose alarms were all slept through or waved away does.
  Future<int> streak(DateTime today) async {
    final db = await _databaseService.database;
    final rows = await db.rawQuery(
      'SELECT day, MAX(CASE WHEN outcome = ? AND seconds <= ? '
      'THEN 1 ELSE 0 END) AS on_time '
      'FROM alarm_wakes WHERE day <= ? GROUP BY day ORDER BY day DESC '
      'LIMIT 400',
      ['up', Wake.onTimeSeconds, dayKey(today)],
    );
    var streak = 0;
    for (final row in rows) {
      if (row['on_time'] != 1) break;
      streak++;
    }
    return streak;
  }
}
