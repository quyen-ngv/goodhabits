import 'dart:async';

import 'package:companion/data/repositories/chat_repository.dart';
import 'package:companion/data/services/assistant_service.dart';
import 'package:companion/data/services/speak_service.dart';
import 'package:companion/data/services/speech_service.dart';
import 'package:companion/l10n/app_localizations.dart';
import 'package:companion/ui/core/widgets/companion_character.dart';
import 'package:companion/ui/features/chat/view_models/chat_view_model.dart';
import 'package:companion/ui/features/chat/views/voice_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../fakes/fake_services.dart';
import '../fakes/in_memory_task_repository.dart';

/// Hears whatever the test tells it to.
class _ScriptedSpeech implements SpeechService {
  int starts = 0;
  int stops = 0;
  String? localeId;
  ValueChanged<double>? level;
  ValueChanged<String>? _onText;
  ValueChanged<SpeechProblem>? _onProblem;
  VoidCallback? _onDone;

  @override
  Future<bool> start({
    required String localeId,
    required ValueChanged<String> onText,
    required ValueChanged<SpeechProblem> onProblem,
    required VoidCallback onDone,
    ValueChanged<double>? onLevel,
  }) async {
    starts++;
    this.localeId = localeId;
    level = onLevel;
    _onText = onText;
    _onProblem = onProblem;
    _onDone = onDone;
    return true;
  }

  void _finish() {
    final onDone = _onDone;
    _onDone = null;
    onDone?.call();
  }

  void hear(String text) => _onText!(text);

  /// The user says [text] and stops speaking.
  void say(String text) {
    hear(text);
    _finish();
  }

  void hearNothing() {
    _onProblem!(SpeechProblem.noSpeech);
    _finish();
  }

  @override
  Future<void> stop() async {
    stops++;
    _finish();
  }
}

/// Speaks until the test says it is done, or until it is stopped.
class _ScriptedVoice implements SpeakService {
  final said = <(String, String)>[];
  Completer<void>? _speaking;

  bool get isSpeaking => _speaking != null;

  void finish() {
    _speaking?.complete();
    _speaking = null;
  }

  @override
  Future<void> speak(String text, {required String language}) {
    said.add((text, language));
    return (_speaking = Completer<void>()).future;
  }

  @override
  Future<void> stop() async => finish();
}

/// Answers the same each time, or fails when there is no [answer].
class _Assistant extends NoAssistantService {
  String? answer = 'Hello there';
  int asked = 0;

  @override
  bool get isAvailable => true;

  @override
  Future<String> reply({
    required String companionName,
    required String context,
    required List<AssistantTurn> history,
    required List<String> tools,
    required AssistantToolRunner runTool,
  }) async {
    asked++;
    return answer ?? (throw const AssistantException('down'));
  }
}

void main() {
  late _ScriptedSpeech speech;
  late _ScriptedVoice voice;
  late _Assistant assistant;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    speech = _ScriptedSpeech();
    voice = _ScriptedVoice();
    assistant = _Assistant();
  });

  /// Lets a turn go through. The companion never stands still, so there is
  /// no settling to wait for.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  Future<void> open(
    WidgetTester tester, {
    bool hasVoice = true,
    Locale locale = const Locale('en'),
  }) async {
    final tasks = InMemoryTaskRepository();
    final chat = ChatViewModel(
      chatRepository: ChatRepository(
        preferences: await SharedPreferences.getInstance(),
        assistantService: assistant,
        taskRepository: tasks,
        noteRepository: InMemoryNoteRepository(),
        gardenRepository: FakeGardenRepository(tasks: tasks),
        expenseRepository: InMemoryExpenseRepository(),
        memoryRepository: InMemoryMemoryRepository(),
        l10n: () => lookupAppLocalizations(locale),
        companionName: () => 'Momo',
      ),
      taskRepository: tasks,
      onListChanged: () async {},
    );
    addTearDown(chat.dispose);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<SpeechService?>.value(value: speech),
          Provider<SpeakService?>.value(value: hasVoice ? voice : null),
        ],
        child: MaterialApp(
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: VoiceScreen(chat: chat, companionName: 'Momo'),
        ),
      ),
    );
    await settle(tester);
  }

  testWidgets('says the answer, then listens again by itself', (tester) async {
    await open(tester);
    expect(speech.starts, 1);

    speech.say('hi');
    await settle(tester);
    expect(voice.said, [('Hello there', 'en')]);
    expect(find.textContaining('Momo is speaking'), findsOneWidget);
    // It does not listen to itself.
    expect(speech.starts, 1);

    voice.finish();
    await settle(tester);
    expect(speech.starts, 2);
    // The answer stays to be read until the next words come.
    expect(find.text('Hello there'), findsOneWidget);

    speech.hear('and now');
    await settle(tester);
    expect(find.text('and now'), findsOneWidget);
    expect(find.text('Hello there'), findsNothing);
  });

  testWidgets('listens and speaks in the language of the app', (tester) async {
    await open(tester, locale: const Locale('vi'));
    speech.say('chào');
    await settle(tester);

    expect(speech.localeId, 'vi_VN');
    expect(voice.said.single.$2, 'vi');
  });

  testWidgets('a tap cuts the answer short and listens', (tester) async {
    await open(tester);
    speech.say('hi');
    await settle(tester);
    expect(voice.isSpeaking, isTrue);

    await tester.tap(find.byType(CompanionCharacter));
    await settle(tester);
    expect(voice.isSpeaking, isFalse);
    // Once, not again for the end of the answer that was cut short.
    expect(speech.starts, 2);
  });

  testWidgets('muting stops the voice and the talk goes on', (tester) async {
    await open(tester);
    speech.say('hi');
    await settle(tester);

    await tester.tap(find.byIcon(LucideIcons.volume_2));
    await settle(tester);
    expect(voice.isSpeaking, isFalse);
    expect(speech.starts, 2);

    speech.say('again');
    await settle(tester);
    expect(assistant.asked, 2);
    expect(voice.said, hasLength(1));
    expect(speech.starts, 3);
  });

  testWidgets('without a voice the answer is still shown', (tester) async {
    await open(tester, hasVoice: false);
    speech.say('hi');
    await settle(tester);

    expect(find.text('Hello there'), findsOneWidget);
    expect(speech.starts, 2);
  });

  testWidgets('a voice that never reports its end does not hold up the talk', (
    tester,
  ) async {
    await open(tester);
    speech.say('hi');
    await settle(tester);
    expect(speech.starts, 1);

    await tester.pump(const Duration(seconds: 10));
    await settle(tester);
    expect(speech.starts, 2);
  });

  testWidgets('silence after an answer ends the talk quietly', (tester) async {
    await open(tester);
    speech.say('hi');
    await settle(tester);
    voice.finish();
    await settle(tester);

    speech.hearNothing();
    await settle(tester);
    expect(speech.starts, 2);
    expect(find.text('Hello there'), findsOneWidget);
    expect(find.text('Tap the microphone to speak'), findsOneWidget);
  });

  testWidgets('a failed answer is not followed by listening', (tester) async {
    assistant.answer = null;
    await open(tester);
    speech.say('hi');
    await settle(tester);
    voice.finish();
    await settle(tester);

    expect(speech.starts, 1);
  });

  testWidgets('going to the background stops listening and speaking', (
    tester,
  ) async {
    void goTo(List<AppLifecycleState> states) =>
        states.forEach(tester.binding.handleAppLifecycleStateChanged);
    const away = [AppLifecycleState.inactive, AppLifecycleState.hidden];
    const back = [AppLifecycleState.inactive, AppLifecycleState.resumed];

    await open(tester);
    speech.hear('half a sen');
    goTo(away);
    await settle(tester);
    expect(speech.stops, 1);
    expect(assistant.asked, 0);

    goTo(back);
    await settle(tester);
    // The microphone opens again only when asked to.
    expect(speech.starts, 1);

    await tester.tap(find.byIcon(LucideIcons.mic));
    await settle(tester);
    speech.say('hi');
    await settle(tester);
    expect(voice.isSpeaking, isTrue);
    goTo(away);
    await settle(tester);
    expect(voice.isSpeaking, isFalse);
    expect(speech.starts, 2);
    goTo(back);
    await settle(tester);
  });

  testWidgets('closing the screen stops listening', (tester) async {
    await open(tester);
    await tester.pumpWidget(const SizedBox());

    expect(speech.stops, 1);
    expect(assistant.asked, 0);
  });

  testWidgets('nothing moves when the phone asks for less motion', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await open(tester);
    speech.level!(1);
    await settle(tester);

    expect(speech.starts, 1);
    expect(tester.binding.hasScheduledFrame, isFalse);
  });
}
