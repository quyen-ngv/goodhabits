import 'dart:typed_data';

import 'package:companion/data/repositories/week_repository.dart';
import 'package:companion/domain/models/pet.dart';
import 'package:companion/domain/models/plant.dart';
import 'package:companion/domain/models/scene.dart';
import 'package:companion/domain/models/week_report.dart';
import 'package:companion/l10n/app_localizations.dart';
import 'package:companion/ui/features/summary/view_models/week_view_model.dart';
import 'package:companion/ui/features/summary/views/week_card.dart';
import 'package:companion/ui/features/summary/views/week_screen.dart';
import 'package:companion/ui/features/summary/views/week_texts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeWeeks implements WeekRepository {
  _FakeWeeks(this.report);

  final WeekReport report;

  @override
  Future<WeekReport> load() async => report;

  @override
  Future<String> saveCard(Uint8List png) async => 'card.png';
}

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));
  final monday = DateTime(2026, 3, 9);
  final good = WeekReport(
    start: monday,
    week: WeekNumbers(walkedAway: 9, done: 12, bloomDays: [monday]),
    before: const WeekNumbers(walkedAway: 6, done: 14),
  );
  final quiet = WeekReport(
    start: monday,
    week: const WeekNumbers(),
    before: const WeekNumbers(),
  );

  Future<void> show(
    WidgetTester tester,
    WeekReport report, {
    double textScale = 1,
  }) async {
    tester.view.physicalSize = const Size(400, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final viewModel = WeekViewModel(weekRepository: _FakeWeeks(report));
    addTearDown(viewModel.dispose);
    await viewModel.load();
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            disableAnimations: true,
            textScaler: TextScaler.linear(textScale),
          ),
          child: child!,
        ),
        home: WeekScreen(viewModel: viewModel, companionName: 'Momo'),
      ),
    );
    await tester.pump();
  }

  for (final scale in [1.0, 2.0]) {
    testWidgets('the companion tells the week and offers the card at text '
        'size $scale', (tester) async {
      await show(tester, good, textScale: scale);

      for (final line in weekStory(l10n, good)) {
        expect(find.text(line), findsOneWidget);
      }
      expect(find.textContaining(l10n.weekReportMore(3)), findsOneWidget);
      expect(find.textContaining(l10n.weekReportLess(14)), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('week-open-card')));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byKey(const ValueKey('week-share')), findsOneWidget);
    });
  }

  testWidgets('a week without data stays quiet and has no card', (
    tester,
  ) async {
    await show(tester, quiet);

    expect(find.text(l10n.weekReportQuiet), findsOneWidget);
    expect(find.byKey(const ValueKey('week-open-card')), findsNothing);
  });

  test('the story is three to five lines long', () {
    final full = WeekReport(
      start: monday,
      week: WeekNumbers(
        walkedAway: 9,
        opened: 4,
        openedMinutes: 20,
        done: 12,
        bloomDays: [monday],
        focusMinutes: 50,
      ),
      before: const WeekNumbers(),
    );
    final little = WeekReport(
      start: monday,
      week: const WeekNumbers(done: 1),
      before: const WeekNumbers(),
    );
    expect(weekStory(l10n, full), hasLength(5));
    expect(weekStory(l10n, good), hasLength(4));
    expect(weekStory(l10n, little), hasLength(3));
    expect(weekStory(l10n, quiet), hasLength(3));
  });

  testWidgets('the card is a picture of a fixed size', (tester) async {
    await tester.runAsync(() async {
      final png = await renderWeekCardPng(
        WeekCardContent(
          title: l10n.weekCardTitle('Momo'),
          stats: [
            for (final (kind, amount) in good.cardNumbers)
              weekCardStat(l10n, kind, amount),
          ],
          appName: l10n.appTitle,
          look: const PetLook(),
          flower: FlowerKind.tulip,
          scene: SceneKind.hills,
        ),
      );
      final image = await decodeImageFromList(png);
      expect(image.width, weekCardWidth);
      expect(image.height, weekCardHeight);
      image.dispose();
    });
  });
}
