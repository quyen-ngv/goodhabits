import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../domain/models/expense.dart';
import '../../../l10n/app_localizations.dart';
import '../../features/settings/view_models/settings_view_model.dart';
import '../theme/app_theme.dart';

String expenseCategoryName(AppLocalizations l10n, ExpenseCategory category) =>
    switch (category) {
      ExpenseCategory.food => l10n.catFood,
      ExpenseCategory.transport => l10n.catTransport,
      ExpenseCategory.shopping => l10n.catShopping,
      ExpenseCategory.bills => l10n.catBills,
      ExpenseCategory.fun => l10n.catFun,
      ExpenseCategory.health => l10n.catHealth,
      ExpenseCategory.other => l10n.catOther,
    };

/// The picture and colour of [category].
(IconData, Color) expenseCategoryLook(ExpenseCategory category) =>
    switch (category) {
      ExpenseCategory.food => (Icons.restaurant_rounded, AppColors.amber),
      ExpenseCategory.transport => (
        Icons.directions_bus_rounded,
        Color(0xFF3B82F6),
      ),
      ExpenseCategory.shopping => (
        Icons.shopping_bag_rounded,
        Color(0xFFEC4899),
      ),
      ExpenseCategory.bills => (Icons.receipt_long_rounded, AppColors.violet),
      ExpenseCategory.fun => (Icons.celebration_rounded, AppColors.emerald),
      ExpenseCategory.health => (Icons.favorite_rounded, AppColors.red),
      ExpenseCategory.other => (Icons.payments_rounded, Color(0xFF64748B)),
    };

/// A category's picture on a soft square of its colour.
class ExpenseCategoryBadge extends StatelessWidget {
  const ExpenseCategoryBadge({
    super.key,
    required this.category,
    this.size = 44,
  });

  final ExpenseCategory category;
  final double size;

  @override
  Widget build(BuildContext context) {
    final (icon, color) = expenseCategoryLook(category);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(size * 0.32),
      ),
      child: Icon(icon, color: color, size: size * 0.5),
    );
  }
}

/// The currency amounts are shown in on this screen, kept up to date when
/// the user changes it in Settings.
Currency currencyOf(BuildContext context) {
  final language = AppLocalizations.of(context).localeName;
  return context.watch<SettingsViewModel?>()?.currencyFor(language) ??
      Currency.forLanguage(language);
}
