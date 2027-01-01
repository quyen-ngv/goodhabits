import 'package:companion/data/repositories/bill_repository.dart';
import 'package:companion/data/repositories/expense_repository.dart';
import 'package:companion/data/repositories/sqlite_task_repository.dart';
import 'package:companion/data/services/database_service.dart';
import 'package:companion/domain/models/bill.dart';
import 'package:companion/domain/models/expense.dart';
import 'package:companion/domain/models/task.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../fakes/fake_services.dart';

void main() {
  Bill sub({
    int id = 0,
    String name = 'Netflix',
    double amount = 260000,
    BillingCycle cycle = BillingCycle.month,
    required DateTime firstDay,
  }) => Bill(
    id: id,
    name: name,
    amount: amount,
    cycle: cycle,
    firstDay: firstDay,
  );

  group('the next payment', () {
    test('is the first day itself while that is still ahead', () {
      expect(
        sub(firstDay: DateTime(2026, 5, 9)).nextOn(DateTime(2026, 3, 10)),
        DateTime(2026, 5, 9),
      );
    });

    test('is today on the day it is paid', () {
      expect(
        sub(firstDay: DateTime(2026, 1, 10)).nextOn(DateTime(2026, 3, 10, 22)),
        DateTime(2026, 3, 10),
      );
    });

    test('on the 31st is the last day of a short month, and the 31st again '
        'after it', () {
      final end = sub(firstDay: DateTime(2026, 1, 31));
      expect(end.nextOn(DateTime(2026, 2, 3)), DateTime(2026, 2, 28));
      expect(end.nextOn(DateTime(2026, 3, 1)), DateTime(2026, 3, 31));
    });

    test('of a yearly one on the 29th of February', () {
      final leap = sub(
        firstDay: DateTime(2024, 2, 29),
        cycle: BillingCycle.year,
      );
      expect(leap.nextOn(DateTime(2026, 1, 5)), DateTime(2026, 2, 28));
      expect(leap.nextOn(DateTime(2027, 3, 1)), DateTime(2028, 2, 29));
    });

    test('of a weekly one keeps its weekday, over the new year too', () {
      final weekly = sub(
        firstDay: DateTime(2026, 12, 28),
        cycle: BillingCycle.week,
      );
      expect(weekly.nextOn(DateTime(2026, 12, 29)), DateTime(2027, 1, 4));
      expect(weekly.nextOn(DateTime(2027, 1, 4)), DateTime(2027, 1, 4));
    });
  });

  group('saved', () {
    late DatabaseService database;
    late FakeReminderService reminders;
    late DateTime now;
    late SqliteTaskRepository tasks;
    late SqliteExpenseRepository expenses;
    late BillRepository bills;

    setUp(() {
      sqfliteFfiInit();
      database = DatabaseService(
        factory: databaseFactoryFfi,
        path: inMemoryDatabasePath,
      );
      reminders = FakeReminderService();
      now = DateTime(2026, 3, 10, 9);
      tasks = SqliteTaskRepository(
        databaseService: database,
        reminderService: reminders,
        clock: () => now,
      );
      expenses = SqliteExpenseRepository(
        databaseService: database,
        clock: () => now,
      );
      bills = BillRepository(
        databaseService: database,
        taskRepository: tasks,
        expenseRepository: expenses,
        reminderService: reminders,
        taskTitle: (bill) => 'Pay ${bill.name} ${bill.amount.toInt()}',
        clock: () => now,
      );
    });
    tearDown(() async => (await database.database).close());

    Future<List<Expense>> paid() =>
        expenses.between(DateTime(2020), DateTime(2030));

    /// The open to-dos, by the day they are for.
    Future<Map<DateTime, Task>> open() async => {
      for (final item in await tasks.itemsFor(DateTime(2030)))
        if (!item.isDone) item.task.dueDate!: item.task,
    };

    test('one paid today is an expense now and a to-do for the next '
        'time', () async {
      await bills.add(sub(firstDay: DateTime(2026, 3, 10)));
      expect((await paid()).single.amount, 260000);
      final next = await open();
      expect(next.keys, [DateTime(2026, 4, 10)]);
      expect(next.values.single.title, 'Pay Netflix 260000');
      expect(reminders.events.values, [DateTime(2026, 4, 10, 8)]);
      // Out of sight until its day.
      expect(await tasks.itemsFor(now), isEmpty);
    });

    test('one that starts later has nothing paid yet', () async {
      await bills.add(sub(firstDay: DateTime(2026, 3, 20)));
      expect(await paid(), isEmpty);
      expect((await open()).keys, [DateTime(2026, 3, 20)]);
    });

    test('ticking the to-do notes the expense once, opening it again takes '
        'it back', () async {
      await bills.add(sub(firstDay: DateTime(2026, 3, 20)));
      final task = (await open()).values.single;
      Future<void> tick({required bool done}) =>
          tasks.setDone(taskId: task.id, day: now, done: done);
      await tick(done: true);
      await tick(done: true);
      final noted = (await paid()).single;
      expect(noted.note, 'Netflix');
      expect(noted.category, ExpenseCategory.bills);
      expect(noted.day, DateTime(2026, 3, 10));
      expect(noted.taskId, task.id);
      await tick(done: false);
      expect(await paid(), isEmpty);
    });

    test('opened much later, every missed payment of the last month is '
        'asked for, and each only once', () async {
      await bills.add(
        sub(cycle: BillingCycle.week, firstDay: DateTime(2026, 3, 10)),
      );
      now = DateTime(2026, 5, 20, 9);
      await Future.wait([bills.sync(), bills.sync()]);
      await bills.sync();
      expect((await open()).keys.toSet(), {
        DateTime(2026, 3, 17),
        for (final day in [21, 28]) DateTime(2026, 4, day),
        for (final day in [5, 12, 19, 26]) DateTime(2026, 5, day),
      });
    });

    test('stopping takes every open to-do and keeps what was paid; undo '
        'brings all of it back', () async {
      await bills.add(
        sub(cycle: BillingCycle.week, firstDay: DateTime(2026, 3, 10)),
      );
      now = DateTime(2026, 3, 25, 9);
      await bills.sync();
      final before = (await open()).keys.toSet();
      expect(before, hasLength(3));
      final bill = (await bills.all()).single;

      await bills.stop(bill.id);
      await bills.sync();
      expect(await bills.all(), isEmpty);
      expect(await open(), isEmpty);
      expect(reminders.events, isEmpty);
      expect(await paid(), hasLength(1));

      await bills.resume(bill.id);
      await bills.sync();
      expect((await open()).keys.toSet(), before);
      expect(reminders.events.values, [DateTime(2026, 3, 31, 8)]);
    });

    test('a payment deleted alone does not come back', () async {
      await bills.add(sub(firstDay: DateTime(2026, 3, 20)));
      await tasks.delete((await open()).values.single.id);
      await bills.sync();
      expect(await open(), isEmpty);
      now = DateTime(2026, 3, 21);
      await bills.sync();
      expect((await open()).keys, [DateTime(2026, 4, 20)]);
    });

    test('a new price renames the to-do; a new day moves it', () async {
      await bills.add(sub(firstDay: DateTime(2026, 3, 20)));
      final bill = (await bills.all()).single;
      await bills.update(
        bill.edited(
          name: 'Netflix',
          amount: 300000,
          category: ExpenseCategory.fun,
          cycle: bill.cycle,
        ),
      );
      final task = (await open()).values.single;
      expect(task.title, 'Pay Netflix 300000');

      await bills.update(
        (await bills.find(bill.id))!.edited(
          name: 'Netflix',
          amount: 300000,
          category: ExpenseCategory.fun,
          cycle: bill.cycle,
          firstDay: DateTime(2026, 3, 25),
        ),
        movedTaskId: task.id,
      );
      expect((await open()).keys, [DateTime(2026, 3, 25)]);
      expect(await paid(), isEmpty);
    });

    test(
      'an expense starts to repeat, and stops, from its own sheet',
      () async {
        final once = await expenses.add(
          amount: 90,
          note: 'Wifi',
          category: ExpenseCategory.bills,
          day: DateTime(2026, 3, 9),
        );
        await bills.follow(once, once, BillingCycle.month);
        expect(await paid(), hasLength(1), reason: 'not noted twice');
        expect((await open()).keys, [DateTime(2026, 4, 9)]);

        final payment = (await paid()).single;
        await bills.follow(
          payment,
          payment.edited(amount: 120),
          BillingCycle.month,
        );
        expect((await open()).values.single.title, 'Pay Wifi 120');

        await bills.follow(payment, payment, null);
        expect(await open(), isEmpty);
        expect(await paid(), hasLength(1));
      },
    );

    test('putting an old payment right leaves the coming ones', () async {
      await bills.add(sub(firstDay: DateTime(2026, 3, 10)));
      now = DateTime(2026, 4, 10, 9);
      await bills.sync();
      final task = (await open())[DateTime(2026, 4, 10)]!;
      await tasks.setDone(taskId: task.id, day: now, done: true);
      final old = (await paid()).last;
      expect(old.day, DateTime(2026, 3, 10));
      await bills.follow(old, old.edited(amount: 1), BillingCycle.month);
      expect((await bills.all()).single.amount, 260000);
    });

    test('a subscription from before gets its to-do, and its old reminder '
        'goes', () async {
      final db = await database.database;
      final id = await db.insert('subscriptions', {
        'name': 'Spotify',
        'amount': 59000,
        'cycle': 'month',
        'first_day': '2026-01-15',
        'remind_before': 1,
        'created_at': 0,
      });
      reminders.events[(200000 + id, 0)] = DateTime(2026, 3, 14, 8);
      await bills.sync();
      expect((await open()).keys, [DateTime(2026, 3, 15)]);
      expect(reminders.events.values, [DateTime(2026, 3, 15, 8)]);
      expect(await paid(), isEmpty);
    });
  });
}
