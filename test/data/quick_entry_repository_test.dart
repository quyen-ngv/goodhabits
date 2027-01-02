import 'package:companion/data/repositories/quick_entry_repository.dart';
import 'package:companion/data/repositories/settings_repository.dart';
import 'package:companion/data/repositories/sqlite_task_repository.dart';
import 'package:companion/data/services/database_service.dart';
import 'package:companion/data/services/surface_service.dart';
import 'package:companion/domain/models/day.dart';
import 'package:companion/domain/models/expense.dart';
import 'package:companion/l10n/app_localizations_en.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../fakes/fake_services.dart';

class _TypedOutside extends NoSurfaceService {
  _TypedOutside(this.lines);

  List<({String text, DateTime at})> lines;
  final results = <({String title, String body, bool isAdded})>[];
  int finished = 0;

  @override
  Future<void> showQuickResult({
    required String title,
    required String body,
    required bool isAdded,
  }) async => results.add((title: title, body: body, isAdded: isAdded));

  @override
  Future<void> finishQuickEntry() async => finished++;

  @override
  Future<List<({String text, DateTime at})>> takeQuickEntries() async {
    final taken = lines;
    lines = const [];
    return taken;
  }
}

class _FullDisk extends InMemoryExpenseRepository {
  @override
  Future<Expense> add({
    required double amount,
    required String note,
    required ExpenseCategory category,
    required DateTime day,
    String? photoPath,
    int? minutes,
    int? billId,
    int? taskId,
  }) async => throw Exception('disk full');
}

void main() {
  late DatabaseService databaseService;
  late SqliteTaskRepository tasks;
  late InMemoryExpenseRepository expenses;
  late _TypedOutside surface;
  late QuickEntryRepository quick;
  final now = DateTime(2026, 3, 10, 10);

  setUpAll(() async {
    sqfliteFfiInit();
    await initializeDateFormatting('en');
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    databaseService = DatabaseService(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
    tasks = SqliteTaskRepository(
      databaseService: databaseService,
      reminderService: FakeReminderService(),
    );
    expenses = InMemoryExpenseRepository();
    surface = _TypedOutside(const []);
    quick = QuickEntryRepository(
      taskRepository: tasks,
      expenseRepository: expenses,
      eventRepository: InMemoryEventRepository(),
      noteRepository: InMemoryNoteRepository(),
      surfaceService: surface,
      settingsRepository: SettingsRepository(
        await SharedPreferences.getInstance(),
      ),
      l10n: AppLocalizationsEn.new,
      clock: () => now,
    );
  });

  tearDown(() => databaseService.close());

  Future<QuickSaved?> save(String text) async =>
      (await quick.save(text)).firstOrNull;

  Future<List<String>> titlesOn(DateTime day) async => [
    for (final item in await tasks.itemsFor(day)) item.task.title,
  ];

  test('a line with an amount becomes an expense of that day', () async {
    final saved = await save('spend 300k lunch');

    expect(saved?.expense?.amount, 300000);
    expect(saved?.expense?.note, 'lunch');
    expect(dayKey(saved!.expense!.day), dayKey(now));
  });

  test('a to-do for a later day waits out of sight until that day', () async {
    final saved = await save('todo call mum tomorrow 9am');

    expect(saved?.task?.title, 'call mum');
    expect(saved?.task?.reminderMinutes, 9 * 60);
    expect(await titlesOn(now), isEmpty);
    expect(await titlesOn(DateTime(2026, 3, 11)), ['call mum']);
    // Not done on its day: it stays in the list after it.
    expect(await titlesOn(DateTime(2026, 3, 13)), ['call mum']);
  });

  test('a time that has passed today means tomorrow', () async {
    final saved = await save('todo stretch 9am');

    expect(dayKey(saved!.task!.dueDate!), dayKey(DateTime(2026, 3, 11)));
  });

  test('a line that is neither is left alone', () async {
    expect(await save('how are you today?'), isNull);
    expect(await titlesOn(now), isEmpty);
  });

  test('lines typed outside the app are saved once, with their time', () async {
    surface.lines = [
      (text: 'coffee 45k', at: DateTime(2026, 3, 9, 8)),
      (text: 'buy milk', at: DateTime(2026, 3, 9, 20)),
    ];

    expect(await quick.importCaptured(), 2);
    expect(await quick.importCaptured(), 0);

    final spent = await expenses.between(
      DateTime(2026, 3, 9),
      DateTime(2026, 3, 9),
    );
    expect(spent.single.amount, 45000);
    expect(await titlesOn(now), ['buy milk']);
  });

  test('a line typed into the notification is answered with what it '
      'became', () async {
    surface.lines = [
      (text: '45k coffee', at: now),
      (text: 'todo call mum tomorrow 9am', at: now),
    ];

    expect(await quick.saveTyped(), 2);

    expect(surface.results, hasLength(2));
    expect(surface.results.every((result) => result.isAdded), isTrue);
    expect(surface.results.first.title, 'Added to spending');
    expect(surface.results.first.body, '45000.0 · coffee');
    expect(surface.results.last.title, 'Added to your to-dos');
    expect(surface.results.last.body, startsWith('call mum · Mar 11 · 9:00'));
    expect(surface.finished, 1);
  });

  test('a line that cannot be saved is said to be missing, and the next one '
      'still has its turn', () async {
    surface.lines = [
      (text: '45k coffee', at: now),
      (text: 'todo call mum', at: now),
    ];
    final broken = QuickEntryRepository(
      taskRepository: tasks,
      expenseRepository: _FullDisk(),
      eventRepository: InMemoryEventRepository(),
      noteRepository: InMemoryNoteRepository(),
      surfaceService: surface,
      settingsRepository: SettingsRepository(
        await SharedPreferences.getInstance(),
      ),
      l10n: AppLocalizationsEn.new,
      clock: () => now,
    );

    expect(await broken.saveTyped(), 1);

    expect(surface.results.first.isAdded, isFalse);
    expect(surface.results.first.title, 'Not added');
    expect(surface.results.first.body, contains('45k coffee'));
    expect(surface.results.last.isAdded, isTrue);
    expect(surface.finished, 1);
  });

  test('lines brought in when the app opens are not reported outside '
      'it', () async {
    surface.lines = [(text: '45k coffee', at: now)];

    expect(await quick.importCaptured(), 1);
    expect(surface.results, isEmpty);
  });
}
