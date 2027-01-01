import 'package:companion/data/repositories/blocker_repository.dart';
import 'package:companion/data/services/database_service.dart';
import 'package:companion/domain/models/blocking.dart';
import 'package:companion/l10n/app_localizations.dart';
import 'package:companion/ui/core/theme/app_theme.dart';
import 'package:companion/ui/features/blocking/view_models/intercept_view_model.dart';
import 'package:companion/ui/features/blocking/views/intercept_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../fakes/fake_services.dart';
import '../fakes/in_memory_task_repository.dart';

void main() {
  const instagram = 'com.instagram.android';
  final now = DateTime(2026, 3, 10, 9);
  final button = find.byKey(const ValueKey('intercept-emergency'));
  final notice = find.byKey(const ValueKey('intercept-no-passes'));
  final openBreak = find.byKey(const ValueKey('intercept-open-break'));

  setUpAll(sqfliteFfiInit);

  /// The pause screen with [used] passes already gone; returns how often the
  /// page for switching blocking off was asked for.
  Future<List<int>> pump(
    WidgetTester tester, {
    required int used,
    Strictness strictness = Strictness.balanced,
  }) async {
    final asked = <int>[];
    final database = DatabaseService(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
    late InterceptViewModel viewModel;
    await tester.runAsync(() async {
      final blocker = BlockerRepository(
        blockerService: FakeBlockerService(
          installed: const [
            BlockTarget(package: instagram, label: 'Instagram'),
          ],
        ),
        databaseService: database,
        clock: () => now,
      );
      for (var i = 0; i < used; i++) {
        await blocker.emergencyTo(instagram);
      }
      viewModel = InterceptViewModel(
        package: instagram,
        blockerRepository: blocker,
        taskRepository: InMemoryTaskRepository(),
        gardenRepository: FakeGardenRepository(),
        clock: () => now,
        strictness: strictness,
      );
      await viewModel.load();
      await database.close();
    });
    addTearDown(viewModel.dispose);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child!,
        ),
        home: InterceptScreen(
          viewModel: viewModel,
          companionName: 'Momo',
          onDone: () {},
          onOpenBreak: () => asked.add(1),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    return asked;
  }

  Color iconColor(WidgetTester tester) => tester
      .widget<Icon>(find.descendant(of: button, matching: find.byType(Icon)))
      .color!;

  testWidgets('the last pass is in warning yellow and says it is the last', (
    tester,
  ) async {
    await pump(tester, used: 1);

    expect(iconColor(tester), AppColors.warning);
    expect(find.descendant(of: button, matching: find.text('1')), findsOne);
    expect(notice, findsNothing);

    await tester.tap(button);
    await tester.pump(const Duration(seconds: 1));
    expect(find.textContaining('your last one today'), findsOneWidget);
  });

  testWidgets('with no pass left the screen says so and leads to switching '
      'blocking off', (tester) async {
    final asked = await pump(tester, used: 2);

    expect(iconColor(tester), isNot(AppColors.warning));
    expect(notice, findsOneWidget);
    expect(find.text('No emergency passes left today'), findsOneWidget);

    await tester.tap(
      find.descendant(of: notice, matching: find.byType(TextButton)),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.textContaining('Turn blocking off for a while'), findsOne);
    expect(asked, isEmpty);

    await tester.tap(openBreak);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(asked, hasLength(1));
  });

  testWidgets('a level without passes explains itself from the same button', (
    tester,
  ) async {
    await pump(tester, used: 0, strictness: Strictness.locked);

    // Nothing was used up, so there is no warning about it.
    expect(notice, findsNothing);
    await tester.tap(button);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.textContaining('No emergency pass:'), findsOneWidget);
    expect(openBreak, findsOneWidget);
  });
}
