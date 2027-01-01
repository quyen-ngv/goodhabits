import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'lunar.dart';

/// Which calendar the date of an event is counted in.
enum EventCalendar { solar, lunar }

/// A day the user wants to be reminded of: a memorial day, a birthday, an
/// appointment. Its date is a day and a month of the solar or the lunar
/// calendar, so a yearly memorial day follows the moon the way it does on
/// a printed calendar.
@immutable
class LifeEvent {
  const LifeEvent({
    this.id = 0,
    required this.title,
    required this.calendar,
    required this.day,
    required this.month,
    this.year,
    this.repeatsYearly = false,
    this.remindBefore = defaultRemindBefore,
    this.minutes,
  });

  /// Days ahead the first reminder comes, unless the user picks another.
  static const defaultRemindBefore = 3;

  /// The choices offered for [remindBefore].
  static const remindChoices = [0, 1, 3, 7];

  final int id;
  final String title;
  final EventCalendar calendar;
  final int day;
  final int month;

  /// The year of [calendar] it happens in. Not used when [repeatsYearly].
  final int? year;
  final bool repeatsYearly;

  /// How many days ahead the user is reminded; 0 is only on the day.
  final int remindBefore;

  /// The time of day it starts at, in minutes after midnight, if it has one.
  final int? minutes;

  bool get isLunar => calendar == EventCalendar.lunar;

  LifeEvent withId(int id) => LifeEvent(
    id: id,
    title: title,
    calendar: calendar,
    day: day,
    month: month,
    year: year,
    repeatsYearly: repeatsYearly,
    remindBefore: remindBefore,
    minutes: minutes,
  );

  /// The calendar day it falls on in [year] of its own calendar.
  DateTime dateIn(int year) => isLunar
      ? solarDate(day, month, year)
      : DateTime(year, month, math.min(day, DateTime(year, month + 1, 0).day));

  /// The first day it falls on that is not before [from], or null when it
  /// is over.
  DateTime? nextOn(DateTime from) {
    final start = DateTime(from.year, from.month, from.day);
    final first = isLunar ? lunarDate(start).year : start.year;
    if (!repeatsYearly) {
      final on = dateIn(year ?? first);
      return on.isBefore(start) ? null : on;
    }
    for (var candidate = first; candidate <= first + 1; candidate++) {
      final on = dateIn(candidate);
      if (!on.isBefore(start)) return on;
    }
    return null;
  }

  /// Whether it falls on the calendar day [date].
  bool isOn(DateTime date) {
    final day = DateTime(date.year, date.month, date.day);
    return nextOn(day) == day;
  }
}

/// An event with the next day it falls on.
typedef UpcomingEvent = ({LifeEvent event, DateTime on, int daysLeft});

/// Whole days from the calendar day [from] to the calendar day [to].
int daysBetween(DateTime from, DateTime to) => DateTime.utc(
  to.year,
  to.month,
  to.day,
).difference(DateTime.utc(from.year, from.month, from.day)).inDays;
