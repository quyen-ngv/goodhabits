import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;

import '../../domain/models/blocking.dart';
import '../../domain/models/day.dart';
import '../../domain/models/pet.dart';
import '../../domain/models/plant.dart';
import '../../domain/models/week_report.dart';
import '../services/database_service.dart';

/// The last finished week and the one before it, counted from what is
/// already stored. Nothing extra is saved.
class WeekRepository {
  WeekRepository({
    required DatabaseService databaseService,
    Future<String> Function(String name)? directory,
    DateTime Function() clock = DateTime.now,
  }) : _databaseService = databaseService,
       _directory = directory ?? databaseService.filesDirectory,
       _clock = clock;

  final DatabaseService _databaseService;

  /// The folder called [name] that holds files of the app.
  final Future<String> Function(String name) _directory;
  final DateTime Function() _clock;

  Future<WeekReport> load() async {
    final monday = weekStart(_clock());
    DateTime daysBack(int days) =>
        DateTime(monday.year, monday.month, monday.day - days);
    final start = daysBack(DateTime.daysPerWeek);
    final startBefore = daysBack(2 * DateTime.daysPerWeek);
    final range = [dayKey(startBefore), dayKey(monday)];

    final db = await _databaseService.database;
    final done = _byDay(
      await db.rawQuery(
        'SELECT day, COUNT(*) AS n FROM completions '
        'WHERE day >= ? AND day < ? GROUP BY day',
        range,
      ),
    );
    final choices = await db.rawQuery(
      'SELECT day, outcome, COUNT(*) AS n, SUM(minutes) AS minutes '
      'FROM intercept_events WHERE day >= ? AND day < ? '
      'GROUP BY day, outcome',
      range,
    );
    final focus = _byDay(
      await db.rawQuery(
        'SELECT day, SUM(minutes) AS n FROM focus_sessions '
        'WHERE day >= ? AND day < ? GROUP BY day',
        range,
      ),
    );
    // Each session is a step for the plant, as in the garden.
    final sessions = _byDay(
      await db.rawQuery(
        'SELECT day, COUNT(*) AS n FROM focus_sessions '
        'WHERE day >= ? AND day < ? GROUP BY day',
        range,
      ),
    );
    final used = _byDay(
      await db.rawQuery(
        'SELECT day, SUM(seconds) AS n FROM usage_days '
        'WHERE day >= ? AND day < ? GROUP BY day',
        range,
      ),
    );
    // With other apps on the list, the time of two weeks is not the same
    // thing measured twice.
    final changes = await db.rawQuery(
      'SELECT COUNT(*) AS n FROM block_changes '
      'WHERE created_at >= ? AND package <> ?',
      [startBefore.millisecondsSinceEpoch, BlockChange.breakPackage],
    );

    final walked = <String, int>{};
    final opened = <String, int>{};
    final minutes = <String, int>{};
    for (final row in choices) {
      final day = row['day']! as String;
      final n = row['n']! as int;
      if (row['outcome'] == InterceptOutcome.resisted.name) {
        walked[day] = n;
      } else {
        opened[day] = (opened[day] ?? 0) + n;
        minutes[day] =
            (minutes[day] ?? 0) + ((row['minutes'] as num?)?.toInt() ?? 0);
      }
    }

    // A day without a row is a day nobody looked, so only whole weeks are
    // added up, and only when both are whole.
    final knowsTimes =
        changes.single['n'] == 0 && used.length == 2 * DateTime.daysPerWeek;

    WeekNumbers weekFrom(DateTime first) {
      final days = [
        for (var day = 0; day < DateTime.daysPerWeek; day++)
          DateTime(first.year, first.month, first.day + day),
      ];
      int sum(Map<String, int> byDay) =>
          days.fold(0, (total, day) => total + (byDay[dayKey(day)] ?? 0));
      return WeekNumbers(
        walkedAway: sum(walked),
        opened: sum(opened),
        openedMinutes: sum(minutes),
        pausedSeconds: knowsTimes ? sum(used) : null,
        done: sum(done),
        bloomDays: [
          for (final day in days)
            if ((done[dayKey(day)] ?? 0) +
                    (walked[dayKey(day)] ?? 0) +
                    (sessions[dayKey(day)] ?? 0) >=
                plantFullSteps)
              day,
        ],
        focusMinutes: sum(focus),
      );
    }

    return WeekReport(
      start: start,
      week: weekFrom(start),
      before: weekFrom(startBefore),
    );
  }

  /// Writes the [png] of the card to a file to share and returns where it
  /// is. Each card takes the place of the last one.
  Future<String> saveCard(Uint8List png) async {
    // The folder of the data export, which goes when the user deletes all.
    final folder = Directory(await _directory('export'));
    await folder.create(recursive: true);
    final file = File(p.join(folder.path, 'socius-week.png'));
    await file.writeAsBytes(png);
    return file.path;
  }

  static Map<String, int> _byDay(List<Map<String, Object?>> rows) => {
    for (final row in rows)
      row['day']! as String: (row['n'] as num?)?.toInt() ?? 0,
  };
}
