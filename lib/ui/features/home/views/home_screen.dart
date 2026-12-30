import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../domain/models/companion_mood.dart';
import '../../../../domain/models/plant.dart';
import '../../../../domain/models/task.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../routing/routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/centered_message.dart';
import '../../../core/widgets/companion_character.dart';
import '../../../core/widgets/entrance.dart';
import '../../../core/widgets/flower_icon.dart';
import '../../settings/view_models/settings_view_model.dart';
import '../view_models/home_view_model.dart';
import 'add_item_sheet.dart';
import 'today_item_tile.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.viewModel,
    required this.settings,
  });

  final HomeViewModel viewModel;
  final SettingsViewModel settings;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: ListenableBuilder(
          listenable: Listenable.merge([viewModel, settings]),
          builder: (context, _) => Column(
            children: [
              _TopBar(today: viewModel.today),
              Entrance(
                child: _CompanionHeader(
                  name: settings.companionName,
                  mood: viewModel.mood,
                  plant: viewModel.plant,
                  cheers: viewModel.celebrations,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Entrance(
                delay: AppMotion.stagger,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                  ),
                  child: _PlantCard(
                    garden: viewModel.garden,
                    onTap: () => context.push(Routes.summary),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Expanded(child: _TodayList(viewModel: viewModel)),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.sm,
                  AppSpacing.lg,
                  AppSpacing.md,
                ),
                child: FilledButton.icon(
                  onPressed: () => _openAddSheet(context),
                  icon: const Icon(Icons.add_rounded),
                  label: Text(l10n.addItem),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openAddSheet(BuildContext context) async {
    final draft = await showModalBottomSheet<NewItemDraft>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const AddItemSheet(),
    );
    if (draft != null) {
      await viewModel.add(
        draft.title,
        draft.kind,
        reminderMinutes: draft.reminderMinutes,
      );
    }
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.today});

  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(
        start: AppSpacing.lg,
        end: AppSpacing.sm,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              MaterialLocalizations.of(context).formatMediumDate(today),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          IconButton(
            tooltip: l10n.notesTitle,
            icon: const Icon(Icons.sticky_note_2_outlined),
            onPressed: () => context.push(Routes.notes),
          ),
          IconButton(
            tooltip: l10n.settingsTitle,
            icon: const Icon(Icons.tune_rounded),
            onPressed: () => context.push(Routes.settings),
          ),
        ],
      ),
    );
  }
}

class _CompanionHeader extends StatelessWidget {
  const _CompanionHeader({
    required this.name,
    required this.mood,
    required this.plant,
    required this.cheers,
  });

  final String name;
  final CompanionMood mood;
  final DayPlant plant;
  final int cheers;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final line = switch (mood) {
      CompanionMood.sleepy => l10n.moodSleepy,
      CompanionMood.waiting => l10n.moodWaiting,
      CompanionMood.happy => l10n.moodHappy,
      CompanionMood.proud => l10n.moodProud,
    };
    // Short screens keep more room for the list.
    final isShort = MediaQuery.sizeOf(context).height < 700;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      child: Column(
        children: [
          // A soft glow in the plant's colour lifts the companion off the
          // page.
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(0, 0.1),
                // Ends inside the box, so the glow has no visible edge.
                radius: 0.45,
                colors: [
                  theme.colorScheme.secondary.withValues(alpha: 0.20),
                  theme.colorScheme.secondary.withValues(alpha: 0),
                ],
              ),
            ),
            child: Center(
              child: CompanionCharacter(
                mood: mood,
                size: isShort ? 140 : 176,
                growth: plant.growth,
                isBloomed: plant.isBloomed,
                flower: plant.kind,
                cheers: cheers,
                isInteractive: true,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            name,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          AnimatedSwitcher(
            duration: AppMotion.standard,
            reverseDuration: AppMotion.quick,
            switchInCurve: AppMotion.enter,
            switchOutCurve: AppMotion.exit,
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween(
                  begin: const Offset(0, 0.4),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
            ),
            child: Text(
              line,
              key: ValueKey(mood),
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
          ),
        ],
      ),
    );
  }
}

/// Today's seed: how close it is to flowering, which flower it turned out
/// to be, and the streak. Opens the garden.
class _PlantCard extends StatelessWidget {
  const _PlantCard({required this.garden, required this.onTap});

  final Garden garden;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final plant = garden.todayPlant;
    final streak = garden.streak;
    final title = plant.isBloomed
        ? flowerName(l10n, plant.kind)
        : l10n.seedMystery;
    final subtitle = !plant.isBloomed
        ? l10n.seedStepsLeft(plant.stepsLeft)
        : garden.isTodayNew
        ? l10n.seedNew
        : l10n.seedBloomed;

    return Material(
      color: scheme.surfaceContainer,
      borderRadius: BorderRadius.circular(AppRadius.card),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            AppSpacing.md,
            AppSpacing.sm + 2,
            AppSpacing.sm,
            AppSpacing.sm + 2,
          ),
          child: Row(
            children: [
              AnimatedSwitcher(
                duration: AppMotion.entrance,
                switchInCurve: AppMotion.spring,
                transitionBuilder: (child, animation) => ScaleTransition(
                  scale: animation,
                  child: FadeTransition(opacity: animation, child: child),
                ),
                child: FlowerIcon(
                  key: ValueKey(plant.isBloomed),
                  kind: plant.isBloomed ? plant.kind : null,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: AnimatedSwitcher(
                  duration: AppMotion.standard,
                  layoutBuilder: (current, previous) => Stack(
                    alignment: AlignmentDirectional.centerStart,
                    children: [...previous, ?current],
                  ),
                  child: Column(
                    key: ValueKey('$title$subtitle'),
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (streak > 0) ...[
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.local_fire_department_rounded,
                          size: 18,
                          color: scheme.tertiary,
                          semanticLabel: l10n.streakDays(streak),
                        ),
                        const SizedBox(width: 2),
                        ExcludeSemantics(
                          child: Text(
                            '$streak',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                  ],
                  _Pips(filled: plant.steps),
                ],
              ),
              Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: scheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One dot per step the plant needs to flower; grown steps are filled.
class _Pips extends StatelessWidget {
  const _Pips({required this.filled});

  final int filled;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var step = 0; step < plantFullSteps; step++)
            AnimatedContainer(
              duration: AppMotion.standard,
              curve: AppMotion.enter,
              margin: const EdgeInsetsDirectional.only(start: 4),
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: step < filled ? scheme.secondary : scheme.outlineVariant,
                shape: BoxShape.circle,
              ),
            ),
        ],
      ),
    );
  }
}

class _TodayList extends StatefulWidget {
  const _TodayList({required this.viewModel});

  final HomeViewModel viewModel;

  @override
  State<_TodayList> createState() => _TodayListState();
}

class _TodayListState extends State<_TodayList> {
  /// Items already on screen. The first batch enters one after the other;
  /// anything added later enters at once.
  final _shown = <int>{};

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final viewModel = widget.viewModel;

    if (viewModel.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (viewModel.hasError) {
      return CenteredMessage(
        title: l10n.loadError,
        action: TextButton(onPressed: viewModel.load, child: Text(l10n.retry)),
      );
    }
    if (viewModel.items.isEmpty) {
      return Entrance(
        delay: AppMotion.stagger * 3,
        child: CenteredMessage(
          title: l10n.emptyTodayTitle,
          body: l10n.emptyTodayBody,
        ),
      );
    }

    final isFirstBatch = _shown.isEmpty;
    final tiles = <Widget>[];
    for (final (index, item) in viewModel.items.indexed) {
      tiles.add(
        Entrance(
          key: ValueKey(item.task.id),
          delay: isFirstBatch
              ? AppMotion.stagger * (index < 8 ? index + 2 : 10)
              : Duration.zero,
          child: TodayItemTile(
            item: item,
            onToggle: () => viewModel.toggle(item),
            onDelete: () => _delete(context, item),
          ),
        ),
      );
      _shown.add(item.task.id);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Expanded(
                    child: Text(
                      l10n.todaySectionTitle,
                      style: theme.textTheme.headlineSmall,
                    ),
                  ),
                  Text(
                    l10n.todayProgress(viewModel.doneCount, viewModel.total),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              _ProgressBar(fraction: viewModel.doneCount / viewModel.total),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            itemCount: tiles.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (context, index) => tiles[index],
          ),
        ),
      ],
    );
  }

  Future<void> _delete(BuildContext context, TodayItem item) async {
    final messenger = ScaffoldMessenger.of(context);
    final message = AppLocalizations.of(context).itemDeleted;
    await widget.viewModel.delete(item);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

/// Today's progress as a thin bar that eases to its new length.
class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.fraction});

  final double fraction;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: fraction),
        duration: AppMotion.entrance,
        curve: AppMotion.enter,
        builder: (context, value, _) => LinearProgressIndicator(
          value: value,
          minHeight: 6,
          borderRadius: BorderRadius.circular(3),
          color: scheme.secondary,
          backgroundColor: scheme.outlineVariant,
        ),
      ),
    );
  }
}
