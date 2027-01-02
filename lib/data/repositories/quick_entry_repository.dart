import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

import '../../domain/models/day.dart';
import '../../domain/models/event.dart';
import '../../domain/models/expense.dart';
import '../../domain/models/note.dart';
import '../../domain/models/quick_command.dart';
import '../../domain/models/quick_entry.dart';
import '../../domain/models/schedule.dart';
import '../../domain/models/task.dart';
import '../../l10n/app_localizations.dart';
import '../services/surface_service.dart';
import 'event_repository.dart';
import 'expense_repository.dart';
import 'note_repository.dart';
import 'settings_repository.dart';
import 'task_repository.dart';

/// What one typed line became; the others are null.
typedef QuickSaved = ({
  Task? task,
  Expense? expense,
  LifeEvent? event,
  Note? note,
});

/// A line the phone could not read, kept until the chat model can.
typedef QuickPending = ({String text, DateTime at});

/// Turns short typed lines into to-dos, expenses, events and notes on the
/// phone itself, with no server: lines from the chat, and lines typed into
/// the pinned notification while the app was closed.
class QuickEntryRepository {
  QuickEntryRepository({
    required TaskRepository taskRepository,
    required ExpenseRepository expenseRepository,
    required EventRepository eventRepository,
    required NoteRepository noteRepository,
    required SurfaceService surfaceService,
    required SettingsRepository settingsRepository,
    required AppLocalizations Function() l10n,
    DateTime Function() clock = DateTime.now,
    String? Function() country = _deviceCountry,
    String Function(double amount)? money,
  }) : _taskRepository = taskRepository,
       _expenseRepository = expenseRepository,
       _eventRepository = eventRepository,
       _noteRepository = noteRepository,
       _surfaceService = surfaceService,
       _settingsRepository = settingsRepository,
       _l10n = l10n,
       _clock = clock,
       _country = country,
       _money = money ?? _plain;

  static const _maxTitleLength = 80;

  /// The most lines kept for a look later; older ones are let go.
  static const _maxPending = 30;

  final TaskRepository _taskRepository;
  final ExpenseRepository _expenseRepository;
  final EventRepository _eventRepository;
  final NoteRepository _noteRepository;
  final SurfaceService _surfaceService;
  final SettingsRepository _settingsRepository;
  final AppLocalizations Function() _l10n;
  final DateTime Function() _clock;

  /// An amount as the app writes it, with the user's currency.
  final String Function(double amount) _money;
  final String? Function() _country;

  static String? _deviceCountry() =>
      PlatformDispatcher.instance.locale.countryCode;

  /// What [text] says, with nothing saved yet. [at] is when it was typed,
  /// when that was not just now. With [isCapture] every line counts as an
  /// entry.
  QuickRead read(String text, {DateTime? at, bool isCapture = false}) =>
      readQuickText(
        text,
        at ?? _clock(),
        isCapture: isCapture,
        isMonthFirst: _isMonthFirst,
      );

  /// Saves everything [text] says, and returns what it became: nothing when
  /// it could not be read.
  Future<List<QuickSaved>> save(
    String text, {
    DateTime? at,
    bool isCapture = false,
  }) async {
    final entries = read(text, at: at, isCapture: isCapture).entries;
    if (entries.isEmpty) await keepForReview(text, at: at);
    return [for (final entry in entries) await write(entry, at: at)];
  }

  /// Saves one thing that was read.
  Future<QuickSaved> write(QuickEntry entry, {DateTime? at}) async {
    final now = at ?? _clock();
    switch (entry) {
      case QuickExpense(:final draft, :final day):
        final expense = await _expenseRepository.add(
          amount: draft.amount,
          note: _short(draft.note),
          category: draft.category,
          day: day ?? now,
        );
        return (task: null, expense: expense, event: null, note: null);
      case QuickTodo(:final title, :final minutes, :final weekdays?):
        final task = await _taskRepository.add(
          title: _short(title),
          kind: TaskKind.habit,
          reminderMinutes: minutes,
          schedule: Schedule(weekdays: weekdays),
        );
        return (task: task, expense: null, event: null, note: null);
      case QuickTodo(:final title, :final day, :final minutes):
        // "9am" with no day, said at ten, means tomorrow morning.
        final isPast =
            day == null &&
            minutes != null &&
            minutes <= now.hour * 60 + now.minute;
        final task = await _taskRepository.add(
          title: _short(title),
          kind: TaskKind.todo,
          reminderMinutes: minutes,
          dueDate: isPast ? DateTime(now.year, now.month, now.day + 1) : day,
        );
        return (task: task, expense: null, event: null, note: null);
      case QuickEvent(:final event):
        final saved = await _eventRepository.add(event);
        return (task: null, expense: null, event: saved, note: null);
      case QuickNote(:final body):
        final note = await _noteRepository.add(body);
        return (task: null, expense: null, event: null, note: note);
    }
  }

  /// [saved] in a few words, with the day and the time it was put on, so a
  /// line read wrongly shows at a glance.
  String describe(QuickSaved saved) {
    final language = _l10n().localeName;
    final date = DateFormat.MMMd(language);
    String clock(int minutes) => DateFormat.jm(
      language,
    ).format(DateTime(2000, 1, 1, minutes ~/ 60, minutes % 60));
    final parts = switch (saved) {
      (:final expense?, task: _, event: _, note: _) => [
        _money(expense.amount),
        expense.note,
        if (dayKey(expense.day) != dayKey(_clock())) date.format(expense.day),
      ],
      (:final task?, expense: _, event: _, note: _) => [
        task.title,
        if (task.dueDate case final day?) date.format(day),
        if (task.kind == TaskKind.habit) _repeatText(task.schedule),
        if (task.reminderMinutes case final minutes?) clock(minutes),
      ],
      (:final event?, task: _, expense: _, note: _) => [
        event.title,
        if (event.nextOn(_clock()) case final day?) date.format(day),
        if (event.minutes case final minutes?) clock(minutes),
      ],
      (:final note?, task: _, expense: _, event: _) => [
        _short(note.body.split('\n').first),
      ],
      _ => const <String>[],
    };
    return parts.where((part) => part.isNotEmpty).join(' · ');
  }

  String _repeatText(Schedule schedule) {
    if (schedule.isEveryDay) return _l10n().quickEveryDay;
    final names = DateFormat.E(_l10n().localeName);
    return [
      for (var weekday = 1; weekday <= 7; weekday++)
        // The 1st of January 2024 was a Monday.
        if (schedule.hasWeekday(weekday))
          names.format(DateTime(2024, 1, weekday)),
    ].join(', ');
  }

  /// Whether "1/3" is January the 3rd here: in the United States, and in
  /// Chinese, Japanese and Korean.
  bool get _isMonthFirst =>
      _country() == 'US' ||
      const {'ja', 'ko', 'zh'}.contains(_l10n().localeName.split('_').first);

  /// The lines the chat model has still to look over, oldest first.
  List<QuickPending> get pendingReview {
    try {
      return [
        for (final line in jsonDecode(_settingsRepository.quickReview) as List)
          if (line case {'text': final String text, 'at': final int at})
            (text: text, at: DateTime.fromMillisecondsSinceEpoch(at)),
      ];
    } on Object catch (error) {
      debugPrint('Quick notes to review could not be read: $error');
      return const [];
    }
  }

  /// Forgets the [count] oldest lines, once they were looked over.
  Future<void> dropReviewed(int count) =>
      _storePending(pendingReview.skip(count).toList());

  /// Keeps a line nobody could read for the chat model. Nothing is kept
  /// for it while the user has it switched off.
  Future<void> keepForReview(String text, {DateTime? at}) async {
    if (!(_settingsRepository.allowsAssistant ?? false)) return;
    final lines = [
      ...pendingReview,
      (text: text.trim().split('\n').first, at: at ?? _clock()),
    ];
    return _storePending(
      lines.length > _maxPending
          ? lines.sublist(lines.length - _maxPending)
          : lines,
    );
  }

  Future<void> _storePending(List<QuickPending> lines) =>
      _settingsRepository.setQuickReview(
        jsonEncode([
          for (final line in lines)
            {'text': line.text, 'at': line.at.millisecondsSinceEpoch},
        ]),
      );

  /// Saves the lines typed into the pinned notification since the last
  /// time, and says how many there were. With [tells] the user hears about
  /// each one in a notification.
  Future<int> importCaptured({bool tells = false}) async {
    var count = 0;
    try {
      for (final line in await _surfaceService.takeQuickEntries()) {
        var saved = const <QuickSaved>[];
        try {
          saved = await save(line.text, at: line.at, isCapture: true);
        } on Exception catch (error) {
          // The other lines still have their turn.
          debugPrint('Saving a quick note failed: $error');
        }
        if (saved.isNotEmpty) count++;
        if (!tells) continue;
        try {
          await _tell(line.text, saved);
        } on Exception catch (error) {
          // It is saved all the same, and so are the lines after it.
          debugPrint('Reporting a quick note failed: $error');
        }
      }
    } on Exception catch (error) {
      debugPrint('Importing quick notes failed: $error');
    }
    return count;
  }

  /// Saves what was just typed into the notification and says there how it
  /// went, while the app itself stays closed or in the back.
  Future<int> saveTyped() async {
    final count = await importCaptured(tells: true);
    await _surfaceService.finishQuickEntry();
    return count;
  }

  /// Says in a few words where [saved] went, or that nothing was added.
  String titleFor(List<QuickSaved> saved) {
    final l10n = _l10n();
    return switch (saved.firstOrNull) {
      null => l10n.quickFailed,
      (expense: _?, task: _, event: _, note: _) => l10n.quickAddedSpending,
      (event: final event?, task: _, expense: _, note: _) =>
        l10n.chatActionEvent(event.title),
      (note: _?, task: _, expense: _, event: _) => l10n.quickAddedNote,
      _ => l10n.quickAddedTodo,
    };
  }

  Future<void> _tell(String line, List<QuickSaved> saved) {
    final l10n = _l10n();
    return _surfaceService.showQuickResult(
      title: titleFor(saved),
      body: saved.isEmpty
          // With how to write it, for the next try.
          ? '${l10n.quickFailedBody(_short(line))}\n${l10n.quickNoticeBody}'
          : saved.map(describe).join('\n'),
      isAdded: saved.isNotEmpty,
    );
  }

  /// Shows the pinned notification when the user turned it on, in the
  /// language of the app, and takes it away when they did not.
  Future<void> syncNotice() async {
    try {
      if (!_settingsRepository.hasQuickNotice) {
        await _surfaceService.hideQuickEntry();
        return;
      }
      final l10n = _l10n();
      await _surfaceService.showQuickEntry(
        title: l10n.quickNoticeTitle,
        body: l10n.quickNoticeBody,
        action: l10n.quickNoticeAction,
        hint: '${l10n.commandSpendExample} · ${l10n.commandTodoExample}',
        guide:
            '${l10n.spendingTitle}: ${l10n.commandSpendExample}\n'
            '${l10n.kindTodo}: ${l10n.commandTodoExample}',
        notYetTitle: l10n.quickNotYet,
        notYetBody: l10n.quickNotYetBody,
        channelName: l10n.quickNoticeTitle,
        resultChannelName: l10n.quickResultChannel,
      );
    } on Exception catch (error) {
      debugPrint('Quick note notification failed: $error');
    }
  }

  static String _plain(double amount) => '$amount';

  static String _short(String text) => text.length > _maxTitleLength
      ? '${text.substring(0, _maxTitleLength - 1)}…'
      : text;
}
