import 'package:companion/data/repositories/event_repository.dart';
import 'package:companion/data/repositories/blocker_repository.dart';
import 'package:companion/data/repositories/focus_repository.dart';
import 'package:companion/data/services/database_service.dart';
import 'package:companion/domain/models/bill.dart';
import 'package:companion/domain/models/expense.dart';
import 'package:companion/domain/models/task.dart';
import 'package:companion/l10n/app_localizations.dart';
import 'package:companion/ui/core/widgets/app_toast.dart';
import 'package:companion/ui/core/widgets/expense_sheet.dart';
import 'package:companion/ui/features/blocking/view_models/blocked_apps_view_model.dart';
import 'package:companion/ui/features/blocking/views/blocked_apps_screen.dart';
import 'package:companion/ui/features/calendar/view_models/calendar_view_model.dart';
import 'package:companion/ui/features/calendar/views/calendar_screen.dart';
import 'package:companion/ui/features/notes/view_models/spending_view_model.dart';
import 'package:companion/ui/features/notes/views/spending_tab.dart';
import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../fakes/fake_services.dart';
import '../fakes/in_memory_task_repository.dart';

void main() {
  final now = DateTime(2026, 3, 10, 9);

  late InMemoryBillRepository bills;
  late InMemoryTaskRepository tasks;
  late InMemoryExpenseRepository expenses;
  late DatabaseService database;
  late CalendarViewModel calendar;

  setUpAll(sqfliteFfiInit);
  setUp(() {
    bills = InMemoryBillRepository();
    tasks = InMemoryTaskRepository();
    expenses = InMemoryExpenseRepository();
    database = DatabaseService(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
    calendar = CalendarViewModel(
      eventRepository: EventRepository(
        databaseService: database,
        reminderService: FakeReminderService(),
        texts: () => (today: '', inDays: (_) => '', date: (_) => ''),
      ),
      taskRepository: tasks,
      expenseRepository: expenses,
      noteRepository: InMemoryNoteRepository(),
      focusRepository: FocusRepository(databaseService: database),
      billRepository: bills,
      clock: () => now,
    );
  });
  tearDown(() => calendar.dispose());

  Bill rent({int id = 1, DateTime? madeUntil}) => Bill(
    id: id,
    name: 'Rent',
    amount: 500,
    cycle: BillingCycle.month,
    firstDay: DateTime(2026, 3, 20),
    madeUntil: madeUntil,
  );

  Future<void> pump(
    WidgetTester tester,
    Widget home, {
    Size size = const Size(400, 1800),
    double textScale = 1,
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: home,
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));
  }

  Widget screen() => CalendarScreen(
    viewModel: calendar,
    showsLunar: false,
    currency: Currency.usd,
  );

  /// The database answers between the pumps.
  Future<void> settle(WidgetTester tester) async {
    for (var turn = 0; turn < 5; turn++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 40)),
      );
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  group('calendar', () {
    test('today lists all that is left, another day only its own', () async {
      await tasks.add(title: 'Read', kind: TaskKind.habit);
      final done = await tasks.add(title: 'Milk', kind: TaskKind.todo);
      await tasks.setDone(taskId: done.id, day: now, done: true);
      await tasks.add(
        title: 'Dentist',
        kind: TaskKind.todo,
        dueDate: DateTime(2026, 3, 12),
      );
      List<String> titles() => [
        for (final item in calendar.journal.todos) item.task.title,
      ];
      await calendar.load();
      expect(titles(), ['Read']);
      await calendar.select(DateTime(2026, 3, 12));
      expect(titles(), ['Dentist']);
      await calendar.finish(calendar.journal.todos.single);
      expect(
        (await tasks.itemsFor(
          DateTime(2026, 3, 12),
        )).singleWhere((item) => item.task.title == 'Dentist').isDone,
        isFalse,
        reason: 'it counts for today, not for the day on show',
      );
      // It stays on its day, where the tick can be taken back.
      expect(calendar.journal.todos, isEmpty);
      await calendar.unfinish(calendar.journal.done.single);
      expect(calendar.journal.done, isEmpty);
      expect(titles(), ['Dentist']);
    });

    test('a bill marks the later months too', () async {
      bills.saved.add(rent(madeUntil: DateTime(2026, 3, 20)));
      await calendar.load();
      expect(calendar.todoDays, isEmpty, reason: 'March has its to-do');
      await calendar.shiftMonth(2);
      expect(calendar.todoDays, {20});
      await calendar.select(DateTime(2026, 5, 20));
      expect(calendar.journal.bills.single.name, 'Rent');
    });

    testWidgets('a to-do is ticked off on its day', (tester) async {
      await tester.runAsync(() async {
        await tasks.add(title: 'Call mum', kind: TaskKind.todo);
        await calendar.load();
      });
      await pump(tester, screen());
      expect(find.text('Call mum'), findsOneWidget);
      await tester.tap(find.byIcon(LucideIcons.circle));
      await settle(tester);
      expect(calendar.journal.todos, isEmpty);
      expect(calendar.journal.done.single.item.task.title, 'Call mum');

      await tester.tap(find.byTooltip('Undo'));
      await settle(tester);
      expect(calendar.journal.done, isEmpty);
      expect(calendar.journal.todos.single.task.title, 'Call mum');
      expect(find.byIcon(LucideIcons.circle), findsOneWidget);
    });

    test('a tick moves nothing in the list', () async {
      for (final title in ['first', 'second', 'third']) {
        await tasks.add(title: title, kind: TaskKind.todo);
      }
      await tasks.add(
        title: 'at eight',
        kind: TaskKind.todo,
        reminderMinutes: 480,
      );
      await calendar.load();
      List<String> titles() => [
        for (final line in calendar.journal.lines) line.item.task.title,
      ];
      const order = ['at eight', 'first', 'second', 'third'];
      expect(titles(), order);
      final first = calendar.journal.todos[1];
      await calendar.finish(first);
      expect(titles(), order);
      expect(calendar.journal.done.single.item.task.title, 'first');
      await calendar.unfinish(calendar.journal.done.single);
      expect(titles(), order);
    });

    for (final day in [DateTime(2026, 3, 5), DateTime(2026, 3, 20)]) {
      test('nor on another day, ${day.day}', () async {
        for (final title in ['first', 'second', 'third']) {
          await tasks.add(title: title, kind: TaskKind.todo, dueDate: day);
        }
        await calendar.select(day);
        await calendar.finish(calendar.journal.todos.first);
        expect(
          [for (final line in calendar.journal.lines) line.item.task.title],
          ['first', 'second', 'third'],
        );
        expect(calendar.journal.lines.first.doneOn, isNotNull);
      });
    }

    testWidgets('a bill can be stopped from a later day, and brought '
        'back', (tester) async {
      bills.saved.add(rent(madeUntil: DateTime(2026, 3, 20)));
      await tester.runAsync(() => calendar.select(DateTime(2026, 4, 20)));
      await pump(tester, screen());
      await tester.tap(find.text(r'Rent · $500'));
      await settle(tester);
      expect(find.text('Monthly'), findsOneWidget);
      await tester.tap(find.byTooltip('Delete'));
      await settle(tester);
      expect(bills.saved, isEmpty);
      expect(find.text(r'Rent · $500'), findsNothing);
      await tester.tap(find.text('Undo'));
      await settle(tester);
      expect(bills.saved.single.name, 'Rent');
      AppToast.dismiss();
    });

    testWidgets('a to-do of a bill asks what goes', (tester) async {
      bills.saved.add(rent(madeUntil: DateTime(2026, 3, 20)));
      await tester.runAsync(() async {
        await tasks.add(
          title: 'Pay Rent',
          kind: TaskKind.todo,
          dueDate: DateTime(2026, 3, 20),
          billId: 1,
        );
        await calendar.select(DateTime(2026, 3, 20));
      });
      await pump(tester, screen());
      await tester.tap(find.text('Pay Rent'));
      await settle(tester);
      await tester.tap(find.byTooltip('Delete'));
      await settle(tester);
      await tester.tap(find.text('Only this one'));
      await settle(tester);
      expect(bills.saved, hasLength(1));
      expect(calendar.journal.todos, isEmpty);
      AppToast.dismiss();
    });
  });

  group('expense sheet', () {
    for (final (width, scale) in [(320.0, 1.6), (400.0, 1.0)]) {
      testWidgets('repeats from a day picked, $width wide', (tester) async {
        ExpenseSheetResult? result;
        await pump(
          tester,
          Builder(
            builder: (context) => TextButton(
              onPressed: () async => result = await showExpenseSheet(
                context,
                today: DateTime(2026, 3, 10),
              ),
              child: const Text('open'),
            ),
          ),
          size: Size(width, 800),
          textScale: scale,
        );
        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField), 'wifi 20');
        await tester.pump();
        // Every choice shows once asked for.
        final repeat = find.byKey(const ValueKey('expense-repeat'));
        await tester.ensureVisible(repeat);
        await tester.tap(repeat);
        await tester.pumpAndSettle();
        for (final label in ['Once', 'Weekly', 'Monthly', 'Yearly']) {
          expect(find.text(label), findsOneWidget);
        }
        expect(find.textContaining('Next payment'), findsNothing);
        await tester.ensureVisible(find.text('Monthly'));
        await tester.tap(find.text('Monthly'));
        await tester.pumpAndSettle();
        expect(find.textContaining('Starts'), findsOneWidget);
        expect(find.textContaining('Next payment: Fri, Apr 10'), findsOne);

        // It can start on a day still to come, which is then paid first.
        await tester.ensureVisible(find.byKey(const ValueKey('expense-day')));
        await tester.tap(find.byKey(const ValueKey('expense-day')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('25'));
        await tester.tap(find.text('OK'));
        await tester.pumpAndSettle();
        expect(find.textContaining('Next payment: Wed, Mar 25'), findsOne);
        expect(tester.takeException(), isNull);
        await tester.ensureVisible(find.byType(FilledButton));
        await tester.tap(find.byType(FilledButton));
        await tester.pumpAndSettle();
        final saved = result! as SaveExpense;
        expect(saved.cycle, BillingCycle.month);
        expect(saved.day, DateTime(2026, 3, 25));
      });
    }
  });

  testWidgets('spending noted from the wallet can come back', (tester) async {
    final spending = SpendingViewModel(
      expenseRepository: expenses,
      billRepository: bills,
      clock: () => now,
    );
    await spending.load();
    await pump(tester, Scaffold(body: SpendingTab(viewModel: spending)));
    await tester.tap(find.byKey(const ValueKey('spending-add')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'wifi 20');
    await tester.pump();
    await tester.ensureVisible(find.byKey(const ValueKey('expense-repeat')));
    await tester.tap(find.byKey(const ValueKey('expense-repeat')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Monthly'));
    await tester.tap(find.text('Monthly'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byType(FilledButton));
    await tester.tap(find.byType(FilledButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(bills.saved.single.name, 'wifi');
    expect(bills.saved.single.cycle, BillingCycle.month);
    expect(find.textContaining('Apr 10'), findsOneWidget);
    AppToast.dismiss();
  });

  testWidgets('their notifications are muted by a switch, where the phone '
      'has one', (tester) async {
    final service = FakeBlockerService(enabled: true)..blocked = {'a'};
    final apps = BlockedAppsViewModel(
      blockerRepository: BlockerRepository(
        blockerService: service,
        databaseService: database,
      ),
    );
    addTearDown(apps.dispose);
    await tester.runAsync(apps.load);
    await pump(tester, BlockedAppsScreen(viewModel: apps));
    const mute = ValueKey('mute-notifications');
    expect(find.byKey(mute), findsNothing);
    service.muting = false;
    await apps.refreshPermission();
    await tester.pump();
    await tester.tap(find.byKey(mute));
    await tester.pump();
    expect(service.muting, isTrue);
    expect(apps.isMuting, isTrue);
  });
}
