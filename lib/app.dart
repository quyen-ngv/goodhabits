import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'data/repositories/blocker_repository.dart';
import 'data/repositories/chat_repository.dart';
import 'data/repositories/lock_screen_repository.dart';
import 'data/repositories/notice_repository.dart';
import 'domain/models/notice.dart';
import 'data/repositories/quick_entry_repository.dart';
import 'data/repositories/bill_repository.dart';
import 'data/repositories/task_repository.dart';
import 'data/services/reminder_service.dart';
import 'data/services/surface_service.dart';
import 'ui/features/focus/view_models/focus_view_model.dart';
import 'data/repositories/settings_repository.dart';
import 'data/repositories/shield_content_publisher.dart';
import 'data/repositories/surface_publisher.dart';
import 'l10n/app_localizations.dart';
import 'routing/router.dart';
import 'routing/routes.dart';
import 'ui/core/launch_inbox.dart';
import 'ui/core/theme/app_theme.dart';
import 'ui/core/widgets/paint.dart';
import 'ui/core/widgets/companion_character.dart';
import 'ui/core/widgets/season.dart';
import 'ui/features/home/view_models/home_view_model.dart';
import 'ui/features/pet/view_models/pet_view_model.dart';
import 'ui/features/plan/view_models/plan_view_model.dart';
import 'ui/features/settings/view_models/settings_view_model.dart';

class CompanionApp extends StatefulWidget {
  const CompanionApp({super.key});

  @override
  State<CompanionApp> createState() => _CompanionAppState();
}

class _CompanionAppState extends State<CompanionApp> {
  late final GoRouter _router;
  late final AppLifecycleListener _lifecycle;
  StreamSubscription<String>? _intercepts;
  StreamSubscription<int>? _alarms;
  StreamSubscription<LaunchAction>? _launches;
  StreamSubscription<void>? _focusStops;
  StreamSubscription<void>? _typed;
  Timer? _alarmWatch;
  Timer? _lockWait;
  late final HomeViewModel _home;
  late final VoidCallback _onListChanged;
  int _interceptCount = 0;

  @override
  void initState() {
    super.initState();
    final plan = context.read<PlanViewModel>();
    _router = createRouter(context.read<SettingsRepository>(), plan);
    final blocker = context.read<BlockerRepository>();
    // With the free days over, nothing steps in front of apps any more.
    void syncBlocking() => blocker
        .setSuspended(plan.isLocked)
        .catchError(
          (Object error) => debugPrint('Suspending the blocker failed: $error'),
        );
    plan.addListener(syncBlocking);
    syncBlocking();
    blocker.syncWindows().catchError(
      (Object error) => debugPrint('Quiet hours not handed over: $error'),
    );
    final home = context.read<HomeViewModel>();
    final shield = context.read<ShieldContentPublisher>();
    final surfaces = context.read<SurfacePublisher>();
    final settings = context.read<SettingsRepository>();
    final lock = context.read<LockScreenRepository>();
    // A little after the list changed, while the app can still draw: the
    // system may not let it once it is in the back.
    _onListChanged = () {
      _lockWait?.cancel();
      _lockWait = Timer(const Duration(seconds: 2), lock.publish);
    };
    home.addListener(_onListChanged);
    _home = home;
    _intercepts = blocker.intercepts.listen(_showIntercept);
    final reminders = context.read<ReminderService>();
    final focus = context.read<FocusViewModel>();
    final surfaceService = context.read<SurfaceService>();
    final tasks = context.read<TaskRepository>();
    final quick = context.read<QuickEntryRepository>();
    final chat = context.read<ChatRepository>();
    // With a connection, the chat model looks over what the phone read by
    // itself; the list is drawn again if it changed something.
    final notices = context.read<NoticeRepository>();
    void review() => chat.reviewQuickEntries().then((count) {
      if (count > 0) {
        home.load();
        notices.add(NoticeKind.quickReviewed, count: count);
      }
    });
    _alarms = reminders.alarms.listen(_showAlarm);
    _launches = surfaceService.launchActions.listen(_open);
    _focusStops = surfaceService.focusStops.listen(
      (_) => _takeFocusStop(surfaceService, focus),
    );
    // A line sent from the pinned notification while the app is in the back.
    _typed = surfaceService.quickEntries.listen((_) async {
      final count = await quick.saveTyped();
      if (count > 0) {
        await notices.add(NoticeKind.quickImported, count: count);
        home.load();
        surfaces.publish();
      }
      review();
    });
    _takeFocusStop(surfaceService, focus);
    surfaceService.takeLaunchAction().then((action) {
      if (action != null) _open(action);
    });
    _importTicks(surfaceService, home);
    _watchAlarms(reminders);
    _syncReminders(tasks);
    _lifecycle = AppLifecycleListener(
      // Coming back to the app may be a new day or follow a choice made on
      // a pause screen, so today's list is refreshed.
      onResume: () async {
        await _takeFocusStop(surfaceService, focus);
        await _importChoices(blocker);
        await _importTicks(surfaceService, home);
        // Lines typed into the pinned notification while away.
        final typed = await quick.importCaptured();
        if (typed > 0) {
          await notices.add(NoticeKind.quickImported, count: typed);
        }
        review();
        home.load();
        // A free day may have run out, or a plan ended, while away.
        plan.refresh();
        await _showPendingIntercept(blocker);
        _watchAlarms(reminders);
        _syncReminders(tasks);
        // What stays on the Lock Screen can only be started or brought up
        // to date while the app is in front.
        if (settings.hasLiveDay) unawaited(surfaces.publish());
      },
      // Leaving is the last moment to tell the system's pause screen what
      // is on today's list, and to bring the home-screen widget up to date.
      onInactive: () {
        shield.publish();
        surfaces.publish();
        _lockWait?.cancel();
        lock.publish();
      },
      onHide: () async {
        _alarmWatch?.cancel();
        _closeLeftIntercept();
        var isOn = false;
        try {
          isOn = await surfaceService.isScreenOn();
        } on Exception catch (error) {
          // Not knowing counts as a locked phone: the session goes on.
          debugPrint('Screen state unknown: $error');
        }
        focus.onHidden(isScreenOn: isOn);
      },
      // This comes before onResume, so a stop pressed outside the app is
      // taken here, before the session could be counted or called left.
      onShow: () async {
        await _takeFocusStop(surfaceService, focus);
        await focus.onShown();
      },
    );
    // The list is already loading; it only needs another look if choices
    // were made on a pause screen while the app was closed.
    _importChoices(blocker).then((count) {
      if (count > 0) home.load();
    });
    quick.importCaptured().then((count) {
      if (count > 0) {
        home.load();
        notices.add(NoticeKind.quickImported, count: count);
      }
      review();
    });
    quick.syncNotice();
    _showPendingIntercept(blocker);
    // Covers a day that starts without the app being opened and left.
    shield.publish();
    surfaces.publish();
  }

  Future<int> _importChoices(BlockerRepository blocker) async {
    try {
      return await blocker.importPlatformEvents();
    } on Exception catch (error, stackTrace) {
      debugPrint('Importing pause screen choices failed: $error\n$stackTrace');
      return 0;
    }
  }

  /// A pause screen may have sent the user here, by starting the app or by
  /// bringing it to the front.
  Future<void> _showPendingIntercept(BlockerRepository blocker) async {
    final package = await blocker.consumePendingIntercept();
    if (package != null) _showIntercept(package);
  }

  /// An alarm that goes off while the app is open only shows a banner, so
  /// the app looks for a ringing one itself, now and every little while.
  void _watchAlarms(ReminderService reminders) {
    Future<void> look() async {
      try {
        final task = await reminders.ringingAlarm();
        if (task != null) _showAlarm(task);
      } on Exception catch (error) {
        debugPrint('Looking for a ringing alarm failed: $error');
      }
    }

    _alarmWatch?.cancel();
    _alarmWatch = Timer.periodic(const Duration(seconds: 20), (_) => look());
    look();
  }

  Future<void> _syncReminders(TaskRepository tasks) async {
    if (!mounted) return;
    final bills = context.read<BillRepository>();
    try {
      await tasks.syncReminders();
      await bills.sync();
    } on Exception catch (error) {
      debugPrint('Renewing reminders failed: $error');
    }
  }

  bool _isPaintReady = false;

  /// The painted surfaces are loaded once, before the first screen needs
  /// them.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isPaintReady) return;
    _isPaintReady = true;
    unawaited(AppPaint.warmUp(context));
  }

  /// Opens what a widget's button or a tile asked for. The home screen
  /// does the opening, so the app goes there first.
  void _open(LaunchAction action) {
    if (!mounted) return;
    if (!context.read<SettingsRepository>().isOnboardingDone) return;
    final path = _router.routerDelegate.currentConfiguration.uri.path;
    // An alarm or a pause screen in front is not walked away from.
    if (path.startsWith('/alarm') || path.startsWith('/intercept')) return;
    context.read<LaunchInbox>().put(action);
    if (path != Routes.home) _router.go(Routes.home);
  }

  /// Ends the session if its stop button was pressed outside the app.
  Future<void> _takeFocusStop(
    SurfaceService surfaces,
    FocusViewModel focus,
  ) async {
    try {
      if (await surfaces.takeFocusStop()) focus.stop();
    } on Exception catch (error) {
      debugPrint('Looking for a stopped session failed: $error');
    }
  }

  /// Ticks off what was ticked on a widget while the app was away.
  Future<void> _importTicks(SurfaceService surfaces, HomeViewModel home) async {
    try {
      final ids = await surfaces.takeWidgetTicks();
      if (ids.isEmpty) return;
      await home.load();
      for (final id in ids) {
        final item = home.items.where((item) => item.task.id == id).firstOrNull;
        if (item != null && !item.isDone) await home.toggle(item);
      }
    } on Exception catch (error) {
      debugPrint('Importing ticks from the widget failed: $error');
    }
  }

  void _showAlarm(int taskId) {
    if (!mounted) return;
    final path = _router.routerDelegate.currentConfiguration.uri.path;
    if (path != Routes.alarm(taskId)) _router.go(Routes.alarm(taskId));
  }

  /// A pause screen belongs to one attempt to open an app. Once the user
  /// has left it, by the home button or the app switcher, it is over:
  /// opening the companion later must show Home, not the old pause.
  void _closeLeftIntercept() {
    final path = _router.routerDelegate.currentConfiguration.uri.path;
    if (path.startsWith('/intercept/')) _router.go(Routes.home);
  }

  void _showIntercept(String package) {
    if (!mounted) return;
    _router.go(Routes.intercept(package), extra: ++_interceptCount);
  }

  @override
  void dispose() {
    _intercepts?.cancel();
    _alarms?.cancel();
    _launches?.cancel();
    _focusStops?.cancel();
    _typed?.cancel();
    _alarmWatch?.cancel();
    _home.removeListener(_onListChanged);
    _lockWait?.cancel();
    _lifecycle.dispose();
    _router.dispose();
    super.dispose();
  }

  bool? _isUpright;

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: context.select<SettingsViewModel, ThemeMode>(
        (settings) => settings.themeMode,
      ),
      locale: context.watch<SettingsViewModel>().locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: _router,
      scrollBehavior: const SameScroll(),
      // Every companion on every screen wears the look the user chose.
      builder: (context, child) {
        // A phone stays upright; a tablet or an unfolded phone may turn.
        // Asked again whenever the size changes, as a phone can be folded
        // and unfolded while the app is open. It is the screen that counts,
        // not the window, which may be one half of a split tablet.
        MediaQuery.sizeOf(context);
        final display = View.of(context).display;
        final isUpright =
            display.size.shortestSide / display.devicePixelRatio < 600;
        if (isUpright != _isUpright) {
          _isUpright = isUpright;
          SystemChrome.setPreferredOrientations(
            isUpright ? [DeviceOrientation.portraitUp] : const [],
          );
        }
        final pet = context.watch<PetViewModel>();
        final isLocked = context.select<PlanViewModel, bool>(
          (plan) => plan.isLocked,
        );
        return SeasonScope(
          season: pet.showsSeasons && !isLocked
              ? Season.of(DateTime.now())
              : null,
          child: PetLookScope(look: pet.look, child: child!),
        );
      },
    );
  }
}
