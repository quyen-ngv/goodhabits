import 'package:flutter/foundation.dart';

import 'event.dart';

/// How often a subscription is paid.
enum BillingCycle { week, month, year }

/// Something paid for again and again, such as a music or storage plan.
@immutable
class Subscription {
  const Subscription({
    required this.id,
    required this.name,
    required this.amount,
    required this.cycle,
    required this.firstDay,
    this.remindBefore = 1,
  });

  final int id;
  final String name;

  /// A plain number in the user's own currency, for one cycle.
  final double amount;
  final BillingCycle cycle;

  /// A day it is paid on; the others are counted from it.
  final DateTime firstDay;

  /// How many days ahead to remind; 0 is the morning it is paid.
  final int remindBefore;

  /// The first payment on or after the day of [from].
  DateTime nextOn(DateTime from) {
    final start = DateTime(from.year, from.month, from.day);
    if (!firstDay.isBefore(start)) {
      return DateTime(firstDay.year, firstDay.month, firstDay.day);
    }
    switch (cycle) {
      case BillingCycle.week:
        final past = daysBetween(firstDay, start) % DateTime.daysPerWeek;
        return DateTime(
          start.year,
          start.month,
          start.day + (past == 0 ? 0 : DateTime.daysPerWeek - past),
        );
      case BillingCycle.month:
        final on = _inMonth(start.year, start.month);
        return on.isBefore(start) ? _inMonth(start.year, start.month + 1) : on;
      case BillingCycle.year:
        final on = _inMonth(start.year, firstDay.month);
        return on.isBefore(start)
            ? _inMonth(start.year + 1, firstDay.month)
            : on;
    }
  }

  /// Its day in a month, or the last one of a shorter month.
  DateTime _inMonth(int year, int month) {
    final last = DateTime(year, month + 1, 0);
    return firstDay.day >= last.day
        ? last
        : DateTime(year, month, firstDay.day);
  }

  /// What it costs in a month on average.
  double get perMonth => switch (cycle) {
    BillingCycle.week => amount * 52 / 12,
    BillingCycle.month => amount,
    BillingCycle.year => amount / 12,
  };

  Subscription withId(int id) => Subscription(
    id: id,
    name: name,
    amount: amount,
    cycle: cycle,
    firstDay: firstDay,
    remindBefore: remindBefore,
  );
}
