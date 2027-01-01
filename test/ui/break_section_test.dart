import 'package:companion/data/repositories/blocker_repository.dart';
import 'package:companion/data/services/database_service.dart';
import 'package:companion/l10n/app_localizations.dart';
import 'package:companion/ui/features/blocking/view_models/blocked_apps_view_model.dart';
import 'package:companion/ui/features/blocking/views/blocked_apps_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../fakes/fake_services.dart';

void main() {
  const instagram = 'com.instagram.android';

  setUpAll(sqfliteFfiInit);

  testWidgets('blocking goes off for the chosen time and back on', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // The usual level, which waits ten seconds before blocking goes off.
    SharedPreferences.setMockInitialValues({});
    final database = DatabaseService(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
    final service = FakeBlockerService(enabled: true)..blocked = {instagram};
    final preferences = await SharedPreferences.getInstance();
    final viewModel = BlockedAppsViewModel(
      blockerRepository: BlockerRepository(
        blockerService: service,
        databaseService: database,
        preferences: preferences,
      ),
    );
    Future<void> settle() async {
      // The database answers between the pumps, later on a busy machine.
      for (var turn = 0; turn < 6; turn++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 80)),
        );
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    await tester.runAsync(viewModel.load);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: BlockedAppsScreen(viewModel: viewModel),
      ),
    );

    await tester.tap(find.byKey(const ValueKey('break-30')));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('0:10'));
    await settle();
    expect(service.pausedUntil, isNull, reason: 'the wait is not over');
    for (var second = 0; second < 10; second++) {
      await tester.pump(const Duration(seconds: 1));
    }
    await tester.tap(find.text('Turn off'));
    await settle();

    final left = service.pausedUntil!.difference(DateTime.now()).inMinutes;
    expect(left, inInclusiveRange(28, 30));
    // The apps stay on the list, which is what their use is counted by.
    expect(service.blocked, {instagram});
    expect(find.textContaining('Blocking is off until'), findsOneWidget);
    expect(find.text('Blocking off for 30m'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('break-end')));
    await settle();

    expect(service.pausedUntil, isNull);
    expect(viewModel.breakUntil, isNull);
    expect(find.byKey(const ValueKey('break-30')), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    viewModel.dispose();
    await tester.runAsync(database.close);
  });
}
