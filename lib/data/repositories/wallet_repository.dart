import 'dart:io';

import 'package:path/path.dart' as p;

import '../../domain/models/wallet_item.dart';
import '../services/database_service.dart';

/// Photos kept in the wallet, newest first. The files are copied into the
/// app's own storage, so they do not show among the phone's pictures and
/// stay when the original is deleted.
abstract interface class WalletRepository {
  Future<List<WalletItem>> all();

  /// Keeps a copy of the photo at [sourcePath] under [title].
  Future<WalletItem> add({required String sourcePath, required String title});

  Future<void> rename(int itemId, String title);

  /// Puts the photo at [sourcePath] in place of the one kept for [itemId].
  Future<void> replacePhoto(int itemId, String sourcePath);

  Future<void> delete(int itemId);
}

class SqliteWalletRepository implements WalletRepository {
  SqliteWalletRepository({
    required DatabaseService databaseService,
    required Future<String> Function() directory,
    DateTime Function() clock = DateTime.now,
  }) : _databaseService = databaseService,
       _directory = directory,
       _clock = clock;

  final DatabaseService _databaseService;

  /// The folder the photos live in. Only file names are stored, because the
  /// folder's own path can change between app updates.
  final Future<String> Function() _directory;
  final DateTime Function() _clock;

  @override
  Future<List<WalletItem>> all() async {
    final db = await _databaseService.database;
    final directory = await _directory();
    final rows = await db.query(
      'wallet_items',
      columns: ['id', 'title', 'file_name', 'created_at'],
      orderBy: 'id DESC',
    );
    return [
      for (final row in rows)
        WalletItem(
          id: row['id']! as int,
          title: row['title']! as String,
          path: p.join(directory, row['file_name']! as String),
          createdAt: DateTime.fromMillisecondsSinceEpoch(
            row['created_at']! as int,
          ),
        ),
    ];
  }

  @override
  Future<WalletItem> add({
    required String sourcePath,
    required String title,
  }) async {
    final db = await _databaseService.database;
    final directory = await _directory();
    await Directory(directory).create(recursive: true);
    final createdAt = _clock();
    final fileName =
        '${createdAt.microsecondsSinceEpoch}${p.extension(sourcePath)}';
    final path = p.join(directory, fileName);
    await File(sourcePath).copy(path);
    final id = await db.insert('wallet_items', {
      'title': title,
      'file_name': fileName,
      'created_at': createdAt.millisecondsSinceEpoch,
    });
    return WalletItem(id: id, title: title, path: path, createdAt: createdAt);
  }

  @override
  Future<void> rename(int itemId, String title) async {
    final db = await _databaseService.database;
    await db.update(
      'wallet_items',
      {'title': title},
      where: 'id = ?',
      whereArgs: [itemId],
    );
  }

  @override
  Future<void> replacePhoto(int itemId, String sourcePath) async {
    final db = await _databaseService.database;
    final directory = await _directory();
    final rows = await db.query(
      'wallet_items',
      columns: ['file_name'],
      where: 'id = ?',
      whereArgs: [itemId],
    );
    if (rows.isEmpty) return;
    // A new name, so the old picture is not shown from memory.
    final fileName =
        '${_clock().microsecondsSinceEpoch}${p.extension(sourcePath)}';
    await File(sourcePath).copy(p.join(directory, fileName));
    await db.update(
      'wallet_items',
      {'file_name': fileName},
      where: 'id = ?',
      whereArgs: [itemId],
    );
    final old = File(p.join(directory, rows.first['file_name']! as String));
    if (old.existsSync()) await old.delete();
  }

  @override
  Future<void> delete(int itemId) async {
    final db = await _databaseService.database;
    final rows = await db.query(
      'wallet_items',
      columns: ['file_name'],
      where: 'id = ?',
      whereArgs: [itemId],
    );
    await db.delete('wallet_items', where: 'id = ?', whereArgs: [itemId]);
    for (final row in rows) {
      final file = File(
        p.join(await _directory(), row['file_name']! as String),
      );
      if (file.existsSync()) await file.delete();
    }
  }
}
