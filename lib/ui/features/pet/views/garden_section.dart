import 'package:flutter/material.dart';

import '../../../../domain/models/garden_story.dart';
import '../../../../domain/models/plant.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/entrance.dart';
import '../../../core/widgets/flower_icon.dart';
import '../../../core/widgets/plant_sprite.dart';
import '../../../core/widgets/scene_things.dart';
import 'how_to_sheet.dart';

/// Words begin a little inside the cards, as in every section of the room.
const _inset = EdgeInsets.symmetric(horizontal: AppSpacing.sm);

/// What a chapter of the garden's story is called.
String chapterTitle(AppLocalizations l10n, GardenChapter chapter) =>
    switch (chapter) {
      GardenChapter.bareLand => l10n.storyBareTitle,
      GardenChapter.firstFlower => l10n.storyFirstTitle,
      GardenChapter.butterflies => l10n.storyButterflyTitle,
      GardenChapter.fence => l10n.storyFenceTitle,
      GardenChapter.lantern => l10n.storyLanternTitle,
      GardenChapter.blossomTree => l10n.storyTreeTitle,
    };

/// What happens in it, told about the companion called [name].
String chapterText(AppLocalizations l10n, GardenChapter chapter, String name) =>
    switch (chapter) {
      GardenChapter.bareLand => l10n.storyBareText(name),
      GardenChapter.firstFlower => l10n.storyFirstText(name),
      GardenChapter.butterflies => l10n.storyButterflyText(name),
      GardenChapter.fence => l10n.storyFenceText(name),
      GardenChapter.lantern => l10n.storyLanternText(name),
      GardenChapter.blossomTree => l10n.storyTreeText(name),
    };

/// The picture of what it brings.
String chapterThing(GardenChapter chapter) => switch (chapter) {
  GardenChapter.bareLand => 'bud',
  GardenChapter.firstFlower => 'daisy',
  GardenChapter.butterflies => 'butterfly',
  GardenChapter.fence => 'fence',
  GardenChapter.lantern => 'lantern',
  GardenChapter.blossomTree => 'blossom',
};

/// Where the story of the garden stands, and what comes next.
class _Story extends StatelessWidget {
  const _Story({required this.garden, required this.companionName});

  final Garden garden;
  final String companionName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final blooms = garden.blooms.length + (garden.todayPlant.isBloomed ? 1 : 0);
    final chapter = GardenChapter.of(blooms);
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    return Container(
      key: const ValueKey('garden-story'),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Row(
        children: [
          ThingImage(chapterThing(chapter), size: 72),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  chapterTitle(l10n, chapter),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(chapterText(l10n, chapter, companionName), style: muted),
                if (chapter.next case final next?) ...[
                  const SizedBox(height: AppSpacing.sm + AppSpacing.xs),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      minHeight: 6,
                      value:
                          (blooms - chapter.blooms) /
                          (next.blooms - chapter.blooms),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs + 2),
                  Text(
                    l10n.storyNext(
                      next.blooms - blooms,
                      chapterTitle(l10n, next),
                    ),
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// How far the plant of today is, and what makes it grow.
class _HowItGrows extends StatelessWidget {
  const _HowItGrows({required this.plant});

  final DayPlant plant;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      key: const ValueKey('garden-how'),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              PlantSprite(plant: plant, size: 56),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.growToday,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    StepBar(
                      progress: plantFullSteps - plant.stepsLeft,
                      target: plantFullSteps,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      plant.isBloomed
                          ? l10n.growDone
                          : l10n.growLeft(plant.stepsLeft),
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            l10n.growHow,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          const GoodChoices(),
        ],
      ),
    );
  }
}

/// The story of the garden, then the last four weeks, one plant per day, a week per row. Today is last.
class GardenSection extends StatelessWidget {
  const GardenSection({
    super.key,
    required this.garden,
    required this.companionName,
  });

  final Garden garden;
  final String companionName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final plants = garden.recent(gardenDays);
    final bloomedDays = plants.where((plant) => plant.isBloomed).length;
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Story(garden: garden, companionName: companionName),
        const SizedBox(height: AppSpacing.md),
        _HowItGrows(plant: garden.todayPlant),
        const SizedBox(height: AppSpacing.lg),
        Padding(
          padding: _inset,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: Text(
                  l10n.gardenTitle,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Text(l10n.gardenBloomDays(bloomedDays), style: muted),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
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
              // Or it takes the height of the bar on top as its own.
              padding: EdgeInsets.zero,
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
                              borderRadius: BorderRadius.circular(
                                AppRadius.small,
                              ),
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
      ],
    );
  }
}

/// Every flower a seed can hold. The ones already grown show their name and
/// how often they bloomed; the rest stay a mystery.
class CollectionSection extends StatelessWidget {
  const CollectionSection({super.key, required this.found});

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
        Padding(
          padding: _inset,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: Text(
                  l10n.collectionTitle,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Text(
                l10n.collectionCount(found.length, FlowerKind.values.length),
                style: muted,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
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
    final l10n = AppLocalizations.of(context);
    return Semantics(
      button: !isFound,
      label: isFound
          ? '${flowerName(l10n, kind)} $count'
          : l10n.flowerUnknownTitle,
      child: Material(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(AppRadius.small),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: isFound ? null : () => showUnknownFlowerSheet(context),
          child: ExcludeSemantics(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              child: Column(
                children: [
                  FlowerIcon(kind: isFound ? kind : null, size: 30),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    isFound ? '×$count' : '?',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: isFound
                          ? scheme.onSurface
                          : scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
