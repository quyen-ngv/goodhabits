import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

import '../../../core/theme/app_theme.dart';

/// A section that stays closed until it is asked for, so the page shows
/// only what matters now.
class Fold extends StatelessWidget {
  const Fold({
    super.key,
    required this.title,
    required this.child,
    this.inset = AppSpacing.lg,
  });

  final String title;
  final Widget child;

  /// How far the title stands from the sides.
  final double inset;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Theme(
      data: theme.copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        trailing: const Icon(LucideIcons.chevrons_up_down, size: 20),
        tilePadding: EdgeInsets.symmetric(horizontal: inset),
        childrenPadding: const EdgeInsets.only(bottom: AppSpacing.sm),
        title: Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        children: [child],
      ),
    );
  }
}
