import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

import '../../../l10n/app_localizations.dart';
import '../theme/app_theme.dart';
import 'app_sheet.dart';

/// Shows how a line has to look to become spending or a to-do, and where
/// outside the app it can be written.
Future<void> showQuickGuide(BuildContext context) =>
    showAppSheet<void>(context: context, builder: (_) => const QuickGuide());

class QuickGuide extends StatelessWidget {
  const QuickGuide({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final (where, steps) = theme.platform == TargetPlatform.iOS
        ? (
            l10n.quickGuideIsland,
            [
              l10n.quickGuideIslandOpen,
              // The two buttons there.
              l10n.quickGuideTap(
                '${l10n.widgetQuickExpense} / ${l10n.widgetQuickTodo}',
              ),
            ],
          )
        : (
            l10n.quickGuideNotice,
            [
              l10n.quickGuideNoticeOpen(l10n.quickNoticeTitle),
              l10n.quickGuideTap(l10n.quickNoticeAction),
              l10n.quickGuideSend,
            ],
          );
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        AppSpacing.lg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(l10n.quickGuideTitle, style: theme.textTheme.titleLarge),
          const SizedBox(height: AppSpacing.md),
          _Kind(
            icon: LucideIcons.banknote,
            color: AppColors.amber,
            name: l10n.spendingTitle,
            how: l10n.quickGuideSpend,
            examples: [l10n.commandSpendExample, l10n.quickGuideSpendMany],
          ),
          const SizedBox(height: AppSpacing.md),
          _Kind(
            icon: LucideIcons.circle_check_big,
            color: AppColors.green,
            name: l10n.kindTodo,
            how: l10n.quickGuideTodo,
            examples: [l10n.commandTodoExample, l10n.quickGuideTodoWeekly],
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(where, style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          for (final (index, step) in steps.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 28,
                    child: Text(
                      '${index + 1}.',
                      style: theme.textTheme.titleSmall,
                    ),
                  ),
                  Expanded(
                    child: Text(step, style: theme.textTheme.bodyMedium),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// One kind of line: what it needs, and how it looks.
class _Kind extends StatelessWidget {
  const _Kind({
    required this.icon,
    required this.color,
    required this.name,
    required this.how,
    required this.examples,
  });

  final IconData icon;
  final Color color;
  final String name;
  final String how;
  final List<String> examples;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(icon, size: 20, color: color),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: theme.textTheme.titleSmall),
              Text(
                how,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                children: [
                  for (final example in examples)
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: AppSpacing.xs,
                        ),
                        child: Text(
                          example,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
