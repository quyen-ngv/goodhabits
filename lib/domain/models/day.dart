/// Calendar-day helpers. Days are stored as `yyyy-MM-dd` in local time, so a
/// habit done at 23:50 counts for that evening wherever the user is.
String dayKey(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}

/// The calendar day before [date]. Uses the day field rather than subtracting
/// 24 hours, which would skip or repeat a day across a clock change.
DateTime previousDay(DateTime date) =>
    DateTime(date.year, date.month, date.day - 1);

/// Number of consecutive days in [doneDays] ending today, or ending yesterday
/// when today is not done yet (the streak is still alive until midnight).
///
/// Days for which [isDue] says no are rest days: they neither count nor end
/// the streak.
int currentStreak(
  Set<String> doneDays,
  DateTime today, {
  bool Function(DateTime day)? isDue,
}) {
  var cursor = doneDays.contains(dayKey(today)) ? today : previousDay(today);
  var streak = 0;
  // A habit that rests on every day would never end the walk back.
  for (var rests = 0; rests < 400;) {
    if (doneDays.contains(dayKey(cursor))) {
      streak++;
      rests = 0;
    } else if (isDue != null && !isDue(cursor)) {
      rests++;
    } else {
      break;
    }
    cursor = previousDay(cursor);
  }
  return streak;
}

/// Like [currentStreak], but one missed day between two good ones does not
/// end it. Missing a single day hardly matters for a habit, while losing a
/// streak makes people give up, so the streak forgives it. Only days in
/// [doneDays] are counted.
///
/// Days for which [isOff] says yes are passed over as if they were not in
/// the calendar: they neither count, nor end the streak, nor use up the
/// missed day.
int forgivingStreak(
  Set<String> doneDays,
  DateTime today, {
  bool Function(DateTime day)? isOff,
}) {
  bool isPassedOver(DateTime day) => isOff?.call(day) ?? false;
  DateTime dayBefore(DateTime day) {
    var before = previousDay(day);
    while (isPassedOver(before)) {
      before = previousDay(before);
    }
    return before;
  }

  var cursor = doneDays.contains(dayKey(today)) && !isPassedOver(today)
      ? today
      : dayBefore(today);
  var streak = 0;
  var hasJustSkipped = false;
  while (true) {
    if (doneDays.contains(dayKey(cursor))) {
      streak++;
      hasJustSkipped = false;
    } else if (streak > 0 &&
        !hasJustSkipped &&
        doneDays.contains(dayKey(dayBefore(cursor)))) {
      hasJustSkipped = true;
    } else {
      return streak;
    }
    cursor = dayBefore(cursor);
  }
}

/// The Monday of the week [day] is in.
DateTime weekStart(DateTime day) =>
    DateTime(day.year, day.month, day.day - (day.weekday - 1));
