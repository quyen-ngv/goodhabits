import 'dart:math';

import 'package:companion/data/repositories/journey_repository.dart';
import 'package:companion/domain/models/journey.dart';
import 'package:companion/domain/models/task.dart';
import 'package:companion/l10n/app_localizations.dart';
import 'package:companion/ui/features/home/view_models/home_view_model.dart';
import 'package:companion/ui/features/pet/views/journey_card.dart';
import 'package:companion/ui/features/pet/views/journey_texts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:companion/data/repositories/expense_repository.dart';
import 'package:companion/data/services/database_service.dart';

import '../fakes/fake_services.dart';
import '../fakes/in_memory_task_repository.dart';

void main() {
  late DateTime now;
  late JourneyRepository journeys;

  setUp(() async {
    now = DateTime(2027, 1, 4, 9);
    SharedPreferences.setMockInitialValues({});
    journeys = JourneyRepository(
      preferences: await SharedPreferences.getInstance(),
      clock: () => now,
      random: Random(2),
    );
  });

  Future<void> show(WidgetTester tester) async {
    tester.view.physicalSize = const Size(400, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: JourneyCard(
              repository: journeys,
              companionName: 'Momo',
              clock: () => now,
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('at home it says what sends it off; away it says when it is '
      'back', (tester) async {
    await show(tester);
    expect(
      find.text(
        "Finish today's list, or make the plant flower, "
        'and Momo sets off on a trip.',
      ),
      findsOneWidget,
    );
    expect(find.text('Baby'), findsOneWidget);
    expect(find.byKey(const ValueKey('journey-hear')), findsNothing);

    await journeys.depart();
    await tester.pump();
    expect(find.textContaining('Momo is out on a trip'), findsOneWidget);
    expect(find.textContaining('12:00'), findsOneWidget);
  });

  testWidgets('back home it tells its story, and the answer shapes it', (
    tester,
  ) async {
    await journeys.depart();
    final out = journeys.journey;
    now = now.add(const Duration(hours: 3));
    await show(tester);
    expect(find.text('Momo is back with a story'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('journey-hear')));
    await tester.pumpAndSettle();
    final l10n = lookupAppLocalizations(const Locale('en'));
    expect(find.textContaining(taleText(l10n, out.tale!)), findsOneWidget);
    expect(find.textContaining(findName(l10n, out.find!)), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('journey-answer-0')));
    await tester.pumpAndSettle();

    final home = journeys.journey;
    expect(home.trips, 1);
    expect(home.finds, {out.find});
    expect(home.traits.values.single, 1);
    expect(find.text('1 trip'), findsOneWidget);
    expect(find.byKey(const ValueKey('journey-hear')), findsNothing);
  });

  test('every story, find and question has its words', () {
    final l10n = lookupAppLocalizations(const Locale('vi'));
    expect({
      for (var i = 0; i < JourneyBook.tales; i++) taleText(l10n, i),
    }, hasLength(JourneyBook.tales));
    expect({
      for (var i = 0; i < JourneyBook.finds; i++) findName(l10n, i),
    }, hasLength(JourneyBook.finds));
    expect(findIcons, hasLength(JourneyBook.finds));
    for (var i = 0; i < JourneyBook.situations.length; i++) {
      expect(situationText(l10n, i), isNotEmpty);
      expect(situationRecall(l10n, i), isNotEmpty);
    }
    for (final stage in GrowthStage.values) {
      expect(abilityText(l10n, stage), isNotEmpty);
    }
    for (var thing = 0; thing < tasteThings.length; thing++) {
      expect(tasteNames(l10n, [thing]), isNotEmpty);
    }
    expect({
      for (var i = 0; i < JourneyBook.tales; i++) questionFor(l10n, i).$1,
    }, hasLength(JourneyBook.questions));
  });

  test('ticking off the last item of the day sends it on its trip', () async {
    sqfliteFfiInit();
    final databaseService = DatabaseService(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
    addTearDown(databaseService.close);
    final tasks = InMemoryTaskRepository();
    await tasks.add(title: 'Water', kind: TaskKind.habit);
    await tasks.add(title: 'Read', kind: TaskKind.habit);
    final home = HomeViewModel(
      taskRepository: tasks,
      gardenRepository: FakeGardenRepository(tasks: tasks),
      expenseRepository: SqliteExpenseRepository(
        databaseService: databaseService,
      ),
      journeyRepository: journeys,
      clock: () => now,
    );
    await home.load();

    await home.toggle(home.items.first);
    expect(journeys.status, JourneyStatus.home);

    await home.toggle(home.items.firstWhere((item) => !item.isDone));
    expect(journeys.status, JourneyStatus.away);
  });
}
