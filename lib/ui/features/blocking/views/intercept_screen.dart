import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import '../../../core/fx.dart';
import '../../../core/widgets/app_toast.dart';

import '../../../../domain/models/block_window.dart';
import '../../../../domain/models/blocking.dart';
import '../../../../domain/models/companion_mood.dart';
import '../../../../domain/models/quote.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/wide_layout.dart';
import '../../../core/widgets/app_dialog.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/companion_character.dart';
import '../../../core/widgets/entrance.dart';
import '../../../core/widgets/event_text.dart';
import '../../cutback/views/cutback_text.dart';
import '../view_models/intercept_view_model.dart';
import 'break_section.dart' show waitText;

/// Shown in front of an app the user wants to use less.
class InterceptScreen extends StatelessWidget {
  const InterceptScreen({
    super.key,
    required this.viewModel,
    required this.companionName,
    required this.onDone,
    required this.onOpenBreak,
  });

  final InterceptViewModel viewModel;
  final String companionName;

  /// Called after the user has made a choice, to leave this screen.
  final VoidCallback onDone;

  /// Opens the page where blocking is switched off for a while.
  final VoidCallback onOpenBreak;

  Future<void> _choose(Future<void> Function() choice) async {
    await choice();
    onDone();
  }

  Future<void> _continue(BuildContext context) async {
    // Looked up first: this screen is gone by the time the message shows.
    final toast = AppToast.of(context);
    final message = AppLocalizations.of(
      context,
    ).interceptPassGranted(viewModel.minutes);
    final l10n = AppLocalizations.of(context);
    await _choose(
      () => viewModel.continueAnyway(
        title: l10n.passTitle(companionName),
        body: l10n.passBody(companionName),
        name: companionName,
        channelName: l10n.passChannel,
      ),
    );
    if (viewModel.returnsByHand) {
      toast.show(message, icon: LucideIcons.timer);
    }
  }

  /// Opens the app at once with an emergency pass, after asking: there
  /// are only a few a day.
  Future<void> _emergency(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    // A different word each time, so it is read and not tapped through.
    final advice = l10n.interceptEmergencyAdvice.split('|');
    final isSure = await showConfirmDialog(
      context,
      icon: LucideIcons.triangle_exclamation_point,
      iconColor: AppColors.warning,
      title: l10n.interceptEmergencyTitle,
      message: [
        advice[(viewModel.quoteSeed + viewModel.emergencyLeft) % advice.length],
        l10n.interceptEmergencyBody(passMinutes, viewModel.emergencyLeft),
        if (viewModel.emergencyLeft == 1) l10n.emergencyLast,
      ].join('\n\n'),
      confirmLabel: l10n.interceptEmergencyConfirm,
      isDestructive: true,
    );
    if (!isSure) return;
    await _choose(
      () => viewModel.openEmergency(
        title: l10n.passTitle(companionName),
        body: l10n.passBody(companionName),
        name: companionName,
        channelName: l10n.passChannel,
      ),
    );
  }

  /// Shows how to switch blocking off for a while, once no pass is left.
  Future<void> _showBreakGuide(BuildContext context) async {
    final wantsBreak = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => _BreakGuide(
        hasPasses: viewModel.emergencyLimit > 0,
        waitSeconds: viewModel.strictness.breakWaitSeconds,
      ),
    );
    if (wantsBreak ?? false) onOpenBreak();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final quotes = quotesFor(Localizations.localeOf(context).languageCode);
    final window = viewModel.window;
    // In half a window, or with very large letters, all but the buttons
    // scrolls; they stay in reach.
    final isShort =
        MediaQuery.sizeOf(context).height <
        MediaQuery.textScalerOf(context).scale(560);

    return PopScope(
      canPop: false,
      // Going back would land in the paused app, so it counts as skipping.
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _choose(viewModel.isFocus ? viewModel.resist : viewModel.leave);
        }
      },
      child: Scaffold(
        body: SafeArea(
          child: ListenableBuilder(
            listenable: viewModel,
            builder: (context, _) {
              final lead = [
                Stack(
                  alignment: Alignment.topCenter,
                  children: [
                    Entrance(
                      child: _Breath(
                        isOn: viewModel.secondsLeft > 0,
                        inLabel: l10n.breatheIn,
                        outLabel: l10n.breatheOut,
                        badge: viewModel.appLabel.isEmpty
                            ? null
                            : AppIcon(
                                icon: viewModel.icon,
                                label: viewModel.appLabel,
                                size: isShort ? 24 : 38,
                              ),
                        child: CompanionCharacter(
                          mood: viewModel.isLate
                              ? CompanionMood.sleepy
                              : CompanionMood.waiting,
                          size: isShort ? 72 : 128,
                          growth: viewModel.plant.growth,
                          isBloomed: viewModel.plant.isBloomed,
                          flower: viewModel.plant.kind,
                        ),
                      ),
                    ),
                    // For what cannot wait: opens at once, a few times
                    // a day. With none left it tells what to do instead.
                    if (!viewModel.isFocus)
                      PositionedDirectional(
                        top: 0,
                        end: 0,
                        child: _EmergencyButton(
                          left: viewModel.emergencyLeft,
                          onPressed: viewModel.canUseEmergency
                              ? () => _emergency(context)
                              : () => _showBreakGuide(context),
                        ),
                      ),
                  ],
                ),
                Text(
                  viewModel.isFocus
                      ? l10n.interceptFocusTitle
                      : window != null
                      ? switch (window.kind) {
                          BlockWindowKind.sleep => l10n.blockWindowSleepNow(
                            companionName,
                          ),
                          BlockWindowKind.work => l10n.blockWindowWorkNow(
                            companionName,
                          ),
                          BlockWindowKind.study => l10n.blockWindowStudyNow(
                            companionName,
                          ),
                        }
                      : viewModel.endedMinutes != null
                      ? l10n.interceptTimeUp(viewModel.endedMinutes!)
                      : viewModel.appLabel.isEmpty
                      ? l10n.interceptTitleGeneric
                      : l10n.interceptTitle(viewModel.appLabel),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall,
                ),
                const SizedBox(height: AppSpacing.sm),
                // One line, the one that matters most now.
                Text(
                  viewModel.isFocus
                      ? l10n.interceptFocusing
                      : window != null
                      ? l10n.blockWindowUntil(
                          MaterialLocalizations.of(context).formatTimeOfDay(
                            TimeOfDay.fromDateTime(window.end),
                            alwaysUse24HourFormat:
                                MediaQuery.alwaysUse24HourFormatOf(context),
                          ),
                        )
                      : viewModel.isAtLimit
                      ? l10n.interceptLimitReached(viewModel.openLimit)
                      : viewModel.isLate
                      ? l10n.interceptLate(companionName)
                      : viewModel.suggestions.isEmpty
                      ? l10n.interceptNoSuggestions
                      : l10n.interceptSuggest,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                if (viewModel.cutbackDay case final day?) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    cutbackStanding(l10n, day),
                    key: const ValueKey('intercept-cutback'),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
                // A day to remember that is near is worth more than a feed.
                for (final upcoming in viewModel.upcoming.take(1)) ...[
                  const SizedBox(height: AppSpacing.sm),
                  _EventLine(
                    text: upcomingLine(l10n, upcoming),
                    daysLeft: upcoming.daysLeft,
                  ),
                ],
                const SizedBox(height: AppSpacing.md),
              ];
              return ContentWidth(
                maxWidth: 560,
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (!isShort) ...lead,
                      // The saying scrolls away with the list, so the buttons
                      // keep their place on a small screen.
                      Expanded(
                        child: ListView(
                          children: [
                            if (isShort) ...lead,
                            if (viewModel.isOutOfEmergency)
                              _OutOfPasses(
                                onHow: () => _showBreakGuide(context),
                              ),
                            for (final item in viewModel.suggestions)
                              Padding(
                                padding: const EdgeInsets.only(
                                  bottom: AppSpacing.sm,
                                ),
                                child: Material(
                                  color: scheme.surfaceContainer,
                                  borderRadius: BorderRadius.circular(
                                    AppRadius.card,
                                  ),
                                  clipBehavior: Clip.antiAlias,
                                  child: ListTile(
                                    minTileHeight: 56,
                                    title: Text(item.task.title),
                                    subtitle:
                                        switch (item.task.reminderMinutes) {
                                          null => null,
                                          final minutes => _DueTime(
                                            minutes: minutes,
                                          ),
                                        },
                                    trailing: const Icon(
                                      LucideIcons.arrow_right,
                                    ),
                                    onTap: () {
                                      Fx.success();
                                      _choose(viewModel.resist);
                                    },
                                  ),
                                ),
                              ),
                            // A saying only when there is nothing to do instead.
                            if (viewModel.suggestions.isEmpty)
                              _QuoteLine(
                                quote:
                                    quotes[viewModel.quoteSeed % quotes.length],
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      // How long to open it for; asked only once the wait is over.
                      // The wait is longer after an app was taken off the list
                      // and put back.
                      if (viewModel.hasPenalty && !viewModel.isShut)
                        Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                          child: Text(
                            l10n.interceptPenalty(viewModel.penaltyFactor),
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.error,
                            ),
                          ),
                        ),
                      if (!viewModel.isShut && viewModel.secondsLeft == 0)
                        Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              for (final minutes in passChoices)
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.xs,
                                  ),
                                  child: ChoiceChip(
                                    label: Text(l10n.interceptMinutes(minutes)),
                                    selected: viewModel.minutes == minutes,
                                    onSelected: (_) =>
                                        viewModel.chooseMinutes(minutes),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      // Walking away and waiting share one row.
                      Row(
                        children: [
                          Expanded(
                            child: FilledButton(
                              style: FilledButton.styleFrom(
                                minimumSize: const Size.fromHeight(52),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.sm,
                                ),
                              ),
                              // In a session the way out leads back to it, not
                              // to the phone's home screen.
                              onPressed: () => _choose(
                                viewModel.isFocus
                                    ? viewModel.resist
                                    : viewModel.leave,
                              ),
                              child: _OneLine(
                                viewModel.isFocus
                                    ? l10n.interceptBackToFocus
                                    : l10n.interceptLeave,
                              ),
                            ),
                          ),
                          if (!viewModel.isShut) ...[
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: OutlinedButton(
                                style: OutlinedButton.styleFrom(
                                  minimumSize: const Size.fromHeight(52),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.sm,
                                  ),
                                  foregroundColor: scheme.onSurfaceVariant,
                                ),
                                onPressed: viewModel.canContinue
                                    ? () => _continue(context)
                                    : null,
                                child: _OneLine(
                                  viewModel.secondsLeft > 0
                                      ? l10n.interceptWaitClock(
                                          _clock(viewModel.secondsLeft),
                                        )
                                      : l10n.interceptOpenShort(
                                          viewModel.minutes,
                                        ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// The time of day something on the list is for.
class _DueTime extends StatelessWidget {
  const _DueTime({required this.minutes});

  final int minutes;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurfaceVariant;
    return Row(
      children: [
        Icon(LucideIcons.clock, size: 14, color: color),
        const SizedBox(width: AppSpacing.xs),
        Text(
          MaterialLocalizations.of(context).formatTimeOfDay(
            TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60),
            alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
          ),
          style: TextStyle(color: color),
        ),
      ],
    );
  }
}

/// The way in for what cannot wait, in warning yellow with the passes left
/// today; grey once they are used up.
class _EmergencyButton extends StatelessWidget {
  const _EmergencyButton({required this.left, required this.onPressed});

  final int left;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final color = left > 0 ? AppColors.warning : scheme.onSurfaceVariant;
    return IconButton(
      key: const ValueKey('intercept-emergency'),
      tooltip: l10n.interceptEmergency(left),
      style: IconButton.styleFrom(
        backgroundColor: color.withValues(alpha: 0.16),
      ),
      icon: Badge(
        label: Text('$left'),
        backgroundColor: scheme.onSurface,
        textColor: scheme.surface,
        child: Icon(LucideIcons.triangle_exclamation_point, color: color),
      ),
      onPressed: onPressed,
    );
  }
}

/// Says that today's emergency passes are used up, and leads to what can be
/// done instead.
class _OutOfPasses extends StatelessWidget {
  const _OutOfPasses({required this.onHow});

  final VoidCallback onHow;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Container(
      key: const ValueKey('intercept-no-passes'),
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm + AppSpacing.xs,
        AppSpacing.md,
        0,
      ),
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.warning),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                LucideIcons.triangle_exclamation_point,
                color: AppColors.warning,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(l10n.emergencyOutTitle, style: text.titleSmall),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(l10n.emergencyOutBody, style: text.bodyMedium),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton(
              onPressed: onHow,
              child: Text(l10n.emergencyHowTo, textAlign: TextAlign.end),
            ),
          ),
        ],
      ),
    );
  }
}

/// The steps to switch blocking off for a while, and a button that goes
/// there. Pops true when that button is pressed.
class _BreakGuide extends StatelessWidget {
  const _BreakGuide({required this.hasPasses, required this.waitSeconds});

  /// Whether the chosen level has emergency passes at all.
  final bool hasPasses;

  /// Seconds the chosen level waits before blocking goes off.
  final int waitSeconds;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final steps = [
      '${l10n.settingsTitle} › ${l10n.settingsApps}',
      l10n.breakGuideChoose(l10n.blockBreak),
      if (waitSeconds > 0) l10n.levelBreakWait(waitText(waitSeconds)),
      l10n.breakGuideEnds,
    ];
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
            Text(l10n.emergencyHowTo, style: theme.textTheme.titleLarge),
            const SizedBox(height: AppSpacing.xs),
            Text(
              hasPasses
                  ? l10n.emergencyOutBody
                  : l10n.settingsStrictnessHint(0),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            for (final (index, step) in steps.indexed)
              Padding(
                padding: const EdgeInsets.only(
                  bottom: AppSpacing.sm + AppSpacing.xs,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 12,
                      backgroundColor: scheme.primaryContainer,
                      foregroundColor: scheme.onPrimaryContainer,
                      child: Text(
                        '${index + 1}',
                        style: theme.textTheme.labelMedium,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm + AppSpacing.xs),
                    Expanded(
                      child: Text(step, style: theme.textTheme.bodyLarge),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: AppSpacing.sm),
            FilledButton(
              key: const ValueKey('intercept-open-break'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l10n.breakGuideOpen),
            ),
          ],
        ),
      ),
    );
  }
}

/// A button label that stays on one line, shrinking a little if it must.
class _OneLine extends StatelessWidget {
  const _OneLine(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Text(text, maxLines: 1, softWrap: false),
  );
}

/// A day to remember that is near, on one line, in the colour of how near.
class _EventLine extends StatelessWidget {
  const _EventLine({required this.text, required this.daysLeft});

  final String text;
  final int daysLeft;

  @override
  Widget build(BuildContext context) {
    final color = eventUrgencyColor(daysLeft) ?? AppColors.amber;
    return Center(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.18),
          borderRadius: BorderRadius.circular(AppRadius.tile),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm + AppSpacing.xs,
            vertical: AppSpacing.xs + 2,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(LucideIcons.calendar_check, size: 18, color: color),
              const SizedBox(width: AppSpacing.sm),
              Flexible(
                child: Text(
                  text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(
                    context,
                  ).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Seconds as they read on a clock: 0:15, 3:00.
String _clock(int seconds) =>
    '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';

/// A ring that swells and shrinks behind [child] at the pace of a slow
/// breath, with the word for each half under it, while [isOn].
class _Breath extends StatefulWidget {
  const _Breath({
    required this.isOn,
    required this.inLabel,
    required this.outLabel,
    required this.child,
    this.badge,
  });

  final bool isOn;
  final String inLabel;
  final String outLabel;
  final Widget child;

  /// Shown at the foot of the ring: the icon of the paused app.
  final Widget? badge;

  @override
  State<_Breath> createState() => _BreathState();
}

class _BreathState extends State<_Breath> with SingleTickerProviderStateMixin {
  /// One way takes four seconds: in, then out.
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 4),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(_Breath old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    final moves = widget.isOn && !MediaQuery.disableAnimationsOf(context);
    if (moves && !_controller.isAnimating) {
      _controller.repeat(reverse: true);
    } else if (!moves && _controller.isAnimating) {
      // Let the ring settle instead of freezing mid-breath.
      _controller.animateBack(0, duration: const Duration(milliseconds: 600));
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.secondary;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            final breath = Curves.easeInOut.transform(_controller.value);
            return DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color.withValues(alpha: 0.05 + 0.09 * breath),
                boxShadow: [
                  BoxShadow(
                    color: color.withValues(alpha: 0.16 * breath),
                    blurRadius: 18,
                    spreadRadius: 2 + 20 * breath,
                  ),
                ],
              ),
              child: child,
            );
          },
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Padding(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: widget.child,
              ),
              if (widget.badge case final badge?)
                PositionedDirectional(end: 0, bottom: 0, child: badge),
            ],
          ),
        ),
        SizedBox(
          height: 28,
          child: Center(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) => Text(
                !widget.isOn
                    ? ''
                    : _controller.status == AnimationStatus.reverse
                    ? widget.outLabel
                    : widget.inLabel,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// A saying to read while the "open anyway" button is still waiting.
class _QuoteLine extends StatelessWidget {
  const _QuoteLine({required this.quote});

  final Quote quote;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final author = quote.author;
    return Column(
      children: [
        Text(
          '“${quote.text}”',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyLarge?.copyWith(
            fontStyle: FontStyle.italic,
            height: 1.4,
          ),
        ),
        if (author != null) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            '— $author',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}
