import '../domain/models/blocking.dart';
import '../data/repositories/user_data_repository.dart';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:provider/provider.dart';

import '../data/services/sound_service.dart';
import '../ui/core/fx.dart';
import 'package:provider/single_child_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/repositories/access_repository.dart';
import '../data/repositories/blocker_repository.dart';
import '../data/repositories/notice_repository.dart';
import '../data/repositories/penalty_repository.dart';
import '../data/repositories/chat_repository.dart';
import '../data/repositories/event_repository.dart';
import '../data/repositories/expense_repository.dart';
import '../data/repositories/craft_repository.dart';
import '../data/repositories/credit_repository.dart';
import '../data/repositories/cutback_repository.dart';
import '../data/repositories/focus_repository.dart';
import '../data/repositories/wake_repository.dart';
import '../data/services/motion_service.dart';
import '../ui/features/focus/view_models/focus_view_model.dart';
import '../ui/features/focus/views/craft_patch.dart';
import '../data/repositories/days_off_repository.dart';
import '../data/repositories/garden_repository.dart';
import '../data/repositories/journey_repository.dart';
import '../domain/models/journey.dart';
import '../data/repositories/memory_repository.dart';
import '../data/repositories/note_repository.dart';
import '../data/repositories/pet_repository.dart';
import '../data/repositories/quick_entry_repository.dart';
import '../data/repositories/receipt_repository.dart';
import '../data/repositories/settings_repository.dart';
import '../data/repositories/bill_repository.dart';
import '../data/repositories/shield_content_publisher.dart';
import '../data/repositories/sqlite_task_repository.dart';
import '../data/repositories/surface_publisher.dart';
import '../data/repositories/task_repository.dart';
import '../data/repositories/wallet_repository.dart';
import '../data/repositories/week_repository.dart';
import '../data/services/assistant_service.dart';
import '../data/services/blocker_service.dart';
import '../data/services/database_service.dart';
import '../data/services/ios_blocker_service.dart';
import '../data/services/photo_picker_service.dart';
import '../data/services/device_auth_service.dart';
import '../data/services/speak_service.dart';
import '../data/services/speech_service.dart';
import '../data/services/reminder_service.dart';
import '../data/services/subscription_service.dart';
import '../data/services/surface_service.dart';
import '../domain/models/heads_up.dart';
import '../domain/models/notice.dart';
import '../domain/models/quote.dart';
import '../domain/models/task.dart';
import '../l10n/app_localizations.dart';
import '../ui/core/widgets/bill_actions.dart';
import '../ui/core/widgets/companion_picture.dart';
import '../ui/core/widgets/day_scene.dart';
import '../ui/core/launch_inbox.dart';
import '../ui/core/widgets/event_text.dart';
import '../ui/features/chat/view_models/chat_view_model.dart';
import '../ui/features/home/view_models/home_view_model.dart';
import '../ui/features/pet/view_models/pet_view_model.dart';
import '../ui/features/plan/view_models/plan_view_model.dart';
import '../ui/features/settings/view_models/settings_view_model.dart';
import '../domain/models/expense.dart';

/// Wires services → repositories → view models for the real app.
List<SingleChildWidget> appProviders(SharedPreferences preferences) => [
  Provider<SettingsRepository>(
    create: (_) {
      final settings = SettingsRepository(preferences);
      Fx.attach(SoundService(), isOn: () => settings.hasSounds);
      return settings;
    },
  ),
  ChangeNotifierProvider<NoticeRepository>(
    create: (_) => NoticeRepository(preferences),
  ),
  Provider<PenaltyRepository>(create: (_) => PenaltyRepository(preferences)),
  Provider<SubscriptionService>(
    create: (_) {
      final key = switch (defaultTargetPlatform) {
        TargetPlatform.android => RevenueCatSubscriptionService.androidKey,
        TargetPlatform.iOS => RevenueCatSubscriptionService.iosKey,
        _ => '',
      };
      return key.isEmpty
          ? NoSubscriptionService()
          : RevenueCatSubscriptionService(key);
    },
  ),
  ChangeNotifierProvider<PlanViewModel>(
    create: (context) {
      final settings = context.read<SettingsRepository>();
      return PlanViewModel(
          accessRepository: AccessRepository(preferences),
          subscriptionService: context.read<SubscriptionService>(),
          isOnboardingDone: () => settings.isOnboardingDone,
        )
        ..refresh()
        // The prices are asked for at the start, so the plans never open
        // on an empty page.
        ..loadOffers();
    },
  ),
  Provider<DatabaseService>(
    create: (_) => DatabaseService(),
    dispose: (_, service) => service.close(),
  ),
  Provider<ReminderService>(
    create: (context) {
      final settings = context.read<SettingsRepository>();
      return LocalNotificationReminderService(
        texts: () => _reminderTexts(settings.localeCode),
      );
    },
  ),
  Provider<BlockerService>(
    create: (_) => switch (defaultTargetPlatform) {
      TargetPlatform.android => MethodChannelBlockerService(),
      TargetPlatform.iOS => IosBlockerService(),
      _ => UnsupportedBlockerService(),
    },
  ),
  Provider<TaskRepository>(
    create: (context) {
      final settings = context.read<SettingsRepository>();
      return SqliteTaskRepository(
        databaseService: context.read<DatabaseService>(),
        reminderService: context.read<ReminderService>(),
        headsUp: (task) => _taskHeadsUp(settings, task),
      );
    },
  ),
  Provider<WakeRepository>(
    create: (context) =>
        WakeRepository(databaseService: context.read<DatabaseService>()),
  ),
  Provider<MotionService>(
    create: (_) =>
        defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS
        ? SensorMotionService()
        : const NoMotionService(),
  ),
  Provider<FocusRepository>(
    create: (context) =>
        FocusRepository(databaseService: context.read<DatabaseService>()),
  ),
  Provider<WeekRepository>(
    create: (context) =>
        WeekRepository(databaseService: context.read<DatabaseService>()),
  ),
  Provider<CraftRepository>(
    create: (_) => CraftRepository(preferences: preferences),
  ),
  Provider<EventRepository>(
    create: (context) => _events(
      context.read<SettingsRepository>(),
      context.read<DatabaseService>(),
      context.read<ReminderService>(),
    ),
  ),
  Provider<UserDataRepository>(
    create: (context) => UserDataRepository(
      databaseService: context.read<DatabaseService>(),
      preferences: preferences,
      forgetApps: () => context.read<BlockerRepository>().forgetAll(),
    ),
  ),
  Provider<NoteRepository>(
    create: (context) =>
        SqliteNoteRepository(databaseService: context.read<DatabaseService>()),
  ),
  Provider<ExpenseRepository>(
    create: (context) => SqliteExpenseRepository(
      databaseService: context.read<DatabaseService>(),
    ),
  ),
  Provider<BillRepository>(
    create: (context) {
      final settings = context.read<SettingsRepository>();
      return BillRepository(
        databaseService: context.read<DatabaseService>(),
        taskRepository: context.read<TaskRepository>(),
        expenseRepository: context.read<ExpenseRepository>(),
        reminderService: context.read<ReminderService>(),
        taskTitle: (bill) {
          final l10n = _l10n(settings.localeCode);
          return '${l10n.billPay(billName(l10n, bill))} · '
              '${_money(settings, bill.amount)}';
        },
      );
    },
  ),
  Provider<MemoryRepository>(
    create: (context) => SqliteMemoryRepository(
      databaseService: context.read<DatabaseService>(),
    ),
  ),
  Provider<PhotoPickerService>(create: (_) => SystemPhotoPickerService()),
  Provider<SpeechService?>(create: (_) => SystemSpeechService()),
  Provider<SpeakService?>(create: (_) => SystemSpeakService()),
  Provider<DeviceAuthService>(create: (_) => SystemDeviceAuthService()),
  Provider<WalletRepository>(
    create: (context) {
      final database = context.read<DatabaseService>();
      return SqliteWalletRepository(
        databaseService: database,
        directory: () => database.filesDirectory('wallet'),
      );
    },
  ),
  Provider<BlockerRepository>(
    create: (context) => BlockerRepository(
      blockerService: context.read<BlockerService>(),
      databaseService: context.read<DatabaseService>(),
      preferences: preferences,
    ),
  ),
  ChangeNotifierProvider<CutbackRepository>(
    create: (context) => CutbackRepository(
      preferences: preferences,
      blockerRepository: context.read<BlockerRepository>(),
    ),
  ),
  Provider<DaysOffRepository>(
    create: (_) => DaysOffRepository(preferences: preferences),
  ),
  Provider<GardenRepository>(
    create: (context) {
      final daysOff = context.read<DaysOffRepository>();
      return SqliteGardenRepository(
        databaseService: context.read<DatabaseService>(),
        daysOff: () => daysOff.all,
      );
    },
  ),
  ChangeNotifierProvider<JourneyRepository>(
    create: (context) {
      final daysOff = context.read<DaysOffRepository>();
      return JourneyRepository(
        preferences: preferences,
        kind: () => PetRepository.kindIn(preferences),
        isResting: () => daysOff.isResting,
      );
    },
  ),
  Provider<PetRepository>(
    create: (context) {
      final journeys = context.read<JourneyRepository>();
      return PetRepository(
        preferences: preferences,
        databaseService: context.read<DatabaseService>(),
        gardenRepository: context.read<GardenRepository>(),
        blockerRepository: context.read<BlockerRepository>(),
        cutbackRepository: context.read<CutbackRepository>(),
        stage: () => journeys.journey.stage,
      );
    },
  ),
  ChangeNotifierProvider<PetViewModel>(
    create: (context) => PetViewModel(
      petRepository: context.read<PetRepository>(),
      gardenRepository: context.read<GardenRepository>(),
      journeyRepository: context.read<JourneyRepository>(),
      daysOffRepository: context.read<DaysOffRepository>(),
      cutbackRepository: context.read<CutbackRepository>(),
    )..load(),
  ),
  Provider<ShieldContentPublisher>(
    create: (context) {
      final settings = context.read<SettingsRepository>();
      return ShieldContentPublisher(
        blockerService: context.read<BlockerService>(),
        taskRepository: context.read<TaskRepository>(),
        texts: () => _shieldTexts(settings.localeCode),
        time: (minutes) => _clockText(settings, minutes),
        theme: () => settings.themeName ?? '',
        rules: (today) async {
          final strictness = Strictness.byName(settings.strictnessName);
          final penaltyFactor = context.read<PenaltyRepository>().factor;
          final counts = await context.read<BlockerRepository>().countsFor(
            today,
          );
          final focusEnds = preferences.getInt('focus_ends_at');
          return ShieldRules.of(
            strictness: strictness,
            openedToday: counts.continued,
            penaltyFactor: penaltyFactor,
            focusUntil: focusEnds == null
                ? null
                : DateTime.fromMillisecondsSinceEpoch(focusEnds),
          );
        },
        quotes: () => [
          for (final quote in quotesFor(_l10n(settings.localeCode).localeName))
            quote.line,
        ],
      );
    },
  ),
  Provider<SurfaceService>(
    create: (_) => switch (defaultTargetPlatform) {
      TargetPlatform.android ||
      TargetPlatform.iOS => MethodChannelSurfaceService(),
      _ => NoSurfaceService(),
    },
  ),
  // What a widget's button or a tile asked the app to open.
  ChangeNotifierProvider<LaunchInbox>(create: (_) => LaunchInbox()),
  Provider<SurfacePublisher>(
    create: (context) {
      final settings = context.read<SettingsRepository>();
      final gardens = context.read<GardenRepository>();
      return SurfacePublisher(
        surfaceService: context.read<SurfaceService>(),
        taskRepository: context.read<TaskRepository>(),
        gardenRepository: gardens,
        blockerRepository: context.read<BlockerRepository>(),
        petRepository: context.read<PetRepository>(),
        l10n: () => _l10n(settings.localeCode),
        companionName: () => settings.companionName,
        picture: renderCompanionPng,
        scenes: () async {
          final language = _l10n(settings.localeCode).localeName;
          final kind =
              SceneKind.byName(settings.sceneName) ??
              SceneKind.forRegion(
                PlatformDispatcher.instance.locale.countryCode,
                language,
              );
          final today = DateTime.now();
          final pet = await context.read<PetRepository>().load(today);
          final garden = await gardens.load(today);
          final world = SceneWorld(
            garden: garden,
            home: pet.home,
            homes: pet.homes,
          );
          return {
            for (final phase in DayPhase.values)
              phase.name: await renderScenePng(phase, kind, world: world),
          };
        },
        showsLiveDay: () => settings.hasLiveDay,
        journeyLine: (l10n, now) {
          final journey = context.read<JourneyRepository>().journey;
          return switch (journey.statusAt(now)) {
            JourneyStatus.home => null,
            JourneyStatus.away => l10n.journeyWidgetAway(
              settings.companionName,
            ),
            JourneyStatus.back => l10n.journeyBack(settings.companionName),
          };
        },
        expenseRepository: context.read<ExpenseRepository>(),
        money: (amount) => _money(settings, amount),
      );
    },
  ),
  // Above the routes: a session goes on while a pause screen is in front.
  ChangeNotifierProvider<FocusViewModel>(
    create: (context) => FocusViewModel(
      focusRepository: context.read<FocusRepository>(),
      craftRepository: context.read<CraftRepository>(),
      surfaceService: context.read<SurfaceService>(),
      preferences: preferences,
      onEndChanged: (endsAt) async {
        final reminders = context.read<ReminderService>();
        if (endsAt == null) return reminders.cancelEvent(_focusEndEvent);
        final settings = context.read<SettingsRepository>();
        final l10n = _l10n(settings.localeCode);
        // The thing that will be finished when the time is up.
        final thing = context.read<CraftRepository>().shelf.current;
        await reminders.scheduleEvent(
          eventId: _focusEndEvent,
          slot: 0,
          title: l10n.liveFocusDone,
          body: thing == null
              ? ''
              : l10n.craftDone(settings.companionName, craftName(l10n, thing)),
          when: endsAt,
        );
      },
    ),
  ),
  ChangeNotifierProvider<HomeViewModel>(
    create: (context) => HomeViewModel(
      taskRepository: context.read<TaskRepository>(),
      gardenRepository: context.read<GardenRepository>(),
      expenseRepository: context.read<ExpenseRepository>(),
      eventRepository: context.read<EventRepository>(),
      journeyRepository: context.read<JourneyRepository>(),
      billRepository: context.read<BillRepository>(),
    )..load(),
  ),
  Provider<QuickEntryRepository>(
    create: (context) {
      final settings = context.read<SettingsRepository>();
      return QuickEntryRepository(
        taskRepository: context.read<TaskRepository>(),
        expenseRepository: context.read<ExpenseRepository>(),
        eventRepository: context.read<EventRepository>(),
        noteRepository: context.read<NoteRepository>(),
        surfaceService: context.read<SurfaceService>(),
        settingsRepository: settings,
        l10n: () => _l10n(settings.localeCode),
        money: (amount) => _money(settings, amount),
      );
    },
  ),
  ChangeNotifierProvider<SettingsViewModel>(
    create: (context) => SettingsViewModel(
      settingsRepository: context.read<SettingsRepository>(),
      onQuickNoticeChanged: () async {
        final surfaces = context.read<SurfacePublisher>();
        await context.read<QuickEntryRepository>().syncNotice();
        await surfaces.publish();
      },
    ),
  ),
  Provider<ServerAssistantService>(
    create: (context) {
      final settings = context.read<SettingsRepository>();
      return ServerAssistantService(
        baseUrl: () => settings.assistantServerUrl,
        accessCode: SettingsRepository.assistantAccessCode,
        installId: () => settings.installId,
        userId: context.read<SubscriptionService>().appUserId,
        isAllowed: () => settings.allowsAssistant ?? false,
      );
    },
  ),
  Provider<AssistantService>(
    create: (context) => context.read<ServerAssistantService>(),
  ),
  ChangeNotifierProvider<CreditRepository>(
    create: (context) =>
        CreditRepository(context.read<ServerAssistantService>()),
  ),
  Provider<ReceiptRepository>(
    create: (context) {
      final settings = context.read<SettingsRepository>();
      return ReceiptRepository(
        assistantService: context.read<AssistantService>(),
        language: () => _l10n(settings.localeCode).localeName,
        currency: () =>
            Currency.byCode(settings.currencyCode) ??
            Currency.forLanguage(_l10n(settings.localeCode).localeName),
      );
    },
  ),
  Provider<ChatRepository>(
    create: (context) {
      final settings = context.read<SettingsRepository>();
      return ChatRepository(
        preferences: preferences,
        assistantService: context.read<AssistantService>(),
        taskRepository: context.read<TaskRepository>(),
        noteRepository: context.read<NoteRepository>(),
        gardenRepository: context.read<GardenRepository>(),
        expenseRepository: context.read<ExpenseRepository>(),
        memoryRepository: context.read<MemoryRepository>(),
        eventRepository: context.read<EventRepository>(),
        quickEntryRepository: context.read<QuickEntryRepository>(),
        interceptCounts: context.read<BlockerRepository>().countsFor,
        pet: context.read<PetRepository>().load,
        currency: () =>
            Currency.byCode(settings.currencyCode) ??
            Currency.forLanguage(_l10n(settings.localeCode).localeName),
        l10n: () => _l10n(settings.localeCode),
        companionName: () => settings.companionName,
        character: () {
          final journeys = context.read<JourneyRepository>();
          return describeJourney(
            journeys.journey,
            DateTime.now(),
            kind: journeys.kind,
            isResting: journeys.isResting,
          );
        },
      );
    },
  ),
  ChangeNotifierProvider<ChatViewModel>(
    create: (context) => ChatViewModel(
      chatRepository: context.read<ChatRepository>(),
      taskRepository: context.read<TaskRepository>(),
      onListChanged: context.read<HomeViewModel>().load,
    ),
  ),
];

/// Texts in the language the app is using right now: the user's choice,
/// else the device language, else English.
AppLocalizations _l10n(String? chosenCode) {
  final wanted = chosenCode ?? PlatformDispatcher.instance.locale.languageCode;
  final locale = AppLocalizations.supportedLocales.firstWhere(
    (candidate) => candidate.languageCode == wanted,
    orElse: () => const Locale('en'),
  );
  return lookupAppLocalizations(locale);
}

/// [amount] in the user's currency, written the way their language does.
String _money(SettingsRepository settings, double amount) {
  final language = _l10n(settings.localeCode).localeName;
  return formatMoney(
    amount,
    language,
    Currency.byCode(settings.currencyCode) ?? Currency.forLanguage(language),
  );
}

/// What the companion writes before [task] is due: the words it made for it
/// in the chat, or else the usual ones.
HeadsUp? _taskHeadsUp(SettingsRepository settings, Task task) => _headsUp(
  settings,
  title: task.title,
  minutes: task.reminderMinutes,
  turn: task.id,
  words: task.headsUp,
);

/// [minutes] after midnight as a time of day: by the phone's clock where it
/// counts to 24, else the way the language does.
String _clockText(SettingsRepository settings, int minutes) {
  final name = _l10n(settings.localeCode).localeName;
  final format = PlatformDispatcher.instance.alwaysUse24HourFormat
      ? DateFormat.Hm(name)
      : DateFormat.jm(name);
  return format.format(DateTime(2000, 1, 1, minutes ~/ 60, minutes % 60));
}

/// A message from the companion about [title] at [minutes], or null when
/// the user does not want any. [turn] varies the words.
HeadsUp? _headsUp(
  SettingsRepository settings, {
  required String title,
  required int? minutes,
  required int turn,
  String? words,
}) {
  if (!settings.sendsHeadsUp || minutes == null) return null;
  final l10n = _l10n(settings.localeCode);
  final time = _clockText(settings, minutes);
  return (
    title: settings.companionName,
    body:
        words ??
        switch (turn % 3) {
          0 => l10n.headsUpOne(title, time),
          1 => l10n.headsUpTwo(title, time),
          _ => l10n.headsUpThree(title, time),
        },
  );
}

/// The calendar's events, with their reminders in the language of the app.
EventRepository _events(
  SettingsRepository settings,
  DatabaseService database,
  ReminderService reminders,
) {
  return EventRepository(
    databaseService: database,
    reminderService: reminders,
    texts: () {
      final l10n = _l10n(settings.localeCode);
      return (
        today: l10n.eventToday,
        inDays: (days) => eventWhenText(l10n, days),
        date: (event) => eventDateText(l10n, event),
      );
    },
    headsUp: (event) => _headsUp(
      settings,
      title: event.title,
      minutes: event.minutes,
      turn: event.id,
    ),
  );
}

/// Saves the lines typed into the pinned notification while the app is not
/// running: only what that needs, and no screen. The database stays open,
/// because the app may be starting next to this in the same process.
Future<void> saveTypedInBackground(SharedPreferences preferences) async {
  final settings = SettingsRepository(preferences);
  final surfaces = MethodChannelSurfaceService();
  try {
    final l10n = _l10n(settings.localeCode);
    // The names of months, which a screen would have loaded.
    await GlobalMaterialLocalizations.delegate.load(Locale(l10n.localeName));
    final database = DatabaseService();
    final reminders = LocalNotificationReminderService(
      texts: () => _reminderTexts(settings.localeCode),
    );
    final count = await QuickEntryRepository(
      taskRepository: SqliteTaskRepository(
        databaseService: database,
        reminderService: reminders,
        headsUp: (task) => _taskHeadsUp(settings, task),
      ),
      expenseRepository: SqliteExpenseRepository(databaseService: database),
      eventRepository: _events(settings, database, reminders),
      noteRepository: SqliteNoteRepository(databaseService: database),
      surfaceService: surfaces,
      settingsRepository: settings,
      l10n: () => l10n,
      money: (amount) => _money(settings, amount),
    ).importCaptured(tells: true);
    if (count > 0) {
      await NoticeRepository(
        preferences,
      ).add(NoticeKind.quickImported, count: count);
    }
  } finally {
    await surfaces.finishQuickEntry();
  }
}

/// The notice that a focus session is over uses the place of an event no
/// calendar will ever reach.
const _focusEndEvent = 249999;

ReminderTexts _reminderTexts(String? chosenCode) {
  final l10n = _l10n(chosenCode);
  return (
    body: l10n.reminderBody,
    channelName: l10n.reminderChannelName,
    alarmBody: l10n.alarmBody,
    alarmChannelName: l10n.alarmChannelName,
    awakeTitle: l10n.awakeTitle,
    awakeBody: l10n.awakeBody,
    awakeAction: l10n.awakeAction,
    alarmStop: l10n.focusStop,
    alarmOpen: l10n.alarmKitOpen,
  );
}

/// Texts of the pause screen the system draws, under the names the platform
/// code looks them up by. Values that are only known when the screen is
/// drawn stay as `{name}` for the platform code to fill in.
Map<String, String> _shieldTexts(String? chosenCode) {
  final l10n = _l10n(chosenCode);
  return {
    'titleNamed': l10n.interceptTitle('{app}'),
    'titleGeneric': l10n.interceptTitleGeneric,
    'intro': l10n.interceptSuggest,
    'emptyIntro': l10n.interceptNoSuggestions,
    'primaryOpen': l10n.shieldSeeList,
    'primaryLeave': l10n.interceptLeave,
    'secondary': l10n.shieldOpenAnyway,
    'secondaryWaiting': l10n.interceptWaitClock('{time}'),
    'secondaryReady': l10n.interceptOpenShort(passMinutes),
    'waitHint': l10n.shieldWaitHint('{seconds}', '{minutes}'),
    'nudgeTitle': l10n.shieldNudgeTitle,
    'nudgeBody': l10n.shieldNudgeBody,
    'limitReached': l10n.shieldLimitReached('{count}'),
    'focusTitle': l10n.interceptFocusTitle,
    'focusLocked': l10n.interceptFocusing,
    'windowLocked': l10n.blockWindowUntil('{time}'),
  };
}
