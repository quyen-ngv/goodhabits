import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../data/repositories/bill_repository.dart';
import '../../../domain/models/bill.dart';
import '../../../domain/models/expense.dart';
import '../../../domain/models/task.dart';
import '../../../l10n/app_localizations.dart';
import '../fx.dart';
import '../theme/app_theme.dart';
import 'app_toast.dart';
import 'expense_category.dart';
import 'expense_sheet.dart';

/// How often an expense comes back, changed by tapping: once, every week,
/// every month, every year. It opens nothing, so the keyboard stays.
class CycleButton extends StatelessWidget {
  const CycleButton({super.key, required this.cycle, required this.onChanged});

  final BillingCycle? cycle;
  final ValueChanged<BillingCycle?> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return TextButton.icon(
      key: const ValueKey('expense-cycle'),
      onPressed: () {
        Fx.toggle();
        onChanged(switch (cycle) {
          null => BillingCycle.month,
          BillingCycle.month => BillingCycle.week,
          BillingCycle.week => BillingCycle.year,
          BillingCycle.year => null,
        });
      },
      style: cycle == null
          ? null
          : TextButton.styleFrom(
              backgroundColor: scheme.primaryContainer,
              foregroundColor: scheme.onPrimaryContainer,
            ),
      icon: const Icon(Icons.repeat_rounded),
      label: Text(switch (cycle) {
        null => l10n.billRepeat,
        BillingCycle.week => l10n.billWeekly,
        BillingCycle.month => l10n.billMonthly,
        BillingCycle.year => l10n.billYearly,
      }),
    );
  }
}

String billName(AppLocalizations l10n, Bill bill) =>
    bill.name.isEmpty ? expenseCategoryName(l10n, bill.category) : bill.name;

/// Says on which day a bill that was just saved is paid next.
void showNextPayment(BuildContext context, Bill bill, DateTime today) {
  final l10n = AppLocalizations.of(context);
  AppToast.of(context).show(
    l10n.chatActionEvent(
      DateFormat.MMMEd(l10n.localeName).format(bill.nextAfter(today)),
    ),
    tone: ToastTone.good,
    icon: Icons.event_repeat_rounded,
  );
}

/// What of a repeating expense goes: the one payment, or the rest as well.
enum BillDelete { one, all }

Future<BillDelete?> askBillDelete(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  final error = Theme.of(context).colorScheme.error;
  return showModalBottomSheet<BillDelete>(
    context: context,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.delete_outline_rounded),
            title: Text(l10n.billDeleteOne),
            onTap: () => Navigator.of(context).pop(BillDelete.one),
          ),
          ListTile(
            leading: Icon(Icons.event_busy_rounded, color: error),
            title: Text(l10n.billStop, style: TextStyle(color: error)),
            subtitle: Text(l10n.billStopHint),
            onTap: () => Navigator.of(context).pop(BillDelete.all),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
      ),
    ),
  );
}

/// Ends [bill] and everything still to come of it, with a way back.
/// [onUndo] brings back what the caller removed along with it.
Future<void> stopBill(
  BuildContext context, {
  required BillRepository bills,
  required Bill bill,
  required Future<void> Function() reload,
  Future<void> Function()? onUndo,
}) async {
  final l10n = AppLocalizations.of(context);
  final toast = AppToast.of(context);
  await bills.stop(bill.id);
  await reload();
  toast.show(
    l10n.billStopped(billName(l10n, bill)),
    icon: Icons.event_busy_rounded,
    actionLabel: l10n.undo,
    onAction: () async {
      await bills.resume(bill.id);
      await onUndo?.call();
      await reload();
    },
  );
}

/// Opens [bill] to change or stop it, from its to-do [task] or from the
/// day [due] a later payment falls on. [deleteTask] removes only [task].
Future<void> openBill(
  BuildContext context, {
  required BillRepository bills,
  required Bill bill,
  required DateTime due,
  required DateTime today,
  required Future<void> Function() reload,
  Task? task,
  Future<void> Function()? deleteTask,
}) async {
  final result = await showExpenseSheet(
    context,
    initial: Expense(
      id: 0,
      amount: bill.amount,
      note: bill.name,
      category: bill.category,
      day: due,
      createdAt: due,
      minutes: bill.minutes ?? BillRepository.defaultMinutes,
    ),
    today: today,
    cycle: bill.cycle,
    isAhead: true,
  );
  if (!context.mounted) return;
  Future<void> stop() =>
      stopBill(context, bills: bills, bill: bill, reload: reload);
  switch (result) {
    case SaveExpense(cycle: null):
      await stop();
    case SaveExpense(cycle: final cycle?):
      await bills.update(
        bill.edited(
          name: result.note,
          amount: result.amount,
          category: result.category,
          cycle: cycle,
          firstDay: DateUtils.isSameDay(result.day, due) ? null : result.day,
          minutes: result.minutes,
        ),
        movedTaskId: task?.id,
      );
      await reload();
    case DeleteExpense():
      if (deleteTask == null) return stop();
      final which = await askBillDelete(context);
      if (which == BillDelete.one) await deleteTask();
      if (which == BillDelete.all && context.mounted) await stop();
    case null:
  }
}
