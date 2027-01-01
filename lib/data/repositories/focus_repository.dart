import '../../domain/models/day.dart';
import '../services/database_service.dart';

/// The focus sessions the user finished. Only finished ones are kept: a
/// session that was stopped leaves nothing behind, good or bad.
class FocusRepository {
  FocusRepository({
    required DatabaseService databaseService,
    DateTime Function() clock = DateTime.now,
  }) : _databaseService = databaseService,
       _clock = clock;

  final DatabaseService _databaseService;
  final DateTime Function() _clock;

  /// Saves a finished session of [minutes].
  Future<void> add(int minutes) async {
    final db = await _databaseService.database;
    final now = _clock();
    await db.insert('focus_sessions', {
      'minutes': minutes,
      'day': dayKey(now),
      'created_at': now.millisecondsSinceEpoch,
    });
  }

  /// How many sessions were finished on [day] and how long they were
  /// together.
  Future<({int sessions, int minutes})> totalsFor(DateTime day) async {
    final db = await _databaseService.database;
    final rows = await db.rawQuery(
      'SELECT COUNT(*) AS n, COALESCE(SUM(minutes), 0) AS minutes '
      'FROM focus_sessions WHERE day = ?',
      [dayKey(day)],
    );
    return (
      sessions: rows.single['n']! as int,
      minutes: (rows.single['minutes']! as num).toInt(),
    );
  }
}
