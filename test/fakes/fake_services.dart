import 'dart:async';
import 'dart:typed_data';

import 'package:companion/data/repositories/event_repository.dart';
import 'package:companion/data/repositories/chat_repository.dart';
import 'package:companion/data/repositories/bill_repository.dart';
import 'package:companion/data/repositories/expense_repository.dart';
import 'package:companion/data/repositories/garden_repository.dart';
import 'package:companion/data/repositories/memory_repository.dart';
import 'package:companion/data/repositories/note_repository.dart';
import 'package:companion/data/repositories/task_repository.dart';
import 'package:companion/data/repositories/wallet_repository.dart';
import 'package:companion/data/services/assistant_service.dart';
import 'package:companion/data/services/blocker_service.dart';
import 'package:companion/data/services/photo_picker_service.dart';
import 'package:companion/data/services/reminder_service.dart';
import 'package:companion/domain/models/event.dart';
import 'package:companion/domain/models/block_window.dart';
import 'package:companion/domain/models/blocking.dart';
import 'package:companion/domain/models/day.dart';
import 'package:companion/domain/models/bill.dart';
import 'package:companion/domain/models/expense.dart';
import 'package:companion/domain/models/memory.dart';
import 'package:companion/domain/models/note.dart';
import 'package:companion/domain/models/plant.dart';
import 'package:companion/domain/models/schedule.dart';
import 'package:companion/domain/models/wallet_item.dart';
import 'package:companion/l10n/app_localizations.dart';
import 'package:companion/ui/features/chat/view_models/chat_view_model.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Records which reminders are scheduled instead of touching the system.
class FakeReminderService implements ReminderService {
  /// Task id → minutes after midnight.
  final scheduled = <int, int>{};
  bool failNext = false;

  @override
  Future<bool> requestPermission() async => true;

  /// Task id → the days and the alarm setting it was scheduled with.
  final schedules = <int, Schedule>{};

  @override
  Future<void> scheduleDaily({
    required int taskId,
    required String title,
    required int minutes,
    Schedule schedule = const Schedule(),
    DateTime? onDay,
  }) async {
    if (failNext) {
      failNext = false;
      throw Exception('notifications unavailable');
    }
    scheduled[taskId] = minutes;
    schedules[taskId] = schedule;
    setCalls.add(taskId);
    if (onDay == null) {
      singleDays.remove(taskId);
    } else {
      singleDays[taskId] = onDay;
    }
  }

  /// Every task a reminder was set for, in order, repeats included.
  final setCalls = <int>[];

  /// Task id → the one day its reminder comes on.
  final singleDays = <int, DateTime>{};

  /// The task whose alarm is ringing.
  int? ringing;

  @override
  Stream<int> get alarms => const Stream.empty();

  @override
  Future<int?> ringingAlarm() async => ringing;

  /// Tasks that asked to be checked on after their alarm.
  final awakeChecks = <int>[];

  @override
  Future<void> scheduleAwakeCheck(int taskId) async => awakeChecks.add(taskId);

  @override
  Future<void> cancel(int taskId, {bool keepsCheck = false}) async {
    scheduled.remove(taskId);
    if (!keepsCheck) awakeChecks.remove(taskId);
  }

  /// Event id and slot → when its reminder comes.
  final events = <(int, int), DateTime>{};

  @override
  Future<void> scheduleEvent({
    required int eventId,
    required int slot,
    required String title,
    required String body,
    required DateTime when,
  }) async {
    events[(eventId, slot)] = when;
    bodies[(eventId, slot)] = body;
  }

  /// Event id and slot → what its reminder says.
  final bodies = <(int, int), String>{};

  @override
  Future<void> cancelEvent(int eventId) async =>
      events.removeWhere((key, _) => key.$1 == eventId);
}

/// Stands in for the platform blocker and records what was asked of it.
class FakeBlockerService with NoSystemShield {
  FakeBlockerService({this.installed = const [], this.enabled = false});

  final List<BlockTarget> installed;
  bool enabled;
  Set<String> blocked = {};
  final passes = <String, int>{};
  int goHomeCalls = 0;
  bool isSuspended = false;

  @override
  Future<void> setSuspended(bool isSuspended) async =>
      this.isSuspended = isSuspended;

  /// The quiet hours last handed over.
  List<BlockWindow> windows = const [];

  @override
  Future<void> setWindows(List<BlockWindow> windows) async =>
      this.windows = windows;

  /// Null hides the switch, as where the system does it by itself.
  bool? muting;

  @override
  Future<bool?> isMuting() async => muting;

  @override
  Future<void> setMuting(bool isMuting) async => muting = isMuting;

  /// Until when blocking was last switched off.
  DateTime? pausedUntil;

  @override
  Future<void> setPausedUntil(DateTime? until) async => pausedUntil = until;

  final _intercepts = StreamController<String>.broadcast();

  @override
  bool get isSupported => true;

  @override
  Stream<String> get intercepts => _intercepts.stream;

  @override
  Future<String?> consumePendingIntercept() async => null;

  @override
  Future<bool> isEnabled() async => enabled;

  @override
  Future<void> openPermissionSettings() async {}

  @override
  Future<List<BlockTarget>> installedTargets(List<String> candidates) async => [
    for (final target in installed)
      if (candidates.contains(target.package)) target,
  ];

  @override
  Future<List<BlockTarget>> launchableApps() async => installed;

  @override
  Future<Uint8List?> appIcon(String package) async => null;

  @override
  Future<Set<String>> blockedPackages() async => blocked;

  @override
  Future<void> setBlockedPackages(Set<String> packages) async =>
      blocked = packages;

  @override
  Future<void> grantPass(String package, int minutes) async =>
      passes[package] = minutes;

  @override
  Future<void> goHome() async => goHomeCalls++;

  /// What the system says about how long the apps were used.
  Map<String, int>? Function(DateTime from, DateTime to)? usageOf;

  @override
  Future<Map<String, int>?> usage(DateTime from, DateTime to) async =>
      usageOf?.call(from, to);
}

/// A garden with a fixed number of skipped scrolls and nothing in the past.
/// A garden whose today grows by [resisted] and, when [tasks] is given, by
/// the items finished there. [earlier] holds the steps of other days.
class FakeGardenRepository implements GardenRepository {
  FakeGardenRepository({this.tasks});

  final TaskRepository? tasks;
  int resisted = 0;
  Map<String, int> earlier = {};

  @override
  Future<Garden> load(DateTime today) async {
    final items = await tasks?.itemsFor(today) ?? const [];
    final steps = resisted + items.where((item) => item.isDone).length;
    return Garden(
      stepsByDay: {...earlier, if (steps > 0) dayKey(today): steps},
      today: today,
    );
  }
}

/// A model that is never there, so the companion answers from the device.
class NoAssistantService implements AssistantService {
  @override
  bool get isAvailable => false;

  @override
  Future<String> reply({
    required String companionName,
    required String context,
    required List<AssistantTurn> history,
    required List<String> tools,
    required AssistantToolRunner runTool,
  }) => throw const AssistantException('No model');

  @override
  Future<ChatCompaction> compact({
    required String companionName,
    required String day,
    required String language,
    required List<AssistantTurn> transcript,
    required List<AssistantMemory> memories,
  }) => throw const AssistantException('No model');

  @override
  Future<ReceiptReading?> readReceipt({
    required List<int> bytes,
    required String mediaType,
    required String language,
    required String currency,
    required String today,
  }) => throw const AssistantException('No model');
}

class InMemoryNoteRepository implements NoteRepository {
  final _notes = <Note>[];

  @override
  Future<List<Note>> all() async => _notes.reversed.toList();

  @override
  Future<Note> add(String body) async {
    final note = Note(
      id: _notes.length + 1,
      body: body,
      createdAt: DateTime(2026, 3, 10),
    );
    _notes.add(note);
    return note;
  }

  @override
  Future<void> update(int noteId, String body) async {
    final index = _notes.indexWhere((note) => note.id == noteId);
    _notes[index] = Note(
      id: noteId,
      body: body,
      createdAt: _notes[index].createdAt,
    );
  }

  @override
  Future<void> delete(int noteId) async =>
      _notes.removeWhere((note) => note.id == noteId);
}

class InMemoryExpenseRepository implements ExpenseRepository {
  final _expenses = <Expense>[];
  var _nextId = 1;

  @override
  Future<List<Expense>> between(DateTime from, DateTime to) async => [
    for (final expense in _expenses.reversed)
      if (dayKey(expense.day).compareTo(dayKey(from)) >= 0 &&
          dayKey(expense.day).compareTo(dayKey(to)) <= 0)
        expense,
  ];

  @override
  Future<Expense?> find(int expenseId) async =>
      _expenses.where((expense) => expense.id == expenseId).firstOrNull;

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
  }) async {
    final expense = Expense(
      photoPath: photoPath,
      minutes: minutes,
      billId: billId,
      taskId: taskId,
      id: _nextId++,
      amount: amount,
      note: note,
      category: category,
      day: DateTime(day.year, day.month, day.day),
      createdAt: day,
    );
    _expenses.add(expense);
    return expense;
  }

  @override
  Future<void> update(Expense expense) async {
    _expenses[_expenses.indexWhere((old) => old.id == expense.id)] = expense;
  }

  @override
  Future<void> delete(int expenseId) async =>
      _expenses.removeWhere((expense) => expense.id == expenseId);
}

/// Bills without their to-dos and expenses, which the tests of the real
/// repository cover.
class InMemoryBillRepository implements BillRepository {
  final saved = <Bill>[];
  Bill? _stopped;

  @override
  Future<List<Bill>> all() async => [...saved];

  @override
  Future<Bill?> find(int id) async =>
      saved.where((bill) => bill.id == id).firstOrNull;

  @override
  Future<void> add(Bill bill, {String? photoPath}) async => saved.add(
    Bill(
      id: saved.length + 1,
      name: bill.name,
      amount: bill.amount,
      cycle: bill.cycle,
      firstDay: bill.firstDay,
      category: bill.category,
      minutes: bill.minutes,
    ),
  );

  @override
  Future<void> update(Bill bill, {int? movedTaskId}) async =>
      saved[saved.indexWhere((old) => old.id == bill.id)] = bill;

  @override
  Future<void> follow(
    Expense before,
    Expense after,
    BillingCycle? cycle,
  ) async {}

  @override
  Future<void> stop(int id) async {
    _stopped = await find(id);
    saved.removeWhere((bill) => bill.id == id);
  }

  @override
  Future<void> resume(int id) async => saved.add(_stopped!);

  @override
  Future<void> sync() async {}
}

/// Keeps wallet photos as rows only; no file is copied.
class InMemoryWalletRepository implements WalletRepository {
  final _items = <WalletItem>[];
  var _nextId = 1;

  @override
  Future<List<WalletItem>> all() async => _items.reversed.toList();

  @override
  Future<WalletItem> add({
    required String sourcePath,
    required String title,
  }) async {
    final item = WalletItem(
      id: _nextId++,
      title: title,
      path: sourcePath,
      createdAt: DateTime(2026, 3, 10),
    );
    _items.add(item);
    return item;
  }

  @override
  Future<void> rename(int itemId, String title) async {
    final index = _items.indexWhere((item) => item.id == itemId);
    final old = _items[index];
    _items[index] = WalletItem(
      id: old.id,
      title: title,
      path: old.path,
      createdAt: old.createdAt,
    );
  }

  @override
  Future<void> replacePhoto(int itemId, String sourcePath) async {
    final index = _items.indexWhere((item) => item.id == itemId);
    final old = _items[index];
    _items[index] = WalletItem(
      id: old.id,
      title: old.title,
      path: sourcePath,
      createdAt: old.createdAt,
    );
  }

  @override
  Future<void> delete(int itemId) async =>
      _items.removeWhere((item) => item.id == itemId);
}

/// Hands back [path] as if the user had picked that photo.
class FakePhotoPickerService implements PhotoPickerService {
  FakePhotoPickerService([this.path]);

  final String? path;

  @override
  Future<String?> pick({required bool fromCamera}) async => path;

  @override
  Future<String?> edit(String path, {required String title}) async => null;
}

class InMemoryMemoryRepository implements MemoryRepository {
  final _memories = <Memory>[];
  var _nextId = 1;

  @override
  Future<List<Memory>> all() async => [..._memories];

  @override
  Future<Memory> add(String fact) async {
    final memory = Memory(
      id: _nextId++,
      fact: fact,
      createdAt: DateTime(2026, 3, 10),
    );
    _memories.add(memory);
    return memory;
  }

  @override
  Future<void> delete(int memoryId) async =>
      _memories.removeWhere((memory) => memory.id == memoryId);
}

/// A chat that works without a model, over [taskRepository].
Future<ChatViewModel> offlineChatViewModel({
  required TaskRepository taskRepository,
  required GardenRepository gardenRepository,
  Future<void> Function()? onListChanged,
}) async => ChatViewModel(
  chatRepository: ChatRepository(
    preferences: await SharedPreferences.getInstance(),
    assistantService: NoAssistantService(),
    taskRepository: taskRepository,
    noteRepository: InMemoryNoteRepository(),
    gardenRepository: gardenRepository,
    expenseRepository: InMemoryExpenseRepository(),
    memoryRepository: InMemoryMemoryRepository(),
    l10n: () => lookupAppLocalizations(const Locale('en')),
    companionName: () => 'Momo',
  ),
  taskRepository: taskRepository,
  onListChanged: onListChanged ?? () async {},
);

/// The days to remember, kept in a list.
class InMemoryEventRepository implements EventRepository {
  final saved = <LifeEvent>[];
  var _nextId = 1;

  @override
  Future<List<LifeEvent>> all() async => [...saved];

  @override
  Future<List<UpcomingEvent>> upcoming(DateTime from, {int within = 30}) async {
    final found = [
      for (final event in saved)
        if (event.nextOn(from) case final on?)
          (event: event, on: on, daysLeft: daysBetween(from, on)),
    ];
    return found.where((next) => next.daysLeft <= within).toList()
      ..sort((a, b) => a.on.compareTo(b.on));
  }

  @override
  Future<LifeEvent> add(LifeEvent event) async {
    saved.add(event.withId(_nextId++));
    return saved.last;
  }

  @override
  Future<void> update(LifeEvent event) async =>
      saved[saved.indexWhere((old) => old.id == event.id)] = event;

  @override
  Future<void> delete(int eventId) async =>
      saved.removeWhere((event) => event.id == eventId);

  @override
  Future<void> syncReminders() async {}
}
