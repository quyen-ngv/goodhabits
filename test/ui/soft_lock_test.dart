import 'package:companion/data/repositories/access_repository.dart';
import 'package:companion/data/repositories/blocker_repository.dart';
import 'package:companion/data/services/database_service.dart';
import 'package:companion/data/services/subscription_service.dart';
import 'package:companion/routing/routes.dart';
import 'package:companion/ui/features/plan/plan_gate.dart';
import 'package:companion/ui/features/plan/view_models/plan_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../fakes/fake_services.dart';

class _Store extends NoSubscriptionService {
  bool pro = false;

  @override
  bool get isConfigured => true;

  @override
  Future<bool> isPro() async => pro;
}

void main() {
  late DateTime now;
  late _Store store;
  late PlanViewModel plan;

  setUp(() async {
    now = DateTime(2027, 1, 1, 9);
    SharedPreferences.setMockInitialValues({});
    store = _Store();
    plan = PlanViewModel(
      accessRepository: AccessRepository(await SharedPreferences.getInstance()),
      subscriptionService: store,
      isOnboardingDone: () => true,
      now: () => now,
    );
    await plan.refresh();
  });

  tearDown(() => plan.dispose());

  /// A page with one button that makes something, behind the gate.
  Future<List<String>> pumpGate(WidgetTester tester) async {
    final made = <String>[];
    final router = GoRouter(
      routes: [
        GoRoute(
          path: Routes.home,
          builder: (context, state) => Scaffold(
            body: TextButton(
              onPressed: () {
                if (mayAdd(context)) made.add('made');
              },
              child: const Text('add'),
            ),
          ),
        ),
        GoRoute(
          path: Routes.plan,
          builder: (context, state) => const Scaffold(body: Text('plans')),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ChangeNotifierProvider<PlanViewModel>.value(
        value: plan,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    return made;
  }

  testWidgets('during the free days new things can be made', (tester) async {
    final made = await pumpGate(tester);
    await tester.tap(find.text('add'));
    await tester.pumpAndSettle();
    expect(made, ['made']);
    expect(find.text('plans'), findsNothing);
  });

  testWidgets('with the free days over, adding opens the plans instead', (
    tester,
  ) async {
    now = DateTime(2027, 1, 10);
    final made = await pumpGate(tester);
    await tester.tap(find.text('add'));
    await tester.pumpAndSettle();
    expect(made, isEmpty);
    expect(find.text('plans'), findsOneWidget);

    // What is behind the plans can still be gone back to.
    final NavigatorState navigator = tester.state(find.byType(Navigator));
    navigator.pop();
    await tester.pumpAndSettle();
    expect(find.text('add'), findsOneWidget);
  });

  testWidgets('a page without a plan above it is never held back', (
    tester,
  ) async {
    var made = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () {
              if (mayAdd(context)) made++;
            },
            child: const Text('add'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('add'));
    expect(made, 1);
  });

  test('the blocker is told to stop once, and to start again', () async {
    final service = FakeBlockerService();
    sqfliteFfiInit();
    final database = DatabaseService(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
    addTearDown(database.close);
    final blocker = BlockerRepository(
      blockerService: service,
      databaseService: database,
    );
    await blocker.setSuspended(true);
    expect(service.isSuspended, isTrue);
    service.isSuspended = false;
    // Nothing changed: the platform is not asked again.
    await blocker.setSuspended(true);
    expect(service.isSuspended, isFalse);
    await blocker.setSuspended(false);
    await blocker.setSuspended(true);
    expect(service.isSuspended, isTrue);
  });
}
