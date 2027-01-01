import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

import '../services/database_service.dart';

/// Everything the app keeps about the user, as one thing: to hand over as
/// a file, and to remove for good.
class UserDataRepository {
  UserDataRepository({
    required DatabaseService databaseService,
    required SharedPreferences preferences,
    Future<String> Function(String name)? directory,
    Future<void> Function()? forgetApps,
    DateTime Function() clock = DateTime.now,
  }) : _databaseService = databaseService,
       _directory = directory ?? databaseService.filesDirectory,
       _preferences = preferences,
       _forgetApps = forgetApps,
       _clock = clock;

  final DatabaseService _databaseService;
  final SharedPreferences _preferences;

  /// Lets go of the paused apps, which the platform code keeps itself.
  final Future<void> Function()? _forgetApps;

  /// The folder called [name] that holds files belonging to the rows.
  final Future<String> Function(String name) _directory;
  final DateTime Function() _clock;

  Future<List<String>> _tables() async {
    final db = await _databaseService.database;
    final rows = await db.query(
      'sqlite_master',
      columns: ['name'],
      where:
          "type = 'table' AND name NOT LIKE 'sqlite_%' "
          "AND name != 'android_metadata'",
      orderBy: 'name',
    );
    return [for (final row in rows) row['name']! as String];
  }

  /// Every row of every table, by table name. Pictures stay on the phone;
  /// a row only names its file.
  Future<Map<String, Object?>> export() async {
    final db = await _databaseService.database;
    return {
      'app': 'Socius',
      'exportedAt': _clock().toIso8601String(),
      'tables': {
        for (final table in await _tables())
          table: [
            for (final row in await db.query(table))
              {
                for (final entry in row.entries)
                  // Raw bytes do not fit in a text file.
                  entry.key: entry.value is List<int> ? null : entry.value,
              },
          ],
      },
    };
  }

  /// Writes [export] to a file and returns where it is.
  Future<String> exportFile() async {
    final folder = Directory(await _directory('export'));
    await folder.create(recursive: true);
    final file = File(p.join(folder.path, 'socius-data.json'));
    await file.writeAsString(
      const JsonEncoder.withIndent(' ').convert(await export()),
    );
    return file.path;
  }

  /// Removes every row and every setting. What is held in memory is still
  /// there until the app is opened again.
  Future<void> deleteAll() async {
    await _forgetApps?.call();
    final db = await _databaseService.database;
    final tables = await _tables();
    await db.transaction((transaction) async {
      for (final table in tables) {
        await transaction.delete(table);
      }
    });
    for (final name in const ['wallet', 'expenses', 'export']) {
      final folder = Directory(await _directory(name));
      if (folder.existsSync()) await folder.delete(recursive: true);
    }
    await _preferences.clear();
  }
}
