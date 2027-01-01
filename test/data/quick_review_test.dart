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
    AppLocalizations l10n() => lookupAppLocalizations(const Locale('vi'));
    tasks = InMemoryTaskRepository();
    expenses = InMemoryExpenseRepository();
    assistant = _Assistant();
    quick = QuickEntryRepository(
      taskRepository: tasks,
      expenseRepository: expenses,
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
    test('hold what was saved and what could not be read', () async {
      final todo = await quick.save('Mai ăn trưa 12h');
      final spent = await quick.save('cà phê 45k');
      expect(await quick.save('hôm nay mệt quá'), isNull);

      final pending = quick.pendingReview;
      expect(pending.map((line) => line.text), [
        'Mai ăn trưa 12h',
        'cà phê 45k',
        'hôm nay mệt quá',
      ]);
      expect(pending[0].taskId, todo!.task!.id);
      expect(pending[1].expenseId, spent!.expense!.id);
      expect(pending[2].taskId, isNull);
      expect(pending[2].expenseId, isNull);
      expect(pending[0].at, now);
    });

    test('let the oldest go past thirty, and drop from the front', () async {
      for (var index = 0; index < 33; index++) {
        await quick.save('todo việc $index', isCapture: true);
      }
      expect(quick.pendingReview, hasLength(30));
      expect(quick.pendingReview.first.text, 'todo việc 3');

      await quick.dropReviewed(8);
      expect(quick.pendingReview, hasLength(22));
      expect(quick.pendingReview.first.text, 'todo việc 11');
    });
  });

  group('the look by the model once there is a connection', () {
    test('tells it each line and what the phone made of it', () async {
      await quick.save('Mai ăn trưa 12h');
      await quick.save('cà phê 45k');
      await quick.save('hôm nay mệt quá');

      expect(await chat.reviewQuickEntries(), 0);

      final context = assistant.contexts.single;
      expect(context, contains('"Mai ăn trưa 12h" -> saved to-do id'));
      expect(context, contains('title "ăn trưa", day 2026-03-11, time 12:00'));
      expect(context, contains('"cà phê 45k" -> saved expense id'));
      expect(context, contains('amount 45000'));
      expect(context, contains('"hôm nay mệt quá" -> nothing saved'));
      expect(quick.pendingReview, isEmpty);
    });

    test('lets it move a to-do to the right day and time', () async {
      // The phone takes a time already past as tomorrow; the person meant
      // Friday.
      final saved = await quick.save('họp với sếp 9h', isCapture: true);
      final id = saved!.task!.id;
      assistant.calls = [
        (
          'update_task',
          {'task_id': id, 'date': '2026-03-13', 'reminder_time': '09:30'},
        ),
      ];

      expect(await chat.reviewQuickEntries(), 1);

      final task = await tasks.find(id);
      expect(dayKey(task!.dueDate!), '2026-03-13');
      expect(task.reminderMinutes, 9 * 60 + 30);
      expect(task.title, 'họp với sếp');
      expect(await titlesOn(DateTime(2026, 3, 11)), isEmpty);
      expect(await titlesOn(DateTime(2026, 3, 13)), ['họp với sếp']);
      expect(quick.pendingReview, isEmpty);
    });

    test('lets it take the day off a to-do, or delete a later one', () async {
      final first = await quick.save('todo gọi mẹ mai');
      final second = await quick.save('todo nộp báo cáo thứ sáu');
      assistant.calls = [
        ('update_task', {'task_id': first!.task!.id, 'date': ''}),
        ('delete_task', {'task_id': second!.task!.id}),
      ];

      await chat.reviewQuickEntries();

      expect((await tasks.find(first.task!.id))!.dueDate, isNull);
      expect(await tasks.find(second.task!.id), isNull);
      expect(assistant.results, everyElement(isNot(startsWith('Failed'))));
    });

    test('lets it save what the phone could not read', () async {
      expect(await quick.save('sinh nhật Lan cuối tháng nhớ mua quà'), isNull);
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
      await quick.save('Mai ăn trưa 12h');
      assistant.isDown = true;

      expect(await chat.reviewQuickEntries(), 0);
      expect(quick.pendingReview, hasLength(1));

      assistant.isDown = false;
      await chat.reviewQuickEntries();
      expect(assistant.contexts, hasLength(1));
      expect(quick.pendingReview, isEmpty);
    });

    test('does not ask about what the person deleted since', () async {
      final saved = await quick.save('Mai ăn trưa 12h');
      await tasks.delete(saved!.task!.id);

      expect(await chat.reviewQuickEntries(), 0);
      expect(assistant.contexts, isEmpty);
      expect(quick.pendingReview, isEmpty);
    });

    test('goes through a long list eight lines at a time', () async {
      for (var index = 0; index < 10; index++) {
        await quick.save('todo việc $index', isCapture: true);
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
        surfaceService: NoSurfaceService(),
        settingsRepository: SettingsRepository(preferences),
        l10n: () => lookupAppLocalizations(const Locale('en')),
        clock: () => now,
        country: () => country,
      );

      final american = await inCountry('US').save('todo dentist 4/5');
      expect(dayKey(american!.task!.dueDate!), '2026-04-05');

      final british = await inCountry('GB').save('todo dentist 4/5');
      expect(dayKey(british!.task!.dueDate!), '2026-05-04');
    },
  );
}
