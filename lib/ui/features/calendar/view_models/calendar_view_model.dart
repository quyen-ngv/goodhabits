import 'package:flutter/foundation.dart';

import '../../../../data/repositories/bill_repository.dart';
import '../../../../data/repositories/event_repository.dart';
import '../../../../data/repositories/expense_repository.dart';
import '../../../../data/repositories/focus_repository.dart';
import '../../../../data/repositories/note_repository.dart';
import '../../../../data/repositories/task_repository.dart';
import '../../../../domain/models/bill.dart';
import '../../../../domain/models/day.dart';
import '../../../../domain/models/event.dart';
import '../../../../domain/models/expense.dart';
import '../../../../domain/models/schedule.dart';
import '../../../../domain/models/task.dart';

/// Something finished, and the day it was ticked off on: the day its tick
/// is taken back from.
typedef DoneItem = ({TodayItem item, DateTime day});

/// A line of a day's list, and the day it was ticked off on; null while it
/// is open.
typedef DayLine = ({TodayItem item, DateTime? doneOn});

/// What the app knows about one day: what was finished, spent, written
/// down and focused on.
@immutable
class DayJournal {
  const DayJournal({
    this.lines = const [],
    this.expenses = const [],
    this.notes = const [],
    this.focusMinutes = 0,
    this.bills = const [],
  });

  /// What was finished that day and what is still to do, as one list in the
  /// order of the list at home. A tick never moves a line.
  final List<DayLine> lines;

  /// What is still to do: for today everything left on its list, for any
  /// other day the to-dos that are for that day.
  List<TodayItem> get todos => [
    for (final line in lines)
      if (line.doneOn == null) line.item,
  ];

  /// The bills paid on that day that are too far ahead to have a to-do.
  final List<Bill> bills;

  /// What was finished that day, and the to-dos for that day that were
  /// finished today.
  List<DoneItem> get done => [
    for (final line in lines)
      if (line.doneOn case final day?) (item: line.item, day: day),
  ];

  /// What was spent that day, the latest first.
  final List<Expense> expenses;
  double get spent => totalOf(expenses);

  /// The notes written that day.
  final List<String> notes;
  final int focusMinutes;

  bool get isEmpty =>
      lines.isEmpty &&
      bills.isEmpty &&
      expenses.isEmpty &&
      notes.isEmpty &&
      focusMinutes == 0;
}

/// One month of the calendar, the days to remember on it, and the journal
/// of the day picked.
class CalendarViewModel extends ChangeNotifier {
  CalendarViewModel({
    required EventRepository eventRepository,
    required TaskRepository taskRepository,
    required ExpenseRepository expenseRepository,
    required NoteRepository noteRepository,
    required FocusRepository focusRepository,
    BillRepository? billRepository,
    DateTime Function() clock = DateTime.now,
  }) : _eventRepository = eventRepository,
       _taskRepository = taskRepository,
       _expenseRepository = expenseRepository,
       _noteRepository = noteRepository,
       _focusRepository = focusRepository,
       bills = billRepository,
       _clock = clock {
    final now = clock();
    _selected = DateTime(now.year, now.month, now.day);
    _month = DateTime(now.year, now.month);
  }

  /// How far ahead the list of what is coming looks.
  static const _upcomingDays = 366;
  static const _maxUpcoming = 8;

  final EventRepository _eventRepository;
  final TaskRepository _taskRepository;
  final ExpenseRepository _expenseRepository;
  final NoteRepository _noteRepository;
  final FocusRepository _focusRepository;
  final DateTime Function() _clock;

  /// The expenses that come back; null where none can.
  final BillRepository? bills;

  late DateTime _month;
  late DateTime _selected;
  List<LifeEvent> _events = const [];
  List<UpcomingEvent> _upcoming = const [];
  DayJournal _journal = const DayJournal();
  Set<int> _eventDays = const {};
  Set<int> _todoDays = const {};
  bool _hasError = false;

  /// The first day of the month on show.
  DateTime get month => _month;
  DateTime get selected => _selected;
  DateTime get today => _clock();
  bool get hasError => _hasError;

  /// The days of the month on show that have something to remember.
  Set<int> get eventDays => _eventDays;

  /// The days of the month on show that an open to-do or a bill is for.
  Set<int> get todoDays => _todoDays;

  /// What is to remember on the day picked.
  List<LifeEvent> get selectedEvents => [
    for (final event in _events)
      if (event.isOn(_selected)) event,
  ];

  /// What the day picked was like.
  DayJournal get journal => _journal;

  /// What comes next, soonest first.
  List<UpcomingEvent> get upcoming => _upcoming;

  Future<void> load() => _run(() async {});

  /// Shows the month [months] after the one on show; negative goes back.
  Future<void> shiftMonth(int months) {
    _month = DateTime(_month.year, _month.month + months);
    final now = _clock();
    // The month of today opens on today, any other on its first day.
    _selected = _month.year == now.year && _month.month == now.month
        ? DateTime(now.year, now.month, now.day)
        : _month;
    return load();
  }

  /// Back to the month and the day of today.
  Future<void> goToToday() {
    final now = _clock();
    _month = DateTime(now.year, now.month);
    _selected = DateTime(now.year, now.month, now.day);
    return load();
  }

  Future<void> select(DateTime day) {
    _selected = DateTime(day.year, day.month, day.day);
    return load();
  }

  /// Shows [day] and the month it is in.
  Future<void> show(DateTime day) {
    _month = DateTime(day.year, day.month);
    return select(day);
  }

  Future<void> addTask(
    String title,
    TaskKind kind, {
    int? reminderMinutes,
    String? icon,
    Schedule schedule = const Schedule(),
    DateTime? dueDate,
  }) => _run(
    () => _taskRepository.add(
      title: title.trim(),
      kind: kind,
      reminderMinutes: reminderMinutes,
      icon: icon,
      schedule: schedule,
      dueDate: dueDate,
    ),
  );

  /// Notes an expense, or with a [cycle] one that comes back.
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

  /// Saves [event]: a new one when it has no id yet.
  Future<void> save(LifeEvent event) => _run(
    () => event.id == 0
        ? _eventRepository.add(event)
        : _eventRepository.update(event),
  );

  Future<void> delete(LifeEvent event) =>
      _run(() => _eventRepository.delete(event.id));

  /// Ticks [item] off; it counts for today, whichever day is on show.
  Future<void> finish(TodayItem item) => _run(
    () => _taskRepository.setDone(
      taskId: item.task.id,
      day: _clock(),
      done: true,
    ),
  );

  /// Takes the tick of [done] back.
  Future<void> unfinish(DoneItem done) => _run(
    () => _taskRepository.setDone(
      taskId: done.item.task.id,
      day: done.day,
      done: false,
    ),
  );

  Future<void> deleteTask(Task task) =>
      _run(() => _taskRepository.delete(task.id));

  /// Takes back the last [deleteTask].
  Future<void> restoreTask(Task task) =>
      _run(() => _taskRepository.restore(task.id));

  Future<void> _run(Future<void> Function() change) async {
    try {
      await change();
      await this.bills?.sync();
      final bills = await this.bills?.all() ?? const <Bill>[];
      _events = await _eventRepository.all();
      final lastDay = DateTime(_month.year, _month.month + 1, 0).day;
      _eventDays = {
        for (var day = 1; day <= lastDay; day++)
          if (_events.any(
            (event) => event.isOn(DateTime(_month.year, _month.month, day)),
          ))
            day,
      };
      final monthEnd = DateTime(_month.year, _month.month, lastDay);
      final now = _clock();
      // Asked as of today for a month gone by: what was finished after it
      // is not open any more.
      final asOf = monthEnd.isBefore(now) ? now : monthEnd;
      _todoDays = {
        for (final item in await _taskRepository.itemsFor(asOf))
          if (item.task.dueDate case final due?
              when !item.isDone &&
                  due.year == _month.year &&
                  due.month == _month.month)
            due.day,
        for (var day = 1; day <= lastDay; day++)
          if (bills.any(
            (bill) => bill.isAheadOn(DateTime(_month.year, _month.month, day)),
          ))
            day,
      };
      _upcoming = (await _eventRepository.upcoming(
        _clock(),
        within: _upcomingDays,
      )).take(_maxUpcoming).toList();
      _journal = await _journalOf(_selected, bills);
      _hasError = false;
    } on Exception catch (error, stackTrace) {
      debugPrint('CalendarViewModel failed: $error\n$stackTrace');
      _hasError = true;
    }
    if (!_isDisposed) notifyListeners();
  }

  bool _isDisposed = false;

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }

  Future<DayJournal> _journalOf(DateTime day, List<Bill> bills) async {
    final now = _clock();
    final daysAhead = daysBetween(now, day);
    final lines = inDayOrder(
      await _linesOf(day, now, daysAhead),
      (line) => line.item.task,
    );
    // A day still to come has nothing else to look back on.
    if (daysAhead > 0) {
      return DayJournal(
        lines: lines,
        bills: [
          for (final bill in bills)
            if (bill.isAheadOn(day)) bill,
        ],
      );
    }
    final key = dayKey(day);
    final focus = await _focusRepository.totalsFor(day);
    return DayJournal(
      lines: lines,
      expenses: await _expenseRepository.between(day, day),
      notes: [
        for (final note in await _noteRepository.all())
          if (dayKey(note.createdAt) == key) note.body,
      ],
      focusMinutes: focus.minutes,
    );
  }

  /// The list of [day] as it was saved. Something for that day that was
  /// ticked off today stays on it, so a wrong tap can be taken back where
  /// it was made.
  Future<List<DayLine>> _linesOf(
    DateTime day,
    DateTime now,
    int daysAhead,
  ) async {
    final onDay = await _taskRepository.itemsFor(day);
    if (daysAhead == 0) {
      return [
        for (final item in onDay)
          (item: item, doneOn: item.isDone ? day : null),
      ];
    }
    final forDay = {
      for (final item in await _taskRepository.itemsFor(now))
        if (item.task.isFor(day)) item.task.id: item,
    };
    if (daysAhead < 0) {
      return [
        for (final item in onDay)
          if (item.isDone)
            (item: item, doneOn: day)
          // Not there today: it was finished on a day in between.
          else if (forDay[item.task.id] case final today?)
            (item: today, doneOn: today.isDone ? now : null),
      ];
    }
    return [
      for (final item in onDay)
        if (item.task.isFor(day) && forDay[item.task.id] == null)
          (item: item, doneOn: null),
      for (final item in forDay.values)
        if (item.isDone) (item: item, doneOn: now),
      // The two lists come apart, so what was added first leads.
    ]..sort((a, b) => a.item.task.id.compareTo(b.item.task.id));
  }
}
