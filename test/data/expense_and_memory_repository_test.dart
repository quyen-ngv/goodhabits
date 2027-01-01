import 'package:companion/data/repositories/expense_repository.dart';
import 'package:companion/data/repositories/memory_repository.dart';
import 'package:companion/data/repositories/note_repository.dart';
import 'package:companion/data/services/database_service.dart';
import 'package:companion/domain/models/expense.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late DatabaseService databaseService;
  final now = DateTime(2026, 3, 10, 9);

  setUpAll(sqfliteFfiInit);

  setUp(() {
    databaseService = DatabaseService(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
  });

  tearDown(() => databaseService.close());

  group('SqliteExpenseRepository', () {
    late SqliteExpenseRepository expenses;

    setUp(() {
      expenses = SqliteExpenseRepository(
        databaseService: databaseService,
        clock: () => now,
      );
    });

    Future<Expense> add(double amount, DateTime day) => expenses.add(
      amount: amount,
      note: 'lunch',
      category: ExpenseCategory.food,
      day: day,
    );

    test('lists only the days asked for, newest first', () async {
      await add(10, DateTime(2026, 2, 28));
      await add(20, DateTime(2026, 3, 1));
      await add(30, DateTime(2026, 3, 10, 23, 59));

      final march = await expenses.between(
        DateTime(2026, 3),
        DateTime(2026, 3, 31),
      );

      expect(march.map((expense) => expense.amount), [30, 20]);
      expect(march.first.day, DateTime(2026, 3, 10));
    });

    test('an edit is stored', () async {
      final expense = await add(10, now);

      await expenses.update(
        expense.edited(amount: 12.5, category: ExpenseCategory.fun),
      );

      final stored = (await expenses.find(expense.id))!;
      expect(stored.amount, 12.5);
      expect(stored.category, ExpenseCategory.fun);
      expect(stored.note, 'lunch');
    });

    test('deleting removes it', () async {
      final expense = await add(10, now);

      await expenses.delete(expense.id);

      expect(await expenses.find(expense.id), isNull);
    });
  });

  group('SqliteMemoryRepository', () {
    late SqliteMemoryRepository memories;

    setUp(() {
      memories = SqliteMemoryRepository(
        databaseService: databaseService,
        clock: () => now,
      );
    });

    test('keeps facts oldest first and forgets one', () async {
      final first = await memories.add('Likes tea');
      await memories.add('Runs on Sundays');

      await memories.delete(first.id);

      expect((await memories.all()).single.fact, 'Runs on Sundays');
    });

    test('the oldest make room once the list is full', () async {
      for (var i = 0; i <= SqliteMemoryRepository.maxKept; i++) {
        await memories.add('fact $i');
      }

      final kept = await memories.all();
      expect(kept, hasLength(SqliteMemoryRepository.maxKept));
      expect(kept.first.fact, 'fact 1');
    });
  });

  test('a note can be rewritten', () async {
    final notes = SqliteNoteRepository(
      databaseService: databaseService,
      clock: () => now,
    );
    final note = await notes.add('milk');

    await notes.update(note.id, 'milk and eggs');

    expect((await notes.all()).single.body, 'milk and eggs');
  });
}
