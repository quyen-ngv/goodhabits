import 'package:flutter/foundation.dart';

import '../../../../data/repositories/event_repository.dart';
import '../../../../data/repositories/expense_repository.dart';
import '../../../../data/repositories/focus_repository.dart';
import '../../../../data/repositories/note_repository.dart';
import '../../../../data/repositories/task_repository.dart';
import '../../../../domain/models/day.dart';
import '../../../../domain/models/event.dart';
import '../../../../domain/models/expense.dart';

/// What the app knows about one day: what was finished, spent, written
/// down and focused on.
@immutable
class DayJournal {
  const DayJournal({
    this.done = const [],
    this.spent = 0,
    this.notes = const [],
    this.focusMinutes = 0,
    this.todos = const [],
  });

  /// The to-dos that are for that day, done or not.
  /// [minutes] is the time one is set for, as minutes after midnight.
  final List<({String title, bool isDone, int? minutes})> todos;

  /// Titles of the items finished that day.
  final List<String> done;
  final double spent;

  /// The notes written that day.
  final List<String> notes;
  final int focusMinutes;

  bool get isEmpty =>
      done.isEmpty &&
      todos.isEmpty &&
      spent == 0 &&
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
    DateTime Function() clock = DateTime.now,
  }) : _eventRepository = eventRepository,
       _taskRepository = taskRepository,
       _expenseRepository = expenseRepository,
       _noteRepository = noteRepository,
       _focusRepository = focusRepository,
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

  /// The days of the month on show that an open to-do is for.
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

  /// Saves [event]: a new one when it has no id yet.
  Future<void> save(LifeEvent event) => _run(
    () => event.id == 0
        ? _eventRepository.add(event)
        : _eventRepository.update(event),
  );

  Future<void> delete(LifeEvent event) =>
      _run(() => _eventRepository.delete(event.id));

  Future<void> _run(Future<void> Function() change) async {
    try {
      await change();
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
      _todoDays = {
        for (final item in await _taskRepository.itemsFor(monthEnd))
          if (item.task.dueDate case final due?
              when !item.isDone &&
                  due.year == _month.year &&
                  due.month == _month.month)
            due.day,
      };
      _upcoming = (await _eventRepository.upcoming(
        _clock(),
        within: _upcomingDays,
      )).take(_maxUpcoming).toList();
      _journal = await _journalOf(_selected);
      _hasError = false;
    } on Exception catch (error, stackTrace) {
      debugPrint('CalendarViewModel failed: $error\n$stackTrace');
      _hasError = true;
    }
    notifyListeners();
  }

  Future<DayJournal> _journalOf(DateTime day) async {
    final todos = [
      for (final item in await _taskRepository.itemsFor(day))
        if (item.task.isFor(day))
          (
            title: item.task.title,
            isDone: item.isDone,
            minutes: item.task.reminderMinutes,
          ),
    ];
    // A day still to come has nothing to look back on.
    if (daysBetween(_clock(), day) > 0) return DayJournal(todos: todos);
    final key = dayKey(day);
    final focus = await _focusRepository.totalsFor(day);
    return DayJournal(
      done: [
        for (final item in await _taskRepository.itemsFor(day))
          if (item.isDone) item.task.title,
      ],
      spent: totalOf(await _expenseRepository.between(day, day)),
      notes: [
        for (final note in await _noteRepository.all())
          if (dayKey(note.createdAt) == key) note.body,
      ],
      focusMinutes: focus.minutes,
      todos: todos,
    );
  }
}
