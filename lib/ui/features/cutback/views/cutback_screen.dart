import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

import '../../../../domain/models/companion_mood.dart';
import '../../../../domain/models/cutback.dart';
import '../../../../domain/models/pet.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_dialog.dart';
import '../../../core/widgets/centered_message.dart';
import '../../../core/widgets/companion_character.dart';
import '../../../core/widgets/wide_layout.dart';
import '../../pet/view_models/pet_view_model.dart';
import '../../pet/views/how_to_sheet.dart';
import '../../pet/views/pet_texts.dart';
import '../view_models/cutback_view_model.dart';
import 'cutback_text.dart';

/// Today's one mission, the gift it leads to, and the plan that makes it a
/// little harder every week.
class CutbackScreen extends StatelessWidget {
  const CutbackScreen({
    super.key,
    required this.viewModel,
    required this.pets,
    required this.onChooseApps,
  });

  final CutbackViewModel viewModel;

  /// Knows today's mission and what was earned.
  final PetViewModel pets;

  /// Opens the list of apps; done when the user is back from it.
  final Future<void> Function() onChooseApps;

  Future<void> _stop(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final isSure = await showConfirmDialog(
      context,
      title: l10n.cutbackStop,
      message: l10n.cutbackStopBody,
      confirmLabel: l10n.cutbackStop,
      isDestructive: true,
    );
    if (isSure) await viewModel.stop();
  }

  Future<void> _changeTarget(BuildContext context, CutbackPlan plan) async {
    final target = await showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      useSafeArea: true,
      builder: (context) => _TargetSheet(plan: plan),
    );
    if (target != null) await viewModel.changeTarget(target);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        titleSpacing: WideLayout.titleSpacing(context),
        title: Text(l10n.missionToday),
      ),
      body: ListenableBuilder(
        listenable: Listenable.merge([viewModel, pets]),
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
          final plan = viewModel.plan;
          return ListView(
            padding: WideLayout.page(
              context,
              const EdgeInsets.all(AppSpacing.md),
            ),
            children: [
              _MissionCard(pet: pets.pet),
              const SizedBox(height: AppSpacing.lg),
              Text(
                l10n.cutbackTitle,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.sm),
              ...plan == null ? _offer(context) : _running(context, plan),
            ],
          );
        },
      ),
    );
  }

  List<Widget> _offer(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (!viewModel.hasApps) {
      return [
        Text(l10n.cutbackIntro),
        const SizedBox(height: AppSpacing.xs),
        _Note(l10n.cutbackNeedApps),
        const SizedBox(height: AppSpacing.sm),
        FilledButton(
          key: const ValueKey('cutback-apps'),
          onPressed: () async {
            await onChooseApps();
            await viewModel.load();
          },
          child: Text(l10n.settingsApps),
        ),
      ];
    }
    final usual = viewModel.usual;
    final target = viewModel.target;
    final goal = Cutback.firstGoal(usual, target);
    return [
      Text(l10n.cutbackIntro),
      const SizedBox(height: AppSpacing.md),
      _Card(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (viewModel.isMeasured)
              Text(l10n.cutbackUsual(cutbackSpan(l10n, usual)))
            else ...[
              _MinutesSlider(
                key: const ValueKey('cutback-guess'),
                label: l10n.cutbackGuess,
                value: usual,
                least: leastGoal * 2,
                most: CutbackViewModel.mostMinutes,
                onChanged: viewModel.setGuess,
              ),
              _Note(l10n.cutbackGuessNote),
            ],
            if (usual > leastGoal) ...[
              const SizedBox(height: AppSpacing.md),
              _MinutesSlider(
                key: const ValueKey('cutback-target'),
                label: l10n.cutbackTarget,
                value: target,
                least: leastGoal,
                most: usual,
                onChanged: viewModel.setTarget,
              ),
            ],
            const SizedBox(height: AppSpacing.sm),
            Text(
              target < usual
                  ? l10n.cutbackWeeks(
                      Cutback.weeksTo(usual, target),
                      cutbackSpan(l10n, goal),
                    )
                  : l10n.missionWithin(cutbackSpan(l10n, goal)),
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ],
        ),
      ),
      if (viewModel.isRough) _Note(l10n.cutbackRough),
      const SizedBox(height: AppSpacing.md),
      FilledButton(
        key: const ValueKey('cutback-start'),
        onPressed: viewModel.start,
        child: Text(l10n.cutbackStart),
      ),
    ];
  }

  List<Widget> _running(BuildContext context, CutbackPlan plan) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return [
      Text(
        l10n.cutbackFromTo(
          cutbackSpan(l10n, plan.cutback.usual),
          cutbackSpan(l10n, plan.cutback.target),
        ),
        style: theme.textTheme.bodyLarge,
      ),
      if (_news(l10n, plan) case final news?) ...[
        const SizedBox(height: AppSpacing.xs),
        Text(news, key: const ValueKey('cutback-news')),
      ],
      const SizedBox(height: AppSpacing.sm),
      _Card(child: _Path(plan: plan)),
      const SizedBox(height: AppSpacing.sm),
      _Note(l10n.cutbackRule),
      if (viewModel.isRough) _Note(l10n.cutbackRough),
      const SizedBox(height: AppSpacing.sm),
      Wrap(
        alignment: WrapAlignment.center,
        spacing: AppSpacing.sm,
        children: [
          TextButton(
            key: const ValueKey('cutback-change'),
            onPressed: () => _changeTarget(context, plan),
            child: Text(l10n.cutbackChange),
          ),
          TextButton(
            key: const ValueKey('cutback-stop'),
            onPressed: () => _stop(context),
            child: Text(l10n.cutbackStop),
          ),
        ],
      ),
    ];
  }

  /// What last week did, or how long the target has been kept.
  static String? _news(AppLocalizations l10n, CutbackPlan plan) {
    if (plan.isThere) {
      return plan.weeksKept > 0
          ? l10n.cutbackKept(plan.weeksKept)
          : l10n.cutbackThere;
    }
    return switch (plan.review) {
      CutbackReview.down => l10n.cutbackDown,
      CutbackReview.stay => l10n.cutbackStay,
      CutbackReview.up => l10n.cutbackUp,
      null => null,
    };
  }
}

/// The one thing to do today, how far it is, and the gift that comes next.
class _MissionCard extends StatelessWidget {
  const _MissionCard({required this.pet});

  final Pet pet;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final mission = pet.mission;
    final isPast = mission is WithinMission && mission.day.isPastGoal;
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              CompanionCharacter(
                mood: isPast ? CompanionMood.waiting : CompanionMood.happy,
                size: 88,
                look: pet.look,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      missionText(l10n, mission),
                      style: theme.textTheme.titleLarge,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      missionStanding(l10n, mission),
                      style: theme.textTheme.bodyLarge,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          ClipRRect(
            borderRadius: BorderRadius.circular(5),
            child: LinearProgressIndicator(
              value: missionShare(mission),
              minHeight: 10,
              color: isPast ? AppColors.amber : AppColors.meadow,
              backgroundColor: scheme.outlineVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            '${l10n.missionDaysDone(pet.missionsDone)} · '
            '+${l10n.rewardTreats(DailyMission.treats)}',
            style: theme.textTheme.labelLarge,
          ),
          if (pet.nextGift case final gift?) ...[
            const SizedBox(height: AppSpacing.xs),
            Text('${l10n.giftNext}: ${rewardName(l10n, gift.reward)}'),
            StepBar(
              progress: pet.missionsDone.clamp(0, gift.missions),
              target: gift.missions,
            ),
          ],
          const SizedBox(height: AppSpacing.xs),
          _Note(l10n.missionHow),
        ],
      ),
    );
  }
}

/// Minutes a day, in steps of five.
class _MinutesSlider extends StatelessWidget {
  const _MinutesSlider({
    super.key,
    required this.label,
    required this.value,
    required this.least,
    required this.most,
    required this.onChanged,
  });

  final String label;
  final int value;
  final int least;
  final int most;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = l10n.cutbackPerDay(cutbackSpan(l10n, value));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label),
        Text(text, style: Theme.of(context).textTheme.titleLarge),
        Slider(
          value: value.clamp(least, most).toDouble(),
          min: least.toDouble(),
          max: most.toDouble(),
          semanticFormatterCallback: (_) => text,
          // A usual day need not be a round number; the end still is it.
          onChanged: (minutes) =>
              onChanged(((minutes / 5).round() * 5).clamp(least, most)),
        ),
      ],
    );
  }
}

/// Asks for another target; pops with it.
class _TargetSheet extends StatefulWidget {
  const _TargetSheet({required this.plan});

  final CutbackPlan plan;

  @override
  State<_TargetSheet> createState() => _TargetSheetState();
}

class _TargetSheetState extends State<_TargetSheet> {
  late int _target = widget.plan.cutback.target;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cutback = widget.plan.cutback;
    final most = [
      cutback.usual,
      cutback.target,
      leastGoal + 5,
    ].reduce((a, b) => a > b ? a : b);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        AppSpacing.lg + MediaQuery.viewPaddingOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _MinutesSlider(
            label: l10n.cutbackTarget,
            value: _target,
            least: cutback.target < leastGoal ? cutback.target : leastGoal,
            most: most,
            onChanged: (minutes) => setState(() => _target = minutes),
          ),
          const SizedBox(height: AppSpacing.md),
          FilledButton(
            key: const ValueKey('cutback-save'),
            onPressed: () => Navigator.of(context).pop(_target),
            child: Text(l10n.save),
          ),
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Material(
    color: Theme.of(context).colorScheme.surfaceContainer,
    borderRadius: BorderRadius.circular(AppRadius.card),
    clipBehavior: Clip.antiAlias,
    child: Padding(padding: const EdgeInsets.all(AppSpacing.md), child: child),
  );
}

class _Note extends StatelessWidget {
  const _Note(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Text(
        text,
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

/// The way down week by week: the last weeks, this one with its days, and
/// those still to go.
class _Path extends StatelessWidget {
  const _Path({required this.plan});

  /// Weeks gone by that stay on show.
  static const _before = 2;

  final CutbackPlan plan;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final past = plan.weeks.length - 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final week
            in plan.weeks.take(past).skip(past > _before ? past - _before : 0))
          _WeekRow(week: week),
        _WeekRow(week: plan.week, isNow: true),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          child: Row(
            children: [
              for (final day in plan.week.days)
                Expanded(
                  child: Center(
                    child: _DayDot(day: day, isToday: day == plan.today),
                  ),
                ),
            ],
          ),
        ),
        for (final week in plan.ahead) _WeekRow(week: week),
        const SizedBox(height: AppSpacing.xs),
        _Note(l10n.cutbackThen),
      ],
    );
  }
}

class _WeekRow extends StatelessWidget {
  const _WeekRow({required this.week, this.isNow = false});

  final CutbackWeek week;
  final bool isNow;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final style = isNow
        ? theme.textTheme.titleSmall?.copyWith(color: AppColors.meadow)
        : theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          Expanded(child: Text(l10n.cutbackWeek(week.number), style: style)),
          if (week.isOver) ...[
            Icon(LucideIcons.check, size: 16, color: style?.color),
            Text(' ${week.met}/7   ', style: style),
          ],
          Text(l10n.cutbackPerDay(cutbackSpan(l10n, week.goal)), style: style),
        ],
      ),
    );
  }
}

/// A tick for a day within its goal, the date for the rest, a ring around
/// today.
class _DayDot extends StatelessWidget {
  const _DayDot({required this.day, required this.isToday});

  final CutbackDay day;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isMet = day.isMet ?? false;
    return Semantics(
      label: MaterialLocalizations.of(context).formatMediumDate(day.date),
      checked: day.isOver ? isMet : null,
      excludeSemantics: true,
      child: Container(
        width: 34,
        height: 34,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isMet
              ? AppColors.meadow
              : day.isOver
              ? scheme.surfaceContainerHighest
              : null,
          border: isToday
              ? Border.all(color: scheme.primary, width: 2.5)
              : day.isOver
              ? null
              : Border.all(color: scheme.outlineVariant),
        ),
        child: isMet
            ? const Icon(LucideIcons.check, size: 18, color: Colors.white)
            : Text(
                '${day.date.day}',
                textScaler: TextScaler.noScaling,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: isToday ? scheme.primary : scheme.onSurfaceVariant,
                ),
              ),
      ),
    );
  }
}
