import 'dart:async';

import 'package:companion/data/repositories/access_repository.dart';
import 'package:companion/data/repositories/credit_repository.dart';
import 'package:companion/data/services/assistant_service.dart';
import 'package:companion/data/services/subscription_service.dart';
import 'package:companion/domain/models/pet.dart';
import 'package:companion/l10n/app_localizations.dart';
import 'package:companion/routing/routes.dart';
import 'package:companion/ui/core/theme/app_theme.dart';
import 'package:companion/ui/features/plan/view_models/plan_view_model.dart';
import 'package:companion/ui/features/plan/views/credit_views.dart';
import 'package:companion/ui/features/plan/views/paywall_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Server implements CreditSource {
  final counts = StreamController<CreditCount>.broadcast();
  CreditStatus? status = (
    left: 42,
    limit: 60,
    proLimit: 400,
    resetsAt: DateTime(2027, 1, 2, 7),
  );
  final asked = <bool>[];

  @override
  Stream<CreditCount> get creditCounts => counts.stream;

  @override
  Future<CreditStatus?> loadCredits({bool fresh = false}) async {
    asked.add(fresh);
    return status;
  }
}

class _Store extends NoSubscriptionService {
  @override
  bool get isConfigured => true;

  @override
  Future<PurchaseOutcome> buy(PlanPeriod period) async =>
      PurchaseOutcome.bought;

  @override
  Future<List<PlanOffer>> offers() async => const [
    PlanOffer(
      period: PlanPeriod.yearly,
      price: '399.000 ₫',
      pricePerMonth: '33.250 ₫',
      savingPercent: 32,
      comparePrice: '588.000 ₫',
    ),
    PlanOffer(period: PlanPeriod.monthly, price: '49.000 ₫'),
  ];
}

void main() {
  late _Server server;
  late PlanViewModel plan;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    server = _Server();
    plan = PlanViewModel(
      accessRepository: AccessRepository(await SharedPreferences.getInstance()),
      subscriptionService: _Store(),
      isOnboardingDone: () => true,
    );
  });

  tearDown(() => plan.dispose());

  Future<void> tall(WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
  }

  Widget app({
    Locale locale = const Locale('en'),
    double textScale = 1,
    String at = '/',
  }) => ChangeNotifierProvider(
    create: (_) => CreditRepository(server),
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
      routerConfig: GoRouter(
        initialLocation: at,
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) =>
                const Scaffold(body: Row(children: [CreditPill()])),
          ),
          GoRoute(
            path: Routes.plan,
            builder: (_, _) => PaywallScreen(
              viewModel: plan,
              companionName: 'Momo',
              onClose: () {},
              progress: () async => const PetStats(),
            ),
          ),
        ],
      ),
    ),
  );

  testWidgets('the number follows each answer, and a tap opens the plans', (
    tester,
  ) async {
    await tall(tester);
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    expect(find.text('42'), findsOneWidget);

    server.counts.add((left: 41, limit: 60));
    await tester.pumpAndSettle();
    expect(find.text('41'), findsOneWidget);

    await tester.tap(find.byType(CreditPill));
    await tester.pumpAndSettle();
    expect(find.byType(PaywallScreen), findsOneWidget);
    expect(find.text('42 / 60'), findsOneWidget);
    expect(find.textContaining('400 a day'), findsOneWidget);
  });

  testWidgets('nothing is shown while the server cannot tell', (tester) async {
    server.status = null;
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    expect(find.byIcon(LucideIcons.zap), findsNothing);
  });

  testWidgets('buying a plan asks for its credits at once', (tester) async {
    await tall(tester);
    await tester.pumpWidget(app(at: Routes.plan));
    await tester.pumpAndSettle();
    expect(server.asked, [false]);

    server.status = (left: 399, limit: 400, proLimit: 400, resetsAt: null);
    await plan.buy();
    await tester.pumpAndSettle();
    expect(server.asked, [false, true]);
    expect(find.text('399 / 400'), findsOneWidget);
    expect(find.textContaining('a day'), findsNothing);
  });

  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('the plans fit a small phone with large letters in '
        '$locale', (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        app(locale: locale, textScale: 1.5, at: Routes.plan),
      );
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ListView).first, const Offset(0, -900));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
