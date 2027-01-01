import 'package:flutter/material.dart';

import '../../../../domain/models/event.dart';
import '../../../../domain/models/expense.dart';
import '../../../../domain/models/subscription.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/entrance.dart';
import '../../../core/widgets/event_text.dart';
import '../../../core/widgets/expense_category.dart';
import '../../plan/plan_gate.dart';
import '../view_models/subscriptions_view_model.dart';
import 'subscription_sheet.dart';

/// What is paid for again and again: what it comes to in a month, and the
/// next payments. One line while there are none.
class SubscriptionsCard extends StatefulWidget {
  const SubscriptionsCard({super.key, required this.viewModel});

  final SubscriptionsViewModel viewModel;

  @override
  State<SubscriptionsCard> createState() => _SubscriptionsCardState();
}

class _SubscriptionsCardState extends State<SubscriptionsCard> {
  /// How many show before the rest is asked for.
  static const _few = 2;
  bool _showsAll = false;

  SubscriptionsViewModel get viewModel => widget.viewModel;

  Future<void> _add() async {
    if (!mayAdd(context)) return;
    final result = await showSubscriptionSheet(context, today: viewModel.today);
    if (result is SaveSubscription) await viewModel.add(result.subscription);
  }

  Future<void> _edit(Subscription subscription) async {
    final l10n = AppLocalizations.of(context);
    final toast = AppToast.of(context);
    final result = await showSubscriptionSheet(
      context,
      initial: subscription,
      today: viewModel.today,
    );
    switch (result) {
      case SaveSubscription(subscription: final changed):
        await viewModel.update(changed);
      case DeleteSubscription():
        await viewModel.delete(subscription);
        toast.show(
          l10n.eventDeleted(subscription.name),
          icon: Icons.delete_outline_rounded,
          actionLabel: l10n.undo,
          onAction: () => viewModel.add(subscription),
        );
      case null:
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final items = viewModel.items;
        final shown = _showsAll ? items : items.take(_few);
        String money(double amount) =>
            formatMoney(amount, l10n.localeName, currencyOf(context));
        return Material(
          color: scheme.surfaceContainer,
          borderRadius: BorderRadius.circular(AppRadius.card),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              InkWell(
                onTap: items.isEmpty
                    ? _add
                    : items.length > _few
                    ? () => setState(() => _showsAll = !_showsAll)
                    : null,
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(
                    start: AppSpacing.md,
                    end: AppSpacing.xs,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.autorenew_rounded,
                        size: 20,
                        color: scheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          l10n.subsTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall,
                        ),
                      ),
                      if (items.isNotEmpty)
                        Expanded(
                          child: Text(
                            l10n.subsPerMonth(money(viewModel.perMonth)),
                            textAlign: TextAlign.end,
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      if (items.length > _few)
                        Icon(
                          _showsAll
                              ? Icons.expand_less_rounded
                              : Icons.expand_more_rounded,
                          color: scheme.onSurfaceVariant,
                        ),
                      IconButton(
                        tooltip: l10n.subsAdd,
                        icon: const Icon(Icons.add_rounded),
                        onPressed: _add,
                      ),
                    ],
                  ),
                ),
              ),
              AnimatedSize(
                duration: AppMotion.brisk,
                curve: Curves.easeOutCubic,
                alignment: Alignment.topCenter,
                child: Column(
                  children: [
                    for (final item in shown)
                      _Row(
                        key: ValueKey('subscription-${item.id}'),
                        subscription: item,
                        daysLeft: daysBetween(
                          viewModel.today,
                          item.nextOn(viewModel.today),
                        ),
                        amount: money(item.amount),
                        onTap: () => _edit(item),
                      ),
                    if (items.isNotEmpty) const SizedBox(height: AppSpacing.xs),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    super.key,
    required this.subscription,
    required this.daysLeft,
    required this.amount,
    required this.onTap,
  });

  final Subscription subscription;
  final int daysLeft;
  final String amount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.xs,
          ),
          child: Row(
            children: [
              Expanded(
                // On one line while it fits, the day below a long name.
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpacing.sm,
                  children: [
                    Text(
                      subscription.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyLarge,
                    ),
                    Text(
                      eventWhenText(AppLocalizations.of(context), daysLeft),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: eventUrgencyColor(daysLeft) ?? muted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Text(
                amount,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
