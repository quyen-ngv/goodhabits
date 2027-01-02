import 'package:companion/data/repositories/focus_repository.dart';
import 'package:companion/domain/models/event.dart';
import 'package:companion/domain/models/expense.dart';
import 'package:companion/domain/models/lunar.dart';
import 'package:companion/domain/models/task.dart';
import 'package:companion/l10n/app_localizations.dart';
import 'package:companion/ui/core/widgets/app_toast.dart';
import 'package:companion/ui/features/calendar/view_models/calendar_view_model.dart';
import 'package:companion/ui/features/calendar/views/calendar_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes/fake_services.dart';
import '../fakes/in_memory_task_repository.dart';

class _FixedFocus implements FocusRepository {
  int minutes = 0;

  @override
  Future<void> add(int minutes) async => this.minutes += minutes;

  @override
  Future<({int sessions, int minutes})> totalsFor(DateTime day) async =>
      (sessions: minutes == 0 ? 0 : 1, minutes: minutes);
}

LifeEvent _on(DateTime day, String title) => LifeEvent(
  title: title,
  calendar: EventCalendar.solar,
  day: day.day,
  month: day.month,
  year: day.year,
);

void main() {
  final now = DateTime(2026, 3, 10, 9);
  final today = DateTime(2026, 3, 10);

  late InMemoryEventRepository events;
  late _FixedFocus focus;
  late InMemoryTaskRepository tasks;
  late InMemoryExpenseRepository expenses;
  late InMemoryNoteRepository notes;
  late CalendarViewModel calendar;

  setUp(() {
    events = InMemoryEventRepository();
    focus = _FixedFocus();
    tasks = InMemoryTaskRepository();
    expenses = InMemoryExpenseRepository();
    notes = InMemoryNoteRepository();
    calendar = CalendarViewModel(
      eventRepository: events,
      taskRepository: tasks,
      expenseRepository: expenses,
      noteRepository: notes,
      focusRepository: focus,
      clock: () => now,
    );
  });

  tearDown(() => calendar.dispose());

  group('view model', () {
    test('leaving while the month still loads does no harm', () async {
      final left = CalendarViewModel(
        eventRepository: events,
        taskRepository: tasks,
        expenseRepository: expenses,
        noteRepository: notes,
        focusRepository: focus,
        clock: () => now,
      );
      final loading = left.load();
      left.dispose();
      await expectLater(loading, completes);
    });

    test('turning the month picks its first day, or today', () async {
      await calendar.load();
      expect(calendar.month, DateTime(2026, 3));
      expect(calendar.selected, today);

      await calendar.shiftMonth(1);
      expect(calendar.month, DateTime(2026, 4));
      expect(calendar.selected, DateTime(2026, 4));

      await calendar.shiftMonth(-1);
      expect(calendar.selected, today);

      // Over the turn of the year, and back in one go.
      await calendar.shiftMonth(-3);
      expect(calendar.month, DateTime(2025, 12));
      await calendar.goToToday();
      expect(calendar.month, DateTime(2026, 3));
      expect(calendar.selected, today);
    });

    test('an event shows on its day, in its month, until deleted', () async {
      await calendar.save(_on(DateTime(2026, 3, 20), 'Dentist'));
      expect(calendar.eventDays, {20});
      expect(calendar.selectedEvents, isEmpty);
      expect(calendar.upcoming.single.daysLeft, 10);

      await calendar.select(DateTime(2026, 3, 20));
      final event = calendar.selectedEvents.single;
      expect(event.title, 'Dentist');

      await calendar.shiftMonth(1);
      expect(calendar.eventDays, isEmpty);

      await calendar.delete(event);
      expect(events.saved, isEmpty);
      expect(calendar.upcoming, isEmpty);
    });

    test('an event that has an id is changed, not added', () async {
      await calendar.save(_on(today, 'Dentist'));
      final saved = events.saved.single;
      await calendar.save(_on(today, 'Doctor').withId(saved.id));

      expect(events.saved.single.title, 'Doctor');
    });

    test('a yearly lunar day is marked where it falls', () async {
      await calendar.save(
        const LifeEvent(
          title: 'Tết',
          calendar: EventCalendar.lunar,
          day: 1,
          month: 1,
          repeatsYearly: true,
        ),
      );
      expect(calendar.eventDays, isEmpty);

      await calendar.shiftMonth(-1);
      expect(calendar.eventDays, {17});
    });

    test('a day looks back, one to come only ahead', () async {
      final done = await tasks.add(title: 'Read', kind: TaskKind.habit);
      await tasks.setDone(taskId: done.id, day: today, done: true);
      await tasks.add(
        title: 'Pay rent',
        kind: TaskKind.todo,
        dueDate: DateTime(2026, 3, 25),
      );
      await expenses.add(
        amount: 12,
        note: 'lunch',
        category: ExpenseCategory.values.first,
        day: today,
      );
      await notes.add('a good day');
      await focus.add(25);

      await calendar.load();
      expect(calendar.todoDays, {25});
      expect(calendar.journal.done.single.item.task.title, 'Read');
      expect(calendar.journal.spent, 12);
      expect(calendar.journal.notes, ['a good day']);
      expect(calendar.journal.focusMinutes, 25);
      expect(calendar.journal.todos, isEmpty);

      await calendar.select(DateTime(2026, 3, 25));
      expect(calendar.journal.todos.single.task.title, 'Pay rent');
      expect(calendar.journal.done, isEmpty);
      expect(calendar.journal.focusMinutes, 0);
    });

    test('a failure is told, and over once it loads again', () async {
      tasks.failNext = true;
      await calendar.load();
      expect(calendar.hasError, isTrue);

      await calendar.load();
      expect(calendar.hasError, isFalse);
    });
  });

  group('screen', () {
    Future<void> settle(WidgetTester tester) async {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));
    }

    Future<void> open(
      WidgetTester tester, {
      Locale locale = const Locale('en'),
      bool showsLunar = true,
    }) async {
      // Tall enough for the month, the day and what comes next.
      tester.view
        ..physicalSize = const Size(800, 1600)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await calendar.load();
      await tester.pumpWidget(
        MaterialApp(
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: CalendarScreen(
            viewModel: calendar,
            showsLunar: showsLunar,
            currency: Currency.usd,
          ),
        ),
      );
      await settle(tester);
    }

    testWidgets('the arrows turn the month and Today comes back', (
      tester,
    ) async {
      await open(tester);
      expect(find.text('March 2026'), findsOneWidget);
      expect(find.text('Today'), findsNothing);

      await tester.tap(find.byTooltip('Next month'));
      await settle(tester);
      expect(find.text('April 2026'), findsOneWidget);

      await tester.tap(find.text('Today'));
      await settle(tester);
      expect(find.text('March 2026'), findsOneWidget);
      expect(calendar.selected, today);

      await tester.tap(find.byTooltip('Previous month'));
      await settle(tester);
      expect(find.text('February 2026'), findsOneWidget);
    });

    testWidgets('something is added to the day, deleted and brought back', (
      tester,
    ) async {
      await open(tester);
      await tester.tap(find.byTooltip('Add to this day'));
      await settle(tester);
      await tester.tap(find.byKey(const ValueKey('add-event')));
      await settle(tester);
      await tester.enterText(find.byType(TextField), 'Dentist');
      await tester.pump();
      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await settle(tester);
      expect(events.saved.single.title, 'Dentist');
      expect(events.saved.single.isOn(today), isTrue);
      // On the day, and among what comes next.
      expect(find.text('Dentist'), findsNWidgets(2));

      await tester.tap(find.byTooltip('Delete'));
      await settle(tester);
      expect(events.saved, hasLength(1));
      await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
      await settle(tester);
      expect(events.saved, isEmpty);
      expect(find.text('Dentist'), findsNothing);

      await tester.tap(find.text('Undo'));
      await settle(tester);
      expect(events.saved.single.title, 'Dentist');
      expect(find.text('Dentist'), findsNWidgets(2));
      AppToast.dismiss();
    });

    testWidgets('a to-do goes on the day picked', (tester) async {
      await open(tester);
      final day = DateTime(today.year, today.month, today.day + 5);
      await calendar.select(day);
      await settle(tester);
      await tester.tap(find.byTooltip('Add to this day'));
      await settle(tester);
      await tester.tap(find.byKey(const ValueKey('add-todo')));
      await settle(tester);
      await tester.enterText(find.byType(TextField).first, 'Pack the bags');
      await tester.pump();
      await tester.tap(find.widgetWithText(FilledButton, 'Add'));
      await settle(tester);

      expect(calendar.selected, day);
      expect(calendar.journal.todos.single.task.title, 'Pack the bags');
      expect(calendar.journal.todos.single.task.dueDate, day);
    });

    testWidgets('spending goes on the day picked, and never on one to come', (
      tester,
    ) async {
      await open(tester);
      Future<void> spend(DateTime day) async {
        await calendar.select(day);
        await settle(tester);
        await tester.tap(find.byTooltip('Add to this day'));
        await settle(tester);
        await tester.tap(find.byKey(const ValueKey('add-expense')));
        await settle(tester);
        await tester.enterText(find.byType(TextField).first, 'coffee 4.50');
        await tester.pump();
        await tester.tap(find.widgetWithText(FilledButton, 'Add'));
        await settle(tester);
      }

      final before = DateTime(today.year, today.month, today.day - 2);
      await spend(before);
      expect(calendar.selected, before);
      expect(calendar.journal.spent, 4.5);
      // Under the day's total is what it went to.
      final line = find.byKey(
        ValueKey('calendar-expense-${calendar.journal.expenses.single.id}'),
      );
      expect(
        find.descendant(of: line, matching: find.text('coffee')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: line, matching: find.textContaining('4.50')),
        findsOneWidget,
      );

      await spend(DateTime(today.year, today.month, today.day + 2));
      expect(calendar.selected, today);
      expect(calendar.journal.spent, 4.5);
    });

    testWidgets('the day picked carries its lunar date', (tester) async {
      await open(tester);
      // The lunar year began on 17 February.
      expect(find.text('22/1 lunar'), findsOneWidget);

      await calendar.shiftMonth(-1);
      await calendar.select(DateTime(2026, 2, 17));
      await settle(tester);
      expect(find.text('1/1 lunar'), findsOneWidget);
    });

    testWidgets('in Vietnamese the lunar year has its name', (tester) async {
      await open(tester, locale: const Locale('vi'));
      expect(find.text('22/1 âm lịch · năm Bính Ngọ'), findsOneWidget);
    });

    testWidgets('the cells show lunar days only when asked to', (tester) async {
      // The day in March a lunar month begins on, which names the month.
      final first = [
        for (var day = 1; day <= 31; day++) lunarDate(DateTime(2026, 3, day)),
      ].firstWhere((lunar) => lunar.day == 1);

      await open(tester);
      expect(find.text('1/${first.month}'), findsOneWidget);

      await open(tester, showsLunar: false);
      expect(find.text('1/${first.month}'), findsNothing);
    });
  });
}
