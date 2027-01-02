import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../../../data/repositories/blocker_repository.dart';
import '../../../../data/repositories/cutback_repository.dart';
import '../../../../data/repositories/event_repository.dart';
import '../../../../data/repositories/garden_repository.dart';
import '../../../../data/repositories/task_repository.dart';
import '../../../../data/services/surface_service.dart';
import '../../../../domain/models/block_window.dart';
import '../../../../domain/models/blocking.dart';
import '../../../../domain/models/companion_mood.dart';
import '../../../../domain/models/cutback.dart';
import '../../../../domain/models/event.dart';
import '../../../../domain/models/plant.dart';
import '../../../../domain/models/task.dart';

/// The moment the companion steps in front of an app the user wants to use
/// less: offer something from the list, and make "open anyway" wait.
class InterceptViewModel extends ChangeNotifier {
  InterceptViewModel({
    required this.package,
    required BlockerRepository blockerRepository,
    required TaskRepository taskRepository,
    required GardenRepository gardenRepository,
    EventRepository? eventRepository,
    SurfaceService? surfaceService,
    CutbackRepository? cutbackRepository,
    DateTime Function() clock = DateTime.now,
    Random? random,
    this.strictness = Strictness.balanced,
    int? openLimit,
    int? emergencyLimit,
    this.penaltyFactor = 1,
    this.window,
    Duration? focusRemaining,
  }) : openLimit = openLimit ?? strictness.opens,
       emergencyLimit = emergencyLimit ?? strictness.emergencyPasses,
       isFocus = focusRemaining != null && focusRemaining > Duration.zero,
       _secondsLeft = focusRemaining != null && focusRemaining > Duration.zero
           ? focusRemaining.inSeconds + 1
           : strictness.waitAfter(0),
       _eventRepository = eventRepository,
       _surfaceService = surfaceService,
       _cutbackRepository = cutbackRepository,
       _blockerRepository = blockerRepository,
       _taskRepository = taskRepository,
       _gardenRepository = gardenRepository,
       _clock = clock,
       quoteSeed = (random ?? Random()).nextInt(1 << 30);

  static const _maxSuggestions = 3;

  final String package;

  /// Whether a focus session is running: the app stays shut until the
  /// session is over, however often it was opened today.
  final bool isFocus;

  /// The quiet hours running now, or null. Until they end only an emergency
  /// pass opens the app.
  final BlockSpan? window;

  /// Whether only walking away is left, by the day's limit or the hour.
  bool get isShut => window != null || isAtLimit;

  /// How many times a day paused apps may be opened, or 0 for no limit.
  final int openLimit;

  /// How firmly the pause holds: how long each opening waits.
  final Strictness strictness;

  /// How many times longer the wait is, after an app was taken off the list
  /// and put back to get around the pause. 1 is no penalty.
  final int penaltyFactor;

  bool get hasPenalty => penaltyFactor > 1 && !isFocus;
  int _opened = 0;
  int? _endedMinutes;

  /// Emergency passes in one day: each opens a paused app at once.
  final int emergencyLimit;
  int _emergencyUsed = 0;

  /// Emergency passes still left today.
  int get emergencyLeft =>
      (emergencyLimit - _emergencyUsed).clamp(0, emergencyLimit);

  /// Whether an emergency pass can be used now. A focus session has none:
  /// it is ended on its own screen.
  bool get canUseEmergency => !isFocus && emergencyLeft > 0 && !_isBusy;

  /// Whether today's emergency passes are used up, which the screen says.
  bool get isOutOfEmergency =>
      !isFocus && emergencyLimit > 0 && emergencyLeft == 0;

  /// The days to remember that are near, soonest first.
  List<UpcomingEvent> get upcoming => _upcoming;
  List<UpcomingEvent> _upcoming = const [];

  /// How near a day has to be to show on the pause screen.
  static const _eventDays = 7;

  /// Whether today's opens are used up, so only walking away is left.
  bool get isAtLimit => openLimit > 0 && _opened >= openLimit;

  /// The minutes that have just run out, when that is why the companion
  /// stepped in, or null on a fresh visit.
  int? get endedMinutes => _endedMinutes;

  /// Picks the saying for this pause: the screen takes it modulo the number
  /// of sayings in its language, so one pause keeps one saying.
  final int quoteSeed;
  final BlockerRepository _blockerRepository;
  final TaskRepository _taskRepository;
  final GardenRepository _gardenRepository;
  final EventRepository? _eventRepository;
  final SurfaceService? _surfaceService;
  final CutbackRepository? _cutbackRepository;
  final DateTime Function() _clock;

  Timer? _timer;
  String _appLabel = '';
  List<TodayItem> _suggestions = const [];
  int _steps = 0;
  int _secondsLeft;
  bool _isBusy = false;
  bool _isDisposed = false;
  int _minutes = passMinutes;
  bool _hasChosenMinutes = false;
  CutbackDay? _cutbackDay;

  /// Today in the plan for using the paused apps less, or null without one.
  CutbackDay? get cutbackDay => _cutbackDay;

  /// Minutes the app would be opened for.
  int get minutes => _minutes;

  void chooseMinutes(int minutes) {
    if (_isBusy) return;
    _hasChosenMinutes = true;
    if (minutes == _minutes) return;
    _minutes = minutes;
    notifyListeners();
  }

  /// Whether it is the companion's bedtime.
  bool get isLate => isBedtime(_clock());

  /// The icon of the app as a PNG, or null where there is none.
  Future<Uint8List?> get icon => _blockerRepository.iconFor(package);

  /// Display name of the app; empty until loaded.
  String get appLabel => _appLabel;

  /// Open items from today's list the user could do instead.
  List<TodayItem> get suggestions => _suggestions;

  /// Today's plant as it is now; walking away adds a step to it.
  DayPlant get plant => DayPlant(day: _clock(), steps: _steps);

  /// Whether "open anyway" only lifts the pause, leaving the user to switch
  /// back to the app, because this platform cannot open it for them.
  bool get returnsByHand => _blockerRepository.usesSystemShield;

  int get secondsLeft => _secondsLeft;
  bool get canContinue => _secondsLeft == 0 && !_isBusy && !isShut;

  Future<void> load() async {
    _startCountdown();
    try {
      _appLabel = await _blockerRepository.labelFor(package);
      final today = _clock();
      final counts = await _blockerRepository.countsFor(today);
      _opened = counts.continued;
      _emergencyUsed = counts.emergency;
      _upcoming =
          await _eventRepository?.upcoming(today, within: _eventDays) ??
          const [];
      _endedMinutes = await _blockerRepository.endedPassMinutes(package);
      // Every time the app was opened today makes this wait longer.
      if (_secondsLeft > 0 && !isFocus) {
        final wait = strictness.waitAfter(counts.continued) * penaltyFactor;
        _secondsLeft +=
            (penaltyFactor > 1 && wait > penaltyWaitCeiling
                ? penaltyWaitCeiling
                : wait) -
            strictness.waitAfter(0);
      }
      final items = inDayOrder(
        await _taskRepository.itemsFor(today),
        (item) => item.task,
      );
      _steps = (await _gardenRepository.load(today)).todayPlant.steps;
      _suggestions = List.unmodifiable(
        items.where((item) => !item.isDone).take(_maxSuggestions),
      );
    } on Exception catch (error, stackTrace) {
      // The screen still works without a name or suggestions.
      debugPrint('InterceptViewModel failed: $error\n$stackTrace');
      if (_appLabel.isEmpty) _appLabel = package;
    }
    // The user may already have chosen and left while this was loading.
    if (_isDisposed) return;
    notifyListeners();
    await _loadCutback();
  }

  /// After the rest, because measuring the day takes a moment.
  Future<void> _loadCutback() async {
    try {
      final plan = await _cutbackRepository?.load();
      if (plan == null || _isDisposed) return;
      _cutbackDay = plan.today;
      // Past the day's goal the shortest opening is the one offered. The
      // others can still be chosen.
      if (plan.today.isPastGoal && !_hasChosenMinutes && !_isBusy) {
        _minutes = passChoices.first;
      }
      notifyListeners();
    } on Exception catch (error, stackTrace) {
      debugPrint('The cutback plan failed to load: $error\n$stackTrace');
    }
  }

  /// The user picked something from the list instead.
  Future<void> resist() => _once(() => _blockerRepository.resist(package));

  /// The user walks away without opening the app.
  Future<void> leave() => _once(() => _blockerRepository.leave(package));

  /// The user opens the app anyway for a few minutes. A quiet countdown
  /// with [title] and [body] shows how long is left.
  Future<void> continueAnyway({
    required String title,
    required String body,
    required String name,
    required String channelName,
  }) => _once(() async {
    try {
      await _surfaceService?.startPass(
        minutes: _minutes,
        endsAt: _clock().add(Duration(minutes: _minutes)),
        title: title,
        body: body,
        name: name,
        channelName: channelName,
      );
    } on Exception catch (error, stackTrace) {
      // The app opens all the same, only without the countdown.
      debugPrint('Starting the countdown failed: $error\n$stackTrace');
    }
    await _blockerRepository.continueTo(package, minutes: _minutes);
  });

  /// The user opens the app at once with an emergency pass, for the usual
  /// few minutes.
  Future<void> openEmergency({
    required String title,
    required String body,
    required String name,
    required String channelName,
  }) {
    _minutes = passMinutes;
    return _once(() async {
      try {
        await _surfaceService?.startPass(
          minutes: passMinutes,
          endsAt: _clock().add(const Duration(minutes: passMinutes)),
          title: title,
          body: body,
          name: name,
          channelName: channelName,
        );
      } on Exception catch (error, stackTrace) {
        debugPrint('Starting the countdown failed: $error\n$stackTrace');
      }
      await _blockerRepository.emergencyTo(package);
    });
  }

  /// Guards against a double tap recording the same choice twice.
  Future<void> _once(Future<void> Function() choice) async {
    if (_isBusy) return;
    _isBusy = true;
    _timer?.cancel();
    notifyListeners();
    await choice();
  }

  void _startCountdown() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _secondsLeft--;
      if (_secondsLeft <= 0) {
        _secondsLeft = 0;
        timer.cancel();
      }
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _isDisposed = true;
    _timer?.cancel();
    super.dispose();
  }
}
