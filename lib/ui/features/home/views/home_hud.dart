import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

import '../../../../domain/models/companion_mood.dart';
import '../../../../domain/models/level.dart';
import '../../../../domain/models/pet.dart';
import '../../../../domain/models/plant.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/fx.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/companion_character.dart';
import '../../../core/widgets/day_scene.dart';
import '../../../core/widgets/entrance.dart';
import '../../../core/widgets/scene_things.dart';
import '../../../core/widgets/wide_layout.dart';

/// The name of the rank [level] belongs to.
String rankName(AppLocalizations l10n, GardenLevel level) =>
    switch (level.rank) {
      0 => l10n.levelRankSeed,
      1 => l10n.levelRankSprout,
      2 => l10n.levelRankBud,
      3 => l10n.levelRankGardener,
      _ => l10n.levelRankKeeper,
    };

/// The companion in its little world: the garden it has
/// grown around its home, the next day to remember, news of its trips, and the garden in three
/// numbers (streak, today's seed, level). Tapping it opens its room.
class HomeScene extends StatelessWidget {
  const HomeScene({
    super.key,
    required this.phase,
    required this.mood,
    required this.garden,
    this.pet,
    required this.level,
    required this.cheers,
    required this.onOpenGarden,
    required this.onOpenPet,
    required this.petLabel,
    this.petNews,
    this.awayUntil,
    required this.petIcon,
    this.eventLine,
    required this.header,
    this.topInset = 0,
    this.isCard = false,
  });

  /// The greeting and the ways to other screens, on the sky.
  final Widget header;

  /// The height of the status bar, when the scene goes up behind it.
  final double topInset;

  /// Whether it fills a column of its own instead of leading the page.
  final bool isCard;

  /// The next day to remember and how far away it is, when one is near.
  final String? eventLine;

  final DayPhase phase;
  final CompanionMood mood;
  final Garden garden;

  /// Whose homes stand in the scene; null before it is known.
  final Pet? pet;
  final GardenLevel level;
  final int cheers;
  final VoidCallback onOpenGarden;

  /// Opens the companion's room, where it is stroked, fed and dressed.
  final VoidCallback onOpenPet;

  /// What a screen reader calls the companion, which is the way in.
  final String petLabel;

  /// What the companion has to tell when it is back with a story, and a
  /// picture for it; null otherwise.
  final String? petNews;

  /// When the companion is back, while it is out: a sign with the time
  /// stands in its place.
  final String? awayUntil;
  final IconData petIcon;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final plant = garden.todayPlant;
    const inset = AppSpacing.sm + AppSpacing.xs;

    Widget companion(double size) => SizedBox(
      width: size * 1.45,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Semantics(
            button: true,
            label: petLabel,
            child: GestureDetector(
              key: const ValueKey('home-companion'),
              behavior: HitTestBehavior.opaque,
              onTap: () {
                Fx.tap();
                onOpenPet();
              },
              // It leaves once it has cheered for the finished list.
              child: AnimatedSwitcher(
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 1800),
                switchInCurve: const Interval(0.7, 1),
                switchOutCurve: const Interval(0, 0.35),
                layoutBuilder: (current, previous) => Stack(
                  alignment: Alignment.bottomCenter,
                  children: [...previous, ?current],
                ),
                child: switch (awayUntil) {
                  final time? => _AwaySign(
                    time: time,
                    size: size,
                    phase: phase,
                  ),
                  null => CompanionCharacter(
                    mood: mood,
                    size: size,
                    growth: plant.growth,
                    isBloomed: plant.isBloomed,
                    flower: plant.kind,
                    cheers: cheers,
                    colors: sceneCompanionColors(phase),
                  ),
                },
              ),
            ),
          ),
        ],
      ),
    );

    final news = [
      if (eventLine case final eventLine?) _EventPill(label: eventLine),
      if (petNews case final petNews?)
        _PetPill(icon: petIcon, label: petNews, onTap: onOpenPet),
    ];
    final top = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(height: topInset),
        header,
        for (final pill in news)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              inset,
              0,
              inset,
              AppSpacing.xs + 2,
            ),
            child: pill,
          ),
      ],
    );
    final stats = _GardenStats(
      onTap: onOpenGarden,
      semanticLabel: [
        l10n.gardenTitle,
        l10n.streakDays(garden.streak),
        if (plant.isBloomed)
          l10n.seedBloomed
        else
          l10n.seedStepsLeft(plant.stepsLeft),
        '${l10n.levelShort(level.level)} · ${rankName(l10n, level)}',
      ].join(', '),
      stats: [
        ('icon_flame', '${garden.streak}'),
        (
          'icon_leaf',
          '${plant.steps.clamp(0, plantFullSteps)}/$plantFullSteps',
        ),
        ('icon_star', '${level.level}'),
      ],
    );

    return DayScene(
      phase: phase,
      borderRadius: sceneCorners(isCard: isCard),
      world: SceneWorld(
        garden: garden,
        home: pet?.home,
        homes: pet?.homes ?? const [],
        plan: isCard ? WorldPlan.column : WorldPlan.lead,
      ),
      // Between the greeting and the icons, which it would make hard to see.
      lightX: isCard ? 0.84 : 0.57,
      // The scene behind moves all the time; on a layer of its own, what
      // stands in front is not drawn again with it.
      child: RepaintBoundary(
        child: Stack(
          children: [
            SceneShade(phase: phase, height: topInset + 72),
            if (isCard)
              Positioned.fill(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    top,
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, box) => Align(
                          alignment: Alignment.bottomCenter,
                          child: companion(
                            (box.maxHeight * 0.55).clamp(40.0, 190.0),
                          ),
                        ),
                      ),
                    ),
                    Align(
                      alignment: AlignmentDirectional.bottomEnd,
                      child: stats,
                    ),
                  ],
                ),
              )
            else
              ConstrainedBox(
                // Taller only when the news or large letters need it.
                constraints: BoxConstraints(
                  minHeight: topInset + leadSceneHeight(MediaQuery.of(context)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    top,
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Padding(
                          padding: const EdgeInsetsDirectional.only(
                            start: inset,
                            bottom: inset,
                          ),
                          // Larger on a tablet, where the scene is wide.
                          child: companion(
                            MediaQuery.sizeOf(context).width >= 600 ? 148 : 106,
                          ),
                        ),
                        Expanded(
                          child: Align(
                            alignment: AlignmentDirectional.bottomEnd,
                            child: stats,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The painted signpost the companion leaves where it stood while it is
/// out, with the time it is back.
class _AwaySign extends StatelessWidget {
  const _AwaySign({
    required this.time,
    required this.size,
    required this.phase,
  });

  final String time;

  /// The height of the companion it stands in for.
  final double size;
  final DayPhase phase;

  @override
  Widget build(BuildContext context) {
    final side = size * 0.92;
    final sign = SizedBox.square(
      dimension: side,
      child: Stack(
        children: [
          ThingImage('signpost', size: side),
          // The plank, without its point.
          Positioned(
            left: side * 0.10,
            top: side * 0.23,
            width: side * 0.72,
            height: side * 0.23,
            child: Transform.rotate(
              angle: -0.03,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  time,
                  maxLines: 1,
                  textScaler: TextScaler.noScaling,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: const Color(0xFF5B3415),
                    fontSize: side * 0.19,
                    height: 1,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
    // The same light as on the fence and the home next to it.
    return switch (sceneLight(phase)) {
      final light? => ColorFiltered(colorFilter: light, child: sign),
      null => sign,
    };
  }
}

/// The next day to remember, when one is near. Only for reading: the
/// calendar has its own button above the list.
class _EventPill extends StatelessWidget {
  const _EventPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const ShapeDecoration(
      color: Color(0xFFFFE08A),
      shape: StadiumBorder(),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm + AppSpacing.xs,
        vertical: AppSpacing.xs + 2,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            LucideIcons.calendar_check,
            size: 16,
            color: Color(0xFF7C2D12),
          ),
          const SizedBox(width: AppSpacing.xs + 2),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: const Color(0xFF7C2D12),
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

/// A dark-glass button that reads on any sky.
class _GlassPill extends StatelessWidget {
  const _GlassPill({super.key, required this.onTap, required this.child});

  /// Dark enough for white words to keep 4.5:1 even over a white cloud
  /// (4.8:1 there).
  static const _shade = 0.55;

  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: Material(
      color: Colors.black.withValues(alpha: _shade),
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: kMinInteractiveDimension,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.xs + 2,
            ),
            child: child,
          ),
        ),
      ),
    ),
  );
}

/// Where the companion is when it is out or back with a story; it opens the
/// companion's room, where the story is.
class _PetPill extends StatelessWidget {
  const _PetPill({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => _GlassPill(
    key: const ValueKey('home-pet'),
    onTap: onTap,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: const Color(0xFFFFD977)),
        const SizedBox(width: AppSpacing.sm),
        Flexible(
          child: Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    ),
  );
}

/// The day's numbers in the corner of the scene, straight on the hill; they
/// open the garden.
class _GardenStats extends StatelessWidget {
  const _GardenStats({
    required this.stats,
    required this.semanticLabel,
    required this.onTap,
  });

  /// The painted picture and the number, for each thing counted.
  final List<(String, String)> stats;
  final String semanticLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      label: semanticLabel,
      child: GestureDetector(
        key: const ValueKey('home-garden'),
        behavior: HitTestBehavior.opaque,
        onTap: () {
          Fx.tap();
          onTap();
        },
        child: ExcludeSemantics(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: kMinInteractiveDimension,
            ),
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpacing.sm,
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.sm + AppSpacing.xs,
              ),
              // Shrinks rather than overflows with very large type.
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final (index, (picture, label)) in stats.indexed) ...[
                      if (index > 0)
                        const SizedBox(width: AppSpacing.sm + AppSpacing.xs),
                      ThingImage(picture, size: 24),
                      const SizedBox(width: AppSpacing.xs),
                      Text(
                        label,
                        style: text.titleMedium?.copyWith(
                          color: onSceneInk,
                          fontWeight: FontWeight.w900,
                          fontFeatures: const [FontFeature.tabularFigures()],
                          shadows: onSceneShadows,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Throws confetti over [child] and floats up what was earned, once each
/// time [cheers] goes up. A new [level] is announced instead of the XP.
class CelebrationOverlay extends StatefulWidget {
  const CelebrationOverlay({
    super.key,
    required this.cheers,
    required this.level,
    required this.child,
  });

  final int cheers;
  final int level;
  final Widget child;

  @override
  State<CelebrationOverlay> createState() => _CelebrationOverlayState();
}

class _CelebrationOverlayState extends State<CelebrationOverlay>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1300),
  );
  bool _isLevelUp = false;

  @override
  void didUpdateWidget(CelebrationOverlay old) {
    super.didUpdateWidget(old);
    final hasLevelled = widget.level > old.level;
    if (widget.cheers > old.cheers || hasLevelled) {
      _isLevelUp = hasLevelled;
      if (!MediaQuery.disableAnimationsOf(context)) {
        _controller.forward(from: 0);
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Stack(
      children: [
        widget.child,
        Positioned.fill(
          child: IgnorePointer(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                final t = _controller.value;
                if (t == 0 || t == 1) return const SizedBox.shrink();
                // The label rises and fades after the burst.
                final rise = Curves.easeOutCubic.transform(t);
                final fade = t < 0.7 ? 1.0 : 1 - (t - 0.7) / 0.3;
                return Stack(
                  children: [
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _ConfettiPainter(
                          progress: t,
                          seed: widget.cheers,
                        ),
                      ),
                    ),
                    Align(
                      alignment: Alignment(0, -0.30 - rise * 0.22),
                      child: Opacity(
                        opacity: fade,
                        child: Transform.scale(
                          scale:
                              0.7 +
                              0.3 *
                                  AppMotion.spring.transform(
                                    (t / 0.35).clamp(0.0, 1.0),
                                  ),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: AppGradients.reward,
                              borderRadius: BorderRadius.circular(
                                AppRadius.pill,
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x40000000),
                                  blurRadius: 12,
                                  offset: Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.md,
                                vertical: AppSpacing.sm,
                              ),
                              child: Text(
                                _isLevelUp
                                    ? l10n.levelUp(widget.level)
                                    : l10n.xpGain(xpPerStep),
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: const Color(0xFF7C2D12),
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter({required this.progress, required this.seed});

  final double progress;
  final int seed;

  static const _colors = [
    AppColors.emerald,
    Color(0xFFFBBF24),
    Color(0xFFF472B6),
    Color(0xFF38BDF8),
    Color(0xFFA78BFA),
    Color(0xFFFB923C),
  ];
  static const _pieces = 36;

  @override
  void paint(Canvas canvas, Size size) {
    // The same seed gives the same throw on every frame of one burst.
    final random = math.Random(seed);
    final origin = Offset(size.width / 2, size.height * 0.30);
    final fade = progress < 0.6 ? 1.0 : 1 - (progress - 0.6) / 0.4;
    for (var piece = 0; piece < _pieces; piece++) {
      final angle = -math.pi / 2 + (random.nextDouble() - 0.5) * math.pi * 1.5;
      final speed = size.width * (0.35 + random.nextDouble() * 0.55);
      final spin = random.nextDouble() * math.pi * 2;
      final width = 6 + random.nextDouble() * 5;
      final color = _colors[piece % _colors.length];
      // Thrown outwards, then pulled down.
      final travelled = Curves.easeOutCubic.transform(progress);
      final at =
          origin +
          Offset(math.cos(angle), math.sin(angle)) * speed * travelled +
          Offset(0, size.height * 0.45 * progress * progress);
      canvas
        ..save()
        ..translate(at.dx, at.dy)
        ..rotate(spin + progress * 6 * (piece.isEven ? 1 : -1))
        ..drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset.zero,
              width: width,
              height: width * 0.55,
            ),
            const Radius.circular(1.5),
          ),
          Paint()..color = color.withValues(alpha: fade),
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) =>
      old.progress != progress || old.seed != seed;
}
