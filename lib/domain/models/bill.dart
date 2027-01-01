import 'package:flutter/foundation.dart';

import 'event.dart';
import 'expense.dart';

/// How often a bill is paid.
enum BillingCycle { week, month, year }

/// An expense that comes back: rent, wifi, a music plan.
@immutable
class Bill {
  const Bill({
    required this.id,
    required this.name,
    required this.amount,
    required this.cycle,
    required this.firstDay,
    this.category = ExpenseCategory.bills,
    this.minutes,
    this.madeUntil,
  });

  final int id;

  /// What it is for; may be empty, as the note of an expense may be.
  final String name;

  /// A plain number in the user's own currency, for one payment.
  final double amount;
  final BillingCycle cycle;

  /// A day it is paid on; the others are counted from it.
  final DateTime firstDay;
  final ExpenseCategory category;

  /// When to remind on the day, in minutes after midnight; null for the
  /// usual time.
  final int? minutes;

  /// The last payment that already has its to-do or was paid at once.
  final DateTime? madeUntil;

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

  /// The first payment after the day of [day].
  DateTime nextAfter(DateTime day) =>
      nextOn(DateTime(day.year, day.month, day.day + 1));

  /// Whether it is paid on [day] and has no to-do for it yet.
  bool isAheadOn(DateTime day) {
    final until = madeUntil;
    final start = DateTime(day.year, day.month, day.day);
    return (until == null || until.isBefore(start)) && nextOn(start) == start;
  }

  /// Its day in a month, or the last one of a shorter month.
  DateTime _inMonth(int year, int month) {
    final last = DateTime(year, month + 1, 0);
    return firstDay.day >= last.day
        ? last
        : DateTime(year, month, firstDay.day);
  }

  Bill edited({
    required String name,
    required double amount,
    required ExpenseCategory category,
    required BillingCycle cycle,
    DateTime? firstDay,
    int? minutes,
  }) => Bill(
    id: id,
    name: name,
    amount: amount,
    cycle: cycle,
    firstDay: firstDay ?? this.firstDay,
    category: category,
    minutes: minutes ?? this.minutes,
    madeUntil: madeUntil,
  );
}
