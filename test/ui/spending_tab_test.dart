import 'package:companion/domain/models/expense.dart';
import 'package:companion/l10n/app_localizations.dart';
import 'package:companion/ui/core/widgets/expense_sheet.dart';
import 'package:companion/ui/features/notes/view_models/spending_view_model.dart';
import 'package:companion/ui/features/notes/views/spending_tab.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes/fake_services.dart';

void main() {
  testWidgets('the plus beside today opens the sheet, and what is noted '
      'there is listed', (tester) async {
    final expenses = InMemoryExpenseRepository();
    final viewModel = SpendingViewModel(
      expenseRepository: expenses,
      clock: () => DateTime(2026, 3, 10, 9),
    );
    await viewModel.load();
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: SpendingTab(viewModel: viewModel)),
      ),
    );
    await tester.pump();

    // Nothing to type in on the page itself, and a way in on an empty month.
    expect(find.byType(TextField), findsNothing);
    await tester.tap(find.byKey(const ValueKey('spending-add')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'cà phê 300k');
    await tester.pump();
    await tester.ensureVisible(find.byType(FilledButton));
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();

    final saved = viewModel.expenses.single;
    expect(saved.amount, 300000);
    expect(saved.note, 'cà phê');
    expect(saved.category, ExpenseCategory.food);
    expect(find.text('cà phê'), findsOneWidget);
    // No currency chosen: Vietnamese counts in đồng.
    expect(find.text('300.000 đ'), findsWidgets);
  });

  test('spending noted while another month is on show brings its own month '
      'back', () async {
    final viewModel = SpendingViewModel(
      expenseRepository: InMemoryExpenseRepository(),
      clock: () => DateTime(2026, 3, 10, 9),
    );
    await viewModel.load();
    await viewModel.shiftMonth(-1);
    expect(viewModel.month, DateTime(2026, 2));

    await viewModel.add(amount: 5, note: 'tea', category: ExpenseCategory.food);

    expect(viewModel.month, DateTime(2026, 3));
    expect(viewModel.expenses.single.note, 'tea');
  });

  testWidgets('changing an expense keeps its amount apart from its words', (
    tester,
  ) async {
    ExpenseSheetResult? result;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async => result = await showExpenseSheet(
              context,
              today: DateTime(2026, 3, 10),
              initial: Expense(
                id: 1,
                amount: 50000,
                note: 'cáp 2 m',
                category: ExpenseCategory.shopping,
                day: DateTime(2026, 3, 9),
                createdAt: DateTime(2026, 3, 9, 8),
              ),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    // "2 m" in the words is not read as two million.
    expect(find.text('50.000 đ'), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('expense-note')),
      'cáp sạc 2 m',
    );
    await tester.pump();
    final l10n = await AppLocalizations.delegate.load(const Locale('vi'));
    await tester.tap(find.widgetWithText(FilledButton, l10n.saveItem));
    await tester.pumpAndSettle();

    final saved = result! as SaveExpense;
    expect(saved.amount, 50000);
    expect(saved.note, 'cáp sạc 2 m');
    expect(saved.category, ExpenseCategory.shopping);
  });
}
