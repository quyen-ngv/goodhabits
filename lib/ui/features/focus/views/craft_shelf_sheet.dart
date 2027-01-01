import 'package:flutter/material.dart';

import '../../../../domain/models/craft.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import 'craft_patch.dart';

/// Opens the collection of things the companion made.
Future<void> showCraftShelf(
  BuildContext context, {
  required CraftShelf shelf,
  required String companionName,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: true,
  builder: (context) => FractionallySizedBox(
    heightFactor: 0.85,
    child: CraftShelfView(shelf: shelf, companionName: companionName),
  ),
);

/// Every thing there is, with a place for each: the made ones in their
/// wool, the others as an outline, and the half-done one on top.
class CraftShelfView extends StatelessWidget {
  const CraftShelfView({
    super.key,
    required this.shelf,
    required this.companionName,
  });

  final CraftShelf shelf;
  final String companionName;

  static const _patch = 56.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final times = theme.textTheme.labelMedium;
    final timesHeight =
        MediaQuery.textScalerOf(context).scale(times?.fontSize ?? 12) * 1.5;
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.craftShelfTitle(companionName),
                        style: theme.textTheme.titleLarge,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      '${shelf.made.length}/${CraftBook.things}',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  l10n.craftShelfHint(companionName),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                if (shelf.current case final current?) ...[
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      CraftPatch(
                        thing: current,
                        size: _patch,
                        progress: shelf.progress(0),
                        outline: scheme.outline,
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Text(
                          l10n.craftHalfDone(craftName(l10n, current)),
                          style: theme.textTheme.titleSmall,
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: AppSpacing.md),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.md,
            0,
            AppSpacing.md,
            AppSpacing.lg + MediaQuery.paddingOf(context).bottom,
          ),
          sliver: SliverGrid.builder(
            gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 80,
              mainAxisExtent: _patch + AppSpacing.sm + timesHeight,
              mainAxisSpacing: AppSpacing.sm,
              crossAxisSpacing: AppSpacing.sm,
            ),
            itemCount: CraftBook.things,
            itemBuilder: (context, thing) {
              final count = shelf.made[thing] ?? 0;
              return Tooltip(
                message: count == 0
                    ? l10n.craftUnknown
                    : craftFullName(l10n, thing),
                triggerMode: TooltipTriggerMode.tap,
                excludeFromSemantics: true,
                child: Semantics(
                  key: ValueKey('craft-$thing'),
                  container: true,
                  label: count == 0
                      ? l10n.craftUnknown
                      : l10n.craftTimes(craftFullName(l10n, thing), count),
                  excludeSemantics: true,
                  child: Column(
                    children: [
                      CraftPatch(
                        thing: thing,
                        size: _patch,
                        progress: count == 0 ? 0 : 1,
                        outline: scheme.outline.withValues(alpha: 0.5),
                        isKnown: false,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      if (count > 0)
                        Text(
                          '×$count',
                          maxLines: 1,
                          style: times?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
