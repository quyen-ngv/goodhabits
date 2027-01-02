import 'package:companion/config/features.dart';
import 'package:companion/data/repositories/chat_repository.dart';
import 'package:companion/data/repositories/quick_entry_repository.dart';
import 'package:companion/data/repositories/settings_repository.dart';
import 'package:companion/data/services/assistant_service.dart';
import 'package:companion/data/services/surface_service.dart';
import 'package:companion/domain/models/blocking.dart';
import 'package:companion/domain/models/day.dart';
import 'package:companion/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../fakes/fake_services.dart';
import '../fakes/in_memory_task_repository.dart';

/// A model that asks for [calls] one after the other, or cannot be reached.
class _Assistant implements AssistantService {
  List<(String, Map<String, Object?>)> calls = const [];
  bool isDown = false;
  final contexts = <String>[];
  final results = <String>[];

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
    if (isDown) throw const AssistantException('down', isOffline: true);
    contexts.add(context);
    for (final (name, input) in calls) {
      results.add(await runTool(name, input));
    }
    return 'OK';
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
  // The parts a model answers are hidden for now; they still have to work.
  setUp(() => Features.assistant = true);
  tearDown(() => Features.assistant = false);

  // A Tuesday, eight in the evening.
  final now = DateTime(2026, 3, 10, 20);
  late InMemoryTaskRepository tasks;
  late InMemoryExpenseRepository expenses;
  late _Assistant assistant;
  late QuickEntryRepository quick;
  late ChatRepository chat;
  late SharedPreferences preferences;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    preferences = await SharedPreferences.getInstance();
    await SettingsRepository(preferences).setAllowsAssistant(true);
    AppLocalizations l10n() => lookupAppLocalizations(const Locale('vi'));
    tasks = InMemoryTaskRepository();
    expenses = InMemoryExpenseRepository();
    assistant = _Assistant();
    quick = QuickEntryRepository(
      taskRepository: tasks,
      expenseRepository: expenses,
      eventRepository: InMemoryEventRepository(),
      noteRepository: InMemoryNoteRepository(),
      surfaceService: NoSurfaceService(),
      settingsRepository: SettingsRepository(preferences),
      l10n: l10n,
      clock: () => now,
      country: () => 'VN',
    );
    chat = ChatRepository(
      preferences: preferences,
      assistantService: assistant,
      taskRepository: tasks,
      noteRepository: InMemoryNoteRepository(),
      gardenRepository: FakeGardenRepository(tasks: tasks),
      expenseRepository: expenses,
      memoryRepository: InMemoryMemoryRepository(),
      quickEntryRepository: quick,
      interceptCounts: (_) async =>
          const InterceptCounts(resisted: 0, continued: 0),
      l10n: l10n,
      companionName: () => 'Momo',
      clock: () => now,
    );
  });

  Future<List<String>> titlesOn(DateTime day) async => [
    for (final item in await tasks.itemsFor(day)) item.task.title,
  ];

  group('the lines kept for a second look', () {
    test('hold only what could not be read', () async {
      expect(await quick.save('Mai ăn trưa 12h'), hasLength(1));
      expect(await quick.save('cà phê 45k'), hasLength(1));
      expect(await quick.save('hôm nay mệt quá'), isEmpty);

      expect(quick.pendingReview, [(text: 'hôm nay mệt quá', at: now)]);
    });

    test('are not kept while the AI is off', () async {
      await SettingsRepository(preferences).setAllowsAssistant(false);

      expect(await quick.save('hôm nay mệt quá'), isEmpty);
      expect(quick.pendingReview, isEmpty);
    });

    test('let the oldest go past thirty, and drop from the front', () async {
      for (var index = 0; index < 33; index++) {
        await quick.save('hôm nay mệt $index');
      }
      expect(quick.pendingReview, hasLength(30));
      expect(quick.pendingReview.first.text, 'hôm nay mệt 3');

      await quick.dropReviewed(8);
      expect(quick.pendingReview, hasLength(22));
      expect(quick.pendingReview.first.text, 'hôm nay mệt 11');
    });
  });

  group('the look by the model once there is a connection', () {
    test('tells it the lines and nothing about what was saved', () async {
      await quick.save('cà phê 45k');
      await quick.save('hôm nay mệt quá');

      expect(await chat.reviewQuickEntries(), 0);

      final context = assistant.contexts.single;
      expect(context, contains('- typed 2026-03-10 20:00: "hôm nay mệt quá"'));
      expect(context, isNot(contains('"cà phê 45k"')));
      expect(quick.pendingReview, isEmpty);
    });

    test('lets it save what the phone could not read', () async {
      expect(await quick.save('Lan sắp sinh nhật rồi đấy'), isEmpty);
      assistant.calls = [
        (
          'add_task',
          {
            'title': 'Mua quà sinh nhật Lan',
            'kind': 'todo',
            'date': '2026-03-28',
          },
        ),
      ];

      expect(await chat.reviewQuickEntries(), 1);
      expect(await titlesOn(DateTime(2026, 3, 28)), ['Mua quà sinh nhật Lan']);
    });

    test('keeps the lines when the model cannot be reached', () async {
      await quick.save('hôm nay mệt quá');
      assistant.isDown = true;

      expect(await chat.reviewQuickEntries(), 0);
      expect(quick.pendingReview, hasLength(1));

      assistant.isDown = false;
      await chat.reviewQuickEntries();
      expect(assistant.contexts, hasLength(1));
      expect(quick.pendingReview, isEmpty);
    });

    test('goes through a long list eight lines at a time', () async {
      for (var index = 0; index < 10; index++) {
        await quick.save('hôm nay mệt $index');
      }

      await chat.reviewQuickEntries();
      expect(quick.pendingReview, hasLength(2));
      await chat.reviewQuickEntries();
      expect(quick.pendingReview, isEmpty);
      expect(assistant.contexts, hasLength(2));
    });
  });

  test(
    'a date with a slash follows the phone: month first in the US',
    () async {
      QuickEntryRepository inCountry(String country) => QuickEntryRepository(
        taskRepository: tasks,
        expenseRepository: expenses,
        eventRepository: InMemoryEventRepository(),
        noteRepository: InMemoryNoteRepository(),
        surfaceService: NoSurfaceService(),
        settingsRepository: SettingsRepository(preferences),
        l10n: () => lookupAppLocalizations(const Locale('en')),
        clock: () => now,
        country: () => country,
      );

      final american = await inCountry('US').save('todo dentist 4/5');
      expect(dayKey(american.single.task!.dueDate!), '2026-04-05');

      final british = await inCountry('GB').save('todo dentist 4/5');
      expect(dayKey(british.single.task!.dueDate!), '2026-05-04');
    },
  );
}
