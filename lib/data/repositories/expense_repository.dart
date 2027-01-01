import 'dart:io';

import 'package:path/path.dart' as p;

import '../../domain/models/day.dart';
import '../../domain/models/expense.dart';
import '../services/database_service.dart';

/// What the user spent, kept on the device.
abstract interface class ExpenseRepository {
  /// Expenses of the days [from] to [to], both included, newest first.
  Future<List<Expense>> between(DateTime from, DateTime to);

  Future<Expense?> find(int expenseId);

  /// [photoPath] is a photo of the bill to keep a copy of. [billId] and
  /// [taskId] name what it is a payment of.
  Future<Expense> add({
    required double amount,
    required String note,
    required ExpenseCategory category,
    required DateTime day,
    String? photoPath,
    int? minutes,
    int? billId,
    int? taskId,
  });

  /// Saves [expense] as it is now. A photo it no longer has is deleted,
  /// and a new one is copied in.
  Future<void> update(Expense expense);

  Future<void> delete(int expenseId);
}

class SqliteExpenseRepository implements ExpenseRepository {
  SqliteExpenseRepository({
    required DatabaseService databaseService,
    Future<String> Function()? directory,
    DateTime Function() clock = DateTime.now,
  }) : _databaseService = databaseService,
       _directory =
           directory ?? (() => databaseService.filesDirectory('expenses')),
       _clock = clock;

  static const _columns = [
    'id',
    'amount',
    'note',
    'category',
    'day',
    'created_at',
    'photo',
    'minutes',
    'bill_id',
    'task_id',
  ];

  final DatabaseService _databaseService;

  /// The folder photos of bills are copied into. Only file names are
  /// stored, because the folder's own path can change between app updates.
  final Future<String> Function() _directory;
  final DateTime Function() _clock;

  @override
  Future<List<Expense>> between(DateTime from, DateTime to) async {
    final db = await _databaseService.database;
    final rows = await db.query(
      'expenses',
      columns: _columns,
      where: 'day BETWEEN ? AND ?',
      whereArgs: [dayKey(from), dayKey(to)],
      orderBy: 'day DESC, id DESC',
    );
    final directory = await _directory();
    // Within a day the latest comes first, by the time each one shows.
    return [for (final row in rows) _expense(row, directory)]..sort((a, b) {
      final byDay = b.day.compareTo(a.day);
      if (byDay != 0) return byDay;
      final byTime = b.timeMinutes.compareTo(a.timeMinutes);
      return byTime != 0 ? byTime : b.id.compareTo(a.id);
    });
  }

  /// The file name to store for the photo at [path]: its own when it is
  /// already in the folder, otherwise that of a copy made there.
  Future<String?> _keep(String? path) async {
    if (path == null) return null;
    final directory = await _directory();
    if (p.equals(p.dirname(path), directory)) return p.basename(path);
    await Directory(directory).create(recursive: true);
    final name = '${_clock().microsecondsSinceEpoch}${p.extension(path)}';
    await File(path).copy(p.join(directory, name));
    return name;
  }

  Future<void> _deletePhoto(Object? name) async {
    if (name is! String) return;
    final file = File(p.join(await _directory(), name));
    if (file.existsSync()) await file.delete();
  }

  @override
  Future<Expense?> find(int expenseId) async {
    final db = await _databaseService.database;
    final rows = await db.query(
      'expenses',
      columns: _columns,
      where: 'id = ?',
      whereArgs: [expenseId],
    );
    return rows.isEmpty ? null : _expense(rows.single, await _directory());
  }

  @override
  Future<Expense> add({
    required double amount,
    required String note,
    required ExpenseCategory category,
    required DateTime day,
    String? photoPath,
    int? minutes,
    int? billId,
    int? taskId,
  }) async {
    final db = await _databaseService.database;
    final createdAt = _clock();
    final photo = await _keep(photoPath);
    final id = await db.insert('expenses', {
      'photo': photo,
      'amount': amount,
      'note': note,
      'category': category.name,
      'day': dayKey(day),
      'created_at': createdAt.millisecondsSinceEpoch,
      'minutes': minutes,
      'bill_id': billId,
      'task_id': taskId,
    });
    return Expense(
      id: id,
      amount: amount,
      note: note,
      category: category,
      day: DateTime(day.year, day.month, day.day),
      createdAt: createdAt,
      photoPath: photo == null ? null : p.join(await _directory(), photo),
      minutes: minutes,
      billId: billId,
      taskId: taskId,
    );
  }

  @override
  Future<void> update(Expense expense) async {
    final db = await _databaseService.database;
    final before = await db.query(
      'expenses',
      columns: ['photo'],
      where: 'id = ?',
      whereArgs: [expense.id],
    );
    final photo = await _keep(expense.photoPath);
    for (final row in before) {
      if (row['photo'] != photo) await _deletePhoto(row['photo']);
    }
    await db.update(
      'expenses',
      {
        'photo': photo,
        'amount': expense.amount,
        'note': expense.note,
        'category': expense.category.name,
        'day': dayKey(expense.day),
        'minutes': expense.minutes,
        'bill_id': expense.billId,
      },
      where: 'id = ?',
      whereArgs: [expense.id],
    );
  }

  @override
  Future<void> delete(int expenseId) async {
    final db = await _databaseService.database;
    final rows = await db.query(
      'expenses',
      columns: ['photo'],
      where: 'id = ?',
      whereArgs: [expenseId],
    );
    await db.delete('expenses', where: 'id = ?', whereArgs: [expenseId]);
    for (final row in rows) {
      await _deletePhoto(row['photo']);
    }
  }

  static Expense _expense(Map<String, Object?> row, String directory) =>
      Expense(
        id: row['id']! as int,
        amount: (row['amount']! as num).toDouble(),
        note: row['note']! as String,
        category:
            ExpenseCategory.values.asNameMap()[row['category']] ??
            ExpenseCategory.other,
        day: DateTime.parse(row['day']! as String),
        createdAt: DateTime.fromMillisecondsSinceEpoch(
          row['created_at']! as int,
        ),
        photoPath: switch (row['photo']) {
          final String name => p.join(directory, name),
          _ => null,
        },
        minutes: row['minutes'] as int?,
        billId: row['bill_id'] as int?,
        taskId: row['task_id'] as int?,
      );
}
