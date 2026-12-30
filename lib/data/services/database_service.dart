import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Opens the on-device database. Everything stays on the phone.
class DatabaseService {
  DatabaseService({DatabaseFactory? factory, String? path})
    : _factory = factory ?? databaseFactory,
      _path = path;

  static const _fileName = 'companion.db';
  static const _version = 3;

  final DatabaseFactory _factory;
  final String? _path;
  Future<Database>? _database;

  Future<Database> get database => _database ??= _open();

  Future<Database> _open() async {
    final path = _path ?? p.join(await _factory.getDatabasesPath(), _fileName);
    return _factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: _version,
        onCreate: (db, _) => _migrate(db, 0),
        onUpgrade: (db, from, _) => _migrate(db, from),
      ),
    );
  }

  /// Applies every schema step after [from], so a fresh install and an
  /// upgrade end with the same tables.
  Future<void> _migrate(Database db, int from) async {
    if (from < 1) {
      await db.execute('''
        CREATE TABLE tasks (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          title TEXT NOT NULL,
          kind TEXT NOT NULL,
          created_at INTEGER NOT NULL
        )
      ''');
      await db.execute('''
        CREATE TABLE completions (
          task_id INTEGER NOT NULL,
          day TEXT NOT NULL,
          PRIMARY KEY (task_id, day)
        )
      ''');
    }
    if (from < 2) {
      await db.execute('ALTER TABLE tasks ADD COLUMN reminder_minutes INTEGER');
      await db.execute('''
        CREATE TABLE notes (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          body TEXT NOT NULL,
          created_at INTEGER NOT NULL
        )
      ''');
      await db.execute('''
        CREATE TABLE intercept_events (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          package TEXT NOT NULL,
          outcome TEXT NOT NULL,
          day TEXT NOT NULL,
          created_at INTEGER NOT NULL
        )
      ''');
      await db.execute(
        'CREATE INDEX idx_intercept_events_day ON intercept_events (day)',
      );
    }
    if (from < 3) {
      await db.execute('ALTER TABLE tasks ADD COLUMN icon TEXT');
      await db.execute(
        'ALTER TABLE tasks ADD COLUMN sort_order INTEGER NOT NULL DEFAULT 0',
      );
      // Until the user moves something, the list keeps the order it had.
      await db.execute('UPDATE tasks SET sort_order = id');
    }
  }

  Future<void> close() async {
    final pending = _database;
    _database = null;
    if (pending != null) await (await pending).close();
  }
}
