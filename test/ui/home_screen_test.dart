import 'package:companion/config/features.dart';
import 'package:companion/domain/models/task.dart';
import 'package:companion/l10n/app_localizations.dart';
import 'package:companion/ui/core/widgets/app_toast.dart';
import 'package:companion/ui/core/widgets/expense_sheet.dart';
import 'package:companion/ui/core/theme/app_theme.dart';
import 'package:companion/ui/features/chat/view_models/chat_view_model.dart';
import 'package:companion/ui/features/home/view_models/home_view_model.dart';
import 'package:companion/ui/features/home/views/day_list.dart';
import 'package:companion/ui/features/home/views/home_screen.dart';
import 'package:companion/ui/features/home/views/home_bar.dart';
import 'package:flutter/material.dart';
import 'package:companion/data/repositories/settings_repository.dart';
import 'package:companion/ui/features/settings/view_models/settings_view_model.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../fakes/fake_services.dart';
import '../fakes/in_memory_task_repository.dart';

/// The circle that ticks off the item called [title].
Finder tickOf(HomeViewModel viewModel, String title) => find.byKey(
  ValueKey(
    'tick-${viewModel.items.firstWhere((item) => item.task.title == title).task.id}',
  ),
);

void main() {
  late HomeViewModel viewModel;
  late SettingsViewModel settings;
  late ChatViewModel chat;
  late InMemoryExpenseRepository expenses;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    settings = SettingsViewModel(
      settingsRepository: SettingsRepository(
        await SharedPreferences.getInstance(),
      ),
    );
    final tasks = InMemoryTaskRepository();
    expenses = InMemoryExpenseRepository();
    final garden = FakeGardenRepository();
    viewModel = HomeViewModel(
      taskRepository: tasks,
      gardenRepository: garden,
      expenseRepository: expenses,
      clock: () => DateTime(2026, 3, 10, 9),
    );
    chat = await offlineChatViewModel(
      taskRepository: tasks,
      gardenRepository: garden,
      onListChanged: viewModel.load,
    );
  });

  Future<void> pumpHome(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
  }) async {
    // A tall phone, so the whole list is on screen below the scene.
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(420, 1400);
    addTearDown(tester.view.reset);
    await viewModel.load();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        // The companion breathes forever; reduced motion lets the tests settle.
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child!,
        ),
        home: HomeScreen(viewModel: viewModel, settings: settings, chat: chat),
      ),
    );
    await tester.pump();
  }

  testWidgets('shows guidance when nothing is planned', (tester) async {
    await pumpHome(tester);

    expect(find.text('Nothing planned yet'), findsOneWidget);
  });

  testWidgets('adding through the sheet puts the item in the list', (
    tester,
  ) async {
    await pumpHome(tester);

    await tester.tap(find.byTooltip('Add'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Call mum');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Add').last);
    await tester.pumpAndSettle();

    // The sheet closes, and the new item is in the list.
    expect(find.widgetWithText(FilledButton, 'Add'), findsNothing);
    expect(viewModel.items.single.task.title, 'Call mum');
    expect(find.text('0/1'), findsOneWidget);
    // The light on the new item goes out by itself.
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
  });

  testWidgets('the alarm shortcut sets one at the next hour, name or not', (
    tester,
  ) async {
    Features.assistant = true;
    addTearDown(() => Features.assistant = false);
    await pumpHome(tester);

    // There is one plus on the list; alarms are behind the one of the box
    // at the bottom.
    expect(find.byIcon(LucideIcons.alarm_clock_plus), findsNothing);
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Shortcuts'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(LucideIcons.alarm_clock_plus));
    await tester.pumpAndSettle();
    final chip = tester.widget<FilterChip>(
      find.byKey(const ValueKey('item-alarm')),
    );
    expect(chip.selected, isTrue);
    await tester.tap(find.widgetWithText(FilledButton, 'Add').last);
    await tester.pumpAndSettle();

    final task = viewModel.items.single.task;
    expect(task.title, 'Alarm');
    expect(task.isAlarm, isTrue);
    expect(task.reminderMinutes! % 60, 0);
    // Back from the chat, the list shows that it rings.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Alarm'), findsWidgets);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
  });

  testWidgets('a to-do gets an alarm with one tap in its sheet', (
    tester,
  ) async {
    await pumpHome(tester);

    await tester.tap(find.byTooltip('Add'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Call mum');
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('item-alarm')));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Add').last);
    await tester.pumpAndSettle();

    final task = viewModel.items.single.task;
    expect(task.title, 'Call mum');
    expect(task.isAlarm, isTrue);
    expect(task.reminderMinutes, isNotNull);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
  });

  testWidgets('only the tick marks an item done; the rest of the card opens '
      'it', (tester) async {
    await viewModel.add('Call mum', TaskKind.todo);
    await pumpHome(tester);

    await tester.tap(find.text('Call mum'));
    await tester.pumpAndSettle();
    expect(viewModel.items.single.isDone, isFalse);
    expect(find.byType(BottomSheet), findsOneWidget);
    Navigator.of(tester.element(find.byType(BottomSheet))).pop();
    await tester.pumpAndSettle();

    await tester.tap(tickOf(viewModel, 'Call mum'));
    await tester.pumpAndSettle();
    expect(find.text('1/1'), findsOneWidget);
  });

  testWidgets('tapping the companion is the way into its room, and the garden '
      'has its own button', (tester) async {
    await pumpHome(tester);

    // No button while the companion is simply at home.
    expect(find.byKey(const ValueKey('home-pet')), findsNothing);
    final room = find.byKey(const ValueKey('home-companion'));
    final garden = find.byKey(const ValueKey('home-garden'));
    expect(
      find.bySemanticsLabel("${settings.companionName}'s home"),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel(RegExp("^Your garden")), findsOneWidget);
    expect(tester.getSize(room).height, greaterThanOrEqualTo(48));
    expect(tester.getSize(garden).height, greaterThanOrEqualTo(48));
  });

  testWidgets('the shortcuts of the message box are there only in the chat', (
    tester,
  ) async {
    Features.assistant = true;
    addTearDown(() => Features.assistant = false);
    await pumpHome(tester);
    expect(find.byTooltip('Shortcuts'), findsNothing);

    await tester.tap(find.byType(TextField).last);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Shortcuts'));
    await tester.pumpAndSettle();
    expect(find.text('Scan a bill'), findsOneWidget);

    await tester.tap(find.byTooltip('Back to today'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Shortcuts'), findsNothing);
    expect(find.text('Scan a bill'), findsNothing);
  });

  testWidgets('renders in German', (tester) async {
    await viewModel.add('Lesen', TaskKind.habit);
    await pumpHome(tester, locale: const Locale('de'));

    expect(find.text('Heute'), findsOneWidget);
    expect(find.text('Gewohnheit'), findsOneWidget);
  });

  testWidgets('habits and to-dos share one list and carry a tag', (
    tester,
  ) async {
    await viewModel.add('Read', TaskKind.habit, icon: 'book');
    await viewModel.add('Call mum', TaskKind.todo);
    await pumpHome(tester);

    expect(find.text('Today'), findsOneWidget);
    expect(find.text('0/2'), findsOneWidget);
    expect(find.text('Habit'), findsOneWidget);
    expect(find.text('To-do'), findsOneWidget);
    expect(find.byIcon(LucideIcons.book_open), findsOneWidget);
  });

  testWidgets('a flick or a short swipe neither deletes nor edits', (
    tester,
  ) async {
    await viewModel.add('Call mum', TaskKind.todo);
    await pumpHome(tester);

    for (final way in const [-1.0, 1.0]) {
      await tester.fling(find.text('Call mum'), Offset(way * 120, 0), 3000);
      await tester.pumpAndSettle();
      await tester.drag(find.text('Call mum'), Offset(way * 200, 0));
      await tester.pumpAndSettle();
    }
    expect(find.text('Delete “Call mum”?'), findsNothing);
    expect(find.widgetWithText(FilledButton, 'Save'), findsNothing);
    expect(viewModel.items, hasLength(1));
  });

  testWidgets('swiping left asks, and Cancel keeps the item', (tester) async {
    await viewModel.add('Call mum', TaskKind.todo);
    await pumpHome(tester);

    await tester.drag(find.text('Call mum'), const Offset(-600, 0));
    await tester.pumpAndSettle();
    expect(find.text('Delete “Call mum”?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(viewModel.items, hasLength(1));
    expect(find.text('Call mum'), findsOneWidget);
  });

  testWidgets('swiping left deletes, and Undo brings the item back', (
    tester,
  ) async {
    await viewModel.add('Call mum', TaskKind.todo);
    await pumpHome(tester);

    await tester.drag(find.text('Call mum'), const Offset(-600, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(viewModel.items, isEmpty);

    await tester.tap(find.text('Undo'));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(viewModel.items, hasLength(1));
    expect(find.text('Call mum'), findsOneWidget);
    AppToast.dismiss();
  });

  testWidgets('an item can be renamed from its edit sheet', (tester) async {
    await viewModel.add('Call mum', TaskKind.todo);
    await pumpHome(tester);

    await tester.drag(find.text('Call mum'), const Offset(300, 0));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Call dad');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();

    expect(find.text('Call dad'), findsOneWidget);
    expect(find.text('Call mum'), findsNothing);
  });

  testWidgets('what is done goes to the end of the list, and back when it is '
      'unticked', (tester) async {
    await viewModel.add('Call mum', TaskKind.todo);
    await viewModel.add('Buy milk', TaskKind.todo);
    await pumpHome(tester);
    double top(String title) => tester.getTopLeft(find.text(title)).dy;
    expect(top('Call mum'), lessThan(top('Buy milk')));

    await tester.tap(tickOf(viewModel, 'Call mum'));
    await tester.pumpAndSettle();
    expect(find.text('1/2'), findsOneWidget);
    expect(top('Call mum'), greaterThan(top('Buy milk')));

    await tester.tap(tickOf(viewModel, 'Call mum'));
    await tester.pumpAndSettle();
    expect(find.text('0/2'), findsOneWidget);
    expect(top('Call mum'), lessThan(top('Buy milk')));
  });

  group('the list of the day', () {
    TodayItem item(int id, {bool isDone = false, int? minutes}) => TodayItem(
      task: Task(
        id: id,
        title: 'Item $id',
        kind: TaskKind.todo,
        createdAt: DateTime(2026),
        reminderMinutes: minutes,
      ),
      isDone: isDone,
    );
    Future<void> pump(
      WidgetTester tester,
      List<TodayItem> items, {
      DateTime Function()? clock,
    }) => tester.pumpWidget(
      MaterialApp(
        home: CustomScrollView(
          slivers: [
            DayList(
              items: items,
              clock: clock ?? () => DateTime(2026, 3, 10, 9),
              onReorder: (_, _) {},
              tile: (item, {required isLate}) => SizedBox(
                height: 60,
                child: Text('${item.task.title}${isLate ? ' late' : ''}'),
              ),
            ),
          ],
        ),
      ),
    );
    double top(WidgetTester tester, int id) =>
        tester.getTopLeft(find.text('Item $id')).dy;

    testWidgets('moves a ticked item without a jump', (tester) async {
      await pump(tester, [item(1), item(2), item(3)]);
      final start = top(tester, 2);
      await pump(tester, [item(1, isDone: true), item(2), item(3)]);
      // The tick is seen first.
      await tester.pump(const Duration(milliseconds: 300));
      expect(top(tester, 2), start);

      // Then the one below comes up a little at a time.
      var last = start;
      for (var frame = 0; frame < 70; frame++) {
        await tester.pump(const Duration(milliseconds: 16));
        final now = top(tester, 2);
        expect(last - now, inInclusiveRange(0, 8));
        last = now;
      }
      expect(last, 0);
      await tester.pumpAndSettle();
      expect(top(tester, 1), greaterThan(top(tester, 3)));
      expect(find.text('Item 1'), findsOneWidget);
    });

    testWidgets('keeps an item whose tick is taken back at once', (
      tester,
    ) async {
      await pump(tester, [item(1), item(2)]);
      await pump(tester, [item(1, isDone: true), item(2)]);
      await tester.pump(const Duration(milliseconds: 600));
      await pump(tester, [item(1), item(2)]);
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(top(tester, 1), 0);
      expect(top(tester, 2), 68);
    });

    testWidgets('says what is late, as soon as it is', (tester) async {
      var now = DateTime(2026, 3, 10, 9);
      await pump(tester, [
        item(1, minutes: 8 * 60),
        item(2, minutes: 8 * 60, isDone: true),
        item(3, minutes: 9 * 60),
        item(4, minutes: 9 * 60 + 5),
      ], clock: () => now);
      expect(find.textContaining('late'), findsOneWidget);
      expect(find.text('Item 1 late'), findsOneWidget);

      now = DateTime(2026, 3, 10, 9, 1, 1);
      await tester.pump(const Duration(seconds: 62));
      expect(find.text('Item 3 late'), findsOneWidget);
      expect(find.text('Item 4'), findsOneWidget);
      now = DateTime(2026, 3, 10, 9, 6, 1);
      await tester.pump(const Duration(minutes: 5));
      expect(find.text('Item 4 late'), findsOneWidget);
    });
  });

  testWidgets('an answer is written out once: the chat opened again shows '
      'it whole', (tester) async {
    Features.assistant = true;
    addTearDown(() => Features.assistant = false);
    await pumpHome(tester);

    await tester.enterText(find.byType(TextField).last, 'Water the plants');
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('Send'));
    await tester.pumpAndSettle();

    expect(chat.messages, hasLength(2));
    expect(chat.freshReply, isNull);
  });

  testWidgets('typing @ in the chat shows the signs, and a tap puts one '
      'into the message', (tester) async {
    Features.assistant = true;
    addTearDown(() => Features.assistant = false);
    await pumpHome(tester);
    await tester.tap(find.byType(TextField).last);
    await tester.pumpAndSettle();
    // A new chat shows them all with an example; the box offers none yet.
    expect(find.textContaining('@spend 4.50'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('chat-signs')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('command-event')), findsNWidgets(2));

    await tester.enterText(find.byType(TextField), 'tea @sp');
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('command-event')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('command-spend')).last);
    await tester.pumpAndSettle();

    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.controller!.text, 'tea @spend ');
    expect(find.byKey(const ValueKey('command-spend')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('writing to the companion opens the chat', (tester) async {
    Features.assistant = true;
    addTearDown(() => Features.assistant = false);
    await pumpHome(tester);

    await tester.enterText(find.byType(TextField).last, 'Water the plants');
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('Send'));
    await tester.pumpAndSettle();

    expect(find.text('Water the plants'), findsOneWidget);
    expect(find.text('Add as a to-do'), findsOneWidget);

    await tester.tap(find.text('Add as a to-do'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Back to today'));
    await tester.pumpAndSettle();

    expect(find.text('0/1'), findsOneWidget);
  });

  group('the bar at the foot', () {
    final plus = find.byKey(const ValueKey('bar-add'));
    final todo = find.byKey(const ValueKey('bar-todo'));
    final expense = find.byKey(const ValueKey('bar-expense'));

    testWidgets('has the wallet and the settings, and no box to type in', (
      tester,
    ) async {
      await pumpHome(tester);
      expect(find.byType(TextField), findsNothing);
      expect(find.byKey(const ValueKey('bar-wallet')), findsOneWidget);
      expect(find.byKey(const ValueKey('bar-settings')), findsOneWidget);
      // Not a second time in the scene.
      expect(find.byTooltip('Wallet'), findsNothing);
      expect(find.byTooltip('Settings'), findsNothing);
      // Each with its name under the picture.
      expect(find.text('Wallet'), findsOneWidget);
      expect(find.text('Settings'), findsOneWidget);
      expect(
        tester.getSize(find.byType(HomeBar)).height,
        moreOrLessEquals(HomeBar.height, epsilon: 2),
      );
    });

    testWidgets('the plus opens it; a tap elsewhere or Back closes it', (
      tester,
    ) async {
      await pumpHome(tester);
      expect(todo, findsNothing);

      await tester.tap(plus);
      await tester.pumpAndSettle();
      expect(todo, findsOneWidget);
      expect(expense, findsOneWidget);

      await tester.tapAt(const Offset(210, 700));
      await tester.pumpAndSettle();
      expect(todo, findsNothing);

      await tester.tap(plus);
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(todo, findsNothing);
      expect(plus, findsOneWidget);
    });

    testWidgets('a to-do added from it is in the list', (tester) async {
      await pumpHome(tester);
      await tester.tap(plus);
      await tester.pumpAndSettle();
      await tester.tap(todo);
      await tester.pumpAndSettle();
      expect(todo, findsNothing);
      await tester.enterText(find.byType(TextField).last, 'Call mum');
      await tester.pump();
      await tester.tap(find.widgetWithText(FilledButton, 'Add').last);
      await tester.pumpAndSettle();
      expect(viewModel.items.single.task.title, 'Call mum');
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
    });

    testWidgets('spending opens its sheet', (tester) async {
      await pumpHome(tester);
      await tester.tap(plus);
      await tester.pumpAndSettle();
      await tester.tap(expense);
      await tester.pumpAndSettle();
      expect(find.byType(ExpenseSheet), findsOneWidget);
    });

    testWidgets('fits a small phone with large letters, in every language', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 600);
      addTearDown(tester.view.reset);
      for (final locale in AppLocalizations.supportedLocales) {
        await tester.pumpWidget(
          MaterialApp(
            locale: locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                disableAnimations: true,
                textScaler: const TextScaler.linear(2),
              ),
              child: child!,
            ),
            home: Scaffold(
              bottomNavigationBar: HomeBar(
                isOpen: true,
                onOpenChanged: (_) {},
                onAddTodo: () {},
                onAddExpense: () {},
                onOpenWallet: () {},
                onOpenSettings: () {},
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$locale');
      }
    });
  });
}
