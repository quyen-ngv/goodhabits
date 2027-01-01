import 'package:companion/data/repositories/subscription_repository.dart';
import 'package:companion/data/services/database_service.dart';
import 'package:companion/domain/models/subscription.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../fakes/fake_services.dart';

void main() {
  Subscription sub({
    int id = 0,
    String name = 'Netflix',
    double amount = 260000,
    BillingCycle cycle = BillingCycle.month,
    required DateTime firstDay,
    int remindBefore = 1,
  }) => Subscription(
    id: id,
    name: name,
    amount: amount,
    cycle: cycle,
    firstDay: firstDay,
    remindBefore: remindBefore,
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
    late SubscriptionRepository repository;

    setUp(() {
      sqfliteFfiInit();
      database = DatabaseService(
        factory: databaseFactoryFfi,
        path: inMemoryDatabasePath,
      );
      reminders = FakeReminderService();
      now = DateTime(2026, 3, 10, 9);
      repository = SubscriptionRepository(
        databaseService: database,
        reminderService: reminders,
        text: (amount, days) => '$amount in $days',
        clock: () => now,
      );
    });
    tearDown(() async => (await database.database).close());

    Map<int, DateTime> of(int id) => {
      for (final MapEntry(:key, :value) in reminders.events.entries)
        if (key.$1 == SubscriptionRepository.reminderBase + id) key.$2: value,
    };

    test('it comes back, soonest payment first', () async {
      await repository.add(sub(name: 'Late', firstDay: DateTime(2026, 3, 30)));
      await repository.add(
        sub(
          name: 'Soon',
          amount: 4.99,
          cycle: BillingCycle.year,
          firstDay: DateTime(2025, 3, 12),
          remindBefore: 3,
        ),
      );
      final all = await repository.all();
      expect([for (final item in all) item.name], ['Soon', 'Late']);
      expect(all.first.amount, 4.99);
      expect(all.first.cycle, BillingCycle.year);
      expect(all.first.firstDay, DateTime(2025, 3, 12));
      expect(all.first.remindBefore, 3);
    });

    test('two payments ahead are announced, and a reminder whose time has '
        'passed moves on to the next', () async {
      final ahead = await repository.add(sub(firstDay: DateTime(2026, 3, 20)));
      expect(of(ahead.id), {
        0: DateTime(2026, 3, 19, 8),
        1: DateTime(2026, 4, 19, 8),
      });
      // Paid tomorrow, and eight this morning is over.
      final late = await repository.add(sub(firstDay: DateTime(2026, 3, 11)));
      expect(of(late.id), {
        0: DateTime(2026, 4, 10, 8),
        1: DateTime(2026, 5, 10, 8),
      });
    });

    test('changing it moves the reminders, deleting it takes them '
        'away', () async {
      final saved = await repository.add(sub(firstDay: DateTime(2026, 3, 20)));
      await repository.update(
        sub(id: saved.id, firstDay: DateTime(2026, 3, 25), remindBefore: 0),
      );
      expect(of(saved.id)[0], DateTime(2026, 3, 25, 8));
      await repository.delete(saved.id);
      expect(of(saved.id), isEmpty);
      expect(await repository.all(), isEmpty);
    });

    test('opening the app later renews them', () async {
      final saved = await repository.add(sub(firstDay: DateTime(2026, 3, 20)));
      now = DateTime(2026, 6, 1, 9);
      await repository.syncReminders();
      expect(of(saved.id)[0], DateTime(2026, 6, 19, 8));
    });
  });
}
