import 'dart:async';

import 'package:flutter/material.dart';

import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:provider/provider.dart';

import '../../../../config/links.dart';
import '../../../../data/repositories/credit_repository.dart';
import '../../../../data/services/subscription_service.dart';
import '../../../../domain/models/pet.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/wide_layout.dart';
import '../../../core/widgets/app_toast.dart';
import '../view_models/plan_view_model.dart';
import 'credit_views.dart';
import 'plan_cards.dart';
import 'plan_scene.dart';
import 'plan_tiles.dart';
import 'plan_widgets.dart';

/// The plans: the companion showing how things stand, what the user has
/// managed so far, what the app does, two prices and one button. It can
/// always be closed: without a plan the app only stops taking new things.
class PaywallScreen extends StatefulWidget {
  const PaywallScreen({
    super.key,
    required this.viewModel,
    required this.companionName,
    required this.onClose,
    this.progress,
  });

  final PlanViewModel viewModel;
  final String companionName;
  final VoidCallback onClose;

  /// What the user has managed so far, shown as the reason to go on.
  final Future<PetStats> Function()? progress;

  @override
  State<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends State<PaywallScreen> {
  PetStats _stats = const PetStats();
  late final _credits = context.read<CreditRepository?>();
  late bool _wasPro = widget.viewModel.status == PlanStatus.pro;

  @override
  void initState() {
    super.initState();
    // After this frame: asking may tell screens below that are listening.
    unawaited(Future.microtask(widget.viewModel.loadOffers));
    unawaited(Future.microtask(() => _credits?.refresh()));
    widget.viewModel.addListener(_onPlanChanged);
    widget.progress?.call().then((stats) {
      if (mounted) setState(() => _stats = stats);
    }, onError: (Object error) => debugPrint('Paywall stats failed: $error'));
  }

  @override
  void dispose() {
    widget.viewModel.removeListener(_onPlanChanged);
    super.dispose();
  }

  /// A plan bought on this very screen brings its credits at once.
  void _onPlanChanged() {
    final isPro = widget.viewModel.status == PlanStatus.pro;
    if (isPro && !_wasPro) unawaited(_credits?.refresh(fresh: true));
    _wasPro = isPro;
  }

  Future<void> _run(Future<PlanMessage?> Function() action) async {
    final message = await action();
    if (!mounted || message == null) return;
    AppToast.of(context).show(
      planMessageText(AppLocalizations.of(context), message),
      tone: message == PlanMessage.nothingToRestore
          ? ToastTone.plain
          : ToastTone.warning,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    const side = EdgeInsets.symmetric(horizontal: AppSpacing.lg);
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final viewModel = widget.viewModel;
        final status = viewModel.status;
        final isPro = status == PlanStatus.pro;
        final (title, body) = switch (status) {
          PlanStatus.pro => (l10n.planPro, l10n.planProBody),
          PlanStatus.trial => (
            l10n.planTrialLeft(viewModel.trialDaysLeft),
            l10n.planTrialBody,
          ),
          PlanStatus.expired => (
            l10n.planTrialOver,
            l10n.planTrialOverBody(widget.companionName),
          ),
        };
        return Scaffold(
          body: SafeArea(
            child: ContentWidth(
              maxWidth: 560,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // A row of its own: over the page it would cover the words
                  // that scroll under it.
                  Padding(
                    padding: const EdgeInsetsDirectional.only(
                      start: AppSpacing.lg,
                      end: AppSpacing.sm,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            l10n.planTitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium,
                          ),
                        ),
                        IconButton(
                          onPressed: widget.onClose,
                          tooltip: MaterialLocalizations.of(
                            context,
                          ).closeButtonTooltip,
                          icon: const Icon(LucideIcons.x),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      children: [
                        Padding(
                          padding: side,
                          child: PlanHeroScene(status: status, height: 136),
                        ),
                        const SizedBox(height: AppSpacing.md - 4),
                        Padding(
                          padding: side,
                          child: Text(
                            title,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.headlineSmall,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Padding(
                          padding: side,
                          child: Text(
                            body,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        // The prices come before the reasons: who opens this
                        // from the credits is looking for them.
                        if (!isPro) ...[
                          Padding(
                            padding: side,
                            child: viewModel.offers.isEmpty
                                ? PlanPriceStatus(viewModel: viewModel)
                                : PlanTiles(viewModel: viewModel),
                          ),
                          const SizedBox(height: AppSpacing.md),
                        ],
                        Padding(
                          padding: side,
                          child: CreditCard(isPro: isPro),
                        ),
                        Padding(
                          padding: side,
                          child: AchievementStrip(stats: _stats),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        const BenefitCarousel(),
                      ],
                    ),
                  ),
                  // Big letters must not push the plans off a small screen.
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: MediaQuery.sizeOf(context).height * 0.45,
                    ),
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.lg,
                        AppSpacing.sm,
                        AppSpacing.lg,
                        AppSpacing.sm,
                      ),
                      child: isPro ? _proBar(l10n) : _buyBar(l10n, viewModel),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _proBar(AppLocalizations l10n) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      FilledButton(
        onPressed: widget.onClose,
        child: Text(MaterialLocalizations.of(context).closeButtonLabel),
      ),
      TextButton(
        onPressed: () => Links.open(Links.manageSubscription),
        child: Text(l10n.planManage, textAlign: TextAlign.center),
      ),
    ],
  );

  Widget _buyBar(AppLocalizations l10n, PlanViewModel viewModel) {
    final theme = Theme.of(context);
    final offer = viewModel.offer(viewModel.selected);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PlanBuyButton(
          label: switch ((viewModel.storeTrialDays, viewModel.selected)) {
            (final days?, _) => l10n.planStartFree(days),
            (null, PlanPeriod.yearly) => l10n.planContinueYearly,
            (null, PlanPeriod.monthly) => l10n.planContinueMonthly,
          },
          isBusy: viewModel.isBusy,
          onPressed: viewModel.canBuy ? () => _run(viewModel.buy) : null,
        ),
        if (offer != null) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(
            planRenewNote(l10n, offer),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
        PlanLinks(
          onRestore: viewModel.isBusy ? null : () => _run(viewModel.restore),
        ),
      ],
    );
  }
}
