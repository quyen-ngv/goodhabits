import 'dart:async';
import 'dart:convert';

import 'package:companion/data/repositories/access_repository.dart';
import 'package:companion/data/repositories/blocker_repository.dart';
import 'package:companion/data/repositories/settings_repository.dart';
import 'package:companion/data/services/database_service.dart';
import 'package:companion/data/services/subscription_service.dart';
import 'package:companion/domain/models/blocking.dart';
import 'package:companion/domain/models/pet.dart';
import 'package:companion/l10n/app_localizations.dart';
import 'package:companion/ui/core/theme/app_theme.dart';
import 'package:companion/ui/core/widgets/app_toast.dart';
import 'package:companion/ui/features/blocking/view_models/blocked_apps_view_model.dart';
import 'package:companion/ui/features/onboarding/views/onboarding_screen.dart';
import 'package:companion/ui/features/plan/view_models/plan_view_model.dart';
import 'package:companion/ui/features/plan/views/paywall_screen.dart';
import 'package:companion/ui/features/plan/views/plan_tiles.dart';
import 'package:companion/ui/features/settings/view_models/settings_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../fakes/fake_services.dart';

const _yearly = PlanOffer(
  period: PlanPeriod.yearly,
  price: r'$39.99',
  pricePerMonth: r'$3.33',
  savingPercent: 33,
  comparePrice: r'$59.88',
);
const _monthly = PlanOffer(period: PlanPeriod.monthly, price: r'$4.99');

class _Store extends NoSubscriptionService {
  bool pro = false;

  /// What the store answers when asked for the plans; null is no answer.
  List<PlanOffer>? onSale = const [_yearly, _monthly];

  /// Holds the answer back while it is not null.
  Completer<void>? gate;
  PurchaseOutcome outcome = PurchaseOutcome.bought;
  final bought = <PlanPeriod>[];

  @override
  bool get isConfigured => true;

  @override
  Future<bool> isPro() async => pro;

  @override
  Future<List<PlanOffer>> offers() async {
    await gate?.future;
    return onSale ?? (throw Exception('no connection'));
  }

  @override
  Future<PurchaseOutcome> buy(PlanPeriod period) async {
    bought.add(period);
    if (outcome == PurchaseOutcome.bought) pro = true;
    return outcome;
  }
}

void main() {
  late DateTime now;
  late SharedPreferences preferences;
  late _Store store;
  late AppLocalizations l10n;

  setUpAll(sqfliteFfiInit);

  setUp(() async {
    now = DateTime(2027, 1, 1, 9);
    SharedPreferences.setMockInitialValues({});
    preferences = await SharedPreferences.getInstance();
    store = _Store();
    l10n = await AppLocalizations.delegate.load(const Locale('en'));
  });

  tearDown(AppToast.dismiss);

  PlanViewModel buildPlan({bool isOnboardingDone = true}) {
    final plan = PlanViewModel(
      accessRepository: AccessRepository(preferences),
      subscriptionService: store,
      isOnboardingDone: () => isOnboardingDone,
      now: () => now,
    );
    addTearDown(plan.dispose);
    return plan;
  }

  Widget app(
    Widget home, {
    Locale locale = const Locale('en'),
    double textScale = 1,
    bool isStill = true,
    ThemeData? theme,
  }) => MaterialApp(
    theme: theme ?? AppTheme.light,
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(
        disableAnimations: isStill,
        textScaler: TextScaler.linear(textScale),
      ),
      child: child!,
    ),
    home: home,
  );

  group('the plans', () {
    Future<void> pumpPaywall(
      WidgetTester tester,
      PlanViewModel plan, {
      VoidCallback? onClose,
      PetStats? stats,
    }) async {
      await tester.binding.setSurfaceSize(const Size(420, 1700));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        app(
          PaywallScreen(
            viewModel: plan,
            companionName: 'Momo',
            onClose: onClose ?? () {},
            progress: stats == null ? null : () async => stats,
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
    }

    PlanBuyButton buyButton(WidgetTester tester) =>
        tester.widget<PlanBuyButton>(find.byType(PlanBuyButton));

    testWidgets('while the store has not answered there is no price and '
        'nothing to buy', (tester) async {
      store.gate = Completer<void>();
      await pumpPaywall(tester, buildPlan());

      expect(find.text(l10n.planLoading), findsOneWidget);
      expect(find.byType(PlanTiles), findsNothing);
      expect(find.textContaining(r'$'), findsNothing);
      expect(buyButton(tester).onPressed, isNull);

      store.gate!.complete();
      await tester.pump();
      await tester.pump();
      expect(find.byType(PlanTiles), findsOneWidget);
      expect(buyButton(tester).onPressed, isNotNull);
    });

    testWidgets('when the prices cannot be had, "try again" asks once more', (
      tester,
    ) async {
      store.onSale = null;
      await pumpPaywall(tester, buildPlan());

      expect(find.text(l10n.planPricesFailed), findsOneWidget);
      expect(find.textContaining(r'$'), findsNothing);
      expect(buyButton(tester).onPressed, isNull);

      store.onSale = const [_yearly, _monthly];
      await tester.tap(find.text(l10n.planRetry));
      await tester.pump();
      await tester.pump();

      expect(find.text(l10n.planPricesFailed), findsNothing);
      expect(find.byType(PlanTiles), findsOneWidget);
    });

    testWidgets('both plans are shown; the yearly one with what twelve '
        'months would cost and the saving', (tester) async {
      await pumpPaywall(tester, buildPlan());

      expect(find.text(l10n.planPopular), findsOneWidget);
      expect(find.text(l10n.planPerMonth(r'$3.33')), findsOneWidget);
      expect(find.text(l10n.planPerYear(r'$39.99')), findsOneWidget);
      expect(find.text(r'$59.88'), findsOneWidget);
      expect(find.text(l10n.planSave(33)), findsOneWidget);
      expect(find.text(l10n.planPerMonth(r'$4.99')), findsOneWidget);
      expect(
        tester.widget<Text>(find.text(r'$59.88')).style?.decoration,
        TextDecoration.lineThrough,
      );
      // The price and the day it is charged are said under the button.
      expect(
        find.text(l10n.planNoteNow(l10n.planPerYear(r'$39.99'))),
        findsOneWidget,
      );
    });

    testWidgets('choosing monthly changes the button and what is bought', (
      tester,
    ) async {
      final plan = buildPlan();
      await pumpPaywall(tester, plan);
      expect(buyButton(tester).label, l10n.planContinueYearly);

      await tester.tap(find.text(l10n.planMonthly));
      await tester.pump();

      expect(plan.selected, PlanPeriod.monthly);
      expect(buyButton(tester).label, l10n.planContinueMonthly);
      expect(
        find.text(l10n.planNoteNow(l10n.planPerMonth(r'$4.99'))),
        findsOneWidget,
      );

      await tester.tap(find.byType(PlanBuyButton));
      await tester.pump();
      await tester.pump();
      expect(store.bought, [PlanPeriod.monthly]);
    });

    testWidgets('free days from the store are named on the button, with '
        'the day of the first charge under it', (tester) async {
      store.onSale = const [
        PlanOffer(
          period: PlanPeriod.yearly,
          price: r'$39.99',
          pricePerMonth: r'$3.33',
          trialDays: 7,
        ),
        _monthly,
      ];
      await pumpPaywall(tester, buildPlan());

      expect(buyButton(tester).label, l10n.planStartFree(7));
      expect(
        find.text(
          l10n.planNoteTrial(
            7,
            planChargeDate(l10n, 7),
            l10n.planPerYear(r'$39.99'),
          ),
        ),
        findsOneWidget,
      );

      // The monthly plan has none, so nothing free is promised for it.
      await tester.tap(find.text(l10n.planMonthly));
      await tester.pump();
      expect(buyButton(tester).label, l10n.planContinueMonthly);
    });

    testWidgets('with a plan there is nothing to buy, and a way to manage '
        'or cancel it', (tester) async {
      store.pro = true;
      final plan = buildPlan();
      await plan.refresh();
      await pumpPaywall(tester, plan);

      expect(find.text(l10n.planPro), findsOneWidget);
      expect(find.text(l10n.planManage), findsOneWidget);
      expect(find.byType(PlanTiles), findsNothing);
      expect(find.byType(PlanBuyButton), findsNothing);
    });

    testWidgets('after the free days it can still be closed', (tester) async {
      final plan = buildPlan();
      await plan.refresh();
      now = now.add(const Duration(days: 10));
      expect(plan.isLocked, isTrue);
      var closed = 0;
      await pumpPaywall(tester, plan, onClose: () => closed++);

      expect(find.text(l10n.planTrialOver), findsOneWidget);
      await tester.tap(find.byTooltip('Close'));
      expect(closed, 1);
    });

    testWidgets('numbers are shown once there is something to show, and '
        'promises before', (tester) async {
      await pumpPaywall(tester, buildPlan());
      expect(find.text(l10n.planHeroPause), findsOneWidget);
      expect(find.text(l10n.planStatWalks), findsNothing);

      await tester.pumpWidget(const SizedBox());
      await pumpPaywall(
        tester,
        buildPlan(),
        stats: const PetStats(walkAways: 12, itemsDone: 40),
      );
      expect(find.text(l10n.planHeroPause), findsNothing);
      expect(find.text('12'), findsOneWidget);
      expect(find.text(l10n.planStatWalks), findsOneWidget);
      expect(find.text('40'), findsOneWidget);
      // What was never done is left out rather than shown as a zero.
      expect(find.text(l10n.planStatQuiet), findsNothing);
    });

    for (final (name, textScale, isStill, theme) in [
      ('a narrow phone', 1.0, false, AppTheme.light),
      ('big letters', 1.5, false, AppTheme.dark),
      ('no motion', 1.5, true, AppTheme.light),
    ]) {
      testWidgets('every language fits with $name', (tester) async {
        tester.view.physicalSize = const Size(320, 640);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        store.onSale = const [
          PlanOffer(
            period: PlanPeriod.yearly,
            price: '1.999.000 ₫',
            pricePerMonth: '166.583 ₫',
            savingPercent: 33,
            comparePrice: '2.988.000 ₫',
            trialDays: 3,
          ),
          PlanOffer(period: PlanPeriod.monthly, price: '249.000 ₫'),
        ];
        final plan = buildPlan();
        await plan.loadOffers();

        for (final locale in AppLocalizations.supportedLocales) {
          await tester.pumpWidget(
            app(
              PaywallScreen(
                key: ValueKey(locale),
                viewModel: plan,
                companionName: 'Momo',
                onClose: () {},
                progress: () async =>
                    const PetStats(walkAways: 128, quietDays: 9, blooms: 3),
              ),
              locale: locale,
              textScale: textScale,
              isStill: isStill,
              theme: theme,
            ),
          );
          await tester.pump(const Duration(milliseconds: 300));
          expect(tester.takeException(), isNull, reason: 'language $locale');

          // The plans are near the top; large letters push them down a bit.
          for (
            var nudge = 0;
            nudge < 5 && find.byType(PlanTiles).evaluate().isEmpty;
            nudge++
          ) {
            await tester.drag(
              find.byType(ListView),
              const Offset(0, -150),
              warnIfMissed: false,
            );
            await tester.pump(const Duration(milliseconds: 300));
          }
          expect(find.byType(PlanTiles), findsOneWidget);

          // Down to the end: what is below is built only once it is near.
          for (var swipe = 0; swipe < 4; swipe++) {
            await tester.drag(
              find.byType(ListView),
              const Offset(0, -2000),
              warnIfMissed: false,
            );
            await tester.pump(const Duration(milliseconds: 300));
          }
          expect(tester.takeException(), isNull, reason: 'language $locale');
        }
        await tester.pumpWidget(const SizedBox());
      });
    }
  });

  group('the free days in the walk-through', () {
    late BlockedAppsViewModel apps;
    late SettingsViewModel settings;

    Future<void> pumpTrialStep(
      WidgetTester tester, {
      List<BlockTarget> installed = const [],
      SubscriptionService? subscriptions,
    }) async {
      SharedPreferences.setMockInitialValues({
        'onboarding_draft': jsonEncode({'step': 'trial', 'kind': 'cat'}),
      });
      preferences = await SharedPreferences.getInstance();
      settings = SettingsViewModel(
        settingsRepository: SettingsRepository(preferences),
      );
      await tester.runAsync(() async {
        apps = BlockedAppsViewModel(
          blockerRepository: BlockerRepository(
            blockerService: FakeBlockerService(installed: installed)
              ..blocked = {for (final app in installed) app.package},
            databaseService: DatabaseService(
              factory: databaseFactoryFfi,
              path: inMemoryDatabasePath,
            ),
          ),
        );
        if (installed.isNotEmpty) await apps.load();
      });
      final plan = PlanViewModel(
        accessRepository: AccessRepository(preferences),
        subscriptionService: subscriptions ?? store,
        isOnboardingDone: () => false,
        now: () => now,
      );
      addTearDown(plan.dispose);
      await tester.binding.setSurfaceSize(const Size(420, 1100));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        app(
          OnboardingScreen(
            settings: settings,
            apps: apps,
            plan: plan,
            onSeePlans: () {},
            onChooseKind: (_) async {},
            onAddHabit: (_, _) async {},
            onFinished: () {},
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
    }

    const withTrial = [
      PlanOffer(
        period: PlanPeriod.yearly,
        price: r'$39.99',
        pricePerMonth: r'$3.33',
        savingPercent: 33,
        trialDays: 3,
      ),
      _monthly,
    ];

    testWidgets('the headline names the companion and the apps picked', (
      tester,
    ) async {
      await pumpTrialStep(
        tester,
        installed: const [
          BlockTarget(
            package: 'com.instagram.android',
            label: 'Instagram',
            isTempting: true,
            isSocial: true,
          ),
          BlockTarget(
            package: 'com.zhiliaoapp.musically',
            label: 'TikTok',
            isTempting: true,
            isSocial: true,
          ),
          BlockTarget(
            package: 'com.google.android.youtube',
            label: 'YouTube',
            isTempting: true,
          ),
        ],
      );
      final picked = [for (final app in apps.chosen) app.label];
      expect(picked, hasLength(3));

      // No more than two are said.
      expect(
        find.text(
          l10n.obOfferTitleApps(
            settings.companionName,
            l10n.obOfferTwo(picked[0], picked[1]),
          ),
        ),
        findsOneWidget,
      );
      expect(find.textContaining(picked[2]), findsNothing);
    });

    testWidgets('with no app picked the headline still says what it is for', (
      tester,
    ) async {
      await pumpTrialStep(tester);

      expect(
        find.text(l10n.obOfferTitle(settings.companionName)),
        findsOneWidget,
      );
    });

    testWidgets('"not now" goes on without buying', (tester) async {
      store.onSale = withTrial;
      await pumpTrialStep(tester);

      expect(find.text(l10n.planStartFree(3)), findsOneWidget);
      // The first charge has its day and its price.
      expect(
        find.text(l10n.obOfferCharge(planChargeDate(l10n, 3))),
        findsOneWidget,
      );
      expect(find.textContaining(r'$39.99'), findsWidgets);

      await tester.tap(find.text(l10n.notNow));
      await tester.pumpAndSettle();

      expect(store.bought, isEmpty);
      expect(
        find.text(l10n.obReadyTitle(settings.companionName)),
        findsOneWidget,
      );
    });

    testWidgets('the button starts the free days through the store and '
        'goes on', (tester) async {
      store.onSale = withTrial;
      await pumpTrialStep(tester);

      await tester.tap(find.byType(PlanBuyButton));
      await tester.pumpAndSettle();

      expect(store.bought, [PlanPeriod.yearly]);
      expect(
        find.text(l10n.obReadyTitle(settings.companionName)),
        findsOneWidget,
      );
    });

    testWidgets('backing out of the store sheet stays on the page', (
      tester,
    ) async {
      store
        ..onSale = withTrial
        ..outcome = PurchaseOutcome.cancelled;
      await pumpTrialStep(tester);

      await tester.tap(find.byType(PlanBuyButton));
      await tester.pumpAndSettle();

      expect(store.bought, hasLength(1));
      expect(find.text(l10n.planStartFree(3)), findsOneWidget);
    });

    testWidgets('a purchase that fails says so and stays on the page', (
      tester,
    ) async {
      store
        ..onSale = withTrial
        ..outcome = PurchaseOutcome.failed;
      await pumpTrialStep(tester);

      await tester.tap(find.byType(PlanBuyButton));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text(l10n.planFailed), findsOneWidget);
      expect(find.text(l10n.planStartFree(3)), findsOneWidget);
    });

    testWidgets('without free days from the store nothing free is promised: '
        'the button only goes on', (tester) async {
      await pumpTrialStep(tester);

      expect(find.byType(PlanBuyButton), findsNothing);
      expect(find.text(l10n.notNow), findsNothing);
      expect(find.text(l10n.obOfferChoose(3)), findsOneWidget);

      await tester.tap(find.text(l10n.next));
      await tester.pumpAndSettle();

      expect(store.bought, isEmpty);
      expect(
        find.text(l10n.obReadyTitle(settings.companionName)),
        findsOneWidget,
      );
    });

    testWidgets('with no store the prices say they could not be loaded', (
      tester,
    ) async {
      await pumpTrialStep(tester, subscriptions: NoSubscriptionService());

      expect(find.text(l10n.planPricesFailed), findsOneWidget);
      expect(find.text(l10n.planRetry), findsOneWidget);
      expect(find.text(l10n.next), findsOneWidget);
    });

    testWidgets('every language fits a narrow phone with big letters', (
      tester,
    ) async {
      store.onSale = withTrial;
      await pumpTrialStep(tester);
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.binding.setSurfaceSize(null);
      final plan = tester
          .widget<OnboardingScreen>(find.byType(OnboardingScreen))
          .plan;

      for (final locale in AppLocalizations.supportedLocales) {
        for (final textScale in [1.0, 1.5]) {
          await tester.pumpWidget(
            app(
              OnboardingScreen(
                key: ValueKey((locale, textScale)),
                settings: settings,
                apps: apps,
                plan: plan,
                onSeePlans: () {},
                onChooseKind: (_) async {},
                onAddHabit: (_, _) async {},
                onFinished: () {},
              ),
              locale: locale,
              textScale: textScale,
              isStill: textScale == 1,
              theme: textScale == 1 ? AppTheme.light : AppTheme.dark,
            ),
          );
          await tester.pump(const Duration(milliseconds: 300));
          await tester.pump(const Duration(seconds: 3));
          expect(
            tester.takeException(),
            isNull,
            reason: 'language $locale at $textScale',
          );
        }
      }
      await tester.pumpWidget(const SizedBox());
    });
  });
}
