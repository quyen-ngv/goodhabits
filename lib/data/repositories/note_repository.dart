import '../../domain/models/note.dart';
import '../services/database_service.dart';

/// Quick notes, newest first.
abstract interface class NoteRepository {
  Future<List<Note>> all();
  Future<Note> add(String body);
  Future<void> update(int noteId, String body);
  Future<void> delete(int noteId);
}

class SqliteNoteRepository implements NoteRepository {
  SqliteNoteRepository({
    required DatabaseService databaseService,
    DateTime Function() clock = DateTime.now,
  }) : _databaseService = databaseService,
       _clock = clock;

  /// Notes are short and listed in full; this keeps the list bounded.
  static const _maxListed = 500;

  final DatabaseService _databaseService;
  final DateTime Function() _clock;

  @override
  Future<List<Note>> all() async {
    final db = await _databaseService.database;
    final rows = await db.query(
      'notes',
      columns: ['id', 'body', 'created_at'],
      orderBy: 'created_at DESC, id DESC',
      limit: _maxListed,
    );
    return [
      for (final row in rows)
        Note(
          id: row['id']! as int,
          body: row['body']! as String,
          createdAt: DateTime.fromMillisecondsSinceEpoch(
            row['created_at']! as int,
          ),
        ),
    ];
  }

  @override
  Future<Note> add(String body) async {
    final db = await _databaseService.database;
    final createdAt = _clock();
    final id = await db.insert('notes', {
      'body': body,
      'created_at': createdAt.millisecondsSinceEpoch,
    });
    return Note(id: id, body: body, createdAt: createdAt);
  }

  @override
  Future<void> update(int noteId, String body) async {
    final db = await _databaseService.database;
    await db.update(
      'notes',
      {'body': body},
      where: 'id = ?',
      whereArgs: [noteId],
    );
  }

  @override
  Future<void> delete(int noteId) async {
    final db = await _databaseService.database;
    await db.delete('notes', where: 'id = ?', whereArgs: [noteId]);
  }
}
