import 'dart:async';

import 'package:companion/data/repositories/blocker_repository.dart';
import 'package:companion/data/repositories/cutback_repository.dart';
import 'package:companion/data/repositories/garden_repository.dart';
import 'package:companion/data/repositories/pet_repository.dart';
import 'package:companion/data/services/database_service.dart';
import 'package:companion/domain/models/blocking.dart';
import 'package:companion/l10n/app_localizations.dart';
import 'package:companion/ui/core/theme/app_theme.dart';
import 'package:companion/ui/features/cutback/view_models/cutback_view_model.dart';
import 'package:companion/ui/features/cutback/views/cutback_section.dart';
import 'package:companion/ui/features/pet/view_models/pet_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../fakes/fake_services.dart';

void main() {
  const instagram = 'com.instagram.android';
  late DateTime now;
  late FakeBlockerService service;
  late DatabaseService database;
  late BlockerRepository blocker;
  late CutbackRepository cutback;
  late SharedPreferences preferences;

  setUpAll(sqfliteFfiInit);

  setUp(() async {
    now = DateTime(2026, 3, 1, 9);
    service = FakeBlockerService(
      installed: const [BlockTarget(package: instagram, label: 'Instagram')],
    )..blocked = {instagram};
    database = DatabaseService(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
    blocker = BlockerRepository(
      blockerService: service,
      databaseService: database,
      clock: () => now,
    );
    SharedPreferences.setMockInitialValues({});
    preferences = await SharedPreferences.getInstance();
    cutback = CutbackRepository(
      preferences: preferences,
      blockerRepository: blocker,
      clock: () => now,
    );
  });

  tearDown(() async {
    cutback.dispose();
    await database.close();
  });

  /// [minutes] a day on the one app, on each of the last ten days.
  void use(int minutes) => service.usageOf = (from, to) => {
    instagram: now.difference(from).inDays > 10 ? 0 : minutes * 60,
  };

  group('the plan', () {
    test('knows the days from before the app was there', () async {
      use(130);
      expect(await blocker.usualMinutes(), 130);

      await cutback.start(usual: 130, target: 65, isGuess: false);
      final plan = (await cutback.load())!;
      expect(plan.number, 1);
      expect(plan.today.goal, 120);
      expect(plan.today.used, 130);
    });

    test('knows nothing without the permission to measure', () async {
      expect(await blocker.usualMinutes(), isNull);
      await cutback.start(usual: 120, target: 60, isGuess: true);
      await blocker.continueTo(instagram, minutes: 15);

      expect((await cutback.load())!.today.used, isNull);
    });

    test('goes on from today\'s goal to another target', () async {
      await cutback.start(usual: 120, target: 60, isGuess: false);
      var told = 0;
      cutback.addListener(() => told++);

      await cutback.changeTarget(30);
      final plan = (await cutback.load())!.cutback;
      expect((plan.usual, plan.from, plan.target), (120, 110, 30));

      await cutback.stop();
      expect(await cutback.load(), isNull);
      expect(told, 2);
    });
  });

  Future<CutbackViewModel> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 5000);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    final viewModel = CutbackViewModel(
      cutbackRepository: cutback,
      blockerRepository: blocker,
    );
    addTearDown(viewModel.dispose);
    final garden = SqliteGardenRepository(databaseService: database);
    final pets = PetViewModel(
      petRepository: PetRepository(
        preferences: preferences,
        databaseService: database,
        gardenRepository: garden,
        blockerRepository: blocker,
        cutbackRepository: cutback,
      ),
      gardenRepository: garden,
      cutbackRepository: cutback,
      clock: () => now,
    );
    addTearDown(pets.dispose);
    await tester.runAsync(pets.load);
    await tester.runAsync(viewModel.load);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child!,
        ),
        home: Scaffold(
          body: ListView(
            children: [
              ListenableBuilder(
                listenable: pets,
                builder: (context, _) => MissionCard(pet: pets.pet),
              ),
              CutbackSection(viewModel: viewModel, onChooseApps: () async {}),
            ],
          ),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    return viewModel;
  }

  /// Taps and waits until [viewModel] has read the plan again.
  Future<void> tap(
    WidgetTester tester,
    String key,
    CutbackViewModel viewModel,
  ) async {
    await tester.runAsync(() async {
      final updated = Completer<void>();
      void complete() {
        if (!updated.isCompleted) updated.complete();
      }

      viewModel.addListener(complete);
      await tester.tap(find.byKey(ValueKey(key)));
      await updated.future;
      viewModel.removeListener(complete);
    });
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('without an app to cut down it asks for one first', (
    tester,
  ) async {
    service.blocked = {};
    await pump(tester);

    expect(find.byKey(const ValueKey('cutback-start')), findsNothing);
    expect(find.byKey(const ValueKey('cutback-apps')), findsOneWidget);
  });

  testWidgets('who was measured starts with one tap, and it is the mission', (
    tester,
  ) async {
    use(130);
    final viewModel = await pump(tester);
    expect(find.text('Finish one thing'), findsOneWidget);
    expect(find.textContaining('about 2h 10m a day'), findsOneWidget);
    expect(find.byKey(const ValueKey('cutback-guess')), findsNothing);

    use(20);
    await tap(tester, 'cutback-start', viewModel);
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('At most 2h on the apps you chose'), findsOneWidget);
    expect(find.text('1h 40m left today'), findsOneWidget);
    expect(find.text('Finish one thing'), findsNothing);
    expect(viewModel.plan!.cutback.isGuess, isFalse);
  });

  testWidgets('who was not measured says what they think', (tester) async {
    final viewModel = await pump(tester);
    expect(viewModel.usual, CutbackViewModel.firstGuess);

    viewModel.setGuess(240);
    await tester.pump();
    expect(viewModel.target, 120);
    await tap(tester, 'cutback-start', viewModel);

    expect(viewModel.plan!.cutback.usual, 240);
    expect(viewModel.plan!.cutback.isGuess, isTrue);
  });
}
