import 'package:companion/data/repositories/blocker_repository.dart';
import 'package:companion/data/services/database_service.dart';
import 'package:companion/domain/models/blocking.dart';
import 'package:companion/l10n/app_localizations.dart';
import 'package:companion/ui/core/widgets/app_icon.dart';
import 'package:companion/ui/features/home/views/guard_strip.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../fakes/fake_services.dart';

void main() {
  setUpAll(sqfliteFfiInit);

  Future<int> show(WidgetTester tester, FakeBlockerService service) async {
    final databaseService = DatabaseService(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
    addTearDown(databaseService.close);
    var fixes = 0;
    await tester.pumpWidget(
      Provider<BlockerRepository>.value(
        value: BlockerRepository(
          blockerService: service,
          databaseService: databaseService,
        ),
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: GuardStrip(onOpen: () async => fixes++)),
        ),
      ),
    );
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();
    if (find.byKey(const ValueKey('guard-warning')).evaluate().isNotEmpty) {
      await tester.tap(find.byKey(const ValueKey('guard-warning')));
    }
    return fixes;
  }

  testWidgets('apps chosen but the permission gone: it says so', (
    tester,
  ) async {
    final service = FakeBlockerService()
      ..enabled = false
      ..blocked = {'com.instagram.android'};
    expect(await show(tester, service), 1);
    expect(find.text('Pausing apps has stopped'), findsOneWidget);
  });

  testWidgets('the apps held back show as icons, and a tap opens them', (
    tester,
  ) async {
    final service =
        FakeBlockerService(
            installed: [
              for (var app = 0; app < 7; app++)
                BlockTarget(package: 'app.$app', label: 'App $app'),
            ],
          )
          ..enabled = true
          ..blocked = {for (var app = 0; app < 7; app++) 'app.$app'};
    expect(await show(tester, service), 0);
    expect(find.text('Standing guard at 7 apps'), findsOneWidget);
    expect(find.byType(AppIcon), findsNWidgets(5));
    expect(find.text('+2'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('guard-strip')));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('nothing chosen: it invites to choose', (tester) async {
    expect(await show(tester, FakeBlockerService()..enabled = false), 0);
    expect(find.byKey(const ValueKey('guard-warning')), findsNothing);
    expect(find.text('No apps chosen yet'), findsOneWidget);
  });
}
