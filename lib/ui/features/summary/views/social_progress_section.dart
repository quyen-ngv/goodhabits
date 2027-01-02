import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

import '../../../../domain/models/social_progress.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/paint.dart';

/// The paused apps at a glance, on one card: time on them today against
/// yesterday and the last days, then what the pauses did, then each app.
class SocialProgressSection extends StatelessWidget {
  const SocialProgressSection({
    super.key,
    required this.progress,
    required this.iconFor,
    required this.companion,
  });

  final SocialProgress progress;
  final Future<Uint8List?> Function(String package) iconFor;

  /// The companion, who stands in the corner of the card.
  final Widget companion;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    String span(int seconds) => spanText(
      seconds,
      minute: l10n.widgetUnitMin,
      hour: l10n.widgetUnitHour,
    );
    final longest = progress.apps.fold(
      0,
      (most, app) => app.seconds > most ? app.seconds : most,
    );
    final card = BoxDecoration(
      color: scheme.surfaceContainer,
      borderRadius: BorderRadius.circular(AppRadius.card),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Headline(progress: progress, span: span, companion: companion),
        const SizedBox(height: AppSpacing.sm),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.sm + AppSpacing.xs,
          ),
          decoration: card,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // With no times the walks are the big number above.
              if (progress.hasTimes)
                _Number(
                  value: '${progress.walks}',
                  label: l10n.widgetGuardWalks,
                  isGood: progress.walks > 0,
                ),
              _Number(value: '${progress.opens}', label: l10n.widgetGuardOpens),
              _Number(
                // An estimate: one short visit for each time walked away.
                value: '≈ ${span(progress.savedSeconds)}',
                label: l10n.widgetGuardSaved,
                isGood: progress.savedSeconds > 0,
              ),
            ],
          ),
        ),
        if (progress.apps.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.xs,
            ),
            decoration: card,
            child: Column(
              children: [
                for (final app in progress.apps)
                  _AppRow(
                    app: app,
                    icon: iconFor(app.package),
                    share: longest == 0 ? 0 : app.seconds / longest,
                    hasTimes: progress.hasTimes,
                    span: span,
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// Less than a minute apart reads as the same.
const _sameSeconds = 60;

/// Today's time, large, how it stands against yesterday at this hour, and
/// a bar for each of the last days. A phone that does not tell the times
/// shows how often the user walked away instead.
class _Headline extends StatelessWidget {
  const _Headline({
    required this.progress,
    required this.span,
    required this.companion,
  });

  final SocialProgress progress;
  final String Function(int seconds) span;
  final Widget companion;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final (icon, tint, line) = switch (progress.change) {
      _ when !progress.hasTimes => (null, Colors.white, l10n.widgetGuardWalks),
      null => (null, Colors.white, null),
      final c when c <= -_sameSeconds => (
        LucideIcons.trending_down,
        const Color(0xFFB4F7D0),
        l10n.progressLess(span(-c)),
      ),
      final c when c >= _sameSeconds => (
        LucideIcons.trending_up,
        const Color(0xFFFFDF8C),
        l10n.progressMore(span(c)),
      ),
      _ => (LucideIcons.move_right, Colors.white, l10n.progressSame),
    };
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.lead,
        image: AppPaint.lead,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.widgetGuardTitle,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                    ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        progress.hasTimes
                            ? span(progress.seconds)
                            : '${progress.walks}',
                        style: theme.textTheme.displaySmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                    if (line != null)
                      Row(
                        children: [
                          if (icon != null) ...[
                            Icon(icon, size: 18, color: tint),
                            const SizedBox(width: AppSpacing.xs),
                          ],
                          Flexible(
                            child: Text(
                              line,
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: tint,
                              ),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              companion,
            ],
          ),
          if (progress.hasTimes) ...[
            const SizedBox(height: AppSpacing.md),
            _Week(progress: progress),
          ],
        ],
      ),
    );
  }
}

/// A bar for each of the last days; today is the last and the brightest.
class _Week extends StatelessWidget {
  const _Week({required this.progress});

  final SocialProgress progress;

  static const _height = 48.0;

  @override
  Widget build(BuildContext context) {
    final week = progress.week;
    final most = week.fold(0, (most, day) => day > most ? day : most);
    final letters = MaterialLocalizations.of(context).narrowWeekdays;
    final now = DateTime.now();
    return ExcludeSemantics(
      child: Row(
        children: [
          for (final (index, seconds) in week.indexed)
            Expanded(
              child: Column(
                children: [
                  SizedBox(
                    height: _height,
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: Container(
                        width: 18,
                        // A day with nothing still leaves a mark.
                        height: most == 0
                            ? 3
                            : (_height * seconds / most).clamp(3, _height),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(
                            alpha: index == week.length - 1 ? 1 : 0.42,
                          ),
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    letters[DateTime(
                          now.year,
                          now.month,
                          now.day - (week.length - 1 - index),
                        ).weekday %
                        DateTime.daysPerWeek],
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: Colors.white.withValues(alpha: 0.9),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// One of the numbers that share a card.
class _Number extends StatelessWidget {
  const _Number({
    required this.value,
    required this.label,
    this.isGood = false,
  });

  final String value;
  final String label;
  final bool isGood;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
        child: Column(
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                style: theme.textTheme.titleLarge?.copyWith(
                  color: isGood ? AppColors.meadow : scheme.onSurface,
                  fontWeight: FontWeight.w800,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
            Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AppRow extends StatelessWidget {
  const _AppRow({
    required this.app,
    required this.icon,
    required this.share,
    required this.hasTimes,
    required this.span,
  });

  final AppUse app;
  final Future<Uint8List?> icon;

  /// This app's time as a part of the most used one's, 0 to 1.
  final double share;
  final bool hasTimes;
  final String Function(int seconds) span;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    final before = app.secondsBefore;
    final change = before == null ? 0 : app.seconds - before;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        children: [
          AppIcon(icon: icon, label: app.label, size: 32),
          const SizedBox(width: AppSpacing.sm + AppSpacing.xs),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        app.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall,
                      ),
                    ),
                    if (hasTimes) ...[
                      if (change <= -_sameSeconds)
                        const Icon(
                          LucideIcons.trending_down,
                          size: 16,
                          color: AppColors.meadow,
                        )
                      else if (change >= _sameSeconds)
                        Icon(
                          LucideIcons.trending_up,
                          size: 16,
                          color: scheme.tertiary,
                        ),
                      const SizedBox(width: AppSpacing.xs),
                      Text(
                        span(app.seconds),
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ],
                ),
                if (hasTimes) ...[
                  const SizedBox(height: AppSpacing.xs),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: LinearProgressIndicator(
                      value: share.clamp(0, 1).toDouble(),
                      minHeight: 5,
                      // Not green: more of it is nothing to be proud of.
                      color: scheme.onSurfaceVariant.withValues(alpha: 0.55),
                      backgroundColor: scheme.surfaceContainerHighest,
                    ),
                  ),
                ],
                if (!hasTimes)
                  Text(
                    '${app.walks} ${l10n.widgetGuardWalks}  ·  '
                    '${app.opens} ${l10n.widgetGuardOpens}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: muted,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
