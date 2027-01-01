import '../../../../domain/models/plant.dart';
import '../../../../domain/models/social_progress.dart';
import '../../../../domain/models/week_report.dart';
import '../../../../l10n/app_localizations.dart';

/// At most this many things are told, so the story stays short.
const _mostFacts = 4;

/// The week as the companion tells it: three to five short lines, the
/// concrete things first, then one small step.
List<String> weekStory(AppLocalizations l10n, WeekReport report) {
  if (report.isEmpty) {
    return [
      l10n.weekReportQuiet,
      l10n.weekReportQuietOwn,
      l10n.weekReportQuietStep,
    ];
  }
  final week = report.week;
  final before = report.before;

  /// [fact], and how it stands against the week before if there was one.
  String compared(String fact, int now, int then) => [
    fact,
    if (report.canCompare)
      if (now > then)
        l10n.weekReportMore(now - then)
      else if (now == then)
        l10n.weekReportSame
      else
        l10n.weekReportLess(then),
  ].join(' ');

  final facts = [
    if (week.walkedAway > 0)
      compared(
        l10n.weekReportWalked(week.walkedAway),
        week.walkedAway,
        before.walkedAway,
      ),
    if (_timeLine(l10n, report) case final line?)
      line
    else if (week.opened > 0)
      compared(
        [
          l10n.weekReportOpened(week.opened),
          // Where the system draws the pause the minutes are not told.
          if (week.openedMinutes > 0)
            l10n.weekReportOpenedMinutes(week.openedMinutes),
        ].join(' '),
        week.opened,
        before.opened,
      ),
    if (week.bloomed > 0) l10n.weekReportBloomed(week.bloomed),
    if (week.done > 0)
      compared(l10n.weekReportDone(week.done), week.done, before.done),
    if (week.focusMinutes > 0) l10n.weekReportFocused(week.focusMinutes),
  ].take(_mostFacts).toList();

  return [
    ...facts,
    switch (report.nextStep) {
      WeekStep.turnBack => l10n.weekReportStepTurnBack,
      WeekStep.growPlant => l10n.weekReportStepPlant(plantFullSteps),
      WeekStep.keepGoing => l10n.weekReportStepKeep,
    },
    // With little to tell about the user it tells what it did itself.
    if (facts.length < 3) l10n.weekReportOwn,
  ];
}

/// The time in the paused apps against the week before, or null when it is
/// not known.
String? _timeLine(AppLocalizations l10n, WeekReport report) {
  final now = report.week.pausedSeconds;
  final then = report.before.pausedSeconds;
  if (now == null || then == null) return null;
  final regained = report.regainedSeconds;
  return regained == null
      ? l10n.weekReportTime(_spokenTime(l10n, now), _spokenTime(l10n, then))
      : l10n.weekReportRegained(_spokenTime(l10n, regained));
}

/// [seconds] in whole words, as it is said aloud.
String _spokenTime(AppLocalizations l10n, int seconds) {
  final minutes = seconds ~/ 60;
  final hours = minutes ~/ 60;
  return [
    if (hours > 0) l10n.weekReportHours(hours),
    if (hours == 0 || minutes % 60 > 0) l10n.weekReportMinutes(minutes % 60),
  ].join(' ');
}

/// One good number of the week as the card shows it.
({String value, String label}) weekCardStat(
  AppLocalizations l10n,
  WeekGood kind,
  int amount,
) => switch (kind) {
  WeekGood.regained => (
    value: spanText(
      amount,
      minute: l10n.widgetUnitMin,
      hour: l10n.widgetUnitHour,
    ),
    label: l10n.weekCardRegained,
  ),
  WeekGood.walkedAway => (value: '$amount', label: l10n.weekCardWalked(amount)),
  WeekGood.bloomed => (value: '$amount', label: l10n.weekCardBloomed(amount)),
  WeekGood.done => (value: '$amount', label: l10n.weekCardDone(amount)),
  WeekGood.focus => (value: '$amount', label: l10n.weekCardFocus(amount)),
};
