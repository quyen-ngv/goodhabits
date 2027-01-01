import 'package:companion/data/repositories/craft_repository.dart';
import 'package:companion/data/repositories/focus_repository.dart';
import 'package:companion/domain/models/craft.dart';
import 'package:companion/l10n/app_localizations.dart';
import 'package:companion/ui/core/widgets/companion_character.dart';
import 'package:companion/ui/features/focus/view_models/focus_view_model.dart';
import 'package:companion/ui/features/focus/views/craft_patch.dart';
import 'package:companion/ui/features/focus/views/focus_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _NoSessions implements FocusRepository {
  @override
  Future<void> add(int minutes) async {}

  @override
  Future<({int sessions, int minutes})> totalsFor(DateTime day) async =>
      (sessions: 0, minutes: 0);
}

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));

  Future<void> show(
    WidgetTester tester, {
    required Size size,
    double textScale = 1,
  }) async {
    SharedPreferences.setMockInitialValues({
      'craft_shelf': '{"made": {"0": 1, "5": 3}, "current": 9, "carried": 0.5}',
    });
    final viewModel = FocusViewModel(
      focusRepository: _NoSessions(),
      craftRepository: CraftRepository(
        preferences: await SharedPreferences.getInstance(),
      ),
    );
    addTearDown(viewModel.dispose);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          // Nothing moves, so the test can wait for the screen to settle.
          data: MediaQuery.of(context).copyWith(
            disableAnimations: true,
            textScaler: TextScaler.linear(textScale),
          ),
          child: child!,
        ),
        home: FocusScreen(
          viewModel: viewModel,
          companionName: 'Momo',
          clock: () => DateTime(2027, 1, 4, 9),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('the collection has a place for everything', (tester) async {
    final semantics = tester.ensureSemantics();
    await show(tester, size: const Size(400, 2400));
    await tester.tap(find.byTooltip(l10n.craftShelfTitle('Momo')));
    await tester.pumpAndSettle();

    expect(find.text('2/${CraftBook.things}'), findsOneWidget);
    expect(find.text('×3'), findsOneWidget);
    expect(find.text(l10n.craftHalfDone(craftName(l10n, 9))), findsOneWidget);
    expect(
      find.bySemanticsLabel(l10n.craftTimes(craftFullName(l10n, 5), 3)),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel(l10n.craftUnknown),
      findsNWidgets(CraftBook.things - 2),
    );
    semantics.dispose();
  });

  testWidgets('with large text the buttons stay clear of the companion', (
    tester,
  ) async {
    await show(tester, size: const Size(360, 640), textScale: 2);

    final choice = find.ancestor(
      of: find.text(l10n.focusMinutes(15)),
      matching: find.byType(InkWell),
    );
    expect(tester.getSize(choice).height, greaterThanOrEqualTo(48));
    expect(
      tester.getBottomLeft(find.byType(CompanionCharacter)).dy,
      lessThanOrEqualTo(tester.getTopLeft(choice).dy),
    );
    expect(tester.takeException(), isNull);
  });

  test('every thing has its name, its colour and its picture', () {
    for (final language in ['en', 'vi']) {
      final texts = lookupAppLocalizations(Locale(language));
      expect({
        for (var thing = 0; thing < CraftBook.things; thing++)
          craftFullName(texts, thing),
      }, hasLength(CraftBook.things));
    }
    expect(craftIcons, hasLength(CraftBook.kinds));
  });

  test('nothing it makes is quite straight', () {
    for (var thing = 0; thing < CraftBook.things; thing++) {
      expect(craftTilt(thing).abs(), greaterThan(0.05));
    }
  });
}
