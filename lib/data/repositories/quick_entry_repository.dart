import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

import '../../domain/models/day.dart';
import '../../domain/models/expense.dart';
import '../../domain/models/quick_entry.dart';
import '../../domain/models/task.dart';
import '../../l10n/app_localizations.dart';
import '../services/surface_service.dart';
import 'expense_repository.dart';
import 'settings_repository.dart';
import 'task_repository.dart';

/// What one typed line became: a to-do or an expense.
typedef QuickSaved = ({Task? task, Expense? expense});

/// A line read on the phone and what was saved for it, kept until the chat
/// model can look it over. Both ids are null when nothing was saved.
typedef QuickPending = ({
  String text,
  DateTime at,
  int? taskId,
  int? expenseId,
});

/// Turns short typed lines into to-dos and expenses on the phone itself,
/// with no server: lines from the chat when there is no connection, and
/// lines typed into the pinned notification while the app was closed.
class QuickEntryRepository {
  QuickEntryRepository({
    required TaskRepository taskRepository,
    required ExpenseRepository expenseRepository,
    required SurfaceService surfaceService,
    required SettingsRepository settingsRepository,
    required AppLocalizations Function() l10n,
    DateTime Function() clock = DateTime.now,
    String? Function() country = _deviceCountry,
    String Function(double amount)? money,
  }) : _taskRepository = taskRepository,
       _expenseRepository = expenseRepository,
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
  final SurfaceService _surfaceService;
  final SettingsRepository _settingsRepository;
  final AppLocalizations Function() _l10n;
  final DateTime Function() _clock;

  /// An amount as the app writes it, with the user's currency.
  final String Function(double amount) _money;
  final String? Function() _country;

  static String? _deviceCountry() =>
      PlatformDispatcher.instance.locale.countryCode;

  /// Saves [text] as what it reads as, or returns null when it is neither
  /// an expense nor a to-do. [at] is when it was typed, when that was not
  /// just now. With [isCapture] every line counts as an entry.
  Future<QuickSaved?> save(
    String text, {
    DateTime? at,
    bool isCapture = false,
  }) async {
    final now = at ?? _clock();
    final saved = await _save(text, now, isCapture);
    await _keepForReview((
      text: text.trim().split('\n').first,
      at: now,
      taskId: saved?.task?.id,
      expenseId: saved?.expense?.id,
    ));
    return saved;
  }

  Future<QuickSaved?> _save(String text, DateTime now, bool isCapture) async {
    final entry = parseQuickEntry(
      text,
      now,
      isCapture: isCapture,
      isMonthFirst: _isMonthFirst,
    );
    switch (entry) {
      case null:
        return null;
      case QuickExpense(:final draft, :final day):
        final expense = await _expenseRepository.add(
          amount: draft.amount,
          note: _short(draft.note),
          category: draft.category,
          day: day ?? now,
        );
        return (task: null, expense: expense);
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
        return (task: task, expense: null);
    }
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
            (
              text: text,
              at: DateTime.fromMillisecondsSinceEpoch(at),
              taskId: line['task'] as int?,
              expenseId: line['expense'] as int?,
            ),
      ];
    } on Object catch (error) {
      debugPrint('Quick notes to review could not be read: $error');
      return const [];
    }
  }

  /// Forgets the [count] oldest lines, once they were looked over.
  Future<void> dropReviewed(int count) =>
      _storePending(pendingReview.skip(count).toList());

  Future<void> _keepForReview(QuickPending line) {
    final lines = [...pendingReview, line];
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
            {
              'text': line.text,
              'at': line.at.millisecondsSinceEpoch,
              'task': line.taskId,
              'expense': line.expenseId,
            },
        ]),
      );

  /// Saves the lines typed into the pinned notification since the last
  /// time, and says how many there were. With [tells] the user hears about
  /// each one in a notification.
  Future<int> importCaptured({bool tells = false}) async {
    var count = 0;
    try {
      for (final line in await _surfaceService.takeQuickEntries()) {
        QuickSaved? saved;
        try {
          saved = await save(line.text, at: line.at, isCapture: true);
        } on Exception catch (error) {
          // The other lines still have their turn.
          debugPrint('Saving a quick note failed: $error');
        }
        if (saved != null) count++;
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

  Future<void> _tell(String line, QuickSaved? saved) {
    final l10n = _l10n();
    final date = DateFormat.MMMd(l10n.localeName);
    final (title, parts) = switch (saved) {
      (:final expense?, task: _) => (
        l10n.quickAddedSpending,
        [
          _money(expense.amount),
          expense.note,
          if (dayKey(expense.day) != dayKey(_clock())) date.format(expense.day),
        ],
      ),
      (:final task?, expense: _) => (
        l10n.quickAddedTodo,
        [
          task.title,
          if (task.dueDate case final day?) date.format(day),
          if (task.reminderMinutes case final minutes?)
            DateFormat.jm(
              l10n.localeName,
            ).format(DateTime(2000, 1, 1, minutes ~/ 60, minutes % 60)),
        ],
      ),
      _ => (l10n.quickFailed, [l10n.quickFailedBody(_short(line))]),
    };
    return _surfaceService.showQuickResult(
      title: title,
      body: parts.where((part) => part.isNotEmpty).join(' · '),
      isAdded: saved != null,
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
        hint: l10n.quickNoticeHint,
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
