import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import '../../../core/fx.dart';
import 'package:flutter/services.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

import '../../../../domain/models/companion_mood.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_dialog.dart';
import '../../../core/widgets/companion_character.dart';
import '../../../core/widgets/day_scene.dart';
import '../../../core/widgets/entrance.dart';
import '../view_models/focus_view_model.dart';
import 'craft_patch.dart';
import 'craft_shelf_sheet.dart';

/// A focus session: pick how long, put the phone down, and the companion
/// makes something by hand in its landscape, which fills the whole screen,
/// until the time is up. It can be stroked, and it walks to wherever the
/// scene is tapped.
class FocusScreen extends StatefulWidget {
  const FocusScreen({
    super.key,
    required this.viewModel,
    required this.companionName,
    this.clock = DateTime.now,
  });

  final FocusViewModel viewModel;
  final String companionName;
  final DateTime Function() clock;

  @override
  State<FocusScreen> createState() => _FocusScreenState();
}

class _FocusScreenState extends State<FocusScreen> {
  FocusViewModel get _viewModel => widget.viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel.load();
    // Nothing but the scene: the phone's own bars step aside.
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  @override
  void dispose() {
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.manual,
      overlays: SystemUiOverlay.values,
    );
    super.dispose();
  }

  Future<void> _stop() async {
    final l10n = AppLocalizations.of(context);
    final stops = await showConfirmDialog(
      context,
      title: l10n.focusStopQuestion,
      message: l10n.focusStopKeeps(widget.companionName),
      confirmLabel: l10n.focusStop,
      icon: LucideIcons.hourglass,
    );
    if (stops) _viewModel.stop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        final stage = _viewModel.stage;
        final isRunning = stage == FocusStage.running;
        final shelf = _viewModel.shelf;
        return PopScope(
          // Leaving in the middle asks first, like the stop button.
          canPop: !isRunning,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) _stop();
          },
          child: Scaffold(
            body: Stack(
              fit: StackFit.expand,
              children: [
                _Stage(
                  phase: DayPhase.at(widget.clock()),
                  mood: switch (stage) {
                    FocusStage.done => CompanionMood.proud,
                    FocusStage.running => CompanionMood.happy,
                    _ => CompanionMood.waiting,
                  },
                  cheers: stage == FocusStage.done ? 1 : 0,
                  note: _viewModel.sessions == 0
                      ? l10n.focusPrinciple
                      : l10n.focusToday(
                          _viewModel.sessions,
                          _viewModel.minutesToday,
                        ),
                  clock: isRunning ? _clock(_viewModel.remaining) : null,
                  progress: isRunning ? _viewModel.progress : null,
                  craft: shelf?.current,
                  craftProgress: _viewModel.craftProgress,
                  controls: _controls(context, stage),
                ),
                SafeArea(
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _GlassButton(
                            tooltip: MaterialLocalizations.of(
                              context,
                            ).backButtonTooltip,
                            icon: LucideIcons.arrow_left,
                            onPressed: () => Navigator.of(context).maybePop(),
                          ),
                          if (stage == FocusStage.idle && shelf != null)
                            _GlassButton(
                              tooltip: l10n.craftShelfTitle(
                                widget.companionName,
                              ),
                              icon: LucideIcons.package,
                              onPressed: () {
                                Fx.next();
                                showCraftShelf(
                                  context,
                                  shelf: shelf,
                                  companionName: widget.companionName,
                                );
                              },
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _controls(BuildContext context, FocusStage stage) {
    final l10n = AppLocalizations.of(context);
    return switch (stage) {
      FocusStage.running => TextButton(
        style: TextButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          foregroundColor: Colors.white,
        ),
        onPressed: _stop,
        child: Text(l10n.focusStop),
      ),
      FocusStage.done => _Outcome(
        title: l10n.focusDoneTitle(_viewModel.minutes),
        body: switch (_viewModel.finishedCraft) {
          final thing? => l10n.craftDone(
            widget.companionName,
            craftName(l10n, thing),
          ),
          null => null,
        },
        craft: _viewModel.finishedCraft,
        action: l10n.focusAgain,
        onAction: _viewModel.reset,
      ),
      FocusStage.left => _Outcome(
        title: l10n.focusLeftTitle,
        body: l10n.focusLeftKeeps(widget.companionName),
        action: l10n.focusAgain,
        onAction: _viewModel.reset,
      ),
      FocusStage.idle => _Pane(
        content: _MinutesChoices(
          selected: _viewModel.minutes,
          onSelected: (minutes) {
            Fx.tap();
            _viewModel.choose(minutes);
          },
        ),
        action: l10n.focusStart,
        onAction: _viewModel.start,
      ),
    };
  }
}

/// A pane of frosted glass over the scene.
class _Glass extends StatelessWidget {
  const _Glass({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(AppRadius.card),
    child: BackdropFilter(
      filter: ui.ImageFilter.blur(sigmaX: 16, sigmaY: 16),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: const Color(0x40101830),
          borderRadius: BorderRadius.circular(AppRadius.card),
          border: Border.all(color: const Color(0x40FFFFFF)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm + AppSpacing.xs),
          child: child,
        ),
      ),
    ),
  );
}

/// A round glass key: the way back, and the things made so far.
class _GlassButton extends StatelessWidget {
  const _GlassButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => ClipOval(
    child: BackdropFilter(
      filter: ui.ImageFilter.blur(sigmaX: 12, sigmaY: 12),
      child: IconButton(
        tooltip: tooltip,
        style: IconButton.styleFrom(
          backgroundColor: const Color(0x40101830),
          foregroundColor: Colors.white,
          minimumSize: const Size.square(48),
        ),
        icon: Icon(icon),
        onPressed: onPressed,
      ),
    ),
  );
}

/// The lengths to choose from: side by side, or two in a row when the text
/// is large.
class _MinutesChoices extends StatelessWidget {
  const _MinutesChoices({required this.selected, required this.onSelected});

  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    const choices = FocusViewModel.choices;
    final isLarge = MediaQuery.textScalerOf(context).scale(10) > 13;
    final perRow = isLarge ? 2 : choices.length;
    return Column(
      spacing: AppSpacing.sm,
      children: [
        for (var first = 0; first < choices.length; first += perRow)
          Row(
            spacing: AppSpacing.sm,
            children: [
              for (final minutes in choices.skip(first).take(perRow))
                Expanded(
                  child: _MinutesChoice(
                    label: l10n.focusMinutes(minutes),
                    isSelected: minutes == selected,
                    onSelected: () => onSelected(minutes),
                  ),
                ),
            ],
          ),
      ],
    );
  }
}

/// One length to choose, as a glass pill that turns white when picked.
class _MinutesChoice extends StatelessWidget {
  const _MinutesChoice({
    required this.label,
    required this.isSelected,
    required this.onSelected,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: isSelected,
    child: Material(
      color: isSelected ? Colors.white : const Color(0x33FFFFFF),
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onSelected,
        // The choice answers with its own sound.
        enableFeedback: false,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Center(
              heightFactor: 1,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: isSelected ? const Color(0xFF2C1E99) : Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// What the glass pane holds: [content], which scrolls when large text
/// leaves no room for it, and under it the one button, always in reach.
class _Pane extends StatelessWidget {
  const _Pane({
    required this.content,
    required this.action,
    required this.onAction,
  });

  final Widget content;
  final String action;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Flexible(child: SingleChildScrollView(child: content)),
      const SizedBox(height: AppSpacing.sm + AppSpacing.xs),
      FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: const Color(0xFF2C1E99),
          minimumSize: const Size.fromHeight(52),
        ),
        onPressed: onAction,
        child: Text(action),
      ),
    ],
  );
}

/// Time left as it reads on a clock: 24:59.
String _clock(Duration left) {
  final seconds = left.inSeconds;
  return '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
}

/// How a session ended, with the thing it finished and one way on.
class _Outcome extends StatelessWidget {
  const _Outcome({
    required this.title,
    required this.body,
    required this.action,
    required this.onAction,
    this.craft,
  });

  final String title;
  final String? body;
  final String action;
  final VoidCallback onAction;
  final int? craft;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return _Pane(
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (craft case final thing?) ...[
            const SizedBox(height: AppSpacing.sm),
            Center(child: CraftPatch(thing: thing, size: 72)),
            const SizedBox(height: AppSpacing.sm + AppSpacing.xs),
          ],
          Text(
            title,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge?.copyWith(color: Colors.white),
          ),
          if (body case final body?) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              body,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: Colors.white.withValues(alpha: 0.8),
              ),
            ),
          ],
        ],
      ),
      action: action,
      onAction: onAction,
    );
  }
}

/// The landscape the companion lives in, with the pane of buttons under
/// it. A tap on the land makes it walk there with a hop; a finger moved
/// over it strokes it.
class _Stage extends StatefulWidget {
  const _Stage({
    required this.phase,
    required this.mood,
    required this.cheers,
    required this.note,
    required this.controls,
    this.clock,
    this.progress,
    this.craft,
    this.craftProgress = 0,
  });

  final DayPhase phase;
  final CompanionMood mood;

  /// Hops asked for from outside, such as when a session is finished.
  final int cheers;

  /// A quiet line: the rule of a session, or today's count.
  final String note;

  /// The time left, shown large in the sky, and how far the session is.
  final String? clock;
  final double? progress;

  /// The thing the companion is making, and how far it is.
  final int? craft;
  final double craftProgress;

  /// What the glass pane holds. The companion stands above it, however
  /// tall it gets.
  final Widget controls;

  @override
  State<_Stage> createState() => _StageState();
}

class _StageState extends State<_Stage> {
  static const _size = 148.0;

  /// On a tablet, where the land is wide.
  static const _wideSize = 200.0;

  /// The smallest it gets, where large text needs the room.
  static const _smallSize = 72.0;

  /// Most of the height the pane of buttons may take.
  static const _paneShare = 0.6;

  /// Where the companion stands across the scene, from -1 to 1.
  double _at = 0;
  Duration _walk = AppMotion.quick;
  int _hops = 0;

  void _walkTo(Offset position, double width) {
    final target = (position.dx / width * 2 - 1).clamp(-0.82, 0.82);
    setState(() {
      // A longer way takes longer, so it walks instead of jumping there.
      _walk = Duration(
        milliseconds: 260 + ((target - _at).abs() * 700).round(),
      );
      _at = target;
      _hops++;
    });
    HapticFeedback.selectionClick();
  }

  @override
  Widget build(BuildContext context) {
    final isStill = MediaQuery.disableAnimationsOf(context);
    final controls = _Glass(
      child: isStill
          ? widget.controls
          : AnimatedSize(
              duration: AppMotion.quick,
              alignment: Alignment.topCenter,
              child: widget.controls,
            ),
    );
    return DayScene(
      phase: widget.phase,
      borderRadius: BorderRadius.zero,
      child: LayoutBuilder(
        builder: (context, screen) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: LayoutBuilder(
                builder: (context, box) => _land(context, box, isStill),
              ),
            ),
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: screen.maxHeight * _paneShare,
              ),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  // On a wide screen the pane stays within reach of a thumb
                  // and the land shows on both sides.
                  child: Center(
                    heightFactor: 1,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 480),
                      child: controls,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// The land above the pane: the words in the sky and the companion.
  Widget _land(BuildContext context, BoxConstraints box, bool isStill) {
    // Under the way back, clear of the phone's own bars.
    final skyTop = MediaQuery.viewPaddingOf(context).top + 64;
    final size = ((box.maxHeight - skyTop) * 0.6).clamp(
      _smallSize,
      box.maxWidth >= 600 ? _wideSize : _size,
    );
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapUp: (details) => _walkTo(details.localPosition, box.maxWidth),
      child: Stack(
        children: [
          Positioned(
            top: skyTop,
            left: AppSpacing.lg,
            right: AppSpacing.lg,
            bottom: size + AppSpacing.sm,
            // Large text scrolls here instead of running over the companion.
            child: SingleChildScrollView(child: _words(context)),
          ),
          AnimatedAlign(
            alignment: Alignment(_at, 1),
            duration: isStill ? Duration.zero : _walk,
            curve: Curves.easeInOutCubic,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // What it makes lies beside it, not on top of it.
                Padding(
                  padding: EdgeInsets.only(
                    right: widget.craft == null ? 0 : size * 0.3,
                  ),
                  child: CompanionCharacter(
                    mood: widget.mood,
                    size: size,
                    growth: 0.35,
                    cheers: _hops + widget.cheers,
                    isInteractive: true,
                    isPettable: true,
                    colors: sceneCompanionColors(widget.phase),
                  ),
                ),
                if (widget.craft case final thing?)
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: IgnorePointer(
                      child: Semantics(
                        label: AppLocalizations.of(context).craftHalfDone(
                          craftName(AppLocalizations.of(context), thing),
                        ),
                        child: CraftPatch(
                          thing: thing,
                          size: size * 0.38,
                          progress: widget.craftProgress,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// The time left, or what there is to do, and a quiet line under it.
  Widget _words(BuildContext context) {
    final theme = Theme.of(context);
    const onSky = TextStyle(
      color: Colors.white,
      shadows: [Shadow(color: Color(0x66000000), blurRadius: 8)],
    );
    return Column(
      children: [
        if (widget.clock case final clock?) ...[
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              clock,
              style: theme.textTheme.displayLarge
                  ?.copyWith(
                    fontWeight: FontWeight.w800,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  )
                  .merge(onSky),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            width: 180,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: widget.progress,
                minHeight: 6,
                color: Colors.white,
                backgroundColor: const Color(0x55FFFFFF),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Text(
            widget.note,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall
                ?.merge(onSky)
                .copyWith(color: Colors.white.withValues(alpha: 0.85)),
          ),
        ),
      ],
    );
  }
}
