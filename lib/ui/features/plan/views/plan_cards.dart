import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

import '../../../../domain/models/pet.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import 'plan_palette.dart';
import 'plan_widgets.dart';

/// The picture of one [PlanFeature], moving a little in its own way: the
/// hourglass turns over, the check pops, the calendar bobs, the bubble
/// wiggles. It moves a few times and then rests; with animations turned
/// off on the phone it stands still.
class FeatureIcon extends StatefulWidget {
  const FeatureIcon({
    super.key,
    required this.feature,
    required this.color,
    this.size = 24,
  });

  final PlanFeature feature;
  final Color color;
  final double size;

  @override
  State<FeatureIcon> createState() => _FeatureIconState();
}

class _FeatureIconState extends State<FeatureIcon>
    with SingleTickerProviderStateMixin {
  static const _cycles = 4;

  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400 * _cycles),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating && !_controller.isCompleted) {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final icon = Icon(
      widget.feature.icon,
      size: widget.size,
      color: widget.color,
    );
    return AnimatedBuilder(
      animation: _controller,
      child: icon,
      builder: (context, child) {
        if (!_controller.isAnimating) return child!;
        // Each one starts a beat after the one before it.
        final t =
            (_controller.value * _cycles + widget.feature.index * 0.25) % 1;
        return switch (widget.feature) {
          PlanFeature.block => Transform.rotate(
            angle:
                math.pi *
                Curves.easeInOut.transform(((t - 0.6) / 0.4).clamp(0, 1)),
            child: child,
          ),
          PlanFeature.day => Transform.scale(
            scale: 1 + 0.2 * math.sin(math.pi * (t / 0.4).clamp(0, 1)),
            child: child,
          ),
          PlanFeature.money => Transform.translate(
            offset: Offset(0, -widget.size * 0.12 * math.sin(2 * math.pi * t)),
            child: child,
          ),
          PlanFeature.chat => Transform.rotate(
            angle: 0.2 * math.sin(4 * math.pi * t) * (1 - t),
            child: child,
          ),
        };
      },
    );
  }
}

/// What the user has managed so far, as coloured tiles whose numbers count
/// up. Someone who has not started yet is told what a plan does instead.
class AchievementStrip extends StatelessWidget {
  const AchievementStrip({super.key, required this.stats});

  final PetStats stats;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tiles = [
      for (final (color, icon, value, label) in [
        (
          PlanPalette.block,
          LucideIcons.footprints,
          stats.walkAways,
          l10n.planStatWalks,
        ),
        (
          PlanPalette.chat,
          LucideIcons.cloud_moon,
          stats.quietDays,
          l10n.planStatQuiet,
        ),
        (
          PlanPalette.day,
          LucideIcons.circle_check,
          stats.itemsDone,
          l10n.planStatDone,
        ),
        (
          PlanPalette.money,
          LucideIcons.flower_2,
          stats.blooms,
          l10n.planStatBlooms,
        ),
      ])
        if (value > 0)
          _StatTile(color: color, icon: icon, value: value, label: label),
    ];
    final title = Text(
      tiles.isEmpty ? l10n.planHeroTitle : l10n.planSoFar,
      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
    );
    if (tiles.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          title,
          const SizedBox(height: AppSpacing.sm),
          for (final (color, icon, text) in [
            (PlanPalette.block, LucideIcons.hourglass, l10n.planHeroPause),
            (PlanPalette.money, LucideIcons.gauge, l10n.planHeroLimit),
            (
              PlanPalette.day,
              LucideIcons.sliders_horizontal,
              l10n.planHeroLevels,
            ),
          ])
            _Promise(color: color, icon: icon, text: text),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        title,
        const SizedBox(height: AppSpacing.sm),
        for (var row = 0; row < tiles.length; row += 2)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: tiles[row]),
                  if (row + 1 < tiles.length) ...[
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(child: tiles[row + 1]),
                  ],
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.color,
    required this.icon,
    required this.value,
    required this.label,
  });

  final Color color;
  final IconData icon;
  final int value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ink = PlanPalette.ink(color, theme.brightness);
    return Semantics(
      label: '$value $label',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md - 4),
        decoration: BoxDecoration(
          color: PlanPalette.wash(color, theme.brightness),
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 20, color: ink),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: value.toDouble()),
                    duration: MediaQuery.disableAnimationsOf(context)
                        ? Duration.zero
                        : const Duration(milliseconds: 900),
                    curve: Curves.easeOutCubic,
                    builder: (context, shown, _) => Text(
                      '${shown.round()}',
                      maxLines: 1,
                      overflow: TextOverflow.fade,
                      softWrap: false,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: ink,
                        fontWeight: FontWeight.w800,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface,
                height: 1.25,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Promise extends StatelessWidget {
  const _Promise({required this.color, required this.icon, required this.text});

  final Color color;
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.md - 4),
      decoration: BoxDecoration(
        color: PlanPalette.wash(color, theme.brightness),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Icon(icon, size: 22, color: PlanPalette.ink(color, theme.brightness)),
          const SizedBox(width: AppSpacing.md - 4),
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The four things the app does as bright cards to swipe through sideways,
/// each in its own colour.
class BenefitCarousel extends StatelessWidget {
  const BenefitCarousel({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    // Bigger letters get a wider card, so the words still fit.
    final scale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.5);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final feature in PlanFeature.values)
              Container(
                width: 172 * scale,
                margin: EdgeInsetsDirectional.only(
                  end: feature == PlanFeature.values.last ? 0 : AppSpacing.sm,
                ),
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  gradient: PlanPalette.fill(feature.color),
                  borderRadius: BorderRadius.circular(AppRadius.card),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                      ),
                      child: FeatureIcon(
                        feature: feature,
                        color: Colors.white,
                        size: 26,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md - 4),
                    Text(
                      featureTexts(l10n, feature).$1,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      featureTexts(l10n, feature).$2,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withValues(alpha: 0.92),
                        height: 1.3,
                      ),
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

/// The four things the app does as small cards, two to a row, that come in
/// one after another as [reveal] runs from 0 to 1.
class BenefitGrid extends StatelessWidget {
  const BenefitGrid({super.key, required this.reveal});

  final Animation<double> reveal;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isWide = MediaQuery.textScalerOf(context).scale(1) <= 1.3;
    final cards = [
      for (final feature in PlanFeature.values)
        _Staggered(
          reveal: reveal,
          index: feature.index,
          child: _BenefitChip(
            feature: feature,
            title: featureTexts(l10n, feature).$1,
          ),
        ),
    ];
    final perRow = isWide ? 2 : 1;
    return Column(
      children: [
        for (var row = 0; row < cards.length; row += perRow)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: cards[row]),
                  if (perRow == 2) ...[
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(child: cards[row + 1]),
                  ],
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// Fades and lifts [child] in; the one at [index] waits for those before.
class _Staggered extends StatelessWidget {
  const _Staggered({
    required this.reveal,
    required this.index,
    required this.child,
  });

  final Animation<double> reveal;
  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final start = 0.4 + index * 0.11;
    final curve = Interval(start, start + 0.26, curve: Curves.easeOutCubic);
    return AnimatedBuilder(
      animation: reveal,
      child: child,
      builder: (context, child) {
        final shown = curve.transform(reveal.value);
        return Opacity(
          opacity: shown,
          child: Transform.translate(
            offset: Offset(0, 14 * (1 - shown)),
            child: Transform.scale(scale: 0.92 + 0.08 * shown, child: child),
          ),
        );
      },
    );
  }
}

class _BenefitChip extends StatelessWidget {
  const _BenefitChip({required this.feature, required this.title});

  final PlanFeature feature;
  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ink = PlanPalette.ink(feature.color, theme.brightness);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm + 2),
      decoration: BoxDecoration(
        color: PlanPalette.wash(feature.color, theme.brightness),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: feature.color,
              borderRadius: BorderRadius.circular(AppRadius.small),
            ),
            child: FeatureIcon(feature: feature, color: Colors.white, size: 20),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              title,
              style: theme.textTheme.titleSmall?.copyWith(
                color: ink,
                fontWeight: FontWeight.w800,
                height: 1.2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
