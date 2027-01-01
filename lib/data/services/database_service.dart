import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Opens the on-device database. Everything stays on the phone.
class DatabaseService {
  DatabaseService({DatabaseFactory? factory, String? path})
    : _factory = factory ?? databaseFactory,
      _path = path;

  static const _fileName = 'companion.db';
  static const _version = 16;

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
    if (from < 4) {
      await db.execute('''
        CREATE TABLE expenses (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          amount REAL NOT NULL,
          note TEXT NOT NULL,
          category TEXT NOT NULL,
          day TEXT NOT NULL,
          created_at INTEGER NOT NULL
        )
      ''');
      await db.execute('CREATE INDEX idx_expenses_day ON expenses (day)');
      await db.execute('''
        CREATE TABLE memories (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          fact TEXT NOT NULL,
          created_at INTEGER NOT NULL
        )
      ''');
    }
    if (from < 5) {
      await db.execute('''
        CREATE TABLE wallet_items (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          title TEXT NOT NULL,
          file_name TEXT NOT NULL,
          created_at INTEGER NOT NULL
        )
      ''');
    }
    if (from < 6) {
      // The file name of a photo of the bill, kept next to the database.
      await db.execute('ALTER TABLE expenses ADD COLUMN photo TEXT');
    }
    if (from < 7) {
      // How long a paused app was opened for.
      await db.execute(
        'ALTER TABLE intercept_events '
        'ADD COLUMN minutes INTEGER NOT NULL DEFAULT 0',
      );
      // The days an item is due on, the single dates it rests on (day keys
      // joined by commas), and whether its time rings as an alarm.
      await db.execute(
        'ALTER TABLE tasks ADD COLUMN weekdays INTEGER NOT NULL DEFAULT 127',
      );
      await db.execute(
        "ALTER TABLE tasks ADD COLUMN skip_days TEXT NOT NULL DEFAULT ''",
      );
      await db.execute(
        'ALTER TABLE tasks ADD COLUMN is_alarm INTEGER NOT NULL DEFAULT 0',
      );
      await db.execute('''
        CREATE TABLE focus_sessions (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          minutes INTEGER NOT NULL,
          day TEXT NOT NULL,
          created_at INTEGER NOT NULL
        )
      ''');
      await db.execute(
        'CREATE INDEX idx_focus_sessions_day ON focus_sessions (day)',
      );
    }
    if (from < 8) {
      // Days to remember. The date is a day and a month of the solar or
      // the lunar calendar; `year` is empty for one that comes every year.
      await db.execute('''
        CREATE TABLE events (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          title TEXT NOT NULL,
          calendar TEXT NOT NULL,
          day INTEGER NOT NULL,
          month INTEGER NOT NULL,
          year INTEGER,
          repeats INTEGER NOT NULL DEFAULT 0,
          remind_before INTEGER NOT NULL DEFAULT 3,
          minutes INTEGER,
          created_at INTEGER NOT NULL
        )
      ''');
    }
    if (from < 9) {
      // The day a to-do is for, as a day key; empty for one without a day.
      await db.execute('ALTER TABLE tasks ADD COLUMN due_day TEXT');
    }
    if (from < 10) {
      // The time of day an expense was made at, when the user set one.
      await db.execute('ALTER TABLE expenses ADD COLUMN minutes INTEGER');
    }
    if (from < 11) {
      // Every time an app was put on the list of paused apps or taken off
      // it. `package` is empty where the system hides which app it was.
      await db.execute('''
        CREATE TABLE block_changes (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          package TEXT NOT NULL,
          label TEXT NOT NULL,
          blocked INTEGER NOT NULL,
          created_at INTEGER NOT NULL
        )
      ''');
    }
    if (from < 12) {
      // What quiets an alarm (empty for the one chosen in the settings)
      // and the code to scan for the alarms that ask for one.
      await db.execute('ALTER TABLE tasks ADD COLUMN alarm_mission TEXT');
      await db.execute('ALTER TABLE tasks ADD COLUMN alarm_code TEXT');
      // Every alarm that rang and was answered: when it rang, how long
      // getting up took, and how it was quieted. `outcome` is `up` or
      // `emergency`.
      await db.execute('''
        CREATE TABLE alarm_wakes (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          task_id INTEGER NOT NULL,
          title TEXT NOT NULL,
          day TEXT NOT NULL,
          rang_at INTEGER NOT NULL,
          seconds INTEGER NOT NULL,
          mission TEXT NOT NULL,
          outcome TEXT NOT NULL
        )
      ''');
      await db.execute('CREATE INDEX idx_alarm_wakes_day ON alarm_wakes (day)');
    }
    if (from < 13) {
      // Seconds a paused app was in front on a day. The system forgets
      // this after some days; kept here, the weeks can still be compared.
      await db.execute('''
        CREATE TABLE usage_days (
          day TEXT NOT NULL,
          package TEXT NOT NULL,
          seconds INTEGER NOT NULL,
          PRIMARY KEY (day, package)
        )
      ''');
    }
    if (from < 14) {
      // What is paid for every week, month or year. `first_day` is one of
      // the days it is paid on; the others are counted from it.
      await db.execute('''
        CREATE TABLE subscriptions (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL,
          amount REAL NOT NULL,
          cycle TEXT NOT NULL,
          first_day TEXT NOT NULL,
          remind_before INTEGER NOT NULL,
          created_at INTEGER NOT NULL
        )
      ''');
    }
    if (from < 15) {
      // They became expenses that come back: `made_until` is the last
      // payment that has its to-do, and to-dos and expenses name the bill
      // (and the expense its to-do) they came from.
      await db.execute(
        "ALTER TABLE subscriptions ADD COLUMN category TEXT NOT NULL "
        "DEFAULT 'bills'",
      );
      await db.execute('ALTER TABLE subscriptions ADD COLUMN minutes INTEGER');
      await db.execute('ALTER TABLE subscriptions ADD COLUMN made_until TEXT');
      await db.execute('ALTER TABLE tasks ADD COLUMN bill_id INTEGER');
      await db.execute('ALTER TABLE expenses ADD COLUMN bill_id INTEGER');
      await db.execute('ALTER TABLE expenses ADD COLUMN task_id INTEGER');
    }
    if (from < 16) {
      // What the companion writes shortly before a to-do is due.
      await db.execute('ALTER TABLE tasks ADD COLUMN heads_up TEXT');
    }
  }

  /// A folder called [name] next to the database, for files that belong to
  /// its rows.
  Future<String> filesDirectory(String name) async =>
      p.join(_path == null ? await _factory.getDatabasesPath() : '.', name);

  Future<void> close() async {
    final pending = _database;
    _database = null;
    if (pending != null) await (await pending).close();
  }
}
