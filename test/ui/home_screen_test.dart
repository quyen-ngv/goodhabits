import 'package:companion/domain/models/task.dart';
import 'package:companion/l10n/app_localizations.dart';
import 'package:companion/ui/core/theme/app_theme.dart';
import 'package:companion/ui/features/home/view_models/home_view_model.dart';
import 'package:companion/ui/features/home/views/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:companion/data/repositories/settings_repository.dart';
import 'package:companion/ui/features/settings/view_models/settings_view_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../fakes/fake_services.dart';
import '../fakes/in_memory_task_repository.dart';

void main() {
  late HomeViewModel viewModel;
  late SettingsViewModel settings;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    settings = SettingsViewModel(
      settingsRepository: SettingsRepository(
        await SharedPreferences.getInstance(),
      ),
    );
    viewModel = HomeViewModel(
      taskRepository: InMemoryTaskRepository(),
      gardenRepository: FakeGardenRepository(),
      clock: () => DateTime(2026, 3, 10, 9),
    );
  });

  Future<void> pumpHome(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
  }) async {
    await viewModel.load();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        // The companion breathes forever; reduced motion lets the tests settle.
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child!,
        ),
        home: HomeScreen(viewModel: viewModel, settings: settings),
      ),
    );
    await tester.pump();
  }

  testWidgets('shows guidance when nothing is planned', (tester) async {
    await pumpHome(tester);

    expect(find.text('Nothing planned yet'), findsOneWidget);
    expect(
      find.text('Shall we plan a little something for today?'),
      findsOneWidget,
    );
  });

  testWidgets('adding through the sheet puts the item in the list', (
    tester,
  ) async {
    await pumpHome(tester);

    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Call mum');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Add').last);
    await tester.pumpAndSettle();

    expect(find.text('Call mum'), findsOneWidget);
    expect(find.text('0 of 1 done'), findsOneWidget);
  });

  testWidgets('tapping an item marks it done and the companion reacts', (
    tester,
  ) async {
    await viewModel.add('Call mum', TaskKind.todo);
    await pumpHome(tester);

    await tester.tap(find.text('Call mum'));
    await tester.pumpAndSettle();

    expect(find.text('1 of 1 done'), findsOneWidget);
    expect(find.text('All done. You showed up today.'), findsOneWidget);
  });

  testWidgets('renders in German', (tester) async {
    await viewModel.add('Lesen', TaskKind.habit);
    await pumpHome(tester, locale: const Locale('de'));

    expect(find.text('Heute'), findsOneWidget);
    expect(find.text('0 von 1 erledigt'), findsOneWidget);
    expect(find.text('Jeden Tag'), findsOneWidget);
  });
}
