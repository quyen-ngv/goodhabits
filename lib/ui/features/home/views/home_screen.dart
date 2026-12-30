import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../../domain/models/companion_mood.dart';
import '../../../../domain/models/plant.dart';
import '../../../../domain/models/task.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../routing/routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/centered_message.dart';
import '../../../core/widgets/companion_character.dart';
import '../../../core/widgets/day_scene.dart';
import '../../../core/widgets/entrance.dart';
import '../../../core/widgets/flower_icon.dart';
import '../../settings/view_models/settings_view_model.dart';
import '../view_models/home_view_model.dart';
import 'item_sheet.dart';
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
    return Scaffold(
      body: SafeArea(
        child: ListenableBuilder(
          listenable: Listenable.merge([viewModel, settings]),
          builder: (context, _) {
            final phase = DayPhase.at(viewModel.today);
            void openGarden() => context.push(Routes.summary);
            return Column(
              children: [
                Expanded(
                  child: CustomScrollView(
                    slivers: [
                      SliverToBoxAdapter(
                        child: _TopBar(today: viewModel.today, phase: phase),
                      ),
                      SliverToBoxAdapter(
                        child: Entrance(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                            ),
                            child: _CompanionScene(
                              phase: phase,
                              mood: viewModel.mood,
                              garden: viewModel.garden,
                              cheers: viewModel.celebrations,
                              onOpenGarden: openGarden,
                            ),
                          ),
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: Entrance(
                          delay: AppMotion.stagger,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(
                              AppSpacing.md,
                              AppSpacing.sm + AppSpacing.xs,
                              AppSpacing.md,
                              0,
                            ),
                            child: _PlantCard(
                              garden: viewModel.garden,
                              onTap: openGarden,
                            ),
                          ),
                        ),
                      ),
                      ..._listSlivers(context),
                      const SliverToBoxAdapter(
                        child: SizedBox(height: AppSpacing.md),
                      ),
                    ],
                  ),
                ),
                _Composer(onTap: () => _openSheet(context)),
              ],
            );
          },
        ),
      ),
    );
  }

  List<Widget> _listSlivers(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (viewModel.isLoading) {
      return const [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(child: CircularProgressIndicator()),
        ),
      ];
    }
    if (viewModel.hasError) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: CenteredMessage(
            title: l10n.loadError,
            action: TextButton(
              onPressed: viewModel.load,
              child: Text(l10n.retry),
            ),
          ),
        ),
      ];
    }
    if (viewModel.items.isEmpty) {
      return [
        SliverToBoxAdapter(
          child: Entrance(
            delay: AppMotion.stagger * 3,
            child: Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xl),
              child: CenteredMessage(
                title: l10n.emptyTodayTitle,
                body: l10n.emptyTodayBody,
              ),
            ),
          ),
        ),
      ];
    }
    final theme = Theme.of(context);
    return [
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg,
            0,
          ),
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
      ),
      ..._section(context, TaskKind.habit, l10n.sectionHabits),
      ..._section(context, TaskKind.todo, l10n.sectionTodos),
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            0,
          ),
          child: Text(
            l10n.listHint,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    ];
  }

  /// A heading and the items of [kind], which can be dragged into a new
  /// order. Nothing at all when there are none.
  List<Widget> _section(BuildContext context, TaskKind kind, String title) {
    final items = kind == TaskKind.habit ? viewModel.habits : viewModel.todos;
    if (items.isEmpty) return const [];
    final theme = Theme.of(context);
    final done = items.where((item) => item.isDone).length;
    return [
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.sm,
          ),
          child: Row(
            children: [
              Expanded(child: Text(title, style: theme.textTheme.titleMedium)),
              Text(
                '$done/${items.length}',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
      ),
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        sliver: SliverReorderableList(
          itemCount: items.length,
          onReorder: (from, to) {
            HapticFeedback.selectionClick();
            viewModel.reorder(kind, from, to);
          },
          proxyDecorator: (child, _, animation) => ScaleTransition(
            scale: Tween(begin: 1.0, end: 1.03).animate(animation),
            child: child,
          ),
          itemBuilder: (context, index) {
            final item = items[index];
            return ReorderableDelayedDragStartListener(
              key: ValueKey(item.task.id),
              index: index,
              child: Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: TodayItemTile(
                  item: item,
                  onToggle: () => viewModel.toggle(item),
                  onEdit: () => _openSheet(context, item: item),
                  onDelete: () => _delete(context, item),
                ),
              ),
            );
          },
        ),
      ),
    ];
  }

  /// Opens the sheet to add an item, or to edit [item].
  Future<void> _openSheet(BuildContext context, {TodayItem? item}) async {
    final result = await showModalBottomSheet<ItemSheetResult>(
      context: context,
      isScrollControlled: true,
      builder: (_) => ItemSheet(initial: item?.task),
    );
    if (!context.mounted) return;
    switch (result) {
      case SaveItem():
        if (item == null) {
          await viewModel.add(
            result.title,
            result.kind,
            reminderMinutes: result.reminderMinutes,
            icon: result.icon,
          );
        } else {
          await viewModel.edit(
            item,
            title: result.title,
            kind: result.kind,
            reminderMinutes: result.reminderMinutes,
            icon: result.icon,
          );
        }
      case DeleteItem():
        if (item != null) await _delete(context, item);
      case null:
    }
  }

  Future<void> _delete(BuildContext context, TodayItem item) async {
    final messenger = ScaffoldMessenger.of(context);
    final message = AppLocalizations.of(context).itemDeleted;
    await viewModel.delete(item);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.today, required this.phase});

  final DateTime today;
  final DayPhase phase;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final greeting = switch (phase) {
      DayPhase.morning => l10n.greetingMorning,
      DayPhase.day => l10n.greetingDay,
      DayPhase.evening || DayPhase.night => l10n.greetingEvening,
    };
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.sm,
        AppSpacing.sm,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  greeting,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                  ),
                ),
                Text(
                  MaterialLocalizations.of(context).formatMediumDate(today),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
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

/// The companion in its little world, with what it says and two counters:
/// the streak and the flowers found so far.
class _CompanionScene extends StatelessWidget {
  const _CompanionScene({
    required this.phase,
    required this.mood,
    required this.garden,
    required this.cheers,
    required this.onOpenGarden,
  });

  final DayPhase phase;
  final CompanionMood mood;
  final Garden garden;
  final int cheers;
  final VoidCallback onOpenGarden;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final plant = garden.todayPlant;
    final line = switch (mood) {
      CompanionMood.sleepy => l10n.moodSleepy,
      CompanionMood.waiting => l10n.moodWaiting,
      CompanionMood.happy => l10n.moodHappy,
      CompanionMood.proud => l10n.moodProud,
    };
    // Short screens keep more room for the list.
    final isShort = MediaQuery.sizeOf(context).height < 700;
    final size = isShort ? 120.0 : 150.0;
    return DayScene(
      phase: phase,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.sm + AppSpacing.xs),
        child: Column(
          children: [
            Row(
              children: [
                _GlassPill(
                  icon: Icons.local_fire_department_rounded,
                  iconColor: const Color(0xFFFFC94D),
                  label: '${garden.streak}',
                  semanticLabel: l10n.streakDays(garden.streak),
                  onTap: onOpenGarden,
                ),
                const Spacer(),
                _GlassPill(
                  icon: Icons.local_florist_rounded,
                  iconColor: const Color(0xFFFFB3D1),
                  label:
                      '${garden.collection.length}/${FlowerKind.values.length}',
                  semanticLabel:
                      '${l10n.collectionTitle} '
                      '${l10n.collectionCount(garden.collection.length, FlowerKind.values.length)}',
                  onTap: onOpenGarden,
                ),
              ],
            ),
            // Room for the flower, which rises above the companion's box.
            SizedBox(height: size * 0.12),
            CompanionCharacter(
              mood: mood,
              size: size,
              growth: plant.growth,
              isBloomed: plant.isBloomed,
              flower: plant.kind,
              cheers: cheers,
              isInteractive: true,
              colors: sceneCompanionColors(phase),
            ),
            const SizedBox(height: AppSpacing.sm + AppSpacing.xs),
            // What the companion says, in a bubble that stays readable on
            // any sky.
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm + 2,
              ),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.94),
                borderRadius: BorderRadius.circular(18),
              ),
              child: AnimatedSwitcher(
                duration: AppMotion.standard,
                reverseDuration: AppMotion.quick,
                switchInCurve: AppMotion.enter,
                switchOutCurve: AppMotion.exit,
                child: Text(
                  line,
                  key: ValueKey(mood),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: const Color(0xFF0F172A),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A small dark-glass counter that reads on any sky.
class _GlassPill extends StatelessWidget {
  const _GlassPill({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.semanticLabel,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final String semanticLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: semanticLabel,
    child: Material(
      color: Colors.black.withValues(alpha: 0.24),
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 36, minWidth: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm + 2),
            child: ExcludeSemantics(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 18, color: iconColor),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    label,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Today's seed: how close it is to flowering and which flower it turned
/// out to be. Opens the garden.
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
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
        side: BorderSide(color: scheme.outlineVariant),
      ),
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
              _Pips(filled: plant.steps),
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
              width: 10,
              height: 10,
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

/// Today's progress as a bar that eases to its new length.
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
          minHeight: 8,
          borderRadius: BorderRadius.circular(4),
          color: scheme.secondary,
          backgroundColor: scheme.outlineVariant,
        ),
      ),
    );
  }
}

/// The bar at the bottom that looks like a message box. It does not take
/// text itself: a tap opens the sheet where an item is written.
class _Composer extends StatelessWidget {
  const _Composer({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.sm + AppSpacing.xs,
      ),
      child: Semantics(
        button: true,
        label: l10n.addItem,
        child: Material(
          color: scheme.surfaceContainer,
          elevation: 3,
          shadowColor: scheme.primary.withValues(alpha: 0.35),
          shape: StadiumBorder(side: BorderSide(color: scheme.outlineVariant)),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Row(
                children: [
                  const SizedBox(width: AppSpacing.sm),
                  Icon(Icons.add_rounded, color: scheme.onSurfaceVariant),
                  const SizedBox(width: AppSpacing.sm + AppSpacing.xs),
                  Expanded(
                    child: Text(
                      l10n.composerHint,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: scheme.onSurfaceVariant,
                        height: 1.2,
                      ),
                    ),
                  ),
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: scheme.primary,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.arrow_upward_rounded,
                      color: scheme.onPrimary,
                      size: 22,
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
