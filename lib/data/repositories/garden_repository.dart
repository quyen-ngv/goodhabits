import '../../domain/models/blocking.dart';
import '../../domain/models/days_off.dart';
import '../../domain/models/plant.dart';
import '../services/database_service.dart';

/// The plants grown by each day's good choices.
abstract interface class GardenRepository {
  /// Everything grown so far, seen from [today].
  Future<Garden> load(DateTime today);
}

/// Reads plants from what is already stored: finished items, finished focus
/// sessions and the choices made when the companion stepped in. Nothing
/// extra is saved.
class SqliteGardenRepository implements GardenRepository {
  SqliteGardenRepository({
    required DatabaseService databaseService,
    List<DaysOff> Function()? daysOff,
  }) : _databaseService = databaseService,
       _daysOff = daysOff;

  final DatabaseService _databaseService;
  final List<DaysOff> Function()? _daysOff;

  @override
  Future<Garden> load(DateTime today) async {
    final db = await _databaseService.database;
    final rows = await db.rawQuery(
      'SELECT day, COUNT(*) AS n FROM completions GROUP BY day '
      'UNION ALL '
      'SELECT day, COUNT(*) AS n FROM focus_sessions GROUP BY day '
      'UNION ALL '
      'SELECT day, COUNT(*) AS n FROM intercept_events '
      'WHERE outcome = ? GROUP BY day',
      [InterceptOutcome.resisted.name],
    );
    final steps = <String, int>{};
    for (final row in rows) {
      final day = row['day']! as String;
      steps[day] = (steps[day] ?? 0) + (row['n']! as int);
    }
    return Garden(
      stepsByDay: Map.unmodifiable(steps),
      today: today,
      daysOff: _daysOff?.call() ?? const [],
    );
  }
}
