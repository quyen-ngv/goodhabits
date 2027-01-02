import 'package:companion/config/dependencies.dart';
import 'package:companion/data/repositories/blocker_repository.dart';
import 'package:companion/data/repositories/expense_repository.dart';
import 'package:companion/data/repositories/settings_repository.dart';
import 'package:companion/data/repositories/task_repository.dart';
import 'package:companion/data/services/blocker_service.dart';
import 'package:companion/data/services/database_service.dart';
import 'package:companion/data/services/reminder_service.dart';
import 'package:companion/data/services/surface_service.dart';
import 'package:companion/domain/models/expense.dart';
import 'package:companion/domain/models/task.dart';
import 'package:companion/l10n/app_localizations.dart';
import 'package:companion/routing/router.dart';
import 'package:companion/routing/routes.dart';
import 'package:companion/ui/core/theme/app_theme.dart';
import 'package:companion/ui/core/widgets/day_scene.dart';
import 'package:companion/ui/core/widgets/wide_layout.dart';
import 'package:companion/ui/features/home/view_models/home_view_model.dart';
import 'package:companion/ui/features/home/views/item_sheet.dart';
import 'package:companion/ui/features/notes/views/notes_screen.dart';
import 'package:companion/ui/features/plan/view_models/plan_view_model.dart';
import 'package:companion/ui/features/pet/views/garden_section.dart';
import 'package:companion/ui/features/cutback/views/cutback_section.dart';
import 'package:companion/ui/features/summary/views/social_progress_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../fakes/fake_services.dart';

/// The windows the app has to look right in.
const _windows = {
  'fold-cover': Size(344, 882),
  'phone': Size(412, 915),
  'half-of-a-phone': Size(412, 430),
  'fold-open-upright': Size(673, 841),
  'fold-open-square': Size(750, 832),
  'fold-open-landscape': Size(884, 640),
  'trifold': Size(1008, 790),
  'ipad-mini': Size(744, 1133),
  'ipad-landscape': Size(1180, 820),
  'ipad-pro-landscape': Size(1376, 1032),
  'ipad-third': Size(375, 1032),
};

final _routes = {
  'home': Routes.home,
  'settings': Routes.settings,
  'apps': Routes.apps,
  'wallet': Routes.wallet,
  'week': Routes.week,
  'pet': Routes.pet,
  'garden': Routes.garden,
  'focus': Routes.focus,
  'calendar': Routes.calendar,
  'notices': Routes.notices,
  'notes': Routes.notes,
  'plan': Routes.plan,
  'alarm': Routes.alarmTest,
  'intercept': Routes.intercept('com.example.app'),
};

void main() {
  setUpAll(() async {
    sqfliteFfiInit();
    // The letters of the app: those of the tests are as wide as they are
    // tall, which no real text is.
    final letters = FontLoader('Nunito');
    for (final weight in ['Regular', 'Bold', 'ExtraBold', 'Black']) {
      letters.addFont(rootBundle.load('assets/fonts/Nunito-$weight.ttf'));
    }
    await letters.load();
  });

  late GoRouter router;

  Future<void> settle(WidgetTester tester, {int turns = 5}) async {
    for (var turn = 0; turn < turns; turn++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 15)),
      );
      await tester.pump(const Duration(milliseconds: 250));
    }
  }

  void resize(WidgetTester tester, Size window) {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = window;
    tester.view.padding = const FakeViewPadding(top: 30, bottom: 20);
    tester.view.viewPadding = const FakeViewPadding(top: 30, bottom: 20);
    addTearDown(tester.view.reset);
  }

  Future<void> start(
    WidgetTester tester,
    Size window, {
    bool isOnboarded = true,
    Locale locale = const Locale('en'),
    double textScale = 1,
  }) async {
    resize(tester, window);
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    if (isOnboarded) await SettingsRepository(preferences).setOnboardingDone();
    final database = DatabaseService(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
    final providers = <SingleChildWidget>[
      for (final provider in appProviders(preferences))
        switch (provider) {
          // Without the sounds, which need the phone.
          Provider<SettingsRepository>() => Provider<SettingsRepository>.value(
            value: SettingsRepository(preferences),
          ),
          Provider<DatabaseService>() => Provider<DatabaseService>.value(
            value: database,
          ),
          Provider<ReminderService>() => Provider<ReminderService>.value(
            value: FakeReminderService(),
          ),
          Provider<BlockerService>() => Provider<BlockerService>.value(
            value: FakeBlockerService(enabled: true),
          ),
          Provider<SurfaceService>() => Provider<SurfaceService>.value(
            value: NoSurfaceService(),
          ),
          _ => provider,
        },
    ];
    late BuildContext root;
    await tester.pumpWidget(
      MultiProvider(
        providers: providers,
        child: Builder(
          builder: (context) {
            root = context;
            return const SizedBox();
          },
        ),
      ),
    );
    await tester.runAsync(() async {
      if (isOnboarded) {
        final tasks = root.read<TaskRepository>();
        for (final title in ['Read ten pages', 'Call mum', 'Water plants']) {
          await tasks.add(title: title, kind: TaskKind.todo);
        }
        for (final (amount, note) in [
          (45000.0, 'coffee'),
          (120000.0, 'fish'),
        ]) {
          await root.read<ExpenseRepository>().add(
            amount: amount,
            note: note,
            category: ExpenseCategory.values.first,
            day: DateTime.now(),
          );
        }
        await root.read<BlockerRepository>().setBlockedPackages({
          'com.example.app',
        });
      }
      await root.read<HomeViewModel>().load();
      await root.read<PlanViewModel>().refresh();
    });
    router = createRouter(
      root.read<SettingsRepository>(),
      root.read<PlanViewModel>(),
    );
    await tester.pumpWidget(
      MultiProvider(
        providers: providers,
        child: MaterialApp.router(
          theme: AppTheme.light,
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              disableAnimations: true,
              textScaler: TextScaler.linear(textScale),
            ),
            child: child!,
          ),
          routerConfig: router,
        ),
      ),
    );
    await settle(tester);
  }

  Future<void> finish(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await settle(tester, turns: 2);
    router.dispose();
  }

  for (final window in const [Size(412, 915), Size(412, 430), Size(884, 640)]) {
    testWidgets('the garden numbers lead to the garden on $window', (
      tester,
    ) async {
      await start(tester, window);
      await tester.tap(find.byKey(const ValueKey('home-garden')));
      await settle(tester);

      final garden = tester.getRect(find.byType(GardenSection));
      expect(garden.top, greaterThanOrEqualTo(30 + kToolbarHeight - 1));
      expect(garden.top, lessThan(window.height * 0.5));
      expect(tester.takeException(), isNull);
      await finish(tester);
    });
  }

  for (final window in const [Size(360, 740), Size(412, 915)]) {
    testWidgets('home and the companion have a scene of one height on '
        '$window', (tester) async {
      await start(tester, window);
      final home = tester.getRect(find.byType(DayScene).first);
      await tester.tap(find.byKey(const ValueKey('home-companion')));
      await settle(tester);
      final room = tester.getRect(find.byType(DayScene).last);
      expect(room.height, closeTo(home.height, 1));

      // One page at a time: no garden and no wardrobe until asked for.
      expect(find.byType(GardenSection), findsNothing);
      await tester.tap(find.byKey(const ValueKey('room-garden')));
      await settle(tester);
      expect(find.byType(GardenSection), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('room-closet')));
      await settle(tester);
      expect(find.byType(GardenSection), findsNothing);
      expect(find.text('Outfit'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await finish(tester);
    });
  }

  testWidgets('the mission and the day stand under the companion', (
    tester,
  ) async {
    await start(tester, const Size(412, 915));
    // The calendar stands at the far end of its row.
    expect(
      tester.getRect(find.widgetWithText(TextButton, 'Calendar')).right,
      412 - 16,
    );
    expect(find.byKey(const ValueKey('home-summary')), findsNothing);
    router.go(Routes.pet);
    await settle(tester);
    await tester.drag(find.byType(ListView).first, const Offset(0, -500));
    await settle(tester);

    expect(find.byType(MissionCard), findsOneWidget);
    expect(find.byType(SocialProgressSection), findsOneWidget);

    // The plan is folded away until it is asked for.
    expect(find.byType(CutbackSection), findsNothing);
    await tester.ensureVisible(find.text('A little less each week'));
    await settle(tester);
    await tester.tap(find.text('A little less each week'));
    await settle(tester);
    expect(find.byType(CutbackSection), findsOneWidget);
    await finish(tester);
  });

  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('large letters in $locale fit a narrow screen', (tester) async {
      await start(tester, const Size(344, 882), locale: locale, textScale: 1.3);
      final broken = <String>[];
      for (final MapEntry(key: screen, value: route) in _routes.entries) {
        router.go(route);
        await settle(tester);
        if (tester.takeException() case final error?) {
          broken.add('$screen: ${'$error'.split('\n').first}');
        }
      }
      expect(broken, isEmpty);
      await finish(tester);
    });
  }

  for (final MapEntry(key: name, value: window) in _windows.entries) {
    testWidgets('every screen fits on $name', (tester) async {
      await start(tester, window);
      final broken = <String>[];
      for (final MapEntry(key: screen, value: route) in _routes.entries) {
        router.go(route);
        await settle(tester);
        if (tester.takeException() != null) broken.add(screen);
      }
      expect(broken, isEmpty);
      await finish(tester);
    });
  }

  for (final window in const [
    Size(344, 882),
    Size(884, 640),
    Size(744, 1133),
  ]) {
    testWidgets('the walk-through fits on $window', (tester) async {
      await start(tester, window, isOnboarded: false);
      for (var step = 0; step < 2; step++) {
        final button = find.byType(FilledButton).last;
        expect(tester.getSize(button).width, lessThanOrEqualTo(560));
        await tester.tap(button);
        await settle(tester);
        expect(tester.takeException(), isNull, reason: 'step $step');
      }
      await finish(tester);
    });
  }

  group('the bar at the foot', () {
    final wallet = find.byKey(const ValueKey('bar-wallet'));
    final settings = find.byKey(const ValueKey('bar-settings'));
    final plus = find.byKey(const ValueKey('bar-add'));
    String path() =>
        router.routerDelegate.currentConfiguration.last.matchedLocation;

    testWidgets('stays in its place on the wallet and the settings', (
      tester,
    ) async {
      await start(tester, const Size(412, 915));
      final place = tester.getRect(plus);
      await tester.tap(wallet);
      await settle(tester);
      expect(find.byType(WalletScreen), findsOneWidget);
      expect(tester.getRect(plus), place);

      await tester.tap(settings);
      await settle(tester);
      expect(path(), Routes.settings);
      expect(find.byType(WalletScreen), findsNothing);
      expect(tester.getRect(plus), place);

      // The lit one leads back to today, not to the wallet.
      await tester.tap(settings);
      await settle(tester);
      expect(path(), Routes.home);
      expect(find.byType(DayScene), findsOneWidget);
      await finish(tester);
    });

    testWidgets('Back on it leads to today, with what was spent', (
      tester,
    ) async {
      await start(tester, const Size(412, 915));
      final home = tester.element(find.byType(DayScene)).read<HomeViewModel>();
      final before = home.spentToday;
      await tester.tap(settings);
      await settle(tester);
      await tester.tap(wallet);
      await settle(tester);
      await tester.tap(plus);
      await settle(tester);
      await tester.tap(find.byKey(const ValueKey('bar-expense')));
      await settle(tester);
      // Noted without leaving the wallet.
      await tester.enterText(find.byType(TextField).last, 'noodles 31000');
      await settle(tester);
      await tester.tap(find.widgetWithText(FilledButton, 'Add'));
      await settle(tester);
      expect(path(), Routes.wallet);
      expect(find.text('noodles'), findsWidgets);

      await tester.tap(find.byType(BackButton));
      await settle(tester, turns: 14);
      expect(path(), Routes.home);
      expect(home.spentToday, before + 31000);
      await finish(tester);
    });

    testWidgets('a to-do from the settings opens on today', (tester) async {
      await start(tester, const Size(412, 915));
      await tester.tap(settings);
      await settle(tester);
      await tester.tap(plus);
      await settle(tester);
      await tester.tap(find.byKey(const ValueKey('bar-todo')));
      await settle(tester);
      expect(path(), Routes.home);
      expect(find.byType(ItemSheet), findsOneWidget);
      await finish(tester);
    });
  });

  testWidgets('unfolding the phone puts the scene beside the list, and '
      'keeps the add menu open', (tester) async {
    await start(tester, const Size(412, 915));
    // Across the whole width and up behind the status bar.
    expect(tester.getTopLeft(find.byType(DayScene)), Offset.zero);
    expect(tester.getSize(find.byType(DayScene)).width, 412);

    await tester.tap(find.byKey(const Key('bar-add')));
    await settle(tester);
    resize(tester, const Size(884, 800));
    await settle(tester);

    expect(tester.takeException(), isNull);
    expect(find.byType(TwoPane), findsOneWidget);
    // The companion stays in sight next to the list.
    expect(find.byType(DayScene), findsOneWidget);
    expect(find.byKey(const Key('bar-todo')), findsOneWidget);
    await finish(tester);
  });
}
