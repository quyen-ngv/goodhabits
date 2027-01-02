import 'package:companion/data/repositories/blocker_repository.dart';
import 'package:companion/data/repositories/garden_repository.dart';
import 'package:companion/data/repositories/pet_repository.dart';
import 'package:companion/data/services/database_service.dart';
import 'package:companion/domain/models/day.dart';
import 'package:companion/domain/models/garden_story.dart';
import 'package:companion/domain/models/pet.dart';
import 'package:companion/domain/models/plant.dart';
import 'package:companion/l10n/app_localizations.dart';
import 'package:companion/ui/features/pet/view_models/pet_view_model.dart';
import 'package:companion/ui/features/pet/views/reward_celebration.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../fakes/fake_services.dart';

void main() {
  setUpAll(sqfliteFfiInit);

  testWidgets('a gift earned is announced once and can be put on at once', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final databaseService = DatabaseService(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
    addTearDown(databaseService.close);
    late PetViewModel viewModel;
    await tester.runAsync(() async {
      final blocker = BlockerRepository(
        blockerService: FakeBlockerService(),
        databaseService: databaseService,
      );
      // One thing done is the first mission: it gives a scarf.
      await (await databaseService.database).insert('completions', {
        'task_id': 1,
        'day': dayKey(DateTime.now()),
      });
      viewModel = PetViewModel(
        gardenRepository: SqliteGardenRepository(
          databaseService: databaseService,
        ),
        petRepository: PetRepository(
          preferences: await SharedPreferences.getInstance(),
          databaseService: databaseService,
          gardenRepository: SqliteGardenRepository(
            databaseService: databaseService,
          ),
          blockerRepository: blocker,
        ),
      );
      await viewModel.load();
    });
    expect(viewModel.pet.unseen, 1);

    late BuildContext context;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (inner) {
            context = inner;
            return const Scaffold();
          },
        ),
      ),
    );
    Future<void> settle() async {
      for (var turn = 0; turn < 6; turn++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 60)),
        );
        await tester.pump(const Duration(milliseconds: 300));
      }
    }

    final done = celebrateRewards(
      context,
      viewModel: viewModel,
      companionName: 'Pip',
    );
    await settle();

    expect(find.text('NEW OUTFIT'), findsOneWidget);
    expect(find.text('Scarf'), findsOneWidget);
    expect(viewModel.pet.unseen, 0);

    await tester.tap(find.text('Wear it now'));
    await settle();
    await tester.runAsync(() => done);

    expect(viewModel.look.accessory, Accessory.scarf);
    expect(find.text('NEW OUTFIT'), findsNothing);

    // Nothing is announced a second time.
    await tester.runAsync(
      () =>
          celebrateRewards(context, viewModel: viewModel, companionName: 'Pip'),
    );
    await tester.pump();
    expect(find.text('NEW OUTFIT'), findsNothing);
  });

  test('a new chapter of the garden is told once', () async {
    SharedPreferences.setMockInitialValues({});
    final databaseService = DatabaseService(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
    addTearDown(databaseService.close);
    final garden = SqliteGardenRepository(databaseService: databaseService);
    final viewModel = PetViewModel(
      gardenRepository: garden,
      petRepository: PetRepository(
        preferences: await SharedPreferences.getInstance(),
        databaseService: databaseService,
        gardenRepository: garden,
        blockerRepository: BlockerRepository(
          blockerService: FakeBlockerService(),
          databaseService: databaseService,
        ),
      ),
    );
    await viewModel.load();
    expect(await viewModel.takeNewChapter(), isNull);

    final db = await databaseService.database;
    for (var task = 1; task <= plantFullSteps; task++) {
      await db.insert('completions', {
        'task_id': task,
        'day': dayKey(DateTime.now()),
      });
    }
    await viewModel.load();

    expect(await viewModel.takeNewChapter(), GardenChapter.firstFlower);
    expect(await viewModel.takeNewChapter(), isNull);
  });
}
