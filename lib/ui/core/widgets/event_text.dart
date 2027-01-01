import 'dart:math' as math;

import 'package:flutter/painting.dart';
import 'package:intl/intl.dart';

import '../../../domain/models/event.dart';
import '../../../l10n/app_localizations.dart';
import '../theme/app_theme.dart';

/// The date of [event] as it is said: "15/7 lunar" or "5 Jan".
String eventDateText(AppLocalizations l10n, LifeEvent event) => event.isLunar
    ? l10n.lunarDate(event.day, '${event.month}')
    // A leap year, so that the 29th of February has a name too. A day the
    // month does not have is its last one, as it is on the calendar.
    : DateFormat.MMMd(l10n.localeName).format(
        DateTime(
          2000,
          event.month,
          math.min(event.day, DateTime(2000, event.month + 1, 0).day),
        ),
      );

/// How far away a day is: today, tomorrow, in so many days.
String eventWhenText(AppLocalizations l10n, int daysLeft) => switch (daysLeft) {
  0 => l10n.eventToday,
  1 => l10n.eventTomorrow,
  _ => l10n.eventInDays(daysLeft),
};

/// An upcoming event on one line: its title and how far away it is.
String upcomingLine(AppLocalizations l10n, UpcomingEvent upcoming) =>
    '${upcoming.event.title} · ${eventWhenText(l10n, upcoming.daysLeft)}';

/// The colour that says how near a day is: red today, orange within three
/// days, amber within a week, and none for what is still far away.
Color? eventUrgencyColor(int daysLeft) => switch (daysLeft) {
  <= 0 => const Color(0xFFDC2626),
  <= 3 => const Color(0xFFEA580C),
  <= 7 => AppColors.amber,
  _ => null,
};
