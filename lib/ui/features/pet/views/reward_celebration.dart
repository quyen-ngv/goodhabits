import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:provider/provider.dart';

import '../../../../domain/models/companion_mood.dart';
import '../../../../domain/models/garden_story.dart';
import '../../../../domain/models/journey.dart';
import '../../../../domain/models/pet.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/fx.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/companion_character.dart';
import '../../../core/widgets/day_scene.dart';
import '../../../core/widgets/home_art.dart';
import '../../../core/widgets/scene_things.dart';
import '../view_models/pet_view_model.dart';
import '../../cutback/views/cutback_text.dart';
import 'garden_section.dart';
import 'journey_texts.dart';
import 'pet_texts.dart';
import '../../../core/widgets/entrance.dart';

/// Something newly earned, to be shown once.
sealed class _Gift {
  const _Gift();
}

class _EarnedGift extends _Gift {
  const _EarnedGift(this.gift);
  final Gift gift;
}

class _MissionGift extends _Gift {
  const _MissionGift(this.mission);
  final DailyMission mission;
}

class _StageGift extends _Gift {
  const _StageGift(this.stage);
  final GrowthStage stage;
}

class _ChapterGift extends _Gift {
  const _ChapterGift(this.chapter);
  final GardenChapter chapter;
}

/// No more than this many one after another: a party for each of ten
/// things at once is a chore.
const _mostAtOnce = 3;

bool _isCelebrating = false;

/// Shows, one after another, what was earned since the user last saw: a
/// gift reached, the treats of a mission done, the companion growing.
/// Each comes with what it is for and a button to use it at once.
///
/// [onOpenPet] opens the companion's room, where treats are given; leave it
/// out when that room is already in front.
Future<void> celebrateRewards(
  BuildContext context, {
  required PetViewModel viewModel,
  required String companionName,
  VoidCallback? onOpenPet,
}) async {
  if (_isCelebrating || !viewModel.isLoaded) return;
  _isCelebrating = true;
  try {
    final pet = viewModel.pet;
    final stage = await viewModel.takeNewStage();
    final chapter = await viewModel.takeNewChapter();
    final earned = [
      for (final gift in gifts)
        if (pet.isEarned(gift) && !pet.seen.contains(gift.id))
          _EarnedGift(gift),
    ];
    final news = <_Gift>[
      ...earned,
      // A gift says already that the mission was done.
      if (pet.newMission case final mission? when earned.isEmpty)
        _MissionGift(mission),
      if (chapter != null) _ChapterGift(chapter),
      if (stage != null) _StageGift(stage),
    ];
    if (news.isEmpty) return;
    // First of all, so that nothing is ever announced twice.
    await viewModel.markSeen();
    for (final gift in news.take(_mostAtOnce)) {
      if (!context.mounted) return;
      final wantsIt = await showGeneralDialog<bool>(
        context: context,
        barrierDismissible: true,
        barrierLabel: MaterialLocalizations.of(
          context,
        ).modalBarrierDismissLabel,
        barrierColor: const Color(0xE6150F3D),
        transitionDuration: AppMotion.brisk,
        transitionBuilder: (context, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
        pageBuilder: (context, _, _) => _RewardDialog(
          gift: gift,
          look: pet.look,
          companionName: companionName,
        ),
      );
      if (wantsIt != true) continue;
      switch (gift) {
        case _EarnedGift(gift: Gift(reward: final AccessoryReward r)):
          await viewModel.wear(r.accessory);
        case _EarnedGift(gift: Gift(reward: final HomeReward r)):
          await viewModel.moveInto(r.home);
        case _EarnedGift() || _MissionGift():
          // Treats are given in the room; the rest can wait there.
          if (onOpenPet != null) {
            onOpenPet();
            return;
          }
        case _StageGift() || _ChapterGift():
          break;
      }
    }
  } finally {
    _isCelebrating = false;
  }
}

/// Looks for something newly earned when the screen it sits on appears,
/// when the app comes back to the front, and a moment after [cheers] goes
/// up. Takes no room.
class RewardWatcher extends StatefulWidget {
  const RewardWatcher({
    super.key,
    required this.cheers,
    required this.companionName,
    required this.onOpenPet,
  });

  /// Goes up each time something is finished on the screen.
  final int cheers;
  final String companionName;
  final VoidCallback onOpenPet;

  @override
  State<RewardWatcher> createState() => _RewardWatcherState();
}

class _RewardWatcherState extends State<RewardWatcher>
    with WidgetsBindingObserver {
  PetViewModel? _pets;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _pets = context.read<PetViewModel?>();
    if (_pets == null) return;
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _look());
  }

  @override
  void didUpdateWidget(RewardWatcher old) {
    super.didUpdateWidget(old);
    // After the small cheer of the item itself.
    if (widget.cheers > old.cheers) _lookIn(const Duration(milliseconds: 1500));
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _lookIn(const Duration(milliseconds: 500));
    }
  }

  void _lookIn(Duration delay) {
    if (_pets == null) return;
    _timer?.cancel();
    _timer = Timer(delay, _look);
  }

  Future<void> _look() async {
    final pets = _pets;
    if (pets == null || !mounted) return;
    await pets.load();
    if (!mounted) return;
    // Only where the user is looking.
    if (!(ModalRoute.of(context)?.isCurrent ?? true)) return;
    await celebrateRewards(
      context,
      viewModel: pets,
      companionName: widget.companionName,
      onOpenPet: widget.onOpenPet,
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    if (_pets != null) WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

class _RewardDialog extends StatefulWidget {
  const _RewardDialog({
    required this.gift,
    required this.look,
    required this.companionName,
  });

  final _Gift gift;
  final PetLook look;
  final String companionName;

  @override
  State<_RewardDialog> createState() => _RewardDialogState();
}

class _RewardDialogState extends State<_RewardDialog>
    with TickerProviderStateMixin {
  late final _enter = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );

  /// The rays turn for as long as the gift is shown, and no longer.
  late final _turn = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 14),
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    Fx.success();
    HapticFeedback.mediumImpact();
    if (MediaQuery.disableAnimationsOf(context)) {
      _enter.value = 1;
    } else {
      _enter.forward();
      _turn.repeat();
    }
  }

  @override
  void dispose() {
    _enter.dispose();
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final name = widget.companionName;
    final gift = widget.gift;
    final colors = sceneCompanionColors(DayPhase.day);
    Widget companion(PetLook look, double size) => CompanionCharacter(
      mood: CompanionMood.happy,
      size: size,
      look: look,
      growth: 0.25,
      cheers: 1,
      colors: colors,
    );

    // What it is, its picture, why, what it is for, and how to use it now.
    final (
      String kicker,
      String title,
      String? reason,
      String use,
      String? action,
      Widget art,
    ) = switch (gift) {
      _EarnedGift(:final gift) => switch (gift.reward) {
        AccessoryReward(:final accessory) => (
          l10n.rewardNewOutfit,
          accessoryName(l10n, accessory),
          l10n.missionDaysDone(gift.missions),
          l10n.rewardOutfitUse(name),
          l10n.rewardWear,
          companion(PetLook(kind: widget.look.kind, accessory: accessory), 170),
        ),
        HomeReward(:final home) => (
          l10n.rewardNewHome,
          homeName(l10n, home),
          l10n.missionDaysDone(gift.missions),
          l10n.rewardHomeUse(name),
          l10n.rewardMoveIn,
          HomeSprite(kind: home, size: 170),
        ),
        TreatReward(:final count) => (
          l10n.rewardTreatsEarned,
          l10n.rewardTreats(count),
          l10n.missionDaysDone(gift.missions),
          l10n.rewardTreatsUse(name),
          l10n.rewardFeed(name),
          _Treats(count: count),
        ),
      },
      _MissionGift(:final mission) => (
        l10n.rewardMissionDone,
        l10n.rewardTreats(DailyMission.treats),
        missionText(l10n, mission),
        l10n.rewardTreatsUse(name),
        l10n.rewardFeed(name),
        const _Treats(count: DailyMission.treats),
      ),
      _ChapterGift(:final chapter) => (
        l10n.storyNew,
        chapterTitle(l10n, chapter),
        l10n.storyBlooms(chapter.blooms),
        chapterText(l10n, chapter, name),
        null,
        ThingImage(chapterThing(chapter), size: 190),
      ),
      _StageGift(:final stage) => (
        l10n.rewardGrew(name),
        stageName(l10n, stage),
        null,
        l10n.rewardGrewUse(name),
        null,
        companion(widget.look, 150 + 14.0 * stage.index),
      ),
    };

    return Material(
      type: MaterialType.transparency,
      child: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _enter,
                builder: (context, _) => CustomPaint(
                  painter: _ConfettiPainter(progress: _enter.value),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 360),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        height: 240,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            ExcludeSemantics(
                              child: RotationTransition(
                                turns: _turn,
                                child: const CustomPaint(
                                  size: Size.square(300),
                                  painter: _RaysPainter(),
                                ),
                              ),
                            ),
                            // It springs in, a little too far, and settles.
                            ScaleTransition(
                              scale: CurvedAnimation(
                                parent: _enter,
                                curve: const Interval(
                                  0,
                                  0.6,
                                  curve: Curves.elasticOut,
                                ),
                              ),
                              child: art,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        kicker.toUpperCase(),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: const Color(0xFFFFD84D),
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        title,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      if (reason != null) ...[
                        const SizedBox(height: AppSpacing.sm),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              LucideIcons.circle_check,
                              size: 18,
                              color: Color(0xFF9CF5C4),
                            ),
                            const SizedBox(width: AppSpacing.xs + 2),
                            Flexible(
                              child: Text(
                                reason,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: const Color(0xFF9CF5C4),
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        use,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: Colors.white.withValues(alpha: 0.88),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: theme.colorScheme.primary,
                            padding: const EdgeInsets.symmetric(
                              vertical: AppSpacing.md,
                            ),
                          ),
                          onPressed: () {
                            Fx.tap();
                            Navigator.of(context).pop(action != null);
                          },
                          child: Text(action ?? l10n.rewardNice),
                        ),
                      ),
                      if (action != null)
                        TextButton(
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.white.withValues(
                              alpha: 0.8,
                            ),
                          ),
                          onPressed: () => Navigator.of(context).pop(false),
                          child: Text(l10n.notNow),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A big treat with how many there are.
class _Treats extends StatelessWidget {
  const _Treats({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 150,
    child: Stack(
      alignment: Alignment.center,
      children: [
        const Icon(LucideIcons.cookie, size: 130, color: Color(0xFFE08A1E)),
        Align(
          alignment: Alignment.bottomRight,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: AppGradients.reward,
              borderRadius: BorderRadius.circular(AppRadius.button),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.xs,
              ),
              child: Text(
                '+$count',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: const Color(0xFF7C2D12),
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

/// Soft rays of light behind the gift.
class _RaysPainter extends CustomPainter {
  const _RaysPainter();

  static const _rays = 12;

  @override
  void paint(Canvas canvas, Size size) {
    final centre = size.center(Offset.zero);
    final reach = size.shortestSide / 2;
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFFFE08A).withValues(alpha: 0.55),
          const Color(0xFFFFE08A).withValues(alpha: 0),
        ],
      ).createShader(Rect.fromCircle(center: centre, radius: reach));
    for (var ray = 0; ray < _rays; ray++) {
      final angle = ray * math.pi * 2 / _rays;
      const half = math.pi / _rays / 2;
      canvas.drawPath(
        Path()
          ..moveTo(centre.dx, centre.dy)
          ..lineTo(
            centre.dx + math.cos(angle - half) * reach,
            centre.dy + math.sin(angle - half) * reach,
          )
          ..lineTo(
            centre.dx + math.cos(angle + half) * reach,
            centre.dy + math.sin(angle + half) * reach,
          )
          ..close(),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_RaysPainter old) => false;
}

/// Paper thrown up from the middle of the screen, falling back down.
class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter({required this.progress});

  final double progress;

  static const _colors = [
    Color(0xFF10B981),
    Color(0xFFFBBF24),
    Color(0xFFF472B6),
    Color(0xFF38BDF8),
    Color(0xFFA78BFA),
    Color(0xFFFB923C),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1) return;
    final random = math.Random(29);
    final from = Offset(size.width / 2, size.height * 0.36);
    final fade = progress < 0.7 ? 1.0 : (1 - progress) / 0.3;
    for (var piece = 0; piece < 90; piece++) {
      final angle = random.nextDouble() * math.pi * 2;
      final speed = size.width * (0.35 + random.nextDouble() * 0.75);
      final spin = random.nextDouble() * 8;
      final wide = 5 + random.nextDouble() * 6;
      // Out fast, then slowing; gravity pulls it down all the while.
      final out = Curves.easeOutCubic.transform(progress);
      final at =
          from +
          Offset(math.cos(angle), math.sin(angle) * 0.8) * speed * out +
          Offset(0, size.height * 0.55 * progress * progress);
      canvas
        ..save()
        ..translate(at.dx, at.dy)
        ..rotate(spin + progress * (6 + spin))
        ..drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset.zero,
              width: wide,
              height: wide * 0.55,
            ),
            const Radius.circular(1.5),
          ),
          Paint()
            ..color = _colors[piece % _colors.length].withValues(alpha: fade),
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.progress != progress;
}
