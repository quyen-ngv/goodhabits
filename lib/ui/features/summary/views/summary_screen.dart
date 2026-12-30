import 'package:flutter/material.dart';

import '../../../../domain/models/plant.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/centered_message.dart';
import '../../../core/widgets/companion_character.dart';
import '../../../core/widgets/entrance.dart';
import '../../../core/widgets/flower_icon.dart';
import '../../../core/widgets/plant_sprite.dart';
import '../view_models/summary_view_model.dart';

class SummaryScreen extends StatelessWidget {
  const SummaryScreen({super.key, required this.viewModel});

  final SummaryViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.summaryTitle)),
      body: ListenableBuilder(
        listenable: viewModel,
        builder: (context, _) {
          if (viewModel.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (viewModel.hasError) {
            return CenteredMessage(
              title: l10n.loadError,
              action: TextButton(
                onPressed: viewModel.load,
                child: Text(l10n.retry),
              ),
            );
          }
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              Center(
                child: CompanionCharacter(
                  mood: viewModel.mood,
                  size: 150,
                  growth: viewModel.plants.last.growth,
                  isBloomed: viewModel.plants.last.isBloomed,
                  flower: viewModel.plants.last.kind,
                  isInteractive: true,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              _Stat(
                value: '${viewModel.done}/${viewModel.total}',
                label: l10n.summaryDoneLabel,
              ),
              const SizedBox(height: AppSpacing.sm),
              _Stat(
                value: '${viewModel.counts.resisted}',
                label: l10n.summaryResistedLabel,
                highlight: viewModel.counts.resisted > 0,
              ),
              const SizedBox(height: AppSpacing.sm),
              _Stat(
                value: '${viewModel.counts.continued}',
                label: l10n.summaryContinuedLabel,
              ),
              const SizedBox(height: AppSpacing.sm),
              _Stat(
                value: '${viewModel.garden.streak}',
                label: l10n.summaryStreakLabel,
                highlight: viewModel.garden.streak > 0,
              ),
              const SizedBox(height: AppSpacing.xl),
              _Garden(
                plants: viewModel.plants,
                bloomedDays: viewModel.bloomedDays,
              ),
              const SizedBox(height: AppSpacing.xl),
              _Collection(found: viewModel.garden.collection),
              const SizedBox(height: AppSpacing.xl),
              Text(
                l10n.summaryClosing,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium,
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.value,
    required this.label,
    this.highlight = false,
  });

  final String value;
  final String label;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Text(
            value,
            style: theme.textTheme.headlineSmall?.copyWith(
              color: highlight ? scheme.secondary : scheme.onSurface,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

/// The last four weeks, one plant per day, a week per row. Today is last.
class _Garden extends StatelessWidget {
  const _Garden({required this.plants, required this.bloomedDays});

  final List<DayPlant> plants;
  final int bloomedDays;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Expanded(
              child: Text(l10n.gardenTitle, style: theme.textTheme.titleLarge),
            ),
            Text(l10n.gardenBloomDays(bloomedDays), style: muted),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: scheme.surfaceContainer,
            borderRadius: BorderRadius.circular(AppRadius.card),
          ),
          child: ExcludeSemantics(
            child: GridView.count(
              crossAxisCount: DateTime.daysPerWeek,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: AppSpacing.sm,
              children: [
                for (final (index, plant) in plants.indexed)
                  Entrance(
                    delay: const Duration(milliseconds: 14) * index,
                    rise: 8,
                    child: DecoratedBox(
                      // A ring marks today, the plant still growing.
                      decoration: index == plants.length - 1
                          ? BoxDecoration(
                              border: Border.all(color: scheme.outlineVariant),
                              borderRadius: BorderRadius.circular(12),
                            )
                          : const BoxDecoration(),
                      child: LayoutBuilder(
                        builder: (context, box) => PlantSprite(
                          plant: plant,
                          size: box.biggest.shortestSide,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(l10n.gardenRule, style: muted),
      ],
    );
  }
}

/// Every flower a seed can hold. The ones already grown show their name and
/// how often they bloomed; the rest stay a mystery.
class _Collection extends StatelessWidget {
  const _Collection({required this.found});

  final Map<FlowerKind, int> found;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Expanded(
              child: Text(
                l10n.collectionTitle,
                style: theme.textTheme.titleLarge,
              ),
            ),
            Text(
              l10n.collectionCount(found.length, FlowerKind.values.length),
              style: muted,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (index, kind) in FlowerKind.values.indexed) ...[
              if (index > 0) const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: _FlowerCell(kind: kind, count: found[kind] ?? 0),
              ),
            ],
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(l10n.collectionHint, style: muted),
      ],
    );
  }
}

class _FlowerCell extends StatelessWidget {
  const _FlowerCell({required this.kind, required this.count});

  final FlowerKind kind;
  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isFound = count > 0;
    return Semantics(
      label: isFound
          ? '${flowerName(AppLocalizations.of(context), kind)} $count'
          : '?',
      child: ExcludeSemantics(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          decoration: BoxDecoration(
            color: scheme.surfaceContainer,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              FlowerIcon(kind: isFound ? kind : null, size: 30),
              const SizedBox(height: AppSpacing.xs),
              Text(
                isFound ? '×$count' : '?',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: isFound ? scheme.onSurface : scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
