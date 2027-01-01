import 'package:companion/data/repositories/blocker_repository.dart';
import 'package:companion/data/repositories/garden_repository.dart';
import 'package:companion/data/repositories/pet_repository.dart';
import 'package:companion/data/services/database_service.dart';
import 'package:companion/domain/models/companion_mood.dart';
import 'package:companion/l10n/app_localizations.dart';
import 'package:companion/ui/core/widgets/day_scene.dart';
import 'package:companion/ui/features/pet/view_models/pet_view_model.dart';
import 'package:companion/ui/features/pet/views/pet_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../fakes/fake_services.dart';

void main() {
  setUpAll(sqfliteFfiInit);

  for (final screen in const [Size(360, 640), Size(412, 915)]) {
    testWidgets('the scene fills the width and the status bar on $screen', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = screen;
      tester.view.padding = const FakeViewPadding(top: 32, bottom: 20);
      tester.view.viewPadding = const FakeViewPadding(top: 32, bottom: 20);
      addTearDown(tester.view.reset);

      SharedPreferences.setMockInitialValues({});
      final databaseService = DatabaseService(
        factory: databaseFactoryFfi,
        path: inMemoryDatabasePath,
      );
      addTearDown(databaseService.close);
      late PetViewModel viewModel;
      await tester.runAsync(() async {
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
            blockerRepository: BlockerRepository(
              blockerService: FakeBlockerService(),
              databaseService: databaseService,
            ),
          ),
        );
        await viewModel.load();
      });
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: PetScreen(
            viewModel: viewModel,
            companionName: 'Pip',
            onChooseApps: () {},
          ),
        ),
      );
      for (var turn = 0; turn < 4; turn++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 60)),
        );
        await tester.pump(const Duration(milliseconds: 300));
      }

      final scene = tester.getRect(find.byType(DayScene).first);
      expect(scene.topLeft, Offset.zero);
      expect(scene.width, screen.width);
      expect(scene.height, lessThan(screen.height * 0.56));

      // The button shows how many treats there are, without a word; at
      // night the companion sleeps and is not fed.
      expect(
        find.text('${viewModel.pet.treats}'),
        isBedtime(DateTime.now()) ? findsNothing : findsOneWidget,
      );
      expect(find.textContaining('·'), findsNothing);

      // The words under the bar start below it.
      final bar = tester.widget<AppBar>(find.byType(AppBar));
      expect(bar.backgroundColor, Colors.transparent);

      // Once the scene is gone the bar has a ground of its own.
      // The wardrobe is the page long enough to scroll it away.
      await tester.tap(find.byKey(const ValueKey('room-closet')));
      await tester.pump(const Duration(milliseconds: 300));
      // On a tall screen only with its missions unfolded.
      if (find.text('Missions').evaluate().isNotEmpty) {
        await tester.ensureVisible(find.text('Missions'));
        await tester.pump();
        await tester.tap(find.text('Missions'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
      }
      await tester.dragFrom(
        Offset(screen.width / 2, screen.height - 60),
        const Offset(0, -450),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(
        tester.widget<AppBar>(find.byType(AppBar)).backgroundColor,
        isNull,
      );
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  }
}
