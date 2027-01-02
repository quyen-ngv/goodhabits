import '../../../../domain/models/cutback.dart';
import '../../../../domain/models/pet.dart';
import '../../../../domain/models/social_progress.dart';
import '../../../../l10n/app_localizations.dart';

/// [minutes] as a short span, such as `45m`.
String cutbackSpan(AppLocalizations l10n, int minutes) => spanText(
  minutes * 60,
  minute: l10n.widgetUnitMin,
  hour: l10n.widgetUnitHour,
);

/// What [mission] asks for, as one line.
String missionText(AppLocalizations l10n, DailyMission mission) =>
    switch (mission) {
      ItemsMission(:final target) => l10n.missionItemsDone(target),
      WithinMission(:final day) => l10n.missionWithin(
        cutbackSpan(l10n, day.goal),
      ),
    };

/// How far [mission] is today.
String missionStanding(AppLocalizations l10n, DailyMission mission) =>
    switch (mission) {
      ItemsMission(isDone: true) => l10n.missionDone,
      ItemsMission(:final progress, :final target) => '$progress/$target',
      WithinMission(:final day) => cutbackStanding(l10n, day),
    };

/// How far along [mission] is, from nothing to all of it. For minutes it is
/// how much of them is used up.
double missionShare(DailyMission mission) => switch (mission) {
  ItemsMission(:final progress, :final target) => progress / target,
  WithinMission(:final day) => day.goal == 0 ? 1 : (day.used ?? 0) / day.goal,
}.clamp(0, 1).toDouble();

/// How today stands against its goal, as far as it is known.
String cutbackStanding(AppLocalizations l10n, CutbackDay day) => day.isPastGoal
    ? l10n.missionOver
    : switch (day.left) {
        final left? => l10n.missionLeft(cutbackSpan(l10n, left)),
        null => l10n.missionWithin(cutbackSpan(l10n, day.goal)),
      };
