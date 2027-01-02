import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import '../../plan/plan_gate.dart';
import '../../../core/fx.dart';
import '../../../core/widgets/app_dialog.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/expense_category.dart';
import '../../../core/widgets/expense_sheet.dart';
import '../../../core/reminder_permission.dart';
import '../../home/views/item_sheet.dart';

import '../../../core/widgets/steady_dismissible.dart';
import '../../../../domain/models/bill.dart';
import '../../../../domain/models/event.dart';
import '../../../../domain/models/expense.dart';
import '../../../../domain/models/lunar.dart';
import '../../../../domain/models/task.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/bill_actions.dart';
import '../../../core/widgets/wide_layout.dart';
import '../../../core/widgets/event_text.dart';
import '../view_models/calendar_view_model.dart';
import 'event_sheet.dart';

/// The month with both calendars on every day, the days to remember, and
/// what the day picked was like: the journal the rest of the app writes.
class CalendarScreen extends StatelessWidget {
  const CalendarScreen({
    super.key,
    required this.viewModel,
    required this.showsLunar,
    required this.currency,
  });

  final CalendarViewModel viewModel;

  /// Whether every day carries its lunar date.
  final bool showsLunar;
  final Currency currency;

  /// Asks what to put on [day], then opens the sheet for it.
  Future<void> _add(BuildContext context, DateTime day) async {
    if (!mayAdd(context)) return;
    final what = await showAppSheet<_Addition>(
      context: context,
      builder: (_) => const _AddSheet(),
    );
    if (!context.mounted) return;
    switch (what) {
      case _Addition.todo:
        await _addTodo(context, day);
      case _Addition.expense:
        await _addExpense(context, day);
      case _Addition.event:
        await _edit(context, day: day);
      case null:
    }
  }

  Future<void> _addTodo(BuildContext context, DateTime day) async {
    final today = DateUtils.dateOnly(viewModel.today);
    final result = await showAppSheet<ItemSheetResult>(
      context: context,
      // Nothing can be left to do on a day that is over.
      builder: (_) => ItemSheet(day: day.isBefore(today) ? today : day),
    );
    if (result is! SaveItem) return;
    await viewModel.addTask(
      result.title,
      result.kind,
      reminderMinutes: result.reminderMinutes,
      icon: result.icon,
      schedule: result.schedule,
      dueDate: result.dueDate,
    );
    // The day it landed on, where it can be seen.
    await viewModel.show(result.dueDate ?? today);
    if (result.reminderMinutes != null && context.mounted) {
      await warnIfSilent(context);
    }
  }

  Future<void> _addExpense(BuildContext context, DateTime day) async {
    final today = DateUtils.dateOnly(viewModel.today);
    final result = await showExpenseSheet(
      context,
      today: today,
      // Nothing is spent yet on a day still to come.
      day: day.isAfter(today) ? today : day,
    );
    if (result is! SaveExpense) return;
    await viewModel.addExpense(
      amount: result.amount,
      note: result.note,
      category: result.category,
      day: result.day,
      photoPath: result.photoPath,
      minutes: result.minutes,
      cycle: result.cycle,
    );
    await viewModel.show(result.day);
    if (result.cycle case final cycle? when context.mounted) {
      showNextPayment(
        context,
        Bill(
          id: 0,
          name: result.note,
          amount: result.amount,
          cycle: cycle,
          firstDay: result.day,
        ),
        viewModel.today,
      );
    }
  }

  /// Opens the sheet for [event], or for a new one on [day].
  Future<void> _edit(
    BuildContext context, {
    LifeEvent? event,
    DateTime? day,
  }) async {
    final result = await showEventSheet(
      context,
      initial: event,
      day: day ?? viewModel.selected,
      today: viewModel.today,
    );
    if (!context.mounted) return;
    switch (result) {
      case SaveEvent(event: final saved):
        await viewModel.save(saved);
      case DeleteEvent():
        if (event != null) await _delete(context, event);
      case null:
    }
  }

  /// Deletes [event] once the user is sure, and offers to bring it back.
  Future<void> _delete(BuildContext context, LifeEvent event) async {
    if (!await confirmDelete(context, event.title) || !context.mounted) return;
    final l10n = AppLocalizations.of(context);
    final toast = AppToast.of(context);
    await viewModel.delete(event);
    toast.show(
      l10n.eventDeleted(event.title),
      icon: LucideIcons.trash,
      actionLabel: l10n.undo,
      onAction: () => viewModel.save(event.withId(0)),
    );
  }

  /// Ticks [item] off. A paid bill goes to what was spent, so say so.
  Future<void> _finish(BuildContext context, TodayItem item) async {
    final l10n = AppLocalizations.of(context);
    final toast = AppToast.of(context);
    Fx.done();
    final billId = item.task.billId;
    final isPayment =
        billId != null && await viewModel.bills?.find(billId) != null;
    await viewModel.finish(item);
    if (isPayment) {
      toast.show(
        l10n.quickAddedSpending,
        tone: ToastTone.good,
        icon: LucideIcons.banknote,
      );
    }
  }

  /// Takes a tick back; a bill paid by it is not spent any more.
  void _unfinish(DoneItem done) {
    Fx.toggle();
    viewModel.unfinish(done);
  }

  /// Opens the bill behind [task], if it still comes back.
  Future<void> _openTask(BuildContext context, Task task) async {
    final billId = task.billId;
    final bill = billId == null ? null : await viewModel.bills?.find(billId);
    if (bill == null || !context.mounted) return;
    await _openBill(context, bill, task: task);
  }

  Future<void> _openBill(BuildContext context, Bill bill, {Task? task}) {
    final l10n = AppLocalizations.of(context);
    final toast = AppToast.of(context);
    return openBill(
      context,
      bills: viewModel.bills!,
      bill: bill,
      due: task?.dueDate ?? viewModel.selected,
      today: viewModel.today,
      reload: viewModel.load,
      task: task,
      deleteTask: task == null
          ? null
          : () async {
              await viewModel.deleteTask(task);
              toast.show(
                l10n.itemDeleted,
                icon: LucideIcons.trash,
                actionLabel: l10n.undo,
                onAction: () => viewModel.restoreTask(task),
              );
            },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        titleSpacing: WideLayout.isTwoPane(context)
            ? null
            : WideLayout.titleSpacing(context),
        title: Text(l10n.calendarTitle),
        actions: [
          // The way back from any month.
          ListenableBuilder(
            listenable: viewModel,
            builder: (context, _) =>
                DateUtils.isSameDay(viewModel.selected, viewModel.today)
                ? const SizedBox.shrink()
                : TextButton.icon(
                    icon: const Icon(LucideIcons.calendar_days, size: 20),
                    label: Text(l10n.eventToday),
                    onPressed: viewModel.goToToday,
                  ),
          ),
          const SizedBox(width: AppSpacing.sm),
        ],
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: viewModel,
          builder: (context, _) {
            final month = _Month(
              viewModel: viewModel,
              showsLunar: showsLunar,
              onAdd: (day) => _add(context, day),
            );
            final day = [
              _Day(
                viewModel: viewModel,
                currency: currency,
                onEdit: (event) => _edit(context, event: event),
                onDelete: (event) => _delete(context, event),
                onAdd: () => _add(context, viewModel.selected),
                onFinish: (item) => _finish(context, item),
                onUnfinish: _unfinish,
                onOpenTask: (task) => _openTask(context, task),
                onOpenBill: (bill) => _openBill(context, bill),
              ),
              if (viewModel.upcoming.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.lg),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                  ),
                  child: Text(
                    l10n.calendarUpcoming,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                for (final upcoming in viewModel.upcoming)
                  SteadyDismissible(
                    key: ValueKey('upcoming-${upcoming.event.id}'),
                    direction: DismissDirection.endToStart,
                    background: const _DeleteBackground(),
                    onSwiped: (_) => _delete(context, upcoming.event),
                    child: _UpcomingTile(
                      upcoming: upcoming,
                      onTap: () => _edit(context, event: upcoming.event),
                    ),
                  ),
              ],
            ];
            const padding = EdgeInsets.fromLTRB(
              AppSpacing.md,
              0,
              AppSpacing.md,
              AppSpacing.lg,
            );
            // The month stays in sight while the day beside it scrolls.
            if (WideLayout.isTwoPane(context)) {
              return TwoPane(
                start: SingleChildScrollView(padding: padding, child: month),
                end: ListView(padding: padding, children: day),
              );
            }
            return ListView(
              padding: WideLayout.page(context, padding),
              children: [
                month,
                const SizedBox(height: AppSpacing.sm),
                ...day,
              ],
            );
          },
        ),
      ),
    );
  }
}

/// What can be put on a day.
enum _Addition { todo, expense, event }

/// Three choices, the likeliest first; pops with the one tapped.
class _AddSheet extends StatelessWidget {
  const _AddSheet();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (what, icon, color, label) in [
          (
            _Addition.todo,
            LucideIcons.circle_check_big,
            AppColors.green,
            l10n.kindTodo,
          ),
          (
            _Addition.expense,
            LucideIcons.banknote,
            AppColors.amber,
            l10n.spendingTitle,
          ),
          (
            _Addition.event,
            LucideIcons.calendar_heart,
            AppColors.violet,
            l10n.calendarAddEvent,
          ),
        ])
          ListTile(
            key: ValueKey('add-${what.name}'),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
            ),
            leading: Icon(icon, color: color),
            title: Text(label),
            onTap: () => Navigator.of(context).pop(what),
          ),
        const SizedBox(height: AppSpacing.sm),
      ],
    );
  }
}

/// The month on show: its name with the arrows, and a cell for every day.
class _Month extends StatelessWidget {
  const _Month({
    required this.viewModel,
    required this.showsLunar,
    required this.onAdd,
  });

  final CalendarViewModel viewModel;
  final bool showsLunar;

  /// Adds something on the day that was held.
  final ValueChanged<DateTime> onAdd;

  @override
  Widget build(BuildContext context) {
    final material = MaterialLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final month = viewModel.month;
    final today = DateUtils.dateOnly(viewModel.today);
    final lastDay = DateUtils.getDaysInMonth(month.year, month.month);
    // Empty cells before the first, so it stands under its weekday.
    final lead = (month.weekday % 7 - material.firstDayOfWeekIndex + 7) % 7;
    final rows = ((lead + lastDay) / 7).ceil();

    return GestureDetector(
      // A swipe turns the page, as on a wall calendar.
      onHorizontalDragEnd: (details) {
        final speed = details.primaryVelocity ?? 0;
        if (speed.abs() > 250) viewModel.shiftMonth(speed < 0 ? 1 : -1);
      },
      child: Material(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(AppRadius.card),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Column(
            children: [
              Row(
                children: [
                  IconButton(
                    tooltip: material.previousMonthTooltip,
                    icon: const Icon(LucideIcons.chevron_left),
                    onPressed: () => viewModel.shiftMonth(-1),
                  ),
                  Expanded(
                    child: Text(
                      material.formatMonthYear(month),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: material.nextMonthTooltip,
                    icon: const Icon(LucideIcons.chevron_right),
                    onPressed: () => viewModel.shiftMonth(1),
                  ),
                ],
              ),
              Row(
                children: [
                  for (var column = 0; column < 7; column++)
                    Expanded(
                      child: Center(
                        child: Text(
                          material.narrowWeekdays[(column +
                                  material.firstDayOfWeekIndex) %
                              7],
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              for (var row = 0; row < rows; row++)
                Row(
                  children: [
                    for (var column = 0; column < 7; column++)
                      Expanded(
                        child: switch (row * 7 + column - lead + 1) {
                          final day when day >= 1 && day <= lastDay => _DayCell(
                            date: DateTime(month.year, month.month, day),
                            isToday:
                                DateTime(month.year, month.month, day) == today,
                            isSelected:
                                DateTime(month.year, month.month, day) ==
                                viewModel.selected,
                            hasEvent:
                                viewModel.eventDays.contains(day) ||
                                viewModel.todoDays.contains(day),
                            dotColor: _dotColor(
                              DateTime(month.year, month.month, day),
                              today,
                            ),
                            showsLunar: showsLunar,
                            onTap: () => viewModel.select(
                              DateTime(month.year, month.month, day),
                            ),
                            onHold: () async {
                              final held = DateTime(
                                month.year,
                                month.month,
                                day,
                              );
                              Fx.pop();
                              await viewModel.select(held);
                              onAdd(held);
                            },
                          ),
                          _ => const SizedBox(height: _DayCell.height),
                        },
                      ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One day: its number, its lunar day under it, and a dot when there is
/// something to remember.
class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.date,
    required this.isToday,
    required this.isSelected,
    required this.hasEvent,
    required this.dotColor,
    required this.showsLunar,
    required this.onTap,
    required this.onHold,
  });

  static const height = 52.0;

  final DateTime date;
  final bool isToday;
  final bool isSelected;
  final bool hasEvent;

  /// The colour of the dot: how near the day is.
  final Color dotColor;
  final bool showsLunar;
  final VoidCallback onTap;
  final VoidCallback onHold;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final lunar = showsLunar ? lunarDate(date) : null;
    final onColor = isSelected ? scheme.onPrimary : scheme.onSurface;
    // The first of a lunar month names the month, as printed calendars do.
    final startsMonth = lunar?.day == 1;
    return Padding(
      padding: const EdgeInsets.all(2),
      child: Semantics(
        selected: isSelected,
        child: Material(
          color: isSelected ? scheme.primary : Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: isToday && !isSelected
                ? BorderSide(color: scheme.primary, width: 1.5)
                : BorderSide.none,
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            onLongPress: onHold,
            // Only a least height, so large type makes the cell taller
            // instead of being cut off.
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: height - 4),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '${date.day}',
                    maxLines: 1,
                    softWrap: false,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: onColor,
                      fontWeight: FontWeight.w700,
                      height: 1.1,
                    ),
                  ),
                  if (lunar != null)
                    // Shrinks rather than wraps in a narrow column.
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        startsMonth ? '1/${lunar.month}' : '${lunar.day}',
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontSize: 11,
                          height: 1.2,
                          fontWeight: startsMonth ? FontWeight.w700 : null,
                          color: isSelected
                              ? onColor.withValues(alpha: 0.85)
                              : startsMonth
                              ? scheme.tertiary
                              : scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  const SizedBox(height: 2),
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: !hasEvent
                          ? Colors.transparent
                          : isSelected
                          ? onColor
                          : dotColor,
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
}

/// The dot of a day with something on it: grey once it has passed, then
/// the colour of how near it is.
Color _dotColor(DateTime day, DateTime today) {
  final daysLeft = daysBetween(today, day);
  if (daysLeft < 0) return const Color(0xFF9CA3AF);
  return eventUrgencyColor(daysLeft) ?? AppColors.sky;
}

/// The day picked: both of its dates, what is to remember on it, and what
/// the app saw of it.
class _Day extends StatelessWidget {
  const _Day({
    required this.viewModel,
    required this.currency,
    required this.onEdit,
    required this.onDelete,
    required this.onAdd,
    required this.onFinish,
    required this.onUnfinish,
    required this.onOpenTask,
    required this.onOpenBill,
  });

  final CalendarViewModel viewModel;
  final Currency currency;
  final ValueChanged<LifeEvent> onEdit;
  final ValueChanged<LifeEvent> onDelete;

  /// Adds something on this day.
  final VoidCallback onAdd;
  final ValueChanged<TodayItem> onFinish;
  final ValueChanged<DoneItem> onUnfinish;

  /// Opens a to-do that pays a bill.
  final ValueChanged<Task> onOpenTask;
  final ValueChanged<Bill> onOpenBill;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final material = MaterialLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final day = viewModel.selected;
    final lunar = lunarDate(day);
    final journal = viewModel.journal;
    final events = viewModel.selectedEvents;
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: scheme.onSurfaceVariant,
    );

    return Material(
      color: scheme.surfaceContainer,
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    material.formatFullDate(day),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton.filledTonal(
                  tooltip: l10n.calendarAddToDay,
                  icon: const Icon(LucideIcons.plus),
                  onPressed: onAdd,
                ),
              ],
            ),
            Text(
              [
                l10n.lunarDate(
                  lunar.day,
                  lunar.isLeapMonth
                      ? l10n.lunarLeapMonth(lunar.month)
                      : '${lunar.month}',
                ),
                // The name of the year is a Vietnamese one.
                if (l10n.localeName.startsWith('vi'))
                  'năm ${lunarYearName(lunar.year)}',
              ].join(' · '),
              style: muted,
            ),
            for (final event in events) ...[
              const SizedBox(height: AppSpacing.sm),
              _EventChip(
                event: event,
                daysLeft: daysBetween(viewModel.today, day),
                onTap: () => onEdit(event),
                onDelete: () => onDelete(event),
              ),
            ],
            for (final (:item, :doneOn) in journal.lines)
              _TodoLine(
                key: ValueKey('calendar-todo-${item.task.id}'),
                item: item,
                isLate:
                    daysBetween(viewModel.today, day) == 0 &&
                    item.isLateAt(viewModel.today),
                onTick: () => doneOn == null
                    ? onFinish(item)
                    : onUnfinish((item: item, day: doneOn)),
                onOpen: item.task.billId == null || doneOn != null
                    ? null
                    : () => onOpenTask(item.task),
              ),
            for (final bill in journal.bills)
              _LineTap(
                key: ValueKey('calendar-bill-${bill.id}'),
                onTap: () => onOpenBill(bill),
                leading: Icon(
                  LucideIcons.calendar_sync,
                  size: 22,
                  color: scheme.onSurfaceVariant,
                ),
                title:
                    '${billName(l10n, bill)} · '
                    '${formatMoney(bill.amount, l10n.localeName, currency)}',
              ),
            const SizedBox(height: AppSpacing.sm),
            if (journal.isEmpty)
              Text(l10n.calendarNoJournal, style: muted)
            else ...[
              if (journal.focusMinutes > 0)
                _JournalLine(
                  icon: LucideIcons.leaf,
                  color: AppColors.violet,
                  title: l10n.calendarFocus(journal.focusMinutes),
                ),
              if (journal.expenses.isNotEmpty) ...[
                _JournalLine(
                  icon: LucideIcons.banknote,
                  color: AppColors.amber,
                  title: l10n.calendarSpent(
                    formatMoney(journal.spent, l10n.localeName, currency),
                  ),
                ),
                for (final expense in journal.expenses)
                  _ExpenseLine(
                    key: ValueKey('calendar-expense-${expense.id}'),
                    expense: expense,
                    currency: currency,
                  ),
              ],
              for (final note in journal.notes)
                _JournalLine(
                  icon: LucideIcons.sticky_note,
                  color: AppColors.sky,
                  title: note,
                ),
            ],
          ],
        ),
      ),
    );
  }
}

/// A day to remember, on the day it falls on.
class _EventChip extends StatelessWidget {
  const _EventChip({
    required this.event,
    required this.daysLeft,
    required this.onTap,
    required this.onDelete,
  });

  /// Days from today to the day shown; below zero once it has passed.
  final int daysLeft;
  final LifeEvent event;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final amber = daysLeft < 0
        ? theme.colorScheme.onSurfaceVariant
        : eventUrgencyColor(daysLeft) ?? AppColors.sky;
    return Material(
      color: amber.withValues(alpha: 0.16),
      borderRadius: BorderRadius.circular(AppRadius.tile),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsetsDirectional.only(
            start: AppSpacing.sm + AppSpacing.xs,
          ),
          child: Row(
            children: [
              Icon(
                event.isLunar ? LucideIcons.moon : LucideIcons.calendar_check,
                size: 20,
                color: amber,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  event.title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                [
                  eventDateText(l10n, event),
                  if (event.minutes case final minutes?)
                    MaterialLocalizations.of(context).formatTimeOfDay(
                      TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60),
                    ),
                ].join(' · '),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              IconButton(
                tooltip: MaterialLocalizations.of(context).deleteButtonTooltip,
                icon: const Icon(LucideIcons.x, size: 20),
                onPressed: onDelete,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// What shows behind a row while it is swiped away.
class _DeleteBackground extends StatelessWidget {
  const _DeleteBackground();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: scheme.errorContainer,
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        child: Align(
          alignment: AlignmentDirectional.centerEnd,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Icon(LucideIcons.trash, color: scheme.onErrorContainer),
          ),
        ),
      ),
    );
  }
}

/// Something to do, with the ring that ticks it off or takes that back.
class _TodoLine extends StatelessWidget {
  const _TodoLine({
    super.key,
    required this.item,
    required this.isLate,
    required this.onTick,
    required this.onOpen,
  });

  final TodayItem item;

  /// Whether its time today has passed and it is not done.
  final bool isLate;
  final VoidCallback onTick;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    final minutes = item.task.reminderMinutes;
    return _LineTap(
      onTap: onOpen,
      isDone: item.isDone,
      isLate: isLate,
      leading: IconButton(
        tooltip: item.isDone ? l10n.undo : l10n.todayDone,
        icon: item.isDone
            ? const Icon(LucideIcons.circle_check, color: AppColors.green)
            : Icon(LucideIcons.circle, color: scheme.onSurfaceVariant),
        onPressed: onTick,
      ),
      title: item.task.title,
      trailing: minutes == null
          ? null
          : TimeOfDay(
              hour: minutes ~/ 60,
              minute: minutes % 60,
            ).format(context),
    );
  }
}

/// A line of the day that may open something.
class _LineTap extends StatelessWidget {
  const _LineTap({
    super.key,
    required this.leading,
    required this.title,
    this.trailing,
    this.onTap,
    this.isDone = false,
    this.isLate = false,
  });

  final Widget leading;
  final String title;
  final String? trailing;
  final VoidCallback? onTap;
  final bool isDone;

  /// Shows [trailing], its time, as passed.
  final bool isLate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.small),
      child: Row(
        children: [
          SizedBox.square(
            dimension: kMinInteractiveDimension,
            child: Center(child: leading),
          ),
          Expanded(
            child: Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: isDone
                  ? theme.textTheme.bodyLarge?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      decoration: TextDecoration.lineThrough,
                    )
                  : theme.textTheme.bodyLarge,
            ),
          ),
          if (trailing case final trailing?) ...[
            const SizedBox(width: AppSpacing.sm),
            Text(
              isLate
                  ? '$trailing · ${AppLocalizations.of(context).itemLate}'
                  : trailing,
              style: theme.textTheme.bodySmall?.copyWith(
                color: isLate
                    ? theme.colorScheme.error
                    : theme.colorScheme.onSurfaceVariant,
                fontWeight: isLate ? FontWeight.w700 : null,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// One thing the app saw of a day.
class _JournalLine extends StatelessWidget {
  const _JournalLine({
    required this.icon,
    required this.color,
    required this.title,
  });

  final IconData icon;
  final Color color;
  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              title,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// One thing that was spent: what it was, and how much.
class _ExpenseLine extends StatelessWidget {
  const _ExpenseLine({
    super.key,
    required this.expense,
    required this.currency,
  });

  final Expense expense;
  final Currency currency;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final style = Theme.of(context).textTheme.bodyMedium;
    final (icon, color) = expenseCategoryLook(expense.category);
    return Padding(
      // Under the words of the day's total.
      padding: const EdgeInsetsDirectional.only(
        start: 20 + AppSpacing.sm,
        top: AppSpacing.xs,
        bottom: AppSpacing.xs,
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              expense.note.isEmpty
                  ? expenseCategoryName(l10n, expense.category)
                  : expense.note,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: style,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(
            formatMoney(expense.amount, l10n.localeName, currency),
            style: style?.copyWith(
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

/// Something that comes next, with how far away it is.
class _UpcomingTile extends StatelessWidget {
  const _UpcomingTile({required this.upcoming, required this.onTap});

  final UpcomingEvent upcoming;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final urgency = eventUrgencyColor(upcoming.daysLeft);
    final color = urgency ?? scheme.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Material(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm + 2,
            ),
            child: Row(
              children: [
                Icon(
                  upcoming.event.isLunar
                      ? LucideIcons.moon
                      : LucideIcons.calendar_check,
                  size: 20,
                  color: color,
                ),
                const SizedBox(width: AppSpacing.sm + AppSpacing.xs),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        upcoming.event.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        [
                          MaterialLocalizations.of(
                            context,
                          ).formatMediumDate(upcoming.on),
                          if (upcoming.event.isLunar)
                            eventDateText(l10n, upcoming.event),
                        ].join(' · '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                // The nearer the day, the louder the label.
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: urgency == null
                        ? scheme.surfaceContainerHighest
                        : urgency.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(AppRadius.small),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xs,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (upcoming.daysLeft <= 3) ...[
                          Icon(
                            LucideIcons.triangle_exclamation_point,
                            size: 14,
                            color: urgency,
                          ),
                          const SizedBox(width: 4),
                        ],
                        Text(
                          eventWhenText(l10n, upcoming.daysLeft),
                          style: theme.textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: urgency,
                          ),
                        ),
                      ],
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
}
