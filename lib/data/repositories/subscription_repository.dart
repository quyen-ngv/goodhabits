import 'package:flutter/foundation.dart';

import '../../domain/models/day.dart';
import '../../domain/models/subscription.dart';
import '../services/database_service.dart';
import '../services/reminder_service.dart';

/// The words under the name in a reminder: how far away the payment is and
/// how much it will be.
typedef SubscriptionText = String Function(double amount, int daysLeft);

/// What the user pays for again and again, and the reminders before each
/// payment.
class SubscriptionRepository {
  SubscriptionRepository({
    required DatabaseService databaseService,
    ReminderService? reminderService,
    SubscriptionText? text,
    DateTime Function() clock = DateTime.now,
  }) : _databaseService = databaseService,
       _reminderService = reminderService,
       _text = text,
       _clock = clock;

  /// Their reminders use the places of calendar events from here on, which
  /// no calendar reaches.
  static const reminderBase = 200000;
  static const _morning = 8;

  final DatabaseService _databaseService;
  final ReminderService? _reminderService;
  final SubscriptionText? _text;
  final DateTime Function() _clock;

  /// Soonest payment first.
  Future<List<Subscription>> all() async {
    final db = await _databaseService.database;
    final rows = await db.query('subscriptions', orderBy: 'id');
    final now = _clock();
    return [
      for (final row in rows)
        Subscription(
          id: row['id']! as int,
          name: row['name']! as String,
          amount: (row['amount']! as num).toDouble(),
          cycle: BillingCycle.values.byName(row['cycle']! as String),
          firstDay: DateTime.parse(row['first_day']! as String),
          remindBefore: row['remind_before']! as int,
        ),
    ]..sort((a, b) => a.nextOn(now).compareTo(b.nextOn(now)));
  }

  Future<Subscription> add(Subscription subscription) async {
    final db = await _databaseService.database;
    final id = await db.insert('subscriptions', {
      ..._row(subscription),
      'created_at': _clock().millisecondsSinceEpoch,
    });
    final saved = subscription.withId(id);
    await _remind(saved, asks: true);
    return saved;
  }

  Future<void> update(Subscription subscription) async {
    final db = await _databaseService.database;
    await db.update(
      'subscriptions',
      _row(subscription),
      where: 'id = ?',
      whereArgs: [subscription.id],
    );
    await _remind(subscription, asks: true);
  }

  Future<void> delete(int id) async {
    final db = await _databaseService.database;
    await db.delete('subscriptions', where: 'id = ?', whereArgs: [id]);
    await _guarded(() => _reminderService?.cancelEvent(reminderBase + id));
  }

  /// Sets every reminder again. Two payments ahead are announced, so one
  /// month without opening the app does not silence them.
  Future<void> syncReminders() async {
    for (final subscription in await all()) {
      await _remind(subscription, asks: false);
    }
  }

  Future<void> _remind(Subscription subscription, {required bool asks}) =>
      _guarded(() async {
        final reminders = _reminderService;
        final text = _text;
        if (reminders == null || text == null) return;
        final eventId = reminderBase + subscription.id;
        await reminders.cancelEvent(eventId);
        if (asks) await reminders.requestPermission();
        final now = _clock();
        DateTime at(DateTime on) => DateTime(
          on.year,
          on.month,
          on.day - subscription.remindBefore,
          _morning,
        );
        var on = subscription.nextOn(now);
        if (!at(on).isAfter(now)) on = _after(subscription, on);
        for (var slot = 0; slot < 2; slot++) {
          await reminders.scheduleEvent(
            eventId: eventId,
            slot: slot,
            title: subscription.name,
            body: text(subscription.amount, subscription.remindBefore),
            when: at(on),
          );
          on = _after(subscription, on);
        }
      });

  static DateTime _after(Subscription subscription, DateTime on) =>
      subscription.nextOn(DateTime(on.year, on.month, on.day + 1));

  /// It is saved whether or not it can be announced.
  Future<void> _guarded(Future<void>? Function() work) async {
    try {
      await work();
    } on Exception catch (error, stackTrace) {
      debugPrint('Subscription reminder failed: $error\n$stackTrace');
    }
  }

  static Map<String, Object?> _row(Subscription subscription) => {
    'name': subscription.name,
    'amount': subscription.amount,
    'cycle': subscription.cycle.name,
    'first_day': dayKey(subscription.firstDay),
    'remind_before': subscription.remindBefore,
  };
}
