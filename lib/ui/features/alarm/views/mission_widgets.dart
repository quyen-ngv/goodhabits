import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

import '../../../../data/services/motion_service.dart';
import '../../../../domain/models/alarm_mission.dart';
import '../../../../domain/models/puzzle.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/fx.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/entrance.dart';
import '../view_models/alarm_view_model.dart';
import 'code_scanner.dart';
import 'mission_text.dart';

/// Builds the camera for an alarm that scans; tests put their own in.
typedef ScannerBuilder =
    Widget Function(ValueChanged<String> onCode, VoidCallback onUnavailable);

/// The pictures of the matching mission: a shape and a colour each, so
/// they can be told apart without reading and by more than colour alone.
const matchPictures = <(IconData, Color)>[
  (LucideIcons.sun, AppColors.amber),
  (LucideIcons.moon, Color(0xFF6366F1)),
  (LucideIcons.heart, AppColors.red),
  (LucideIcons.star, Color(0xFFEAB308)),
  (LucideIcons.flower_2, Color(0xFFEC4899)),
  (LucideIcons.droplet, AppColors.sky),
  (LucideIcons.tree_deciduous, AppColors.green),
  (LucideIcons.paw_print, Color(0xFF92400E)),
  (LucideIcons.eighth_notes, Color(0xFF7C3AED)),
  (LucideIcons.house, Color(0xFFEA580C)),
  (LucideIcons.cloud, Color(0xFF64748B)),
  (LucideIcons.zap, Color(0xFF0D9488)),
];

/// What the ringing alarm asks for, drawn large: the part of the screen
/// that changes with the mission.
class MissionArea extends StatelessWidget {
  const MissionArea({
    super.key,
    required this.viewModel,
    required this.motion,
    this.scannerBuilder,
  });

  final AlarmViewModel viewModel;
  final MotionService motion;
  final ScannerBuilder? scannerBuilder;

  @override
  Widget build(BuildContext context) {
    final mission = viewModel.mission;
    return switch (mission) {
      AlarmMission.hold => _HoldButton(onDone: viewModel.holdDone),
      AlarmMission.shake || AlarmMission.steps => _MotionCounter(
        key: ValueKey(mission),
        viewModel: viewModel,
        motion: motion,
      ),
      AlarmMission.match => _MatchRound(viewModel: viewModel),
      AlarmMission.mathEasy ||
      AlarmMission.mathMedium ||
      AlarmMission.mathHard => _Sum(viewModel: viewModel),
      AlarmMission.scan => _Scan(
        viewModel: viewModel,
        scannerBuilder: scannerBuilder,
      ),
    };
  }
}

/// One large round button to keep pressed until its ring is full.
class _HoldButton extends StatefulWidget {
  const _HoldButton({required this.onDone});

  final VoidCallback onDone;

  @override
  State<_HoldButton> createState() => _HoldButtonState();
}

class _HoldButtonState extends State<_HoldButton>
    with SingleTickerProviderStateMixin {
  late final _hold =
      AnimationController(
        vsync: this,
        duration: const Duration(seconds: AlarmGoal.holdSeconds),
      )..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          Fx.success();
          widget.onDone();
        }
      });

  @override
  void dispose() {
    _hold.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Center(
      child: Semantics(
        button: true,
        label: l10n.alarmHoldButton,
        onLongPress: widget.onDone,
        child: GestureDetector(
          key: const ValueKey('alarm-hold'),
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) {
            HapticFeedback.selectionClick();
            _hold.forward();
          },
          onTapUp: (_) => _hold.reverse(),
          onTapCancel: _hold.reverse,
          child: SizedBox.square(
            dimension: 208,
            child: Stack(
              alignment: Alignment.center,
              children: [
                AnimatedBuilder(
                  animation: _hold,
                  builder: (context, _) => SizedBox.square(
                    dimension: 208,
                    child: CircularProgressIndicator(
                      value: _hold.value,
                      strokeWidth: 10,
                      strokeCap: StrokeCap.round,
                      backgroundColor: scheme.outlineVariant,
                    ),
                  ),
                ),
                Container(
                  width: 168,
                  height: 168,
                  decoration: BoxDecoration(
                    color: scheme.primary,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: ExcludeSemantics(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            LucideIcons.pointer,
                            size: 48,
                            color: scheme.onPrimary,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            l10n.alarmHoldButton,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: scheme.onPrimary,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Shakes or steps counted up to the goal, as the phone feels them.
class _MotionCounter extends StatefulWidget {
  const _MotionCounter({
    super.key,
    required this.viewModel,
    required this.motion,
  });

  final AlarmViewModel viewModel;
  final MotionService motion;

  @override
  State<_MotionCounter> createState() => _MotionCounterState();
}

class _MotionCounterState extends State<_MotionCounter> {
  StreamSubscription<void>? _moves;

  @override
  void initState() {
    super.initState();
    final viewModel = widget.viewModel;
    final stream = viewModel.mission == AlarmMission.shake
        ? widget.motion.shakes()
        : widget.motion.steps();
    _moves = stream.listen(
      (_) {
        HapticFeedback.lightImpact();
        viewModel.addMotion();
      },
      // A phone that cannot feel it must not ring for ever.
      onError: (Object _) => viewModel.fallBack(),
    );
  }

  @override
  void dispose() {
    _moves?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final viewModel = widget.viewModel;
    return Column(
      children: [
        Icon(viewModel.mission.icon, size: 72, color: scheme.primary),
        const SizedBox(height: AppSpacing.sm),
        Text(
          l10n.alarmCount(viewModel.progress, viewModel.goal),
          style: theme.textTheme.displaySmall?.copyWith(
            fontWeight: FontWeight.w800,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: viewModel.progress / viewModel.goal,
            minHeight: 14,
            backgroundColor: scheme.outlineVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        TextButton(
          onPressed: viewModel.fallBack,
          child: Text(l10n.alarmCantDo, textAlign: TextAlign.center),
        ),
      ],
    );
  }
}

/// One picture to find among a few: no numbers and no words.
class _MatchRound extends StatelessWidget {
  const _MatchRound({required this.viewModel});

  final AlarmViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final round = viewModel.match;
    if (round == null) return const SizedBox.shrink();
    final (targetIcon, targetTint) = matchPictures[round.target];
    // On its side a phone is low; the answers should not need scrolling.
    final isLow = MediaQuery.sizeOf(context).height < 700;
    final targetSize = isLow ? 80.0 : 128.0;
    return Column(
      children: [
        Entrance(
          key: ValueKey('${viewModel.progress}/${round.target}'),
          child: Container(
            width: targetSize,
            height: targetSize,
            decoration: BoxDecoration(
              color: targetTint.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(AppRadius.card),
              border: Border.all(color: targetTint, width: 3),
            ),
            child: Icon(targetIcon, size: targetSize * 0.66, color: targetTint),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Icon(LucideIcons.chevron_down, color: scheme.outline),
        const SizedBox(height: AppSpacing.sm),
        // Three to a row at most, so no picture is left over on a line.
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: Wrap(
            alignment: WrapAlignment.center,
            spacing: AppSpacing.sm + 4,
            runSpacing: AppSpacing.sm + 4,
            children: [
              for (final option in round.options)
                _PictureTile(
                  key: ValueKey('match-$option'),
                  picture: option,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    viewModel.answer(option);
                  },
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PictureTile extends StatelessWidget {
  const _PictureTile({super.key, required this.picture, required this.onTap});

  final int picture;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (icon, tint) = matchPictures[picture];
    return Semantics(
      button: true,
      label: '${picture + 1}',
      child: Material(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            width: 92,
            height: 92,
            child: Icon(icon, size: 56, color: tint),
          ),
        ),
      ),
    );
  }
}

/// A sum and four answers on large buttons.
class _Sum extends StatelessWidget {
  const _Sum({required this.viewModel});

  final AlarmViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final Puzzle? puzzle = viewModel.puzzle;
    if (puzzle == null) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Entrance(
          key: ValueKey('${viewModel.progress}/${puzzle.question}'),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              puzzle.question,
              style: theme.textTheme.displaySmall?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: 1,
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        for (var row = 0; row < puzzle.options.length; row += 2)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm + 4),
            child: Row(
              children: [
                for (final (index, option)
                    in puzzle.options.skip(row).take(2).indexed) ...[
                  if (index > 0) const SizedBox(width: AppSpacing.sm + 4),
                  Expanded(
                    child: FilledButton.tonal(
                      key: ValueKey('${puzzle.question}/$option'),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(76),
                        textStyle: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      onPressed: () {
                        HapticFeedback.selectionClick();
                        viewModel.answer(option);
                      },
                      // The button only has a least height; with large
                      // type the number shrinks rather than breaks in two.
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text('$option'),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

/// The camera, waiting for the one code chosen for this alarm.
class _Scan extends StatelessWidget {
  const _Scan({required this.viewModel, this.scannerBuilder});

  final AlarmViewModel viewModel;
  final ScannerBuilder? scannerBuilder;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 260,
          child:
              scannerBuilder?.call(viewModel.scanned, viewModel.fallBack) ??
              CodeScanner(
                onCode: viewModel.scanned,
                onUnavailable: viewModel.fallBack,
              ),
        ),
        const SizedBox(height: AppSpacing.sm),
        TextButton(
          onPressed: viewModel.fallBack,
          child: Text(l10n.alarmCantDo, textAlign: TextAlign.center),
        ),
      ],
    );
  }
}
