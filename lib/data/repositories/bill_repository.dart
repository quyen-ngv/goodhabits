import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';

import '../../domain/models/bill.dart';
import '../../domain/models/day.dart';
import '../../domain/models/expense.dart';
import '../../domain/models/task.dart';
import '../services/database_service.dart';
import '../services/reminder_service.dart';
import 'expense_repository.dart';
import 'task_repository.dart';

/// The expenses that come back. Every payment gets a to-do on its day;
/// ticking that to-do is what notes the expense.
class BillRepository {
  BillRepository({
    required DatabaseService databaseService,
    required TaskRepository taskRepository,
    required ExpenseRepository expenseRepository,
    required String Function(Bill bill) taskTitle,
    ReminderService? reminderService,
    DateTime Function() clock = DateTime.now,
  }) : _databaseService = databaseService,
       _taskRepository = taskRepository,
       _expenseRepository = expenseRepository,
       _taskTitle = taskTitle,
       _reminderService = reminderService,
       _clock = clock;

  /// Where their reminders were kept before they had to-dos.
  static const _oldReminderBase = 200000;
  static const defaultMinutes = 8 * 60;
  static const taskIcon = 'money';

  /// A payment missed longer ago than this is not asked for any more.
  static const _lateDays = 31;

  final DatabaseService _databaseService;
  final TaskRepository _taskRepository;
  final ExpenseRepository _expenseRepository;
  final String Function(Bill bill) _taskTitle;
  final ReminderService? _reminderService;
  final DateTime Function() _clock;

  DateTime get _today {
    final now = _clock();
    return DateTime(now.year, now.month, now.day);
  }

  static DateTime _shift(DateTime day, int days) =>
      DateTime(day.year, day.month, day.day + days);

  Future<List<Bill>> all() async {
    final db = await _databaseService.database;
    return [
      for (final row in await db.query('subscriptions', orderBy: 'id'))
        _bill(row),
    ];
  }

  Future<Bill?> find(int id) async {
    final db = await _databaseService.database;
    final rows = await db.query(
      'subscriptions',
      where: 'id = ?',
      whereArgs: [id],
    );
    return rows.isEmpty ? null : _bill(rows.single);
  }

  /// Saves a new bill. A first payment of today or earlier is noted as
  /// paid; one still to come gets its to-do.
  Future<void> add(Bill bill, {String? photoPath}) async {
    final isPaid = !bill.firstDay.isAfter(_today);
    final id = await _insert(bill, madeUntil: isPaid ? bill.firstDay : _today);
    if (isPaid) {
      await _expenseRepository.add(
        amount: bill.amount,
        note: bill.name,
        category: bill.category,
        day: bill.firstDay,
        minutes: bill.minutes,
        photoPath: photoPath,
        billId: id,
      );
    }
    await sync();
    await _guarded(() => _reminderService?.requestPermission());
  }

  /// Brings the bill in line with an expense that was just changed from
  /// [before] to [after]: null for [cycle] stops it, and an expense that
  /// did not repeat starts to.
  Future<void> follow(
    Expense before,
    Expense after,
    BillingCycle? cycle,
  ) async {
    final billId = before.billId;
    final bill = billId == null ? null : await find(billId);
    if (cycle == null) {
      if (bill != null) await stop(bill.id);
      return;
    }
    if (bill == null) {
      final id = await _insert(
        Bill(
          id: 0,
          name: after.note,
          amount: after.amount,
          category: after.category,
          cycle: cycle,
          firstDay: after.day,
          minutes: after.minutes,
        ),
        madeUntil: after.day,
      );
      await _expenseRepository.update(after.withBill(id));
      return sync();
    }
    // Setting an old payment right says nothing about the coming ones.
    final db = await _databaseService.database;
    final later = await db.query(
      'expenses',
      columns: ['id'],
      where: 'bill_id = ? AND day > ?',
      whereArgs: [bill.id, dayKey(before.day)],
      limit: 1,
    );
    final isNewest = later.isEmpty;
    await update(
      bill.edited(
        name: isNewest && after.note != before.note ? after.note : bill.name,
        amount: isNewest && after.amount != before.amount
            ? after.amount
            : bill.amount,
        category: isNewest && after.category != before.category
            ? after.category
            : bill.category,
        cycle: cycle,
      ),
    );
  }

  /// Saves the changed [bill] and its open to-dos with it. When its days
  /// moved, the to-dos still to come are made anew; [movedTaskId] is the
  /// one the change was made on, which moves even when it is late.
  Future<void> update(Bill bill, {int? movedTaskId}) async {
    final before = await find(bill.id);
    if (before == null) return;
    final db = await _databaseService.database;
    await db.update(
      'subscriptions',
      _row(bill),
      where: 'id = ?',
      whereArgs: [bill.id],
    );
    final hasMoved =
        before.cycle != bill.cycle ||
        dayKey(before.firstDay) != dayKey(bill.firstDay);
    for (final row in await _openTasks(db, bill.id)) {
      final id = row['id']! as int;
      final due = row['due_day']! as String;
      if (hasMoved &&
          (id == movedTaskId || due.compareTo(dayKey(_today)) >= 0)) {
        await _taskRepository.delete(id);
        continue;
      }
      final task = await _taskRepository.find(id);
      if (task == null) continue;
      await _taskRepository.update(
        task.edited(
          title: _taskTitle(bill),
          kind: TaskKind.todo,
          reminderMinutes: bill.minutes ?? defaultMinutes,
          icon: task.icon,
        ),
      );
    }
    if (hasMoved) {
      // What is paid already is not asked for again.
      final paid = await db.rawQuery(
        'SELECT MAX(day) AS day FROM ('
        'SELECT day FROM expenses WHERE bill_id = ?1 AND task_id IS NULL '
        'UNION ALL SELECT due_day FROM tasks WHERE bill_id = ?1 AND EXISTS '
        '(SELECT 1 FROM completions WHERE task_id = tasks.id))',
        [bill.id],
      );
      final yesterday = dayKey(_shift(_today, -1));
      final last = paid.single['day'] as String?;
      await db.update(
        'subscriptions',
        {
          'made_until': last != null && last.compareTo(yesterday) > 0
              ? last
              : yesterday,
        },
        where: 'id = ?',
        whereArgs: [bill.id],
      );
    }
    await sync();
  }

  /// Ends the bill: nothing of it comes any more and its open to-dos go.
  /// What was paid stays.
  Future<void> stop(int id) async {
    final db = await _databaseService.database;
    final rows = await db.query(
      'subscriptions',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (rows.isEmpty) return;
    final tasks = await _openTasks(db, id);
    await db.delete('subscriptions', where: 'id = ?', whereArgs: [id]);
    for (final task in tasks) {
      await _taskRepository.delete(task['id']! as int);
    }
    await _guarded(() => _reminderService?.cancelEvent(_oldReminderBase + id));
    _stopped = (bill: rows.single, tasks: tasks);
  }

  ({Map<String, Object?> bill, List<Map<String, Object?>> tasks})? _stopped;

  /// Takes back the last [stop], if it was of the bill [id].
  Future<void> resume(int id) async {
    final stopped = _stopped;
    if (stopped == null || stopped.bill['id'] != id) return;
    _stopped = null;
    final db = await _databaseService.database;
    await db.transaction((transaction) async {
      await transaction.insert('subscriptions', stopped.bill);
      for (final task in stopped.tasks) {
        await transaction.insert(
          'tasks',
          task,
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
      }
    });
    await _taskRepository.syncReminders();
  }

  Future<void> _syncing = Future.value();

  /// Makes the to-dos that are missing: one for every payment up to today
  /// and one for the next, so its reminder is set ahead of time.
  Future<void> sync() => _syncing = _syncing.then((_) => _sync());

  Future<void> _sync() async {
    try {
      final today = _today;
      final oldest = _shift(today, -_lateDays);
      for (final bill in await all()) {
        var last = bill.madeUntil;
        if (last == null) {
          await _guarded(
            () => _reminderService?.cancelEvent(_oldReminderBase + bill.id),
          );
        }
        while (last == null || !last.isAfter(today)) {
          final due = last == null ? bill.nextOn(today) : bill.nextAfter(last);
          if (!await _claim(bill.id, last, due)) break;
          if (!due.isBefore(oldest)) {
            await _taskRepository.add(
              title: _taskTitle(bill),
              kind: TaskKind.todo,
              reminderMinutes: bill.minutes ?? defaultMinutes,
              icon: taskIcon,
              dueDate: due,
              billId: bill.id,
            );
          }
          last = due;
        }
      }
    } on Exception catch (error, stackTrace) {
      // Tried again the next time a list is opened.
      debugPrint('Making the to-dos of bills failed: $error\n$stackTrace');
    }
  }

  /// Takes the payment of [due] on, unless someone else already has.
  Future<bool> _claim(int id, DateTime? last, DateTime due) async {
    final db = await _databaseService.database;
    final changed = await db.update(
      'subscriptions',
      {'made_until': dayKey(due)},
      where: last == null
          ? 'id = ? AND made_until IS NULL'
          : 'id = ? AND made_until = ?',
      whereArgs: [id, if (last != null) dayKey(last)],
    );
    return changed == 1;
  }

  Future<List<Map<String, Object?>>> _openTasks(Database db, int billId) =>
      db.query(
        'tasks',
        where:
            'bill_id = ? AND due_day IS NOT NULL AND NOT EXISTS '
            '(SELECT 1 FROM completions WHERE task_id = tasks.id)',
        whereArgs: [billId],
      );

  Future<int> _insert(Bill bill, {required DateTime madeUntil}) async {
    final db = await _databaseService.database;
    return db.insert('subscriptions', {
      ..._row(bill),
      'made_until': dayKey(madeUntil),
      'created_at': _clock().millisecondsSinceEpoch,
    });
  }

  /// A bill is saved whether or not it can be announced.
  Future<void> _guarded(Future<void>? Function() work) async {
    try {
      await work();
    } on Exception catch (error, stackTrace) {
      debugPrint('Bill reminder failed: $error\n$stackTrace');
    }
  }

  static Map<String, Object?> _row(Bill bill) => {
    'name': bill.name,
    'amount': bill.amount,
    'cycle': bill.cycle.name,
    'first_day': dayKey(bill.firstDay),
    'category': bill.category.name,
    'minutes': bill.minutes,
    'remind_before': 0,
  };

  static Bill _bill(Map<String, Object?> row) => Bill(
    id: row['id']! as int,
    name: row['name']! as String,
    amount: (row['amount']! as num).toDouble(),
    cycle: BillingCycle.values.byName(row['cycle']! as String),
    firstDay: DateTime.parse(row['first_day']! as String),
    category:
        ExpenseCategory.values.asNameMap()[row['category']] ??
        ExpenseCategory.bills,
    minutes: row['minutes'] as int?,
    madeUntil: switch (row['made_until']) {
      final String day => DateTime.parse(day),
      _ => null,
    },
  );
}
