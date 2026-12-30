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
int currentStreak(Set<String> doneDays, DateTime today) {
  var cursor = doneDays.contains(dayKey(today)) ? today : previousDay(today);
  var streak = 0;
  while (doneDays.contains(dayKey(cursor))) {
    streak++;
    cursor = previousDay(cursor);
  }
  return streak;
}
