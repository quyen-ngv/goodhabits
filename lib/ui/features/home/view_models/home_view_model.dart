import 'package:flutter/foundation.dart';

import '../../../../data/repositories/journey_repository.dart';
import '../../../../data/repositories/bill_repository.dart';
import '../../../../data/repositories/event_repository.dart';
import '../../../../data/repositories/expense_repository.dart';
import '../../../../data/repositories/garden_repository.dart';
import '../../../../data/repositories/task_repository.dart';
import '../../../../domain/models/bill.dart';
import '../../../../domain/models/companion_mood.dart';
import '../../../../domain/models/event.dart';
import '../../../../domain/models/expense.dart';
import '../../../../domain/models/level.dart';
import '../../../../domain/models/plant.dart';
import '../../../../domain/models/schedule.dart';
import '../../../../domain/models/task.dart';

class HomeViewModel extends ChangeNotifier {
  HomeViewModel({
    required TaskRepository taskRepository,
    required GardenRepository gardenRepository,
    required ExpenseRepository expenseRepository,
    EventRepository? eventRepository,
    JourneyRepository? journeyRepository,
    BillRepository? billRepository,
    DateTime Function() clock = DateTime.now,
  }) : _eventRepository = eventRepository,
       bills = billRepository,
       _journeyRepository = journeyRepository,
       _taskRepository = taskRepository,
       _gardenRepository = gardenRepository,
       _expenseRepository = expenseRepository,
       _clock = clock;

  final TaskRepository _taskRepository;
  final GardenRepository _gardenRepository;
  final ExpenseRepository _expenseRepository;
  final EventRepository? _eventRepository;
  final JourneyRepository? _journeyRepository;
  final DateTime Function() _clock;

  /// The expenses that come back; null where none can.
  final BillRepository? bills;

  /// How far ahead the scene looks for a day to remember.
  static const _eventDays = 30;

  List<UpcomingEvent> _upcoming = const [];
  bool _hasSyncedEvents = false;

  /// The days to remember that come within a month, soonest first.
  List<UpcomingEvent> get upcoming => _upcoming;

  List<TodayItem> _items = const [];
  Garden? _garden;
  double _spentToday = 0;
  int _celebrations = 0;
  bool _isLoading = true;
  bool _hasError = false;

  /// Today's habits and to-dos, see [_byTime].
  List<TodayItem> get items => _items;
  bool get isLoading => _isLoading;
  bool get hasError => _hasError;

  DateTime get today => _clock();

  int get total => _items.length;
  int get doneCount => _items.where((item) => item.isDone).length;
  CompanionMood get mood => moodFor(done: doneCount, total: total);

  /// Everything grown so far. Today's plant gains one step per finished item
  /// and per scroll skipped.
  Garden get garden => _garden ?? Garden(stepsByDay: const {}, today: today);
  DayPlant get plant => garden.todayPlant;

  /// What the user noted as spent today.
  double get spentToday => _spentToday;

  /// How far everything grown so far has taken the user.
  GardenLevel get level => GardenLevel.of(garden);

  /// Goes up each time the user finishes an item, so the companion can
  /// celebrate exactly once per finish.
  int get celebrations => _celebrations;

  Future<void> load() => _run(() async => bills?.sync());

  Future<void> add(
    String title,
    TaskKind kind, {
    int? reminderMinutes,
    String? icon,
    Schedule schedule = const Schedule(),
    DateTime? dueDate,
  }) {
    final trimmed = title.trim();
    if (trimmed.isEmpty) return Future.value();
    return _run(
      () => _taskRepository.add(
        title: trimmed,
        kind: kind,
        reminderMinutes: reminderMinutes,
        icon: icon,
        schedule: schedule,
        dueDate: dueDate,
      ),
    );
  }

  /// Saves new values for [item]. A blank title changes nothing.
  Future<void> edit(
    TodayItem item, {
    required String title,
    required TaskKind kind,
    required int? reminderMinutes,
    required String? icon,
    Schedule? schedule,
    DateTime? dueDate,
  }) {
    final trimmed = title.trim();
    if (trimmed.isEmpty) return Future.value();
    return _run(
      () => _taskRepository.update(
        item.task
            .edited(
              title: trimmed,
              kind: kind,
              reminderMinutes: reminderMinutes,
              icon: icon,
              schedule: schedule,
            )
            .withDueDate(kind == TaskKind.todo ? dueDate : null),
      ),
    );
  }

  /// The items with a time, which the clock keeps in order.
  List<TodayItem> get timed => [
    for (final item in _items)
      if (item.task.reminderMinutes != null) item,
  ];

  /// The items without a time, in the order the user gave them.
  List<TodayItem> get untimed => [
    for (final item in _items)
      if (item.task.reminderMinutes == null) item,
  ];

  /// Moves the item at [from] among the [untimed] ones to [to], where both
  /// count positions before the move.
  Future<void> reorder(int from, int to) {
    final moved = untimed;
    moved.insert(to > from ? to - 1 : to, moved.removeAt(from));
    // Shown at once, so the item stays where the finger left it.
    _items = List.unmodifiable([...timed, ...moved]);
    notifyListeners();
    return _run(
      () => _taskRepository.reorder([for (final item in _items) item.task.id]),
    );
  }

  Future<void> toggle(TodayItem item) => _run(() async {
    await _taskRepository.setDone(
      taskId: item.task.id,
      day: _clock(),
      done: !item.isDone,
    );
    if (!item.isDone) {
      _celebrations++;
      await _maySetOff();
    }
  });

  /// Sends the companion off once today's list is done or today's plant is
  /// in bloom, whichever comes first. It leaves at most once a day.
  Future<void> _maySetOff() async {
    final journeys = _journeyRepository;
    if (journeys == null) return;
    final today = _clock();
    final items = await _taskRepository.itemsFor(today);
    final isListDone = items.isNotEmpty && items.every((item) => item.isDone);
    if (isListDone ||
        (await _gardenRepository.load(today)).todayPlant.isBloomed) {
      await journeys.depart();
    }
  }

  Future<void> addExpense({
    required double amount,
    required String note,
    required ExpenseCategory category,
    required DateTime day,
    String? photoPath,
    int? minutes,
    BillingCycle? cycle,
  }) => _run(() async {
    final bills = this.bills;
    if (cycle != null && bills != null) {
      return bills.add(
        Bill(
          id: 0,
          name: note,
          amount: amount,
          category: category,
          cycle: cycle,
          firstDay: DateTime(day.year, day.month, day.day),
          minutes: minutes,
        ),
        photoPath: photoPath,
      );
    }
    await _expenseRepository.add(
      amount: amount,
      note: note,
      category: category,
      day: day,
      photoPath: photoPath,
      minutes: minutes,
    );
  });

  Future<void> delete(TodayItem item) =>
      _run(() => _taskRepository.delete(item.task.id));

  /// Takes back the last [delete].
  Future<void> restore(TodayItem item) =>
      _run(() => _taskRepository.restore(item.task.id));

  /// Habits and to-dos as one list: those with a time first, earliest on
  /// top, then the rest in the order they were added.
  static List<TodayItem> _byTime(List<TodayItem> items) {
    final timed = [
      for (final item in items)
        if (item.task.reminderMinutes != null) item,
    ];
    // Dart's sort is not stable, so equal times fall back to the old place.
    timed.sort((a, b) {
      final byTime = a.task.reminderMinutes!.compareTo(b.task.reminderMinutes!);
      return byTime != 0
          ? byTime
          : items.indexOf(a).compareTo(items.indexOf(b));
    });
    return [
      ...timed,
      for (final item in items)
        if (item.task.reminderMinutes == null) item,
    ];
  }

  /// Applies [change], then reloads today so the screen always shows what is
  /// stored.
  Future<void> _run(Future<void> Function() change) async {
    try {
      await change();
      final today = _clock();
      _items = List.unmodifiable(
        _byTime(await _taskRepository.itemsFor(today)),
      );
      _garden = await _gardenRepository.load(today);
      _spentToday = totalOf(await _expenseRepository.between(today, today));
      final events = _eventRepository;
      if (events != null) {
        _upcoming = await events.upcoming(today, within: _eventDays);
        if (!_hasSyncedEvents) {
          // Once per start: a yearly day gets its next reminder.
          _hasSyncedEvents = true;
          await events.syncReminders();
        }
      }
      _hasError = false;
    } on Exception catch (error, stackTrace) {
      debugPrint('HomeViewModel failed: $error\n$stackTrace');
      _hasError = true;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
