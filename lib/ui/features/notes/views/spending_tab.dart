import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

import '../../plan/plan_gate.dart';
import '../../../core/widgets/steady_dismissible.dart';
import '../../../../domain/models/bill.dart';
import '../../../../domain/models/day.dart';
import '../../../../domain/models/expense.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_dialog.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/bill_actions.dart';
import '../../../core/widgets/centered_message.dart';
import '../../../core/widgets/expense_category.dart';
import '../../../core/widgets/expense_sheet.dart';
import '../../../core/widgets/paint.dart';
import '../view_models/spending_view_model.dart';

/// A month of spending: the total on a card, the expenses of the day being
/// looked at, the month as a calendar under them, and the other days below.
/// The box at the bottom takes a new expense in a single line.
class SpendingTab extends StatefulWidget {
  const SpendingTab({
    super.key,
    required this.viewModel,
    this.showsMonthCard = true,
  });

  final SpendingViewModel viewModel;

  /// Whether the month's card leads the list; false where the screen shows
  /// it by itself.
  final bool showsMonthCard;

  @override
  State<SpendingTab> createState() => _SpendingTabState();
}

class _SpendingTabState extends State<SpendingTab> {
  final _input = TextEditingController();
  bool _needsAmount = false;

  /// The category the user tapped for the line being typed, if any.
  ExpenseCategory? _picked;

  SpendingViewModel get viewModel => widget.viewModel;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_input.text.trim().isEmpty) return;
    final draft = ExpenseDraft.parse(_input.text);
    setState(() => _needsAmount = draft == null);
    if (draft == null || !mayAdd(context)) return;
    final category = _picked ?? draft.category;
    _clearLine();
    // Typed while a day's bar is picked, it belongs to that day.
    await viewModel.add(
      amount: draft.amount,
      note: draft.note,
      category: category,
      day: viewModel.selectedDay,
    );
  }

  void _clearLine() {
    _input.clear();
    setState(() => _picked = null);
  }

  /// Takes the line being typed to the sheet, where how often it comes back
  /// and the day it starts are picked. Every month is what most do.
  Future<void> _repeat() async {
    if (!mayAdd(context)) return;
    final isAdded = await _addInSheet(
      line: _input.text,
      cycle: BillingCycle.month,
    );
    if (isAdded && mounted) _clearLine();
  }

  /// Says when what was just noted is paid next, if it comes back.
  void _tellNext(BillingCycle? cycle, DateTime firstDay) {
    if (cycle == null || !mounted) return;
    showNextPayment(
      context,
      Bill(id: 0, name: '', amount: 0, cycle: cycle, firstDay: firstDay),
      viewModel.today,
    );
  }

  /// Notes an expense starting from a photo of the bill.
  Future<void> _scan() async {
    if (!mayAdd(context)) return;
    await _addInSheet(scan: true);
  }

  /// Whether something was noted in the sheet.
  Future<bool> _addInSheet({
    String line = '',
    BillingCycle? cycle,
    bool scan = false,
  }) async {
    final result = await showExpenseSheet(
      context,
      today: viewModel.today,
      day: viewModel.selectedDay,
      scansFirst: scan,
      line: line,
      category: _picked,
      cycle: cycle,
    );
    if (result is! SaveExpense) return false;
    await viewModel.add(
      amount: result.amount,
      note: result.note,
      category: result.category,
      day: result.day,
      photoPath: result.photoPath,
      minutes: result.minutes,
      cycle: result.cycle,
    );
    _tellNext(result.cycle, result.day);
    return true;
  }

  Future<void> _edit(Expense expense) async {
    final result = await showExpenseSheet(
      context,
      initial: expense,
      today: viewModel.today,
      cycle: viewModel.billOf(expense)?.cycle,
    );
    switch (result) {
      case SaveExpense():
        await viewModel.update(
          expense
              .edited(
                amount: result.amount,
                note: result.note,
                category: result.category,
                day: result.day,
                minutes: result.minutes,
              )
              .withPhoto(result.photoPath),
          before: expense,
          cycle: result.cycle,
        );
      case DeleteExpense():
        await _delete(expense);
      case null:
    }
  }

  /// Asks first and leaves a way back, as in the calendar. One that comes
  /// back may go alone or with everything still to come.
  Future<void> _delete(Expense expense) async {
    final bill = viewModel.billOf(expense);
    if (bill != null) {
      final which = await askBillDelete(context);
      if (which == null) return;
      if (which == BillDelete.all) {
        await viewModel.delete(expense);
        if (!mounted) return;
        return stopBill(
          context,
          bills: viewModel.bills!,
          bill: bill,
          reload: viewModel.load,
          onUndo: () => viewModel.restore(expense),
        );
      }
    }
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    if (bill == null) {
      final name = expense.note.isEmpty
          ? expenseCategoryName(l10n, expense.category)
          : expense.note;
      if (!await confirmDelete(context, name) || !mounted) return;
    }
    final toast = AppToast.of(context);
    await viewModel.delete(expense);
    toast.show(
      l10n.expenseDeleted,
      icon: LucideIcons.trash,
      actionLabel: l10n.undo,
      onAction: () => viewModel.restore(expense),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        Expanded(
          child: ListenableBuilder(
            listenable: viewModel,
            builder: (context, _) {
              if (viewModel.isLoading) {
                return const Center(child: CircularProgressIndicator());
              }
              if (viewModel.hasError) {
                return CenteredMessage(
                  title: l10n.loadError,
                  action: TextButton(
                    onPressed: viewModel.load,
                    child: Text(l10n.retry),
                  ),
                );
              }
              return _list(context);
            },
          ),
        ),
        // What was understood is shown while typing: the amount with its
        // currency, and the category, which a tap changes.
        ListenableBuilder(
          listenable: _input,
          builder: (context, _) {
            final theme = Theme.of(context);
            final draft = ExpenseDraft.parse(_input.text);
            final category = _picked ?? draft?.category;
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (draft != null) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      AppSpacing.sm,
                      AppSpacing.lg,
                      AppSpacing.xs,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            formatMoney(
                              draft.amount,
                              l10n.localeName,
                              currencyOf(context),
                            ),
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        if (viewModel.bills != null)
                          TextButton.icon(
                            key: const ValueKey('expense-cycle'),
                            onPressed: _repeat,
                            icon: const Icon(LucideIcons.repeat),
                            label: Text(l10n.billRepeat),
                          ),
                      ],
                    ),
                  ),
                  SizedBox(
                    // A full touch target, and room for the chips to grow
                    // with large type.
                    height: math.max(
                      48.0,
                      MediaQuery.textScalerOf(context).scale(24) + 16,
                    ),
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                      ),
                      itemCount: ExpenseCategory.values.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(width: AppSpacing.sm),
                      itemBuilder: (context, index) {
                        final value = ExpenseCategory.values[index];
                        final (icon, color) = expenseCategoryLook(value);
                        return ChoiceChip(
                          avatar: Icon(icon, size: 18, color: color),
                          showCheckmark: false,
                          label: Text(expenseCategoryName(l10n, value)),
                          selected: value == category,
                          onSelected: (_) => setState(() => _picked = value),
                        );
                      },
                    ),
                  ),
                ],
                Padding(
                  // Its own key: the lines above come and go while typing,
                  // and without it the field would be built anew each time
                  // and lose the keyboard.
                  key: const ValueKey('spending-input'),
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.xs,
                    AppSpacing.sm,
                    AppSpacing.sm,
                    AppSpacing.md,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      IconButton(
                        tooltip: l10n.expenseScan,
                        icon: const Icon(LucideIcons.scan_text),
                        onPressed: _scan,
                      ),
                      Expanded(
                        child: TextField(
                          controller: _input,
                          maxLength: 120,
                          textCapitalization: TextCapitalization.sentences,
                          textInputAction: TextInputAction.done,
                          decoration: InputDecoration(
                            hintText: l10n.spendingHint,
                            counterText: '',
                            errorText: _needsAmount && draft == null
                                ? l10n.spendingNeedAmount
                                : null,
                          ),
                          onSubmitted: (_) => _submit(),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      IconButton.filled(
                        style: const ButtonStyle(
                          backgroundBuilder: paintedDisc,
                          foregroundColor: WidgetStatePropertyAll(Colors.white),
                        ),
                        tooltip: l10n.spendingAdd,
                        icon: const Icon(LucideIcons.arrow_up),
                        onPressed: _submit,
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _list(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final localizations = MaterialLocalizations.of(context);
    // Expenses come newest first, so each day's are already together.
    final days = <String, List<Expense>>{};
    for (final expense in viewModel.expenses) {
      days.putIfAbsent(dayKey(expense.day), () => []).add(expense);
    }
    // The day on top: the one whose bar was tapped, else today.
    final picked = viewModel.selectedDay;
    final shownDay =
        picked ?? (viewModel.isCurrentMonth ? viewModel.today : null);
    final shownKey = shownDay == null ? null : dayKey(shownDay);
    final ofDay = shownKey == null
        ? const <Expense>[]
        : days[shownKey] ?? const <Expense>[];

    List<Widget> section(DateTime day, List<Expense> expenses) => [
      Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.sm,
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.sm,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                dayKey(day) == dayKey(viewModel.today)
                    ? l10n.todaySectionTitle
                    : localizations.formatMediumDate(day),
                style: theme.textTheme.titleSmall,
              ),
            ),
            Text(
              formatMoney(
                totalOf(expenses),
                l10n.localeName,
                currencyOf(context),
              ),
              style: theme.textTheme.labelLarge?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
      if (expenses.isEmpty)
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.sm,
            0,
            AppSpacing.sm,
            AppSpacing.sm,
          ),
          child: Text(
            l10n.spendingDayEmpty,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ),
      for (final expense in expenses)
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: _ExpenseTile(
            key: ValueKey(expense.id),
            expense: expense,
            repeats: viewModel.billOf(expense) != null,
            onTap: () => _edit(expense),
            onDelete: () => _delete(expense),
          ),
        ),
    ];

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        if (widget.showsMonthCard) SpendingMonthCard(viewModel: viewModel),
        if (viewModel.byCategory.isNotEmpty)
          Padding(
            padding: EdgeInsets.only(
              top: widget.showsMonthCard ? AppSpacing.sm + AppSpacing.xs : 0,
            ),
            child: _CategoryStrip(viewModel: viewModel),
          ),
        if (viewModel.expenses.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
            child: CenteredMessage(
              title: l10n.spendingEmptyTitle,
              body: l10n.spendingEmptyBody,
            ),
          )
        else if (shownDay != null)
          ...section(shownDay, ofDay),
        for (final expenses in days.values)
          if (dayKey(expenses.first.day) != shownKey)
            ...section(expenses.first.day, expenses),
      ],
    );
  }
}

/// The month at a glance: its total, and a bar for every day so the
/// heavy days stand out. A tap on a bar shows that day's expenses.
class SpendingMonthCard extends StatelessWidget {
  const SpendingMonthCard({
    super.key,
    required this.viewModel,
    this.isOnBrand = false,
  });

  final SpendingViewModel viewModel;

  /// Whether it lies on the lead colour, as the front of the wallet does:
  /// then it has no card of its own and is drawn in white.
  final bool isOnBrand;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final localizations = MaterialLocalizations.of(context);
    final month = viewModel.month;
    // The day whose bar is lit: the one tapped, else today.
    final shownDay =
        viewModel.selectedDay ??
        (viewModel.isCurrentMonth ? viewModel.today : null);
    final ink = isOnBrand ? Colors.white : scheme.onSurface;
    final soft = isOnBrand
        ? Colors.white.withValues(alpha: 0.76)
        : scheme.onSurfaceVariant;
    final lastDay = DateUtils.getDaysInMonth(month.year, month.month);
    final byDay = viewModel.byDay;
    // Days still to come have no bar to tap.
    final reached = viewModel.isCurrentMonth ? viewModel.today.day : lastDay;
    final muted = theme.textTheme.labelSmall?.copyWith(
      color: soft,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    String money(double amount) =>
        formatMoney(amount, l10n.localeName, currencyOf(context));

    return Material(
      color: isOnBrand ? Colors.transparent : scheme.surfaceContainer,
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.md,
          AppSpacing.xs,
          AppSpacing.xs,
          AppSpacing.md,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    localizations.formatMonthYear(month),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(color: soft),
                  ),
                ),
                IconButton(
                  color: ink,
                  disabledColor: ink.withValues(alpha: 0.3),
                  tooltip: localizations.previousMonthTooltip,
                  icon: const Icon(LucideIcons.chevron_left),
                  onPressed: () => viewModel.shiftMonth(-1),
                ),
                IconButton(
                  color: ink,
                  disabledColor: ink.withValues(alpha: 0.3),
                  tooltip: localizations.nextMonthTooltip,
                  icon: const Icon(LucideIcons.chevron_right),
                  onPressed: viewModel.isCurrentMonth
                      ? null
                      : () => viewModel.shiftMonth(1),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        money(viewModel.total),
                        style: theme.textTheme.headlineMedium?.copyWith(
                          color: ink,
                          fontWeight: FontWeight.w800,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ),
                  // The lit bar in words: its day and what went that day.
                  if (shownDay case final day?)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(
                        start: AppSpacing.sm,
                        bottom: AppSpacing.xs,
                      ),
                      child: Text(
                        '${localizations.formatShortMonthDay(day)} · '
                        '${money(byDay[day.day] ?? 0)}',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: soft,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm + AppSpacing.xs),
            Padding(
              padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
              child: Column(
                children: [
                  SizedBox(
                    height: 56,
                    child: LayoutBuilder(
                      builder: (context, constraints) => GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        // A screen reader gets a node for each bar from
                        // the painter; one tap for the whole chart would
                        // pick the middle day.
                        excludeFromSemantics: true,
                        // The whole column of a day is its target, not
                        // only the bar.
                        onTapUp: (details) {
                          final day =
                              (details.localPosition.dx /
                                      constraints.maxWidth *
                                      lastDay)
                                  .floor() +
                              1;
                          if (day < 1 || day > reached) return;
                          viewModel.selectDay(
                            DateTime(month.year, month.month, day),
                          );
                        },
                        child: CustomPaint(
                          size: Size(constraints.maxWidth, 56),
                          painter: _DayBarsPainter(
                            days: lastDay,
                            byDay: byDay,
                            labels: {
                              for (final MapEntry(key: day, value: amount)
                                  in byDay.entries)
                                if (amount > 0 && day <= reached)
                                  day:
                                      '${localizations.formatShortMonthDay(DateTime(month.year, month.month, day))}, '
                                      '${money(amount)}',
                            },
                            textDirection: Directionality.of(context),
                            onPick: (day) => viewModel.selectDay(
                              DateTime(month.year, month.month, day),
                            ),
                            lit: shownDay?.day,
                            color: isOnBrand ? Colors.white : scheme.primary,
                            rest: isOnBrand
                                ? Colors.white.withValues(alpha: 0.24)
                                : scheme.outlineVariant,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('1', style: muted),
                      Text('${(lastDay / 2).round()}', style: muted),
                      Text('$lastDay', style: muted),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One thin bar for each day of the month, standing on a common line.
/// Every bar has the same colour, the lit one at full strength; a day
/// with nothing spent is a short stub so the month keeps its rhythm.
class _DayBarsPainter extends CustomPainter {
  const _DayBarsPainter({
    required this.days,
    required this.byDay,
    required this.labels,
    required this.textDirection,
    required this.onPick,
    required this.lit,
    required this.color,
    required this.rest,
  });

  final int days;
  final Map<int, double> byDay;

  /// What a screen reader says for each day that has a bar.
  final Map<int, String> labels;
  final TextDirection textDirection;
  final ValueChanged<int> onPick;
  final int? lit;
  final Color color;
  final Color rest;

  @override
  void paint(Canvas canvas, Size size) {
    var highest = 0.0;
    for (final amount in byDay.values) {
      if (amount > highest) highest = amount;
    }
    final slot = size.width / days;
    // Two pixels of the card show between neighbours.
    final width = (slot - 2).clamp(2.0, 14.0);
    for (var day = 1; day <= days; day++) {
      final amount = byDay[day] ?? 0;
      final height = highest == 0 || amount == 0
          ? 2.0
          : (amount / highest * size.height).clamp(4.0, size.height);
      final left = (day - 1) * slot + (slot - width) / 2;
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(left, size.height - height, width, height),
          topLeft: const Radius.circular(4),
          topRight: const Radius.circular(4),
        ),
        Paint()
          ..color = amount == 0
              ? rest
              : day == lit
              ? color
              : color.withValues(alpha: 0.38),
      );
    }
  }

  @override
  SemanticsBuilderCallback get semanticsBuilder => (size) {
    final slot = size.width / days;
    return [
      for (var day = 1; day <= days; day++)
        if (labels[day] case final label?)
          CustomPainterSemantics(
            rect: Rect.fromLTWH((day - 1) * slot, 0, slot, size.height),
            properties: SemanticsProperties(
              label: label,
              textDirection: textDirection,
              button: true,
              selected: day == lit,
              onTap: () => onPick(day),
            ),
          ),
    ];
  };

  // The labels and the taps are made anew with the card.
  @override
  bool shouldRebuildSemantics(_DayBarsPainter old) => true;

  @override
  bool shouldRepaint(_DayBarsPainter old) =>
      old.days != days ||
      old.byDay != byDay ||
      old.lit != lit ||
      old.color != color ||
      old.rest != rest;
}

/// Where the month's money went, as chips in one row to swipe through:
/// the biggest share first, each with its part of the month in percent.
class _CategoryStrip extends StatelessWidget {
  const _CategoryStrip({required this.viewModel});

  final SpendingViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final sums = viewModel.byCategory;
    final total = viewModel.total;
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: sums.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (context, index) {
          final (category, sum) = sums[index];
          final (icon, color) = expenseCategoryLook(category);
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm + 2),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(AppRadius.button),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 16, color: color),
                const SizedBox(width: AppSpacing.xs + 2),
                Text(
                  expenseCategoryName(l10n, category),
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: scheme.onSurface,
                  ),
                ),
                if (total > 0) ...[
                  const SizedBox(width: AppSpacing.xs + 2),
                  Text(
                    '${(sum / total * 100).round()}%',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: scheme.onSurface,
                      fontWeight: FontWeight.w800,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
                const SizedBox(width: AppSpacing.xs + 2),
                Text(
                  formatMoney(sum, l10n.localeName, currencyOf(context)),
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ExpenseTile extends StatelessWidget {
  const _ExpenseTile({
    super.key,
    required this.expense,
    required this.repeats,
    required this.onTap,
    required this.onDelete,
  });

  final Expense expense;

  /// Whether it is a payment of something that comes back.
  final bool repeats;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final category = expenseCategoryName(l10n, expense.category);
    final time = MaterialLocalizations.of(context).formatTimeOfDay(
      TimeOfDay(
        hour: expense.timeMinutes ~/ 60,
        minute: expense.timeMinutes % 60,
      ),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );
    return SteadyDismissible(
      key: ValueKey('dismiss-expense-${expense.id}'),
      direction: DismissDirection.endToStart,
      onSwiped: (_) => onDelete(),
      background: Container(
        alignment: AlignmentDirectional.centerEnd,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        decoration: BoxDecoration(
          color: scheme.error,
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
        child: Icon(
          LucideIcons.trash,
          color: scheme.onError,
          semanticLabel: l10n.delete,
        ),
      ),
      child: Material(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(AppRadius.card),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.sm + AppSpacing.xs),
            child: Row(
              children: [
                ExpenseCategoryBadge(category: expense.category),
                const SizedBox(width: AppSpacing.sm + AppSpacing.xs),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        expense.note.isEmpty ? category : expense.note,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyLarge,
                      ),
                      Text(
                        expense.note.isEmpty ? time : '$time · $category',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
                if (expense.photoPath case final photoPath?) ...[
                  const SizedBox(width: AppSpacing.sm),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.file(
                      File(photoPath),
                      width: 36,
                      height: 36,
                      fit: BoxFit.cover,
                      cacheWidth: 108,
                      errorBuilder: (_, _, _) => Icon(
                        LucideIcons.receipt_text,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
                const SizedBox(width: AppSpacing.sm),
                if (repeats) ...[
                  Icon(
                    LucideIcons.repeat,
                    size: 16,
                    color: scheme.onSurfaceVariant,
                    semanticLabel: l10n.billRepeat,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                ],
                Text(
                  formatMoney(
                    expense.amount,
                    l10n.localeName,
                    currencyOf(context),
                  ),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
