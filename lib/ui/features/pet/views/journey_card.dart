import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

import '../../../../data/repositories/journey_repository.dart';
import '../../../../domain/models/journey.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/fx.dart';
import '../../../core/theme/app_theme.dart';
import 'journey_texts.dart';

/// The companion's life of its own, in its room: where it is, how grown
/// it is, the character it has taken on and what it has found.
class JourneyCard extends StatelessWidget {
  const JourneyCard({
    super.key,
    required this.repository,
    required this.companionName,
    this.clock = DateTime.now,
  });

  final JourneyRepository repository;
  final String companionName;
  final DateTime Function() clock;

  Future<void> _hear(BuildContext context, Journey journey) async {
    final tale = journey.tale;
    if (tale == null) return;
    Fx.pop();
    // Closing the story without answering still counts the trip.
    final answer = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => _Story(
        tale: tale,
        finds: [?journey.find, ?journey.secondFind],
        recalled: journey.recalled,
        companionName: companionName,
      ),
    );
    await repository.hear(answer: answer);
  }

  Future<void> _listen(BuildContext context, int situation) async {
    Fx.pop();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => _Situation(situation),
    );
    await repository.tell(situation);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return ListenableBuilder(
      listenable: repository,
      builder: (context, _) {
        final journey = repository.journey;
        final now = clock();
        final status = journey.statusAt(now);
        final line =
            journeyLine(
              l10n,
              MaterialLocalizations.of(context),
              journey,
              now,
              companionName,
              alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(
                context,
              ),
            ) ??
            (repository.isResting
                ? l10n.restLine(companionName)
                : journey.canLeave(now)
                ? l10n.journeyHomeHint(companionName)
                : l10n.journeyDoneToday(companionName));
        final stage = journey.stage;
        final next = stage.next;
        final situation = journey.situationAt(now);
        final tastes = switch (repository.kind) {
          final kind? => tastesShown(kind, journey.trips),
          null => null,
        };
        final small = theme.textTheme.bodySmall?.copyWith(
          color: scheme.onSurfaceVariant,
        );
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Material(
            color: scheme.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(AppRadius.card),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Icon(switch (status) {
                        JourneyStatus.home => LucideIcons.house,
                        JourneyStatus.away => LucideIcons.mountain_snow,
                        JourneyStatus.back => LucideIcons.book_open_text,
                      }, color: scheme.onSurfaceVariant),
                      const SizedBox(width: AppSpacing.sm + 4),
                      Expanded(
                        child: Text(
                          line,
                          key: const ValueKey('journey-line'),
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                    ],
                  ),
                  if (status == JourneyStatus.back) ...[
                    const SizedBox(height: AppSpacing.sm + 4),
                    FilledButton.icon(
                      key: const ValueKey('journey-hear'),
                      onPressed: () => _hear(context, journey),
                      icon: const Icon(LucideIcons.book_open_text),
                      label: Text(l10n.journeyHear),
                    ),
                  ],
                  if (situation != null) ...[
                    const SizedBox(height: AppSpacing.sm + 4),
                    FilledButton.tonalIcon(
                      key: const ValueKey('journey-situation'),
                      onPressed: () => _listen(context, situation),
                      icon: const Icon(LucideIcons.message_circle),
                      label: Text(l10n.situationOpen),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.md),
                  // How grown it is, and how far the next stage is.
                  Row(
                    children: [
                      Text(
                        stageName(l10n, stage),
                        style: theme.textTheme.labelLarge,
                      ),
                      const Spacer(),
                      Text(
                        l10n.journeyTrips(journey.trips),
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      minHeight: 8,
                      backgroundColor: scheme.outlineVariant,
                      value: next == null
                          ? 1
                          : (journey.trips - stage.trips) /
                                (next.trips - stage.trips),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    next == null
                        ? l10n.journeyGrownUp(companionName)
                        : l10n.journeyGrow(journey.tripsToGrow, companionName),
                    style: small,
                  ),
                  // The rest is for who wants to know it.
                  _About(
                    title: l10n.petAbout(companionName),
                    children: [
                      for (final known in GrowthStage.values)
                        if (known.index <= stage.index)
                          _Ability(abilityText(l10n, known), style: small),
                      if (next != null)
                        _Ability(
                          l10n.journeyNextAbility(
                            stageName(l10n, next),
                            abilityText(l10n, next),
                          ),
                          style: small,
                          isKnown: false,
                        ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        l10n.journeyEnergy(journey.energy, Journey.maxEnergy),
                        style: theme.textTheme.labelLarge,
                      ),
                      Text(
                        l10n.journeyEnergyHint(companionName),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        l10n.journeyCharacter,
                        style: theme.textTheme.labelLarge,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      if (journey.traits.isEmpty)
                        Text(
                          l10n.journeyCharacterEmpty(companionName),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        )
                      else
                        Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.xs,
                          children: [
                            for (final trait in Trait.values)
                              if ((journey.traits[trait] ?? 0) > 0)
                                Chip(
                                  visualDensity: VisualDensity.compact,
                                  backgroundColor: trait == journey.mainTrait
                                      ? scheme.primaryContainer
                                      : null,
                                  label: Text(
                                    '${traitName(l10n, trait)} · '
                                    '${journey.traits[trait]}',
                                  ),
                                ),
                          ],
                        ),
                      if (tastes case (:final likes, :final dislikes)) ...[
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          l10n.tasteTitle,
                          style: theme.textTheme.labelLarge,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        if (likes.isNotEmpty)
                          Text(
                            l10n.tasteLikes(tasteNames(l10n, likes)),
                            style: theme.textTheme.bodyMedium,
                          ),
                        if (dislikes.isNotEmpty)
                          Text(
                            l10n.tasteDislikes(tasteNames(l10n, dislikes)),
                            style: theme.textTheme.bodyMedium,
                          ),
                        if (dislikes.length < 3)
                          Text(l10n.tasteMore(companionName), style: small),
                      ],
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        l10n.journeyBook(
                          journey.finds.length,
                          JourneyBook.finds,
                        ),
                        style: theme.textTheme.labelLarge,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.sm,
                        children: [
                          for (var find = 0; find < JourneyBook.finds; find++)
                            _Find(
                              find: find,
                              isFound: journey.finds.contains(find),
                            ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Everything else there is to know about the companion, closed at first.
class _About extends StatelessWidget {
  const _About({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Theme(
      data: theme.copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        trailing: const Icon(LucideIcons.chevrons_up_down, size: 20),
        key: const ValueKey('journey-about'),
        dense: true,
        visualDensity: VisualDensity.compact,
        tilePadding: EdgeInsets.zero,
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        title: Text(
          title,
          style: theme.textTheme.labelLarge?.copyWith(
            color: theme.colorScheme.primary,
          ),
        ),
        children: children,
      ),
    );
  }
}

/// Something the companion can do at its age, or the next thing it learns.
class _Ability extends StatelessWidget {
  const _Ability(this.text, {required this.style, this.isKnown = true});

  final String text;
  final TextStyle? style;
  final bool isKnown;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            isKnown ? LucideIcons.check : LucideIcons.lock,
            size: 16,
            color: isKnown ? AppColors.meadow : scheme.onSurfaceVariant,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: Text(text, style: style)),
        ],
      ),
    );
  }
}

/// A small thing that happened at home, told once.
class _Situation extends StatelessWidget {
  const _Situation(this.situation);

  final int situation;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.lg,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '“${situationText(l10n, situation)}”',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(height: 1.35),
            ),
            const SizedBox(height: AppSpacing.lg),
            FilledButton.tonal(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.situationClose, textAlign: TextAlign.center),
            ),
          ],
        ),
      ),
    );
  }
}

/// One place in the book of finds: the thing, or an empty spot.
class _Find extends StatelessWidget {
  const _Find({required this.find, required this.isFound});

  final int find;
  final bool isFound;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isRare = find >= JourneyBook.commonFinds;
    final label = isFound ? findName(l10n, find) : l10n.journeyUnknown;
    return Tooltip(
      message: label,
      triggerMode: TooltipTriggerMode.tap,
      child: Semantics(
        label: label,
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: isFound
                ? (isRare ? scheme.tertiaryContainer : scheme.primaryContainer)
                : scheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(AppRadius.small),
          ),
          child: Icon(
            isFound ? findIcons[find] : LucideIcons.circle_question_mark,
            size: 22,
            color: isFound
                ? (isRare
                      ? scheme.onTertiaryContainer
                      : scheme.onPrimaryContainer)
                : scheme.outline,
          ),
        ),
      ),
    );
  }
}

/// The story of a trip, perhaps with a word about something [recalled] from
/// home, what came back with it, and the question the companion asks. Closes with the number of the answer chosen.
class _Story extends StatelessWidget {
  const _Story({
    required this.tale,
    required this.finds,
    required this.recalled,
    required this.companionName,
  });

  final int tale;
  final List<int> finds;
  final int? recalled;
  final String companionName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final (question, first, second) = questionFor(l10n, tale);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.lg,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '“${taleText(l10n, tale)}”',
              style: theme.textTheme.titleLarge?.copyWith(height: 1.35),
            ),
            if (recalled case final recalled?) ...[
              const SizedBox(height: AppSpacing.md),
              Text(
                '“${situationRecall(l10n, recalled)}”',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
            for (final find in finds) ...[
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Icon(findIcons[find], color: scheme.onSurfaceVariant),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      l10n.journeyFound(companionName, findName(l10n, find)),
                      style: theme.textTheme.bodyLarge,
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            Text(question, style: theme.textTheme.titleMedium),
            const SizedBox(height: AppSpacing.sm + 4),
            FilledButton.tonal(
              key: const ValueKey('journey-answer-0'),
              onPressed: () => Navigator.of(context).pop(0),
              child: Text(first, textAlign: TextAlign.center),
            ),
            const SizedBox(height: AppSpacing.sm),
            FilledButton.tonal(
              key: const ValueKey('journey-answer-1'),
              onPressed: () => Navigator.of(context).pop(1),
              child: Text(second, textAlign: TextAlign.center),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.journeyJustListen),
            ),
          ],
        ),
      ),
    );
  }
}
