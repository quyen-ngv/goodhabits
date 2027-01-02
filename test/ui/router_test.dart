import 'package:companion/data/repositories/access_repository.dart';
import 'package:companion/data/repositories/settings_repository.dart';
import 'package:companion/data/services/subscription_service.dart';
import 'package:companion/routing/router.dart';
import 'package:companion/routing/routes.dart';
import 'package:companion/ui/features/plan/view_models/plan_view_model.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Store extends NoSubscriptionService {
  @override
  bool get isConfigured => true;

  @override
  Future<bool> isPro() async => false;

  @override
  Future<PurchaseOutcome> buy(PlanPeriod period) async =>
      PurchaseOutcome.bought;
}

void main() {
  late DateTime now;
  late SettingsRepository settings;
  late PlanViewModel plan;
  late GoRouter router;

  setUp(() async {
    now = DateTime(2027, 1, 1, 9);
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    settings = SettingsRepository(preferences);
    plan = PlanViewModel(
      accessRepository: AccessRepository(preferences),
      subscriptionService: _Store(),
      isOnboardingDone: () => settings.isOnboardingDone,
      now: () => now,
    );
    router = createRouter(settings, plan);
  });

  tearDown(() {
    router.dispose();
    plan.dispose();
  });

  /// Where going to [location] ends up. Only the rules run: no screen is
  /// built, so none of what the screens need has to be there.
  Future<String> landing(WidgetTester tester, String location) async {
    await tester.pumpWidget(const SizedBox());
    final matches = await router.routeInformationParser
        .parseRouteInformationWithDependencies(
          RouteInformation(uri: Uri.parse(location)),
          tester.element(find.byType(SizedBox)),
        );
    expect(matches.isError, isFalse, reason: '$location is not a route');
    return matches.uri.toString();
  }

  Future<void> finishOnboarding() async {
    await settings.setOnboardingDone();
    await plan.refresh();
  }

  testWidgets('until the walk-through is done everything leads to it', (
    tester,
  ) async {
    for (final location in [
      Routes.home,
      Routes.settings,
      Routes.plan,
      Routes.focus,
      Routes.papers,
      Routes.onboarding,
    ]) {
      expect(await landing(tester, location), Routes.onboarding);
    }
  });

  testWidgets('an alarm can be tried out during the walk-through', (
    tester,
  ) async {
    expect(await landing(tester, Routes.alarmTest), Routes.alarmTest);
  });

  testWidgets('afterwards it is not shown again', (tester) async {
    await finishOnboarding();

    expect(await landing(tester, Routes.onboarding), Routes.home);
    expect(await landing(tester, Routes.home), Routes.home);
  });

  testWidgets('in the free days every screen opens', (tester) async {
    await finishOnboarding();

    for (final location in [
      Routes.settings,
      Routes.apps,
      Routes.wallet,
      Routes.papers,
      Routes.summary,
      Routes.week,
      Routes.cutback,
      Routes.pet,
      Routes.focus,
      Routes.calendar,
      Routes.notices,
      Routes.notes,
      Routes.plan,
      Routes.alarm(7),
      Routes.alarmTest,
      Routes.intercept('com.example.app'),
    ]) {
      expect(await landing(tester, location), location);
    }
  });

  group('with the free days over', () {
    setUp(() async {
      await finishOnboarding();
      now = DateTime(2027, 1, 10);
      expect(plan.isLocked, isTrue);
    });

    testWidgets('home gives way to the plans once', (tester) async {
      expect(await landing(tester, Routes.home), Routes.plan);
      expect(await landing(tester, Routes.home), Routes.home);
    });

    testWidgets('plans that were opened already do not come up again', (
      tester,
    ) async {
      expect(await landing(tester, Routes.plan), Routes.plan);
      expect(await landing(tester, Routes.home), Routes.home);
    });

    testWidgets('a focus session always leads to the plans', (tester) async {
      expect(await landing(tester, Routes.focus), Routes.plan);
      expect(await landing(tester, Routes.focus), Routes.plan);
    });

    testWidgets('what was saved, the alarm and the apps stay open', (
      tester,
    ) async {
      for (final location in [
        Routes.settings,
        Routes.apps,
        Routes.wallet,
        Routes.papers,
        Routes.summary,
        Routes.week,
        Routes.pet,
        Routes.calendar,
        Routes.notices,
        Routes.notes,
        Routes.alarm(7),
      ]) {
        expect(await landing(tester, location), location);
      }
    });

    testWidgets('a plan opens everything again', (tester) async {
      expect(await landing(tester, Routes.focus), Routes.plan);
      await plan.buy();

      expect(await landing(tester, Routes.focus), Routes.focus);
      expect(await landing(tester, Routes.home), Routes.home);
    });
  });
}
