import 'package:flutter/foundation.dart';

import '../../domain/models/blocking.dart';
import '../../domain/models/day.dart';
import '../../domain/models/task.dart';
import '../services/blocker_service.dart';
import 'task_repository.dart';

/// Keeps the pause screen the system draws up to date with today's list.
///
/// That screen is drawn by the system while this app is not running, so it
/// can only show what was handed over beforehand. Publishing whenever the
/// user leaves the app is enough: the list cannot change while they are
/// away.
class ShieldContentPublisher {
  ShieldContentPublisher({
    required BlockerService blockerService,
    required TaskRepository taskRepository,
    required Map<String, String> Function() texts,
    required String Function(int minutes) time,
    List<String> Function() quotes = _noQuotes,
    String Function()? theme,
    Future<ShieldRules> Function(DateTime today)? rules,
    DateTime Function() clock = DateTime.now,
  }) : _blockerService = blockerService,
       _taskRepository = taskRepository,
       _texts = texts,
       _time = time,
       _quotes = quotes,
       _theme = theme,
       _rules = rules,
       _clock = clock;

  /// The pause screen has room for a few lines only.
  static const _maxItems = 3;

  final BlockerService _blockerService;
  final TaskRepository _taskRepository;
  final Map<String, String> Function() _texts;

  /// Minutes after midnight, written as the user reads the clock.
  final String Function(int minutes) _time;
  final List<String> Function() _quotes;

  /// The look the user chose: light, dark, or empty for the phone's own.
  final String Function()? _theme;
  final Future<ShieldRules> Function(DateTime today)? _rules;
  final DateTime Function() _clock;

  Future<void> publish() async {
    if (!_blockerService.usesSystemShield) return;
    try {
      final today = _clock();
      final items = inDayOrder(
        await _taskRepository.itemsFor(today),
        (item) => item.task,
      );
      await _blockerService.syncShieldContent(
        ShieldContent(
          day: dayKey(today),
          items: _titles(items.where((item) => !item.isDone)),
          habits: _titles(
            items.where((item) => item.task.kind == TaskKind.habit),
          ),
          texts: _texts(),
          quotes: _quotes(),
          theme: _theme?.call() ?? '',
          rules: await _rules?.call(today) ?? const ShieldRules(),
        ),
      );
    } on Exception catch (error, stackTrace) {
      // The pause screen keeps what it had; it still works.
      debugPrint('ShieldContentPublisher failed: $error\n$stackTrace');
    }
  }

  static List<String> _noQuotes() => const [];

  List<String> _titles(Iterable<TodayItem> items) => [
    for (final item in items.take(_maxItems))
      switch (item.task.reminderMinutes) {
        null => item.task.title,
        final minutes => '${_time(minutes)} · ${item.task.title}',
      },
  ];
}
