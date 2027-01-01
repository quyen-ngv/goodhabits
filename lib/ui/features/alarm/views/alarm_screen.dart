import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../data/services/motion_service.dart';
import '../../../../domain/models/alarm_mission.dart';
import '../../../../domain/models/companion_mood.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/fx.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/wide_layout.dart';
import '../../../core/widgets/companion_character.dart';
import '../../../core/widgets/entrance.dart';
import '../view_models/alarm_view_model.dart';
import 'mission_text.dart';
import 'mission_widgets.dart';

/// Shown while an alarm rings. It goes quiet once the alarm's mission is
/// done; the emergency way out stays in sight the whole time.
class AlarmScreen extends StatelessWidget {
  const AlarmScreen({
    super.key,
    required this.viewModel,
    required this.onDone,
    this.motion = const NoMotionService(),
    this.scannerBuilder,
  });

  final AlarmViewModel viewModel;

  /// Called once the alarm is off and the user moves on.
  final VoidCallback onDone;

  /// What feels the shakes and steps.
  final MotionService motion;
  final ScannerBuilder? scannerBuilder;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final isFinished = viewModel.isFinished;
        final mission = viewModel.mission;
        final hint = switch (viewModel) {
          AlarmViewModel(wasWrong: true) when mission == AlarmMission.scan =>
            l10n.alarmScanWrong,
          AlarmViewModel(wasWrong: true, wasEased: true) =>
            '${l10n.alarmWrong} ${l10n.alarmEased}',
          AlarmViewModel(wasWrong: true) => l10n.alarmWrong,
          _ => mission.hint(l10n),
        };
        return PopScope(
          // Going back would leave the alarm ringing behind the app.
          canPop: viewModel.isTest,
          child: Scaffold(
            body: SafeArea(
              child: ContentWidth(
                maxWidth: 560,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      // A small phone or large type scrolls instead of
                      // cutting the mission off.
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.lg,
                          AppSpacing.md,
                          AppSpacing.lg,
                          AppSpacing.md,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (viewModel.isTest)
                              Text(
                                l10n.alarmTestBanner,
                                textAlign: TextAlign.center,
                                style: theme.textTheme.labelLarge?.copyWith(
                                  color: scheme.primary,
                                ),
                              ),
                            _Clock(now: () => viewModel.now),
                            if (viewModel.title.isNotEmpty)
                              Text(
                                viewModel.title,
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.headlineSmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            const SizedBox(height: AppSpacing.sm),
                            Center(
                              child: CompanionCharacter(
                                // Skipping the mission is fine, but nothing
                                // to cheer about.
                                mood: isFinished && !viewModel.wasEmergency
                                    ? CompanionMood.proud
                                    : CompanionMood.waiting,
                                size: isFinished ? 150 : 92,
                                cheers: mission.hasRounds
                                    ? viewModel.progress
                                    : 0,
                                isInteractive: true,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            if (isFinished) ...[
                              Text(
                                viewModel.wasEmergency
                                    ? l10n.alarmStopped
                                    : l10n.alarmDone,
                                textAlign: TextAlign.center,
                                style: theme.textTheme.headlineSmall,
                              ),
                              if (viewModel.asksAgain) ...[
                                const SizedBox(height: AppSpacing.sm),
                                Text(
                                  l10n.alarmAskLater,
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.bodyLarge?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ] else ...[
                              Text(
                                hint,
                                key: const ValueKey('alarm-hint'),
                                textAlign: TextAlign.center,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: viewModel.wasWrong
                                      ? scheme.error
                                      : scheme.onSurface,
                                ),
                              ),
                              if (mission.hasRounds) ...[
                                const SizedBox(height: AppSpacing.sm),
                                _Progress(
                                  done: viewModel.progress,
                                  total: viewModel.goal,
                                ),
                              ],
                              const SizedBox(height: AppSpacing.lg),
                              MissionArea(
                                viewModel: viewModel,
                                motion: motion,
                                scannerBuilder: scannerBuilder,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    // Below the scrolling part, so it is always in sight.
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.lg,
                        0,
                        AppSpacing.lg,
                        AppSpacing.md,
                      ),
                      child: isFinished
                          ? FilledButton(
                              onPressed: onDone,
                              child: Text(l10n.alarmContinue),
                            )
                          : viewModel.isTest
                          ? TextButton(
                              onPressed: onDone,
                              child: Text(
                                MaterialLocalizations.of(
                                  context,
                                ).closeButtonLabel,
                              ),
                            )
                          : _HoldToDismiss(
                              label: l10n.alarmEmergency,
                              onDone: viewModel.dismiss,
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// The time, large, moving on with the minutes while the alarm rings.
class _Clock extends StatefulWidget {
  const _Clock({required this.now});

  final DateTime Function() now;

  @override
  State<_Clock> createState() => _ClockState();
}

class _ClockState extends State<_Clock> {
  late final Timer _tick;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _tick.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        TimeOfDay.fromDateTime(widget.now()).format(context),
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.displayLarge?.copyWith(
          fontWeight: FontWeight.w800,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}

/// The way out for a real emergency: a line that has to be held for a
/// few seconds, so a sleepy thumb does not get there by accident.
class _HoldToDismiss extends StatefulWidget {
  const _HoldToDismiss({required this.label, required this.onDone});

  final String label;
  final VoidCallback onDone;

  @override
  State<_HoldToDismiss> createState() => _HoldToDismissState();
}

class _HoldToDismissState extends State<_HoldToDismiss>
    with SingleTickerProviderStateMixin {
  late final _hold =
      AnimationController(vsync: this, duration: const Duration(seconds: 5))
        ..addStatusListener((status) {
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
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Semantics(
      button: true,
      label: widget.label,
      onLongPress: widget.onDone,
      child: GestureDetector(
        key: const ValueKey('alarm-emergency'),
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _hold.forward(),
        onTapUp: (_) => _hold.reverse(),
        onTapCancel: _hold.reverse,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ExcludeSemantics(
                child: Text(
                  widget.label,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              AnimatedBuilder(
                animation: _hold,
                builder: (context, _) => SizedBox(
                  width: 160,
                  child: LinearProgressIndicator(
                    value: _hold.value,
                    minHeight: 4,
                    borderRadius: BorderRadius.circular(2),
                    backgroundColor: scheme.outlineVariant,
                    color: scheme.error,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One dot for each round, filled as they are done.
class _Progress extends StatelessWidget {
  const _Progress({required this.done, required this.total});

  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < total; i++)
          AnimatedContainer(
            duration: AppMotion.quick,
            margin: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
            width: i < done ? 32 : 14,
            height: 14,
            decoration: BoxDecoration(
              color: i < done ? scheme.secondary : scheme.outlineVariant,
              borderRadius: BorderRadius.circular(7),
            ),
          ),
      ],
    );
  }
}
