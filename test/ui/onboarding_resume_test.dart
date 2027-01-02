import 'dart:convert';

import 'package:companion/config/features.dart';
import 'package:companion/data/repositories/access_repository.dart';
import 'package:companion/data/repositories/blocker_repository.dart';
import 'package:companion/data/repositories/settings_repository.dart';
import 'package:companion/data/services/database_service.dart';
import 'package:companion/data/services/subscription_service.dart';
import 'package:companion/domain/models/alarm_mission.dart';
import 'package:companion/domain/models/blocking.dart';
import 'package:companion/l10n/app_localizations.dart';
import 'package:companion/ui/core/theme/app_theme.dart';
import 'package:companion/ui/core/widgets/egg.dart';
import 'package:companion/ui/features/blocking/view_models/blocked_apps_view_model.dart';
import 'package:companion/ui/features/onboarding/views/onboarding_screen.dart';
import 'package:companion/ui/features/plan/view_models/plan_view_model.dart';
import 'package:companion/ui/features/settings/view_models/settings_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../fakes/fake_services.dart';

void main() {
  // The parts a model answers are hidden for now; they still have to work.
  setUp(() => Features.assistant = true);
  tearDown(() => Features.assistant = false);

  late SettingsRepository repository;
  late SettingsViewModel settings;
  late List<String> habits;
  var finished = 0;
  var allowsNotifications = true;
  late BlockedAppsViewModel apps;
  late FakeBlockerService blocker;

  setUpAll(sqfliteFfiInit);

  Future<void> pumpOnboarding(
    WidgetTester tester, {
    Map<String, Object?>? draft,
    Size size = const Size(420, 1100),
    double textScale = 1,
    List<BlockTarget> chosen = const [],
    String server = '',
  }) async {
    SharedPreferences.setMockInitialValues({
      'onboarding_draft': ?(draft == null ? null : jsonEncode(draft)),
    });
    final preferences = await SharedPreferences.getInstance();
    repository = SettingsRepository(preferences);
    await repository.setAssistantServerUrl(server);
    settings = SettingsViewModel(settingsRepository: repository);
    habits = [];
    finished = 0;
    blocker = FakeBlockerService(installed: chosen)
      ..blocked = {for (final app in chosen) app.package};
    // Left loading where no app is given: its page then shows a spinner.
    apps = BlockedAppsViewModel(
      blockerRepository: BlockerRepository(
        blockerService: blocker,
        databaseService: DatabaseService(
          factory: databaseFactoryFfi,
          path: inMemoryDatabasePath,
        ),
      ),
    );
    if (chosen.isNotEmpty) await tester.runAsync(apps.load);
    await tester.binding.setSurfaceSize(size);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            disableAnimations: true,
            textScaler: TextScaler.linear(textScale),
          ),
          child: child!,
        ),
        home: OnboardingScreen(
          settings: settings,
          apps: apps,
          plan: PlanViewModel(
            accessRepository: AccessRepository(preferences),
            subscriptionService: NoSubscriptionService(),
            isOnboardingDone: () => false,
            now: () => DateTime(2027, 1, 1, 9),
          ),
          onSeePlans: () {},
          onChooseKind: (_) async {},
          onAddHabit: (title, icon) async => habits.add(icon),
          onFinished: () => finished++,
          onSkipApps: () async => blocker.blocked = {},
          onAskNotifications: () async => allowsNotifications,
        ),
      ),
    );
    await tester.pump();
  }

  /// Lets a page turn. Some pages never settle: a spinner, a stirring egg.
  Future<void> turn(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
  }

  /// Takes the screen down and lets the timer of the stirring egg run out.
  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 2));
  }

  Map<String, Object?> savedDraft() =>
      jsonDecode(repository.onboardingDraft!) as Map<String, Object?>;

  testWidgets('opens on the page it was left at, with the answers given', (
    tester,
  ) async {
    await pumpOnboarding(
      tester,
      draft: {
        'step': 'plan',
        'kind': 'cat',
        'hatched': true,
        'areas': ['sleep'],
        'dropped': ['water'],
        'added': <String>[],
      },
    );
    final l10n = await AppLocalizations.delegate.load(const Locale('en'));

    expect(find.text(l10n.obPlanTitle), findsOneWidget);
    // Only what was picked is in the plan.
    expect(find.text(l10n.obHabitSleep), findsOneWidget);
    expect(find.text(l10n.obHabitMove), findsNothing);
  });

  testWidgets('turning pages is remembered and adds no habit', (tester) async {
    await pumpOnboarding(tester, draft: {'step': 'focus', 'kind': 'cat'});
    final l10n = await AppLocalizations.delegate.load(const Locale('en'));

    await tester.tap(find.text(l10n.next));
    await tester.pumpAndSettle();
    expect(savedDraft()['step'], 'egg');

    // Back and on again, as someone unsure would.
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.next));
    await tester.pumpAndSettle();

    expect(savedDraft()['step'], 'egg');
    expect(habits, isEmpty);
  });

  testWidgets('the habits are added once, at the end', (tester) async {
    await pumpOnboarding(tester, draft: {'step': 'ready', 'kind': 'cat'});
    final l10n = await AppLocalizations.delegate.load(const Locale('en'));

    await tester.tap(find.text(l10n.getStarted));
    await tester.pumpAndSettle();

    expect(habits, ['water', 'walk', 'book']);
    expect(finished, 1);
    expect(repository.isOnboardingDone, isTrue);
    expect(repository.onboardingDraft, isNull);
  });

  testWidgets('a habit added before the app was closed is not added again', (
    tester,
  ) async {
    await pumpOnboarding(
      tester,
      draft: {
        'step': 'ready',
        'kind': 'cat',
        'added': ['water'],
      },
    );
    final l10n = await AppLocalizations.delegate.load(const Locale('en'));

    await tester.tap(find.text(l10n.getStarted));
    await tester.pumpAndSettle();

    expect(habits, ['walk', 'book']);
  });

  testWidgets('what matters decides the companion, which hatches and is named '
      'on one page', (tester) async {
    await pumpOnboarding(tester);
    final l10n = await AppLocalizations.delegate.load(const Locale('en'));

    await tester.tap(find.text(l10n.getStarted));
    await turn(tester);
    await tester.tap(find.text(l10n.obAreaLearn));
    await turn(tester);
    await tester.tap(find.text(l10n.next));
    await turn(tester);

    expect(find.text(l10n.obMatchTitle('Lumi')), findsOneWidget);
    expect(find.text(l10n.obMatchLearn('Lumi')), findsOneWidget);

    await tester.tap(find.text(l10n.obEggCta));
    await turn(tester);
    FilledButton button() =>
        tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button().onPressed, isNull);
    expect(find.byType(TextField), findsNothing);

    for (var tap = 0; tap < 3; tap++) {
      await tester.tap(find.byType(Egg));
      await tester.pump(const Duration(milliseconds: 100));
    }
    await turn(tester);
    expect(button().onPressed, isNotNull);
    expect(find.text(l10n.obWorldLine), findsOneWidget);
    expect(find.widgetWithText(TextField, 'Lumi'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Bo');
    await tester.tap(find.text(l10n.next));
    await turn(tester);
    expect(find.text(l10n.obPlanTitle), findsOneWidget);
    expect(settings.companionName, 'Bo');
    expect(savedDraft()['kind'], 'fox');
    await close(tester);
  });

  testWidgets('an egg chosen by hand stays when the answers change', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpOnboarding(
      tester,
      draft: {
        'step': 'egg',
        'kind': 'fox',
        'picked': false,
        'name': null,
        'areas': ['learn'],
      },
    );
    final l10n = await AppLocalizations.delegate.load(const Locale('en'));
    expect(find.text(l10n.obMatchTitle('Lumi')), findsOneWidget);

    tester.semantics.tap(find.semantics.byLabel(l10n.petKindCat));
    await turn(tester);
    expect(find.text(l10n.obEggTitle), findsOneWidget);

    await tester.tap(find.byTooltip('Back'));
    await turn(tester);
    await tester.tap(find.text(l10n.obAreaLearn));
    await turn(tester);
    await tester.tap(find.text(l10n.obAreaMove));
    await turn(tester);
    await tester.tap(find.text(l10n.next));
    await turn(tester);

    expect(savedDraft()['kind'], 'cat');
    expect(find.text(l10n.obEggTitle), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('going on from the name page, which says what is sent, turns '
      'the assistant on', (tester) async {
    const draft = {
      'step': 'hatch',
      'kind': 'cat',
      'picked': true,
      'hatched': true,
      'name': null,
    };
    final l10n = await AppLocalizations.delegate.load(const Locale('en'));
    await pumpOnboarding(
      tester,
      draft: draft,
      size: const Size(320, 568),
      textScale: 2,
      server: 'https://example.test',
    );
    await tester.enterText(find.byType(TextField), 'Bo');
    await tester.pump();
    expect(find.text(l10n.aiOnNote('Bo')), findsOneWidget);
    expect(repository.allowsAssistant, isNull);
    await tester.tap(find.text(l10n.next));
    await turn(tester);
    expect(repository.allowsAssistant, isTrue);
    await close(tester);

    // Without a server nothing is sent, so nothing is said or allowed.
    await pumpOnboarding(tester, draft: draft);
    expect(find.textContaining('Anthropic'), findsNothing);
    await tester.tap(find.text(l10n.next));
    await turn(tester);
    expect(repository.allowsAssistant, isNull);
    await close(tester);
  });

  testWidgets('a screen reader can hatch the egg', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpOnboarding(
      tester,
      draft: {'step': 'hatch', 'kind': 'cat', 'picked': true, 'name': null},
    );
    final l10n = await AppLocalizations.delegate.load(const Locale('en'));

    for (var tap = 0; tap < 3; tap++) {
      tester.semantics.tap(find.semantics.byLabel(l10n.petKindCat));
      await tester.pump(const Duration(milliseconds: 100));
    }
    await turn(tester);

    expect(savedDraft()['hatched'], isTrue);
    expect(find.widgetWithText(TextField, 'Miso'), findsOneWidget);
    semantics.dispose();
    await close(tester);
  });

  testWidgets('"later" on the plan adds no habit, and the hours are turned '
      'into days only once given', (tester) async {
    await pumpOnboarding(
      tester,
      draft: {'step': 'plan', 'kind': 'cat', 'hatched': true},
    );
    final l10n = await AppLocalizations.delegate.load(const Locale('en'));

    await tester.tap(find.text(l10n.notNow));
    await turn(tester);
    expect(find.text(l10n.appsTitle), findsOneWidget);

    // Coming back shows the plan again.
    await tester.tap(find.byTooltip('Back'));
    await turn(tester);
    expect(find.text(l10n.obHabitWater), findsOneWidget);
    // Past the plan, the apps and the permissions.
    for (var page = 0; page < 3; page++) {
      await tester.tap(find.text(l10n.notNow));
      await turn(tester);
    }
    expect(find.text(l10n.obTimeAsk), findsOneWidget);
    expect(
      tester
          .widgetList<ChoiceChip>(find.byType(ChoiceChip))
          .where((chip) => chip.selected),
      isEmpty,
    );
    await tester.tap(find.widgetWithText(ChoiceChip, '4'));
    await turn(tester);
    expect(find.text(l10n.obTimeYear(61)), findsOneWidget);
    expect(savedDraft()['hours'], 4);

    await tester.tap(find.text(l10n.next));
    await turn(tester);
    await tester.tap(find.text(l10n.next));
    await turn(tester);
    await tester.tap(find.text(l10n.getStarted));
    await turn(tester);
    expect(habits, isEmpty);
    expect(finished, 1);
  });

  testWidgets('"later" on the alarm keeps the way it was', (tester) async {
    await pumpOnboarding(
      tester,
      draft: {
        'step': 'alarm',
        'kind': 'cat',
        'hatched': true,
        'areas': ['sleep'],
      },
    );
    final l10n = await AppLocalizations.delegate.load(const Locale('en'));

    await tester.tap(
      find.byKey(ValueKey('ob-mission-${AlarmMission.shake.index}')),
    );
    await turn(tester);
    await tester.tap(find.text(l10n.notNow));
    await turn(tester);

    expect(find.text(l10n.appsTitle), findsOneWidget);
    expect(repository.alarmMission, isNull);
  });

  testWidgets('"later" on the apps leaves none chosen', (tester) async {
    await pumpOnboarding(
      tester,
      draft: {'step': 'apps', 'kind': 'cat', 'hatched': true},
      chosen: const [
        BlockTarget(
          package: 'com.instagram.android',
          label: 'Instagram',
          isTempting: true,
        ),
      ],
    );
    final l10n = await AppLocalizations.delegate.load(const Locale('en'));

    // Reading the list again goes through the real database.
    await tester.runAsync(() async {
      await tester.tap(find.text(l10n.notNow));
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await turn(tester);

    expect(blocker.blocked, isEmpty);
    expect(apps.chosen, isEmpty);
    expect(find.text(l10n.obPermTitle), findsOneWidget);
  });

  testWidgets('each permission is asked on its own page, and ticked off', (
    tester,
  ) async {
    await pumpOnboarding(
      tester,
      draft: {'step': 'permission', 'kind': 'cat', 'hatched': true},
    );
    final l10n = await AppLocalizations.delegate.load(const Locale('en'));
    expect(find.text(l10n.permissionTitle), findsOneWidget);
    expect(find.text(l10n.permNotifyTitle), findsOneWidget);

    // Refused first: the page says so and can be asked again.
    allowsNotifications = false;
    await tester.ensureVisible(find.text(l10n.permAllow));
    await tester.tap(find.text(l10n.permAllow));
    await tester.pump();
    expect(find.text(l10n.permNotifyOff), findsOneWidget);
    allowsNotifications = true;
    await tester.ensureVisible(find.text(l10n.permAllow));
    await tester.tap(find.text(l10n.permAllow));
    await tester.pump();
    expect(find.text(l10n.permAllow), findsNothing);
    expect(find.text(l10n.permGranted), findsOneWidget);

    await tester.tap(find.text(l10n.next));
    await turn(tester);
    expect(find.text(l10n.obTimeAsk), findsOneWidget);
  });

  for (final (old, now) in [('tour', 'focus'), ('name', 'hatch')]) {
    testWidgets('a draft left at the old page "$old" opens at "$now"', (
      tester,
    ) async {
      await pumpOnboarding(
        tester,
        draft: {'step': old, 'kind': 'cat', 'hatched': true},
      );
      final l10n = await AppLocalizations.delegate.load(const Locale('en'));

      final title = switch (now) {
        'focus' => l10n.obFocusAsk,
        _ => l10n.obNameWhat,
      };
      expect(find.text(title), findsOneWidget);
    });
  }

  testWidgets('every page fits a small phone with letters twice as big', (
    tester,
  ) async {
    // The trial page has a test of its own.
    for (final step in [
      'welcome',
      'focus',
      'egg',
      'hatch',
      'plan',
      'alarm',
      'apps',
      'permission',
      'time',
      'ready',
    ]) {
      await pumpOnboarding(
        tester,
        draft: {
          'step': step,
          'kind': 'cat',
          'hatched': true,
          'areas': ['sleep', 'focus'],
          'hours': 6,
        },
        size: const Size(360, 640),
        textScale: 2,
      );
      await turn(tester);
      expect(tester.takeException(), isNull, reason: step);
      await close(tester);
    }
  });
}
