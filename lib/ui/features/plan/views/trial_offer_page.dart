import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

import '../../../../domain/models/pet.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/day_scene.dart';
import '../view_models/plan_view_model.dart';
import 'plan_cards.dart';
import 'plan_palette.dart';
import 'plan_scene.dart';
import 'plan_tiles.dart';

/// The page of the walk-through that offers the free days: the companion
/// that just hatched guarding the user, what it helps with in the user's
/// own words, and the plans with the day of the first charge. The buttons
/// belong to the walk-through around it.
class TrialOfferPage extends StatefulWidget {
  const TrialOfferPage({
    super.key,
    required this.plan,
    required this.companionName,
    required this.look,
    required this.appLabels,
    required this.onSeePlans,
    this.scene,
  });

  final PlanViewModel plan;
  final String companionName;
  final PetLook look;

  /// Names of the apps the user chose to use less; the first two are said.
  final List<String> appLabels;

  /// Opens the plans, for a plan the store gives no free days on.
  final VoidCallback onSeePlans;

  /// The land behind the companion; the user's choice when left out.
  final SceneKind? scene;

  @override
  State<TrialOfferPage> createState() => _TrialOfferPageState();
}

class _TrialOfferPageState extends State<TrialOfferPage>
    with SingleTickerProviderStateMixin {
  /// The opening: the shield, the apps bouncing off, the plant, then the
  /// cards one after another.
  late final _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  )..addStatusListener(_onIntroStatus);
  int _cheers = 0;

  void _onIntroStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && mounted && _cheers == 0) {
      setState(() => _cheers = 1);
    }
  }

  @override
  void initState() {
    super.initState();
    if (widget.plan.offersState != OffersState.ready) {
      // After this frame: the walk-through around this page is listening.
      unawaited(Future.microtask(widget.plan.loadOffers));
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _intro
        ..removeStatusListener(_onIntroStatus)
        ..value = 1;
    } else if (_intro.value == 0 && !_intro.isAnimating) {
      _intro.forward();
    }
  }

  @override
  void dispose() {
    _intro.dispose();
    super.dispose();
  }

  String _headline(AppLocalizations l10n) => switch (widget.appLabels) {
    [] => l10n.obOfferTitle(widget.companionName),
    [final only] => l10n.obOfferTitleApps(widget.companionName, only),
    [final first, final second, ...] => l10n.obOfferTitleApps(
      widget.companionName,
      l10n.obOfferTwo(first, second),
    ),
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GuardScene(
            progress: _intro,
            look: widget.look,
            scene: widget.scene,
            cheers: _cheers,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            _headline(l10n),
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall,
          ),
          const SizedBox(height: AppSpacing.md),
          BenefitGrid(reveal: _intro),
          const SizedBox(height: AppSpacing.sm),
          ListenableBuilder(
            listenable: widget.plan,
            builder: (context, _) =>
                _Plans(plan: widget.plan, onSeePlans: widget.onSeePlans),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
      ),
    );
  }
}

/// The plans, and in one line what happens when: today, and the day money
/// is first taken or a plan has to be chosen.
class _Plans extends StatelessWidget {
  const _Plans({required this.plan, required this.onSeePlans});

  final PlanViewModel plan;
  final VoidCallback onSeePlans;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final offer = plan.offer(plan.selected);
    final storeDays = plan.status == PlanStatus.pro ? null : offer?.trialDays;
    final note = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (plan.offers.isEmpty)
          PlanPriceStatus(viewModel: plan)
        else
          PlanTiles(viewModel: plan),
        const SizedBox(height: AppSpacing.md),
        _Timeline(
          points: storeDays != null
              ? [
                  (PlanPalette.day, l10n.obOfferFree),
                  (
                    PlanPalette.money,
                    l10n.obOfferCharge(planChargeDate(l10n, storeDays)),
                  ),
                ]
              : [
                  (PlanPalette.day, l10n.obOfferFree),
                  (PlanPalette.chat, l10n.obOfferNote(plan.trialDays - 1)),
                  (PlanPalette.block, l10n.obOfferChoose(plan.trialDays)),
                ],
        ),
        const SizedBox(height: AppSpacing.sm),
        if (storeDays != null && offer != null)
          Text(
            planRenewNote(l10n, offer),
            textAlign: TextAlign.center,
            style: note,
          )
        else ...[
          Text(l10n.obTrialBody, textAlign: TextAlign.center, style: note),
          if (plan.offers.isNotEmpty)
            Center(
              child: TextButton(
                onPressed: onSeePlans,
                child: Text(l10n.planSeePlans),
              ),
            ),
        ],
      ],
    );
  }
}

/// A few moments in a row with arrows between them; it wraps where the
/// screen is narrow.
class _Timeline extends StatelessWidget {
  const _Timeline({required this.points});

  final List<(Color, String)> points;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brightness = theme.brightness;
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs + 2,
      children: [
        for (final (index, (color, text)) in points.indexed) ...[
          if (index > 0)
            Icon(
              LucideIcons.arrow_right,
              size: 16,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: PlanPalette.wash(color, brightness),
              borderRadius: BorderRadius.circular(AppRadius.small),
            ),
            child: Text(
              text,
              style: theme.textTheme.labelMedium?.copyWith(
                color: PlanPalette.ink(color, brightness),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
