import 'package:flutter/foundation.dart';

import '../../../../data/repositories/bill_repository.dart';
import '../../../../data/repositories/expense_repository.dart';
import '../../../../domain/models/bill.dart';
import '../../../../domain/models/expense.dart';

/// One month of spending.
class SpendingViewModel extends ChangeNotifier {
  SpendingViewModel({
    required ExpenseRepository expenseRepository,
    BillRepository? billRepository,
    DateTime Function() clock = DateTime.now,
  }) : _expenseRepository = expenseRepository,
       bills = billRepository,
       _clock = clock {
    final now = clock();
    _month = DateTime(now.year, now.month);
  }

  final ExpenseRepository _expenseRepository;
  final DateTime Function() _clock;

  /// The expenses that come back; null where none can.
  final BillRepository? bills;
  Map<int, Bill> _bills = const {};

  /// The bill [expense] is a payment of, while it still comes back.
  Bill? billOf(Expense expense) => _bills[expense.billId];

  late DateTime _month;
  List<Expense> _expenses = const [];
  bool _isLoading = true;
  bool _hasError = false;

  /// The first day of the month on show.
  DateTime get month => _month;
  DateTime get today => _clock();

  /// Newest first.
  List<Expense> get expenses => _expenses;
  bool get isLoading => _isLoading;
  bool get hasError => _hasError;

  double get total => totalOf(_expenses);

  /// Whether the month on show is the current one, after which there is
  /// nothing to see.
  bool get isCurrentMonth {
    final now = _clock();
    return _month.year == now.year && _month.month == now.month;
  }

  /// What went to each category this month, biggest first.
  List<(ExpenseCategory, double)> get byCategory {
    final sums = <ExpenseCategory, double>{};
    for (final expense in _expenses) {
      sums.update(
        expense.category,
        (sum) => sum + expense.amount,
        ifAbsent: () => expense.amount,
      );
    }
    return [for (final entry in sums.entries) (entry.key, entry.value)]
      ..sort((a, b) => b.$2.compareTo(a.$2));
  }

  Future<void> load() => _run(() async {});

  /// Shows the month [months] after the current one; negative goes back.
  Future<void> shiftMonth(int months) {
    _month = DateTime(_month.year, _month.month + months);
    _selectedDay = null;
    return _run(() async {});
  }

  Future<void> add({
    required double amount,
    required String note,
    required ExpenseCategory category,
    DateTime? day,
    String? photoPath,
    int? minutes,
    BillingCycle? cycle,
  }) {
    final now = _clock();
    final spentOn = day ?? DateTime(now.year, now.month, now.day);
    final bills = this.bills;
    if (cycle != null && bills != null) {
      return _run(
        () => bills.add(
          Bill(
            id: 0,
            name: note,
            amount: amount,
            category: category,
            cycle: cycle,
            firstDay: spentOn,
            minutes: minutes,
          ),
          photoPath: photoPath,
        ),
      );
    }
    // Noted while another month is on show, it would vanish from sight:
    // the month it landed in is shown instead.
    if (spentOn.year != _month.year || spentOn.month != _month.month) {
      _month = DateTime(spentOn.year, spentOn.month);
      _selectedDay = null;
    }
    return _run(
      () => _expenseRepository.add(
        amount: amount,
        note: note,
        category: category,
        day: spentOn,
        photoPath: photoPath,
        minutes: minutes,
      ),
    );
  }

  /// The day picked in the calendar, whose expenses are listed on top.
  DateTime? _selectedDay;
  DateTime? get selectedDay => _selectedDay;

  /// Picks [day]; picking it again, or null, goes back to today.
  void selectDay(DateTime? day) {
    _selectedDay = day == null || _isSameDay(day, _selectedDay) ? null : day;
    notifyListeners();
  }

  static bool _isSameDay(DateTime a, DateTime? b) =>
      b != null && a.year == b.year && a.month == b.month && a.day == b.day;

  /// What was spent on each day of the month, by day of the month.
  Map<int, double> get byDay {
    final sums = <int, double>{};
    for (final expense in _expenses) {
      sums.update(
        expense.day.day,
        (sum) => sum + expense.amount,
        ifAbsent: () => expense.amount,
      );
    }
    return sums;
  }

  /// Saves [expense], which was [before], and the bill behind it.
  Future<void> update(
    Expense expense, {
    required Expense before,
    BillingCycle? cycle,
  }) => _run(() async {
    await _expenseRepository.update(expense);
    await bills?.follow(before, expense, cycle);
  });

  Future<void> delete(Expense expense) =>
      _run(() => _expenseRepository.delete(expense.id));

  /// Brings back an expense that was just deleted. The photo of its bill
  /// went with it and does not come back.
  Future<void> restore(Expense expense) => _run(
    () => _expenseRepository.add(
      amount: expense.amount,
      note: expense.note,
      category: expense.category,
      day: expense.day,
      minutes: expense.minutes,
      billId: expense.billId,
      taskId: expense.taskId,
    ),
  );

  Future<void> _run(Future<void> Function() change) async {
    try {
      await change();
      _expenses = List.unmodifiable(
        await _expenseRepository.between(
          _month,
          DateTime(_month.year, _month.month + 1, 0),
        ),
      );
      _bills = {
        for (final bill in await bills?.all() ?? const <Bill>[]) bill.id: bill,
      };
      _hasError = false;
    } on Exception catch (error, stackTrace) {
      debugPrint('SpendingViewModel failed: $error\n$stackTrace');
      _hasError = true;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
