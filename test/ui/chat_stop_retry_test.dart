import 'dart:async';

import 'package:companion/data/repositories/chat_repository.dart';
import 'package:companion/data/services/assistant_service.dart';
import 'package:companion/l10n/app_localizations.dart';
import 'package:companion/ui/features/chat/view_models/chat_view_model.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../fakes/fake_services.dart';
import '../fakes/in_memory_task_repository.dart';

/// A model whose answers are let through one by one.
class _SlowAssistant implements AssistantService {
  final pending = <Completer<String>>[];

  @override
  bool get isAvailable => true;

  @override
  Future<String> reply({
    required String companionName,
    required String context,
    required List<AssistantTurn> history,
    required List<String> tools,
    required AssistantToolRunner runTool,
  }) {
    pending.add(Completer<String>());
    return pending.last.future;
  }

  @override
  Future<ChatCompaction> compact({
    required String companionName,
    required String day,
    required String language,
    required List<AssistantTurn> transcript,
    required List<AssistantMemory> memories,
  }) async => (summary: '', remember: <String>[], forget: <int>[]);

  @override
  Future<ReceiptReading?> readReceipt({
    required List<int> bytes,
    required String mediaType,
    required String language,
    required String currency,
    required String today,
  }) async => null;
}

void main() {
  late _SlowAssistant assistant;
  late ChatRepository repository;
  late ChatViewModel chat;

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final tasks = InMemoryTaskRepository();
    assistant = _SlowAssistant();
    repository = ChatRepository(
      preferences: await SharedPreferences.getInstance(),
      assistantService: assistant,
      taskRepository: tasks,
      noteRepository: InMemoryNoteRepository(),
      gardenRepository: FakeGardenRepository(tasks: tasks),
      expenseRepository: InMemoryExpenseRepository(),
      memoryRepository: InMemoryMemoryRepository(),
      l10n: () => lookupAppLocalizations(const Locale('en')),
      companionName: () => 'Momo',
    );
    chat = ChatViewModel(
      chatRepository: repository,
      taskRepository: tasks,
      onListChanged: () async {},
    );
  });

  test('what was written is kept before the answer arrives', () async {
    unawaited(chat.send('hello'));
    await settle();

    expect(chat.isThinking, isTrue);
    expect(repository.history().single.text, 'hello');
  });

  test('stopping drops the late answer and offers to ask again', () async {
    unawaited(chat.send('hello'));
    await settle();
    chat.stop();
    expect(chat.isThinking, isFalse);
    expect(chat.canRetry, isTrue);

    assistant.pending.single.complete('too late');
    await settle();
    expect(chat.messages, hasLength(1));

    unawaited(chat.retry());
    await settle();
    expect(chat.isThinking, isTrue);
    assistant.pending.last.complete('here I am');
    await settle();
    expect(chat.messages.last.text, 'here I am');
    expect(chat.messages, hasLength(2));
    expect(chat.canRetry, isFalse);
  });

  test('a failed answer can be asked again, and is replaced', () async {
    unawaited(chat.send('hello'));
    await settle();
    assistant.pending.single.completeError(const AssistantException('down'));
    await settle();
    expect(chat.messages.last.isError, isTrue);
    expect(chat.canRetry, isTrue);

    unawaited(chat.retry());
    await settle();
    assistant.pending.last.complete('better');
    await settle();
    expect(
      [for (final message in chat.messages) message.text],
      ['hello', 'better'],
    );
  });
}
