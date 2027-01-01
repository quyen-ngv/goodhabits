import 'package:flutter/foundation.dart';

import '../../domain/models/blocking.dart';
import '../../domain/models/day.dart';
import '../../domain/models/pet.dart';
import '../../domain/models/plant.dart';
import '../../domain/models/task.dart';
import '../../l10n/app_localizations.dart';
import '../services/surface_service.dart';
import 'blocker_repository.dart';
import 'expense_repository.dart';
import 'garden_repository.dart';
import 'pet_repository.dart';
import 'task_repository.dart';

/// Draws the companion with [plant] on its head as a PNG.
typedef CompanionPicture =
    Future<Uint8List> Function(PetLook look, DayPlant plant);

/// Draws the scenery behind the companion for each part of the day.
typedef ScenePictures = Future<Map<String, Uint8List>> Function();

/// Keeps the home-screen widget up to date with today's list.
///
/// The widget is only seen while the app is not in front, so publishing
/// whenever the user leaves the app is enough.
class SurfacePublisher {
  SurfacePublisher({
    required SurfaceService surfaceService,
    required TaskRepository taskRepository,
    required GardenRepository gardenRepository,
    required BlockerRepository blockerRepository,
    required PetRepository petRepository,
    required AppLocalizations Function() l10n,
    required String Function() companionName,
    required CompanionPicture picture,
    ScenePictures? scenes,
    ExpenseRepository? expenseRepository,
    String Function(double amount)? money,
    bool Function()? showsLiveDay,
    String? Function(AppLocalizations l10n, DateTime now)? journeyLine,
    DateTime Function() clock = DateTime.now,
  }) : _surfaceService = surfaceService,
       _taskRepository = taskRepository,
       _gardenRepository = gardenRepository,
       _blockerRepository = blockerRepository,
       _petRepository = petRepository,
       _l10n = l10n,
       _companionName = companionName,
       _picture = picture,
       _scenes = scenes,
       _expenseRepository = expenseRepository,
       _money = money,
       _showsLiveDay = showsLiveDay,
       _journeyLine = journeyLine,
       _clock = clock;

  /// The widget has room for a few lines only.
  static const _maxItems = 3;

  final SurfaceService _surfaceService;
  final TaskRepository _taskRepository;
  final GardenRepository _gardenRepository;
  final BlockerRepository _blockerRepository;
  final PetRepository _petRepository;
  final AppLocalizations Function() _l10n;
  final String Function() _companionName;
  final CompanionPicture _picture;
  final ScenePictures? _scenes;
  final ExpenseRepository? _expenseRepository;
  final String Function(double amount)? _money;
  final bool Function()? _showsLiveDay;

  /// Where the companion is when it is not simply at home.
  final String? Function(AppLocalizations l10n, DateTime now)? _journeyLine;
  final DateTime Function() _clock;

  Future<void> publish() async {
    try {
      final l10n = _l10n();
      final today = _clock();
      final items = await _taskRepository.itemsFor(today);
      final open = items.where((item) => !item.isDone).toList();
      final habits = items
          .where((item) => item.task.kind == TaskKind.habit)
          .toList();
      final plant = (await _gardenRepository.load(today)).todayPlant;
      final counts = await _blockerRepository.countsFor(today);
      final walked = counts.resisted;
      // Each opening waited its turn on the ladder; an emergency pass
      // skips the wait.
      var waited = 0;
      for (var opened = 0; opened < counts.continued; opened++) {
        waited += _blockerRepository.strictness.waitAfter(opened);
      }
      final look = _petRepository.look;
      final tomorrow = DateTime(today.year, today.month, today.day + 1);
      await _surfaceService.updateWidget(
        WidgetContent(
          day: dayKey(today),
          name: _companionName(),
          kind: look.kind.name,
          title: items.isEmpty
              ? l10n.widgetEmpty
              : open.isEmpty
              ? l10n.widgetAllDone
              : l10n.widgetOpen(open.length),
          titleNext: habits.isEmpty
              ? l10n.widgetEmpty
              : l10n.widgetOpen(habits.length),
          items: _titles(open),
          habits: _titles(habits),
          // The companion being out or back is the news of the moment.
          footer:
              _journeyLine?.call(l10n, today) ??
              (walked > 0 ? l10n.widgetWalked(walked) : ''),
          done: items.length - open.length,
          total: items.length,
          isLive: _showsLiveDay?.call() ?? false,
          emptyText: items.isEmpty ? l10n.widgetAddHint : l10n.widgetRest,
          image: await _picture(look, plant),
          imageNext: await _picture(look, DayPlant(day: tomorrow, steps: 0)),
          itemIds: [for (final item in open.take(_maxItems)) item.task.id],
          titles: [
            l10n.widgetAllDone,
            for (var count = 1; count <= open.length; count++)
              l10n.widgetOpen(count),
          ],
          scenes: await _scenes?.call() ?? const {},
          spendToday: await _spent(today, today),
          spendMonth: await _spent(DateTime(today.year, today.month), today),
          labels: {
            'spendToday': l10n.widgetSpendToday,
            'spendMonth': l10n.widgetSpendMonth,
            'expense': l10n.widgetQuickExpense,
            'todo': l10n.widgetQuickTodo,
            'voice': l10n.widgetQuickVoice,
            'social': l10n.widgetGuardTitle,
            'spent': l10n.widgetGuardSpent,
            'saved': l10n.widgetGuardSaved,
            'waited': l10n.widgetGuardWaited,
            'walks': l10n.widgetGuardWalks,
            'opens': l10n.widgetGuardOpens,
            'unitMin': l10n.widgetUnitMin,
            'unitHour': l10n.widgetUnitHour,
            'tick': l10n.liveTick,
            'focusTitle': l10n.focusTitle,
            'focusBody': l10n.liveFocusBody(_companionName()),
            'focusDone': l10n.liveFocusDone,
            'focusStop': l10n.focusStop,
            'allDone': l10n.widgetAllDone,
          },
          guard: {
            'walks': walked,
            'opens': counts.continued + counts.emergency,
            'waitedSeconds': waited,
            // One visit not made for each time walked away.
            'savedMinutes': walked * passMinutes,
            'openItems': open.length,
          },
        ),
      );
    } on Exception catch (error, stackTrace) {
      // The widget keeps what it had.
      debugPrint('SurfacePublisher failed: $error\n$stackTrace');
    }
  }

  /// What was spent from [from] to [to], both days counted, written out.
  Future<String> _spent(DateTime from, DateTime to) async {
    final expenses = _expenseRepository;
    final money = _money;
    if (expenses == null || money == null) return '';
    var total = 0.0;
    for (final expense in await expenses.between(from, to)) {
      total += expense.amount;
    }
    return money(total);
  }

  List<String> _titles(Iterable<TodayItem> items) => [
    for (final item in items.take(_maxItems)) item.task.title,
  ];
}
