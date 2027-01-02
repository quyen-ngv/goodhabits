import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../core/fx.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/entrance.dart';
import '../../../core/widgets/paint.dart';
import '../../../core/widgets/scene_glass.dart';
import '../../../core/widgets/scene_things.dart';

/// The screens the bar leads to from today.
enum BarPlace { wallet, settings }

/// A small bar of liquid glass floating over the foot of a page, as wide as
/// what is on it: the wallet, the plus and the settings. The plus shows what
/// can be added, a to-do or spending, on glass of its own over the bar.
class HomeBar extends StatelessWidget {
  const HomeBar({
    super.key,
    this.current,
    required this.isOpen,
    required this.onOpenChanged,
    required this.onAddTodo,
    required this.onAddExpense,
    required this.onOpenWallet,
    required this.onOpenSettings,
  });

  /// The room it takes at the foot of the screen, closed.
  static const height = 64.0 + AppSpacing.sm;

  /// Where the user is, which is lit; null on today.
  final BarPlace? current;

  /// Whether what can be added is shown.
  final bool isOpen;
  final ValueChanged<bool> onOpenChanged;
  final VoidCallback onAddTodo;
  final VoidCallback onAddExpense;
  final VoidCallback onOpenWallet;
  final VoidCallback onOpenSettings;

  /// Closes the bar first, so it is not open behind what comes up.
  void _then(VoidCallback action) {
    if (isOpen) onOpenChanged(false);
    action();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isStill = MediaQuery.disableAnimationsOf(context);
    return PopScope(
      canPop: !isOpen,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && isOpen) onOpenChanged(false);
      },
      child: TapRegion(
        // That tap only closes the bar.
        consumeOutsideTaps: isOpen,
        onTapOutside: isOpen ? (_) => onOpenChanged(false) : null,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            0,
            AppSpacing.md,
            AppSpacing.sm,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isOpen)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: _Rising(
                    isStill: isStill,
                    child: LiquidGlass(
                      radius: BorderRadius.circular(26),
                      child: Padding(
                        padding: const EdgeInsets.all(6),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: _Choice(
                                key: const ValueKey('bar-todo'),
                                icon: LucideIcons.circle_check_big,
                                color: AppColors.green,
                                label: l10n.kindTodo,
                                onTap: () => _then(onAddTodo),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: _Choice(
                                key: const ValueKey('bar-expense'),
                                icon: LucideIcons.banknote,
                                color: AppColors.amber,
                                label: l10n.spendingTitle,
                                onTap: () => _then(onAddExpense),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              LiquidGlass(
                radius: BorderRadius.circular(32),
                child: Padding(
                  padding: const EdgeInsets.all(6),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 6,
                    children: [
                      _Place(
                        key: const ValueKey('bar-wallet'),
                        picture: 'icon_wallet',
                        label: l10n.walletScreenTitle,
                        isCurrent: current == BarPlace.wallet,
                        onTap: () => _then(onOpenWallet),
                      ),
                      _Plus(
                        isOpen: isOpen,
                        isStill: isStill,
                        label: l10n.addItem,
                        onTap: () {
                          Fx.tap();
                          onOpenChanged(!isOpen);
                        },
                      ),
                      _Place(
                        key: const ValueKey('bar-settings'),
                        picture: 'icon_gear',
                        label: l10n.settingsTitle,
                        isCurrent: current == BarPlace.settings,
                        onTap: () => _then(onOpenSettings),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Comes up out of the bar once, as it is built.
class _Rising extends StatelessWidget {
  const _Rising({required this.isStill, required this.child});

  final bool isStill;
  final Widget child;

  @override
  Widget build(BuildContext context) => isStill
      ? child
      : TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.8, end: 1),
          duration: AppMotion.standard,
          curve: AppMotion.enter,
          child: child,
          builder: (context, scale, child) => Transform.scale(
            scale: scale,
            alignment: Alignment.bottomCenter,
            child: child,
          ),
        );
}

/// A way to another screen: its painted picture over its name, lit when the
/// user is there.
class _Place extends StatelessWidget {
  const _Place({
    super.key,
    required this.picture,
    required this.label,
    required this.isCurrent,
    required this.onTap,
  });

  final String picture;
  final String label;
  final bool isCurrent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: isCurrent,
    label: label,
    child: Material(
      color: isCurrent
          ? AppColors.lead.withValues(alpha: 0.2)
          : Colors.transparent,
      borderRadius: BorderRadius.circular(26),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          // The same on both sides, so that the plus is in the middle.
          width: 68,
          height: 52,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ThingImage(picture, size: 28),
              // A long word, or large letters, shrinks to fit.
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: SizedBox(
                  height: 17,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: ExcludeSemantics(
                      child: Text(
                        label,
                        maxLines: 1,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          fontWeight: isCurrent
                              ? FontWeight.w800
                              : FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// The painted round plus, which turns into a cross while the bar is open.
class _Plus extends StatelessWidget {
  const _Plus({
    required this.isOpen,
    required this.isStill,
    required this.label,
    required this.onTap,
  });

  final bool isOpen;
  final bool isStill;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    expanded: isOpen,
    label: label,
    child: Container(
      width: 48,
      height: 48,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.lead,
        image: AppPaint.lead,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          key: const ValueKey('bar-add'),
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: AnimatedRotation(
            turns: isOpen ? 0.125 : 0,
            duration: isStill ? Duration.zero : AppMotion.standard,
            curve: AppMotion.enter,
            child: const Icon(LucideIcons.plus, size: 26, color: Colors.white),
          ),
        ),
      ),
    ),
  );
}

/// One thing that can be added.
class _Choice extends StatelessWidget {
  const _Choice({
    super.key,
    required this.icon,
    required this.color,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: Material(
      color: color.withValues(alpha: 0.16),
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm + AppSpacing.xs,
              vertical: AppSpacing.sm,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 22, color: color),
                const SizedBox(width: AppSpacing.sm),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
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
