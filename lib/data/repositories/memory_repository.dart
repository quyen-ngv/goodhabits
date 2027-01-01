import '../../domain/models/memory.dart';
import '../services/database_service.dart';

/// What the companion remembers about the user, oldest first. It stays on
/// the device and goes along with each chat message.
abstract interface class MemoryRepository {
  Future<List<Memory>> all();
  Future<Memory> add(String fact);
  Future<void> delete(int memoryId);
}

class SqliteMemoryRepository implements MemoryRepository {
  SqliteMemoryRepository({
    required DatabaseService databaseService,
    DateTime Function() clock = DateTime.now,
  }) : _databaseService = databaseService,
       _clock = clock;

  /// Every memory is sent with every message, so the list stays short. The
  /// oldest ones make room.
  static const maxKept = 200;

  final DatabaseService _databaseService;
  final DateTime Function() _clock;

  @override
  Future<List<Memory>> all() async {
    final db = await _databaseService.database;
    final rows = await db.query(
      'memories',
      columns: ['id', 'fact', 'created_at'],
      orderBy: 'id',
    );
    return [
      for (final row in rows)
        Memory(
          id: row['id']! as int,
          fact: row['fact']! as String,
          createdAt: DateTime.fromMillisecondsSinceEpoch(
            row['created_at']! as int,
          ),
        ),
    ];
  }

  @override
  Future<Memory> add(String fact) async {
    final db = await _databaseService.database;
    final createdAt = _clock();
    final id = await db.insert('memories', {
      'fact': fact,
      'created_at': createdAt.millisecondsSinceEpoch,
    });
    await db.delete(
      'memories',
      where:
          'id NOT IN (SELECT id FROM memories ORDER BY id DESC LIMIT $maxKept)',
    );
    return Memory(id: id, fact: fact, createdAt: createdAt);
  }

  @override
  Future<void> delete(int memoryId) async {
    final db = await _databaseService.database;
    await db.delete('memories', where: 'id = ?', whereArgs: [memoryId]);
  }
}
