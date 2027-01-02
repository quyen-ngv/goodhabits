import 'package:companion/config/features.dart';
import 'package:companion/data/repositories/settings_repository.dart';
import 'package:companion/l10n/app_localizations.dart';
import 'package:companion/ui/core/assistant_consent.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  // The parts a model answers are hidden for now; they still have to work.
  setUp(() => Features.assistant = true);
  tearDown(() => Features.assistant = false);

  late SettingsRepository settings;
  bool? answer;

  Future<void> ask(WidgetTester tester, {required String server}) async {
    SharedPreferences.setMockInitialValues({});
    settings = SettingsRepository(await SharedPreferences.getInstance());
    await settings.setAssistantServerUrl(server);
    answer = null;
    await tester.pumpWidget(
      Provider<SettingsRepository?>.value(
        value: settings,
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () async => answer = await mayAskAssistant(context),
              child: const Text('send'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('send'));
    await tester.pumpAndSettle();
  }

  testWidgets('nothing is sent before the user said yes, and it is asked '
      'once', (tester) async {
    await ask(tester, server: 'https://example.test');
    expect(answer, isNull);
    expect(find.textContaining('Anthropic'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(answer, isFalse);
    expect(settings.allowsAssistant ?? false, isFalse);

    await tester.tap(find.text('send'));
    await tester.pumpAndSettle();
    final l10n = lookupAppLocalizations(const Locale('en'));
    await tester.tap(find.text(l10n.aiConsentAllow));
    await tester.pumpAndSettle();
    expect(answer, isTrue);
    expect(settings.allowsAssistant, isTrue);

    answer = null;
    await tester.tap(find.text('send'));
    await tester.pumpAndSettle();
    expect(answer, isTrue);
  });

  testWidgets('without a server there is nothing to ask', (tester) async {
    await ask(tester, server: '');
    expect(answer, isTrue);
  });
}
