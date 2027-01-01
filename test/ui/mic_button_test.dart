import 'package:companion/data/services/speech_service.dart';
import 'package:companion/l10n/app_localizations.dart';
import 'package:companion/ui/core/widgets/mic_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

/// Hears whatever the test tells it to.
class _ScriptedSpeech implements SpeechService {
  _ScriptedSpeech({this.works = true});

  final bool works;
  String? localeId;
  ValueChanged<String>? hear;
  VoidCallback? _onDone;

  @override
  Future<bool> start({
    required String localeId,
    required ValueChanged<String> onText,
    required ValueChanged<SpeechProblem> onProblem,
    required VoidCallback onDone,
    ValueChanged<double>? onLevel,
  }) async {
    this.localeId = localeId;
    hear = onText;
    _onDone = onDone;
    if (!works) onProblem(SpeechProblem.unavailable);
    return works;
  }

  @override
  Future<void> stop() async => _onDone?.call();
}

void main() {
  Future<TextEditingController> pump(
    WidgetTester tester,
    SpeechService? speech,
  ) async {
    final controller = TextEditingController(text: 'Buy ');
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      Provider<SpeechService?>.value(
        value: speech,
        child: MaterialApp(
          locale: const Locale('vi'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: MicButton(controller: controller)),
        ),
      ),
    );
    return controller;
  }

  testWidgets('what is heard goes after what was typed', (tester) async {
    final speech = _ScriptedSpeech();
    final controller = await pump(tester, speech);

    await tester.tap(find.byTooltip('Nói'));
    await tester.pump();
    speech.hear!('sữa');
    speech.hear!('sữa và trứng');
    await tester.pump();

    expect(speech.localeId, 'vi_VN');
    expect(controller.text, 'Buy sữa và trứng');
    expect(find.byTooltip('Dừng nghe'), findsOneWidget);

    await tester.tap(find.byTooltip('Dừng nghe'));
    await tester.pump();
    expect(find.byTooltip('Nói'), findsOneWidget);
  });

  testWidgets('says so when the phone cannot listen', (tester) async {
    await pump(tester, _ScriptedSpeech(works: false));

    await tester.tap(find.byTooltip('Nói'));
    await tester.pump();

    expect(
      find.text('Chưa dùng được giọng nói. Hãy kiểm tra quyền micro.'),
      findsOneWidget,
    );
    expect(find.byTooltip('Nói'), findsOneWidget);
  });

  testWidgets('is not there without a speech service', (tester) async {
    await pump(tester, null);

    expect(find.byType(IconButton), findsNothing);
  });
}
