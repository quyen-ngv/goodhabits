import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../config/links.dart';
import '../../../../data/services/subscription_service.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/fx.dart';
import '../../../core/theme/app_theme.dart';
import '../view_models/plan_view_model.dart';
import 'plan_palette.dart';
import '../../../core/widgets/entrance.dart';

/// The price of [offer] with its period, e.g. "$39.99 a year".
String planPriceLine(AppLocalizations l10n, PlanOffer offer) =>
    switch (offer.period) {
      PlanPeriod.yearly => l10n.planPerYear(offer.price),
      PlanPeriod.monthly => l10n.planPerMonth(offer.price),
    };

/// The day the store first charges after [freeDays] free ones, in words.
String planChargeDate(AppLocalizations l10n, int freeDays) => DateFormat.MMMd(
  l10n.localeName,
).format(DateTime.now().add(Duration(days: freeDays)));

/// What [offer] costs and when it is first charged, said plainly.
String planRenewNote(AppLocalizations l10n, PlanOffer offer) =>
    switch (offer.trialDays) {
      final days? => l10n.planNoteTrial(
        days,
        planChargeDate(l10n, days),
        planPriceLine(l10n, offer),
      ),
      null => l10n.planNoteNow(planPriceLine(l10n, offer)),
    };

/// The plans on sale as tiles, side by side where they fit and one under
/// the other on a narrow screen or with big letters. The yearly one stands
/// out; the chosen one grows a little and is ticked.
class PlanTiles extends StatelessWidget {
  const PlanTiles({super.key, required this.viewModel});

  final PlanViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final offers = viewModel.offers;
    return LayoutBuilder(
      builder: (context, constraints) {
        final sideBySide =
            offers.length == 2 &&
            constraints.maxWidth >= 250 &&
            MediaQuery.textScalerOf(context).scale(1) <= 1.3;
        Widget tile(PlanOffer offer) => _PlanTile(
          offer: offer,
          isSelected: viewModel.selected == offer.period,
          fills: sideBySide,
          onTap: () => viewModel.select(offer.period),
        );
        if (!sideBySide) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final offer in offers)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: tile(offer),
                ),
            ],
          );
        }
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: tile(offers[0])),
              const SizedBox(width: AppSpacing.sm + 4),
              Expanded(child: tile(offers[1])),
            ],
          ),
        );
      },
    );
  }
}

class _PlanTile extends StatelessWidget {
  const _PlanTile({
    required this.offer,
    required this.isSelected,
    required this.fills,
    required this.onTap,
  });

  final PlanOffer offer;
  final bool isSelected;

  /// Whether the tile is stretched to the height of its neighbour.
  final bool fills;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isYearly = offer.period == PlanPeriod.yearly;
    final saving = offer.savingPercent ?? 0;
    final perMonth = offer.pricePerMonth;
    final title = isYearly ? l10n.planYearly : l10n.planMonthly;
    final big = isYearly && perMonth != null
        ? l10n.planPerMonth(perMonth)
        : planPriceLine(l10n, offer);
    final whole = isYearly && perMonth != null
        ? l10n.planPerYear(offer.price)
        : null;
    final still = MediaQuery.disableAnimationsOf(context);

    final panel = Container(
      padding: const EdgeInsets.all(AppSpacing.md - 4),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(AppRadius.card - 4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                // Made smaller before it would break inside a word.
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    title,
                    maxLines: 1,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
              Icon(
                isSelected
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_off_rounded,
                size: 22,
                color: isSelected ? scheme.primary : scheme.outline,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              big,
              maxLines: 1,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          if (whole != null || offer.comparePrice != null) ...[
            const SizedBox(height: 2),
            Wrap(
              spacing: 6,
              children: [
                if (offer.comparePrice case final compare?)
                  Text(
                    compare,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      decoration: TextDecoration.lineThrough,
                    ),
                  ),
                if (whole != null)
                  Text(
                    whole,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
          ],
          if (saving > 0) ...[
            const SizedBox(height: AppSpacing.sm),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: PlanPalette.warm,
                borderRadius: BorderRadius.circular(9),
              ),
              child: Text(
                l10n.planSave(saving),
                style: theme.textTheme.labelMedium?.copyWith(
                  color: PlanPalette.onWarm,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ],
      ),
    );

    return Semantics(
      button: true,
      selected: isSelected,
      label: [
        if (isYearly) l10n.planPopular,
        title,
        big,
        ?whole,
        if (saving > 0) l10n.planSave(saving),
      ].join(', '),
      excludeSemantics: true,
      // The ripple's own action is left out with the rest of the card.
      onTap: () {
        Fx.tap();
        onTap();
      },
      child: AnimatedScale(
        scale: isSelected ? 1.04 : 1,
        duration: still ? Duration.zero : AppMotion.brisk,
        curve: Curves.easeOutBack,
        // The ripple lies over the card, or the panel would hide it.
        child: Stack(
          fit: StackFit.passthrough,
          children: [
            AnimatedContainer(
              duration: still ? Duration.zero : AppMotion.brisk,
              padding: const EdgeInsets.all(2.5),
              decoration: BoxDecoration(
                gradient: isYearly ? PlanPalette.lead : null,
                color: isYearly
                    ? null
                    : isSelected
                    ? scheme.primary
                    : scheme.outlineVariant,
                borderRadius: BorderRadius.circular(AppRadius.card - 1.5),
                boxShadow: [
                  if (isSelected)
                    BoxShadow(
                      color: PlanPalette.block.withValues(alpha: 0.22),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                ],
              ),
              child: Column(
                mainAxisSize: fills ? MainAxisSize.max : MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (isYearly)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(8, 3, 8, 5),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          l10n.planPopular,
                          maxLines: 1,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  if (fills) Expanded(child: panel) else panel,
                ],
              ),
            ),
            Positioned.fill(
              child: Material(
                type: MaterialType.transparency,
                child: InkWell(
                  borderRadius: BorderRadius.circular(AppRadius.card - 1.5),
                  onTap: () {
                    Fx.tap();
                    onTap();
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Shown in place of the plans while the store has not answered, or when
/// it could not be reached: never a made-up price.
class PlanPriceStatus extends StatelessWidget {
  const PlanPriceStatus({super.key, required this.viewModel});

  final PlanViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isLoading = viewModel.offersState == OffersState.loading;
    final style = theme.textTheme.bodyMedium?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: isLoading
          ? Row(
              children: [
                // A spinner never rests, so it is left out when the phone
                // asks for no motion.
                if (MediaQuery.disableAnimationsOf(context))
                  Icon(Icons.hourglass_top_rounded, color: scheme.primary)
                else
                  const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                const SizedBox(width: AppSpacing.md - 4),
                Expanded(child: Text(l10n.planLoading, style: style)),
              ],
            )
          : Column(
              children: [
                Text(
                  l10n.planPricesFailed,
                  textAlign: TextAlign.center,
                  style: style,
                ),
                const SizedBox(height: AppSpacing.sm),
                OutlinedButton.icon(
                  onPressed: viewModel.loadOffers,
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: Text(l10n.planRetry),
                ),
              ],
            ),
    );
  }
}

/// The button that buys: a bright gradient with a soft light passing over
/// it now and then. Grey and still when [onPressed] is null.
class PlanBuyButton extends StatefulWidget {
  const PlanBuyButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isBusy = false,
  });

  final String label;
  final VoidCallback? onPressed;

  /// Shows a spinner in place of the label.
  final bool isBusy;

  @override
  State<PlanBuyButton> createState() => _PlanBuyButtonState();
}

class _PlanBuyButtonState extends State<PlanBuyButton>
    with SingleTickerProviderStateMixin {
  late final _sheen = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3200),
  );

  void _sync() {
    final moves =
        widget.onPressed != null && !MediaQuery.disableAnimationsOf(context);
    if (moves && !_sheen.isAnimating) {
      _sheen.repeat();
    } else if (!moves && _sheen.isAnimating) {
      _sheen
        ..stop()
        ..value = 0;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(PlanBuyButton old) {
    super.didUpdateWidget(old);
    _sync();
  }

  @override
  void dispose() {
    _sheen.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isOn = widget.onPressed != null;
    final ink = isOn || widget.isBusy
        ? Colors.white
        : scheme.onSurface.withValues(alpha: 0.38);
    return Semantics(
      button: true,
      enabled: isOn,
      label: widget.label,
      excludeSemantics: true,
      // The button's own action is left out with the rest of it.
      onTap: widget.onPressed,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.button),
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: isOn || widget.isBusy ? PlanPalette.lead : null,
            color: isOn || widget.isBusy
                ? null
                : scheme.onSurface.withValues(alpha: 0.12),
          ),
          child: CustomPaint(
            foregroundPainter: isOn ? _SheenPainter(_sheen) : null,
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                onTap: widget.onPressed,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 56),
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg,
                        vertical: AppSpacing.sm + 2,
                      ),
                      child: widget.isBusy
                          ? const SizedBox.square(
                              dimension: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              widget.label,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: ink,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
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
}

/// A slanted band of light that crosses the button, then waits.
class _SheenPainter extends CustomPainter {
  _SheenPainter(this.time) : super(repaint: time);

  final Animation<double> time;

  @override
  void paint(Canvas canvas, Size size) {
    // It crosses in the first third of each turn.
    final t = time.value / 0.34;
    if (t <= 0 || t >= 1) return;
    final band = size.height * 1.4;
    final x =
        -band + (size.width + band * 2) * Curves.easeInOut.transform(t) - band;
    final rect = Rect.fromLTWH(x, 0, band * 2, size.height);
    canvas
      ..save()
      ..clipRect(Offset.zero & size)
      ..drawRect(
        rect,
        Paint()
          ..shader = LinearGradient(
            begin: const Alignment(-1, -0.4),
            end: const Alignment(1, 0.4),
            colors: [
              Colors.white.withValues(alpha: 0),
              Colors.white.withValues(alpha: 0.28),
              Colors.white.withValues(alpha: 0),
            ],
          ).createShader(rect),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_SheenPainter old) => old.time != time;
}

/// Restore, and the terms and the privacy policy when the build has them.
class PlanLinks extends StatelessWidget {
  const PlanLinks({super.key, required this.onRestore});

  /// Null while something else is under way.
  final VoidCallback? onRestore;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // Drawn small; the button's usual padding still makes it 48 to touch.
    final style = TextButton.styleFrom(
      minimumSize: const Size(56, 32),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      textStyle: Theme.of(context).textTheme.labelMedium,
    );
    return Wrap(
      alignment: WrapAlignment.center,
      children: [
        TextButton(
          style: style,
          onPressed: onRestore,
          child: Text(l10n.planRestore),
        ),
        if (Links.terms.isNotEmpty)
          TextButton(
            style: style,
            onPressed: () => Links.open(Links.terms),
            child: Text(l10n.planTerms),
          ),
        if (Links.privacy.isNotEmpty)
          TextButton(
            style: style,
            onPressed: () => Links.open(Links.privacy),
            child: Text(l10n.planPrivacy),
          ),
      ],
    );
  }
}
