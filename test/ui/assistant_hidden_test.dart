import 'package:companion/config/features.dart';
import 'package:companion/data/repositories/settings_repository.dart';
import 'package:companion/l10n/app_localizations.dart';
import 'package:companion/ui/core/widgets/expense_sheet.dart';
import 'package:companion/ui/core/widgets/quick_guide.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Widget app(Widget home, {TargetPlatform? platform}) => MaterialApp(
    theme: ThemeData(platform: platform),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: home),
  );

  test(
    'with the AI hidden an earlier yes and server count for nothing',
    () async {
      SharedPreferences.setMockInitialValues({'uses_assistant': true});
      final settings = SettingsRepository(
        await SharedPreferences.getInstance(),
      );
      await settings.setAssistantServerUrl('https://example.test');
      expect(settings.allowsAssistant, isFalse);
      expect(settings.assistantServerUrl, isEmpty);

      Features.assistant = true;
      addTearDown(() => Features.assistant = false);
      expect(settings.allowsAssistant, isTrue);
      expect(settings.assistantServerUrl, 'https://example.test');
    },
  );

  testWidgets('a photo of a bill can be kept but not scanned', (tester) async {
    await tester.pumpWidget(
      app(
        ExpenseSheet(
          today: DateTime(2026, 3, 10),
          pickPhoto: ({required fromCamera}) async => null,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byTooltip('Scan a bill'), findsNothing);
    expect(find.byTooltip('Add photo'), findsOneWidget);
  });

  for (final (platform, where) in [
    (TargetPlatform.android, 'From the notifications'),
    (TargetPlatform.iOS, 'From the Dynamic Island'),
  ]) {
    testWidgets('the guide names the place to write on $platform', (
      tester,
    ) async {
      await tester.pumpWidget(app(const QuickGuide(), platform: platform));
      expect(find.text(where), findsOneWidget);
      // The Dynamic Island has a button for each, the notification one line.
      expect(
        find.text(
          platform == TargetPlatform.iOS
              ? 'Tap “Spending / To-do”.'
              : 'Tap “Write”.',
        ),
        findsOneWidget,
      );
      expect(find.text('lunch 12, taxi 8'), findsOneWidget);
    });
  }
}
