import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../data/repositories/credit_repository.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../routing/routes.dart';
import '../../../core/theme/app_theme.dart';
import 'plan_palette.dart';

/// Under this share of the day's credits the number turns red.
const _lowShare = 0.1;

Color _creditColor(BuildContext context, int left, int limit) {
  final theme = Theme.of(context);
  return left <= limit * _lowShare
      ? theme.colorScheme.error
      : theme.colorScheme.primary;
}

/// The credits left today, small, for the top of the chat. A tap opens the
/// plans. Not there while the server has not said how many there are.
class CreditPill extends StatefulWidget {
  const CreditPill({super.key});

  @override
  State<CreditPill> createState() => _CreditPillState();
}

class _CreditPillState extends State<CreditPill> {
  @override
  void initState() {
    super.initState();
    final credits = context.read<CreditRepository?>();
    if (credits != null) unawaited(Future.microtask(credits.refresh));
  }

  @override
  Widget build(BuildContext context) {
    final status = context.watch<CreditRepository?>()?.status;
    if (status == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final color = _creditColor(context, status.left, status.limit);
    return Semantics(
      button: true,
      label: AppLocalizations.of(context).creditsLeft(status.left),
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.pill),
        onTap: () => context.push(Routes.plan),
        // The coloured part is small; what can be tapped is not.
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: PlanPalette.wash(color, theme.brightness),
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(LucideIcons.zap, size: 18, color: color),
                  const SizedBox(width: 2),
                  Text(
                    '${status.left}',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: color,
                      fontWeight: FontWeight.w800,
                      fontFeatures: const [FontFeature.tabularFigures()],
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

/// The same on the plans screen, with what a message uses, when the credits
/// fill up again and what Pro gives.
class CreditCard extends StatelessWidget {
  const CreditCard({super.key, required this.isPro});

  final bool isPro;

  @override
  Widget build(BuildContext context) {
    final status = context.watch<CreditRepository?>()?.status;
    if (status == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final color = _creditColor(context, status.left, status.limit);
    final resetsAt = status.resetsAt?.toLocal();
    final localizations = MaterialLocalizations.of(context);
    final refill = resetsAt == null
        ? null
        : [
            // The credits of a month that has run out are further off.
            if (resetsAt.difference(DateTime.now()) > const Duration(days: 1))
              localizations.formatShortMonthDay(resetsAt),
            localizations.formatTimeOfDay(
              TimeOfDay.fromDateTime(resetsAt),
              alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(
                context,
              ),
            ),
          ].join(', ');
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.lg),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: PlanPalette.wash(color, theme.brightness),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(LucideIcons.zap, size: 22, color: color),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  l10n.creditsTitle,
                  style: theme.textTheme.titleSmall,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                '${status.left} / ${status.limit}',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w800,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.pill),
            child: LinearProgressIndicator(
              value: status.limit == 0 ? 0 : status.left / status.limit,
              minHeight: 8,
              color: color,
              backgroundColor: scheme.surface,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            [
              l10n.creditsUse,
              if (refill != null) l10n.creditsRefill(refill),
              if (!isPro && status.limit < status.proLimit)
                l10n.creditsPro(status.proLimit),
            ].join(' '),
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurface,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}
