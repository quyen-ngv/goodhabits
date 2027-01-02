import 'package:companion/config/features.dart';
import 'package:companion/data/repositories/chat_repository.dart';
import 'package:companion/data/repositories/quick_entry_repository.dart';
import 'package:companion/data/repositories/settings_repository.dart';
import 'package:companion/data/services/assistant_service.dart';
import 'package:companion/data/services/surface_service.dart';
import 'package:companion/domain/models/blocking.dart';
import 'package:companion/domain/models/chat.dart';
import 'package:companion/domain/models/expense.dart';
import 'package:companion/domain/models/schedule.dart';
import 'package:companion/domain/models/task.dart';
import 'package:companion/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../fakes/fake_services.dart';
import '../fakes/in_memory_task_repository.dart';

/// A model that asks for [calls] one after the other, then says "ok".
class ScriptedAssistantService implements AssistantService {
  ScriptedAssistantService(this.calls);

  final List<(String, Map<String, Object?>)> calls;
  final results = <String>[];
  late String context;
  List<String> tools = const [];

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
    this.context = context;
    this.tools = tools;
    if (failure case final failure?) throw failure;
    for (final (name, input) in calls) {
      results.add(await runTool(name, input));
    }
    return 'ok';
  }

  /// What [reply] fails with, if anything.
  AssistantException? failure;

  /// What [compact] answers with, and what it was last asked.
  ChatCompaction compaction = (summary: '', remember: [], forget: []);
  String? compactedDay;
  List<AssistantTurn> compactedTranscript = const [];
  bool failsToCompact = false;

  @override
  Future<ChatCompaction> compact({
    required String companionName,
    required String day,
    required String language,
    required List<AssistantTurn> transcript,
    required List<AssistantMemory> memories,
  }) async {
    if (failsToCompact) throw const AssistantException('down');
    compactedDay = day;
    compactedTranscript = transcript;
    return compaction;
  }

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
  // The parts a model answers are hidden for now; they still have to work.
  setUp(() => Features.assistant = true);
  tearDown(() => Features.assistant = false);

  final now = DateTime(2026, 3, 10, 9);
  late InMemoryTaskRepository tasks;
  late InMemoryNoteRepository notes;
  late InMemoryExpenseRepository expenses;
  late InMemoryMemoryRepository memories;
  late InMemoryEventRepository events;

  setUpAll(() => initializeDateFormatting('en'));

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    tasks = InMemoryTaskRepository();
    notes = InMemoryNoteRepository();
    expenses = InMemoryExpenseRepository();
    memories = InMemoryMemoryRepository();
    events = InMemoryEventRepository();
  });

  Future<(ChatMessage, ScriptedAssistantService)> ask(
    List<(String, Map<String, Object?>)> calls,
  ) async {
    final assistant = ScriptedAssistantService(calls);
    final repository = ChatRepository(
      preferences: await SharedPreferences.getInstance(),
      assistantService: assistant,
      taskRepository: tasks,
      noteRepository: notes,
      gardenRepository: FakeGardenRepository(tasks: tasks),
      expenseRepository: expenses,
      memoryRepository: memories,
      interceptCounts: (_) async =>
          const InterceptCounts(resisted: 2, continued: 1),
      l10n: () => lookupAppLocalizations(const Locale('vi')),
      companionName: () => 'Momo',
      clock: () => now,
    );
    final reply = await repository.answer([
      const ChatMessage(role: ChatRole.user, text: 'hi'),
    ]);
    return (reply, assistant);
  }

  test('offers the model every tool the server knows', () async {
    final (_, assistant) = await ask([]);

    expect(assistant.tools, hasLength(11));
    expect(assistant.tools, containsAll(['add_expense', 'remember']));
  });

  test('the model can add, change, tick and delete a task', () async {
    final task = await tasks.add(title: 'Read', kind: TaskKind.todo);

    final (reply, assistant) = await ask([
      (
        'update_task',
        {'task_id': task.id, 'title': 'Read 10 pages', 'kind': 'habit'},
      ),
      ('set_task_done', {'task_id': task.id, 'done': true}),
      ('add_task', {'title': 'Call mum', 'kind': 'todo'}),
      ('delete_task', {'task_id': 99}),
    ]);

    final items = await tasks.itemsFor(now);
    expect(items.first.task.title, 'Read 10 pages');
    expect(items.first.task.kind, TaskKind.habit);
    expect(items.first.isDone, isTrue);
    expect(items.last.task.title, 'Call mum');
    expect(assistant.results.last, startsWith('Failed'));
    expect(reply.actions.map((action) => action.kind), [
      ChatActionKind.updated,
      ChatActionKind.taskDone,
      ChatActionKind.taskAdded,
    ]);
  });

  test('the model can note, read, change and delete spending', () async {
    final (reply, assistant) = await ask([
      ('add_expense', {'amount': 45000, 'note': 'cà phê', 'category': 'food'}),
      (
        'add_expense',
        {
          'amount': 30000,
          'note': 'grab',
          'category': 'transport',
          'date': '2026-03-09',
        },
      ),
      ('update_expense', {'expense_id': 1, 'amount': 50000}),
      ('delete_expense', {'expense_id': 2}),
      ('list_expenses', <String, Object?>{}),
      ('add_expense', {'amount': -1, 'note': 'x', 'category': 'food'}),
    ]);

    final stored = await expenses.between(DateTime(2026, 3), now);
    expect(stored.single.amount, 50000);
    expect(stored.single.category, ExpenseCategory.food);
    expect(assistant.results[4], contains('total 50000'));
    expect(
      assistant.results[4],
      contains('id 1 2026-03-10 food 50000: cà phê'),
    );
    expect(assistant.results.last, startsWith('Failed'));
    expect(reply.actions.first.label, '45.000 đ · cà phê');
  });

  test('a state too long to send loses the oldest memories, not the newest, '
      'and names the weekday', () async {
    for (var n = 0; n < 60; n++) {
      await memories.add('Fact number $n ${'x' * 150}');
    }

    final (_, assistant) = await ask([]);

    expect(assistant.context.length, lessThanOrEqualTo(6000));
    expect(assistant.context, contains('Fact number 59'));
    expect(assistant.context, isNot(contains('Fact number 0 ')));
    expect(assistant.context, contains('Now: Tuesday 2026-03-10'));
  });

  test(
    'the model can keep and drop what it knows, and sees it again',
    () async {
      await memories.add('Likes tea');

      final (_, assistant) = await ask([
        ('remember', {'fact': 'Is saving for a bike'}),
        ('forget', {'memory_id': 1}),
      ]);

      expect(
        assistant.context,
        contains('- id 1 (saved 2026-03-10): Likes tea'),
      );
      expect((await memories.all()).single.fact, 'Is saving for a bike');
    },
  );

  final l10n = lookupAppLocalizations(const Locale('en'));

  /// The answer to [text] in an app that reads lines by itself. [assistant]
  /// is the model behind it; without one the AI is off.
  Future<(ChatMessage, QuickEntryRepository)> type(
    String text, {
    ScriptedAssistantService? assistant,
  }) async {
    final preferences = await SharedPreferences.getInstance();
    final settings = SettingsRepository(preferences);
    await settings.setAllowsAssistant(assistant != null);
    final quick = QuickEntryRepository(
      taskRepository: tasks,
      expenseRepository: expenses,
      eventRepository: events,
      noteRepository: notes,
      surfaceService: NoSurfaceService(),
      settingsRepository: settings,
      l10n: () => l10n,
      clock: () => now,
      country: () => 'VN',
    );
    final repository = ChatRepository(
      preferences: preferences,
      assistantService: assistant ?? NoAssistantService(),
      taskRepository: tasks,
      noteRepository: notes,
      gardenRepository: FakeGardenRepository(tasks: tasks),
      expenseRepository: expenses,
      memoryRepository: memories,
      quickEntryRepository: quick,
      l10n: () => l10n,
      companionName: () => 'Momo',
      clock: () => now,
    );
    final answer = await repository.answer([
      ChatMessage(role: ChatRole.user, text: text),
    ]);
    return (answer, quick);
  }

  group('lines the phone reads by itself', () {
    test('each sign writes down its own kind of thing', () async {
      final (reply, _) = await type(
        '@spend 45k coffee\n'
        '@todo call mum tomorrow 9am\n'
        '@habit read at 9pm\n'
        "@event mum's birthday 12/5\n"
        '@note a blue scarf',
      );

      expect(reply.text, l10n.chatQuickNoted);
      expect(reply.isError, isFalse);
      expect(reply.actions.map((action) => action.kind), [
        ChatActionKind.expenseAdded,
        ChatActionKind.taskAdded,
        ChatActionKind.taskAdded,
        ChatActionKind.eventAdded,
        ChatActionKind.noteAdded,
      ]);
      expect(reply.actions.map((action) => action.label), [
        '45000.0 · coffee',
        'call mum · Mar 11 · 9:00\u202fAM',
        'read · every day · 9:00\u202fPM',
        "mum's birthday · May 12",
        'a blue scarf',
      ]);
      expect((await expenses.between(now, now)).single.note, 'coffee');
      expect((await tasks.itemsFor(now)).single.task.kind, TaskKind.habit);
      expect((await events.all()).single.year, isNull);
      expect((await notes.all()).single.body, 'a blue scarf');
    });

    test('a sign never reaches the model, even when the line is '
        'unclear', () async {
      for (final text in ['@spend coffee', '@event dentist', '@todo', '@']) {
        final assistant = ScriptedAssistantService(const []);
        final (reply, _) = await type(text, assistant: assistant);
        expect(assistant.tools, isEmpty, reason: text);
        expect(reply.actions, isEmpty);
      }
    });

    test('what is missing is asked for with an example', () async {
      expect(
        (await type('@spend coffee')).$1.text,
        'How much was it? Like this: @spend 4.50 coffee',
      );
      expect((await type('@event dentist')).$1.text, contains('Which day'));
      expect((await type('@todo')).$1.text, contains('behind the sign'));
      expect((await type('@')).$1.text, contains('@habit read every day 9pm'));
    });

    test('a clear line needs no model, a question does', () async {
      final quiet = ScriptedAssistantService(const []);
      await type('coffee 45k', assistant: quiet);
      expect(quiet.tools, isEmpty);
      expect(await expenses.between(now, now), hasLength(1));

      for (final text in [
        'how much was the coffee for 45k?',
        'change coffee to 40k',
        'I feel tired',
      ]) {
        final asked = ScriptedAssistantService(const []);
        await type(text, assistant: asked);
        expect(asked.tools, isNotEmpty, reason: text);
      }
      expect(await expenses.between(now, now), hasLength(1));
    });

    test('with the AI off, what was not understood is said', () async {
      final (reply, _) = await type('coffee 45k\nI feel tired');
      expect(reply.text, contains(l10n.chatUnread('I feel tired')));
      expect(reply.actions, hasLength(1));

      final (lost, quick) = await type('I feel tired');
      expect(lost.text, l10n.chatOfflineReply);
      expect(quick.pendingReview, isEmpty);
    });
  });

  group('when the model fails', () {
    Future<(ChatMessage, QuickEntryRepository)> failing(
      AssistantException failure,
    ) => type(
      'I had lunch for 300k, was that much?',
      assistant: ScriptedAssistantService(const [])..failure = failure,
    );

    test('without a connection the line is kept for later', () async {
      final (reply, quick) = await failing(
        const AssistantException('Network', isOffline: true),
      );

      expect(reply.text, l10n.chatQuickKept);
      expect(quick.pendingReview, hasLength(1));
      expect(await expenses.between(DateTime(2026), DateTime(2027)), isEmpty);
    });

    test('an empty answer writes nothing down', () async {
      final (reply, quick) = await failing(
        const AssistantException('Empty answer'),
      );

      expect(reply.isError, isTrue);
      expect(reply.text, l10n.chatErrorEmpty);
      expect(quick.pendingReview, isEmpty);
      expect(await expenses.between(DateTime(2026), DateTime(2027)), isEmpty);
    });

    test('the limit is said as such, with a way to more', () async {
      final (reply, _) = await failing(
        const AssistantException('Limit reached', statusCode: 429),
      );

      expect(reply.text, l10n.chatErrorLimit);
      expect(reply.isLimit, isTrue);
    });

    test('a refused access code points at the settings', () async {
      final (reply, _) = await failing(
        const AssistantException('No', statusCode: 401),
      );

      expect(reply.text, l10n.chatErrorKey);
      expect(reply.isLimit, isFalse);
    });
  });

  test('history tells each day apart', () async {
    final task = await tasks.add(title: 'Read', kind: TaskKind.habit);
    await tasks.setDone(taskId: task.id, day: now, done: true);
    await expenses.add(
      amount: 20000,
      note: 'bus',
      category: ExpenseCategory.transport,
      day: DateTime(2026, 3, 9),
    );

    final (_, assistant) = await ask([
      ('get_history', {'days': 2}),
    ]);

    final lines = assistant.results.single.split('\n');
    expect(lines, hasLength(2));
    expect(lines[0], startsWith('2026-03-10: finished Read; plant 1/4 steps,'));
    expect(lines[0], contains('skipped 2 times and opened 1 times'));
    expect(lines[1], startsWith('2026-03-09: nothing finished,'));
    expect(lines[1], endsWith('spent 20000.'));
  });

  group('a new conversation each day', () {
    var today = DateTime(2026, 3, 10, 21);
    late ScriptedAssistantService assistant;

    Future<ChatRepository> repository() async => ChatRepository(
      preferences: await SharedPreferences.getInstance(),
      assistantService: assistant,
      taskRepository: tasks,
      noteRepository: notes,
      gardenRepository: FakeGardenRepository(tasks: tasks),
      expenseRepository: expenses,
      memoryRepository: memories,
      l10n: () => lookupAppLocalizations(const Locale('en')),
      companionName: () => 'Momo',
      clock: () => today,
    );

    setUp(() {
      today = DateTime(2026, 3, 10, 21);
      assistant = ScriptedAssistantService(const []);
    });

    test('yesterday is not shown again', () async {
      final chat = await repository();
      await chat.save(const [
        ChatMessage(role: ChatRole.user, text: 'I love coffee'),
        ChatMessage(role: ChatRole.companion, text: 'Noted!'),
      ]);
      expect(chat.history(), hasLength(2));

      today = DateTime(2026, 3, 11, 8);

      expect(chat.history(), isEmpty);
    });

    test('a chat is over after hours of silence, and kept to read', () async {
      final chat = await repository();
      await chat.save(const [
        ChatMessage(role: ChatRole.user, text: 'Plan my evening'),
        ChatMessage(role: ChatRole.companion, text: 'Sure'),
      ]);

      today = DateTime(2026, 3, 10, 23, 30);
      expect(chat.history(), hasLength(2));
      expect(chat.oldChats(), isEmpty);

      // Past midnight, but the talk only just stopped.
      await chat.save(chat.history());
      today = DateTime(2026, 3, 11, 0, 10);
      expect(chat.history(), hasLength(2));

      today = DateTime(2026, 3, 11, 4);
      expect(chat.history(), isEmpty);
      final old = chat.oldChats().single;
      expect(old.title, 'Plan my evening');
      expect(old.at, DateTime(2026, 3, 10, 23, 30));
      expect(old.messages, hasLength(2));
    });

    test('a change of mind replaces the old memory', () async {
      final coffee = await memories.add('Loves coffee');
      final chat = await repository();
      await chat.save(const [
        ChatMessage(role: ChatRole.user, text: 'I stopped drinking coffee'),
        ChatMessage(role: ChatRole.companion, text: 'Good for you'),
      ]);
      today = DateTime(2026, 3, 15, 8);
      assistant.compaction = (
        summary: 'They gave up coffee.',
        remember: ['Stopped drinking coffee; used to love it'],
        forget: [coffee.id, 999],
      );

      await chat.compactEarlierDays();

      expect(assistant.compactedDay, '2026-03-10');
      expect(
        assistant.compactedTranscript.first.text,
        'I stopped drinking coffee',
      );
      expect(
        [for (final memory in await memories.all()) memory.fact],
        ['Stopped drinking coffee; used to love it'],
      );
      expect(chat.recaps().single, (
        day: '2026-03-10',
        summary: 'They gave up coffee.',
      ));

      // The model is told about it from then on.
      await chat.answer(const [ChatMessage(role: ChatRole.user, text: 'hi')]);
      expect(assistant.context, contains('Stopped drinking coffee'));
      expect(assistant.context, isNot(contains('Loves coffee')));
      expect(assistant.context, contains('- 2026-03-10: They gave up coffee.'));
    });

    test('a day waits when the model cannot be reached', () async {
      final chat = await repository();
      await chat.save(const [ChatMessage(role: ChatRole.user, text: 'hello')]);
      today = DateTime(2026, 3, 11, 8);
      assistant.failsToCompact = true;

      await chat.compactEarlierDays();
      expect(chat.recaps(), isEmpty);

      assistant
        ..failsToCompact = false
        ..compaction = (summary: 'Said hello.', remember: [], forget: []);
      await chat.compactEarlierDays();

      expect(chat.recaps().single.summary, 'Said hello.');
      // Folded once: nothing is left to do.
      assistant.compactedDay = null;
      await chat.compactEarlierDays();
      expect(assistant.compactedDay, isNull);
    });
  });

  test('the model can set an alarm with a message of its own', () async {
    final (reply, assistant) = await ask([
      (
        'add_task',
        {
          'title': 'Gym',
          'kind': 'todo',
          'reminder_time': '18:00',
          'alarm': true,
          'heads_up': 'Shoes on soon?',
        },
      ),
      ('add_task', {'title': 'Nap', 'kind': 'todo', 'alarm': true}),
      ('update_task', {'task_id': 1, 'alarm': false}),
    ]);

    final task = (await tasks.itemsFor(now)).single.task;
    expect(task.reminderMinutes, 18 * 60);
    expect(task.headsUp, 'Shoes on soon?');
    expect(task.isAlarm, isFalse);
    expect(assistant.results.first, contains('as an alarm at 18:00'));
    expect(assistant.results[1], startsWith('Failed'));
    expect(reply.actions.first.label, 'Gym · 18:00');
  });

  test('the model is told which to-dos ring', () async {
    await tasks.add(
      title: 'Gym',
      kind: TaskKind.todo,
      reminderMinutes: 18 * 60,
      schedule: const Schedule(isAlarm: true),
    );

    final (_, assistant) = await ask([]);

    expect(assistant.context, contains('(alarm 18:00)'));
  });
}
