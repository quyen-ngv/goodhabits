import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

import '../../../../domain/models/journey.dart';
import '../../../../l10n/app_localizations.dart';

/// The story with number [tale], as the companion tells it.
String taleText(AppLocalizations l10n, int tale) => [
  l10n.tale0,
  l10n.tale1,
  l10n.tale2,
  l10n.tale3,
  l10n.tale4,
  l10n.tale5,
  l10n.tale6,
  l10n.tale7,
  l10n.tale8,
  l10n.tale9,
  l10n.tale10,
  l10n.tale11,
  ...l10n.talesByKind.split('|'),
  ...l10n.talesByStage.split('|'),
][tale % JourneyBook.tales];

/// What happened to the companion at home, by number, as it tells it.
String situationText(AppLocalizations l10n, int situation) =>
    l10n.situationTales.split('|')[situation];

/// How it comes back to that later.
String situationRecall(AppLocalizations l10n, int situation) =>
    l10n.situationRecalls.split('|')[situation];

/// What a companion learns on reaching [stage].
String abilityText(AppLocalizations l10n, GrowthStage stage) =>
    l10n.journeyAbilities.split('|')[stage.index];

/// The names of [things] it has a taste for, in one line.
String tasteNames(AppLocalizations l10n, List<int> things) {
  final names = l10n.tasteNames.split('|');
  return [for (final thing in things) names[thing]].join(', ');
}

/// The name of the find with number [find].
String findName(AppLocalizations l10n, int find) => [
  l10n.find0,
  l10n.find1,
  l10n.find2,
  l10n.find3,
  l10n.find4,
  l10n.find5,
  l10n.find6,
  l10n.find7,
  l10n.find8,
  l10n.find9,
  l10n.find10,
  l10n.find11,
  l10n.find12,
  l10n.find13,
  l10n.find14,
  l10n.find15,
][find % JourneyBook.finds];

/// The question that goes with the story [tale], and its two answers.
(String, String, String) questionFor(AppLocalizations l10n, int tale) => [
  (l10n.ask0, l10n.ask0a, l10n.ask0b),
  (l10n.ask1, l10n.ask1a, l10n.ask1b),
  (l10n.ask2, l10n.ask2a, l10n.ask2b),
  (l10n.ask3, l10n.ask3a, l10n.ask3b),
  (l10n.ask4, l10n.ask4a, l10n.ask4b),
  (l10n.ask5, l10n.ask5a, l10n.ask5b),
][JourneyBook.questionFor(tale)];

/// A picture for each find: the near ones first, then the far ones.
const findIcons = <IconData>[
  LucideIcons.circle,
  LucideIcons.bird,
  LucideIcons.leaf,
  LucideIcons.sprout,
  LucideIcons.waves_horizontal,
  LucideIcons.tree_deciduous,
  LucideIcons.circle_dot,
  LucideIcons.flower_2,
  LucideIcons.lamp,
  LucideIcons.map,
  LucideIcons.star,
  LucideIcons.cloud,
  LucideIcons.bell,
  LucideIcons.feather,
  LucideIcons.compass,
  LucideIcons.circle_dot_dashed,
];

String stageName(AppLocalizations l10n, GrowthStage stage) => switch (stage) {
  GrowthStage.baby => l10n.journeyStageBaby,
  GrowthStage.small => l10n.journeyStageSmall,
  GrowthStage.big => l10n.journeyStageBig,
  GrowthStage.grown => l10n.journeyStageGrown,
};

String traitName(AppLocalizations l10n, Trait trait) => switch (trait) {
  Trait.curious => l10n.traitCurious,
  Trait.calm => l10n.traitCalm,
  Trait.playful => l10n.traitPlayful,
  Trait.caring => l10n.traitCaring,
  Trait.brave => l10n.traitBrave,
};

/// Where the companion is, in one line; null when it is simply at home.
String? journeyLine(
  AppLocalizations l10n,
  MaterialLocalizations material,
  Journey journey,
  DateTime now,
  String name, {
  bool alwaysUse24HourFormat = false,
}) => switch (journey.statusAt(now)) {
  JourneyStatus.home => null,
  JourneyStatus.away => l10n.journeyAway(
    name,
    material.formatTimeOfDay(
      TimeOfDay.fromDateTime(journey.backAt!),
      alwaysUse24HourFormat: alwaysUse24HourFormat,
    ),
  ),
  JourneyStatus.back => l10n.journeyBack(name),
};
