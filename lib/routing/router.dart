import '../config/features.dart';
import '../data/repositories/user_data_repository.dart';
import '../ui/features/notes/views/notes_list_screen.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../data/repositories/lock_screen_repository.dart';
import '../data/repositories/blocker_repository.dart';
import '../data/repositories/notice_repository.dart';
import '../ui/features/notices/views/notices_screen.dart';
import '../data/repositories/penalty_repository.dart';
import '../data/repositories/cutback_repository.dart';
import '../data/repositories/event_repository.dart';
import '../data/repositories/expense_repository.dart';
import '../data/repositories/bill_repository.dart';
import '../data/repositories/focus_repository.dart';
import '../data/repositories/garden_repository.dart';
import '../data/repositories/note_repository.dart';
import '../data/repositories/pet_repository.dart';
import '../data/repositories/settings_repository.dart';
import '../data/repositories/task_repository.dart';
import '../data/repositories/wake_repository.dart';
import '../data/repositories/wallet_repository.dart';
import '../data/repositories/week_repository.dart';
import '../data/services/motion_service.dart';
import '../domain/models/alarm_mission.dart';
import '../ui/features/alarm/alarm_trial.dart';
import '../data/services/device_auth_service.dart';
import '../data/services/photo_picker_service.dart';
import '../data/services/reminder_service.dart';
import '../data/services/surface_service.dart';
import '../domain/models/pet.dart';
import '../domain/models/task.dart';
import '../l10n/app_localizations.dart';
import '../ui/core/widgets/companion_character.dart';
import '../ui/core/widgets/entrance.dart';
import '../ui/core/widgets/paint.dart';
import '../ui/core/widgets/season.dart';
import '../ui/features/blocking/view_models/blocked_apps_view_model.dart';
import '../ui/features/alarm/view_models/alarm_view_model.dart';
import '../ui/features/alarm/views/alarm_screen.dart';
import '../ui/features/blocking/view_models/intercept_view_model.dart';
import '../ui/features/cutback/view_models/cutback_view_model.dart';
import '../ui/features/focus/view_models/focus_view_model.dart';
import '../ui/features/focus/views/focus_screen.dart';
import '../ui/features/blocking/views/blocked_apps_screen.dart';
import '../ui/features/blocking/views/intercept_screen.dart';
import '../ui/features/calendar/view_models/calendar_view_model.dart';
import '../ui/features/calendar/views/calendar_screen.dart';
import '../ui/features/chat/view_models/chat_view_model.dart';
import '../ui/features/home/view_models/home_view_model.dart';
import '../ui/features/home/views/bar_page.dart';
import '../ui/features/home/views/home_bar.dart';
import '../ui/features/home/views/home_screen.dart';
import '../ui/features/memory/memories_sheet.dart';
import '../ui/features/notes/view_models/spending_view_model.dart';
import '../ui/features/notes/view_models/wallet_view_model.dart';
import '../ui/features/notes/views/notes_screen.dart';
import '../ui/features/notes/views/spending_tab.dart';
import '../ui/features/onboarding/views/onboarding_screen.dart';
import '../ui/features/pet/view_models/pet_view_model.dart';
import '../ui/features/pet/views/pet_screen.dart';
import '../ui/features/pet/views/today_section.dart';
import '../ui/features/plan/plan_gate.dart';
import '../ui/features/plan/view_models/plan_view_model.dart';
import '../ui/features/plan/views/paywall_screen.dart';
import '../ui/features/settings/view_models/settings_view_model.dart';
import '../ui/features/settings/views/settings_screen.dart';
import '../ui/features/summary/view_models/summary_view_model.dart';
import '../ui/features/summary/view_models/week_view_model.dart';
import '../ui/features/summary/views/week_screen.dart';
import 'routes.dart';

GoRouter createRouter(
  SettingsRepository settingsRepository,
  PlanViewModel plan,
) {
  // The plans are put in front once when the free days end, not every
  // time: what was saved stays the user's to read.
  var hasShownPlans = false;
  return GoRouter(
    initialLocation: Routes.home,
    // The lock closes the moment the trial ends and opens on a purchase.
    refreshListenable: plan,
    redirect: (context, state) {
      final location = state.matchedLocation;
      final atOnboarding = location == Routes.onboarding;
      if (!settingsRepository.isOnboardingDone) {
        // The walk-through lets the user try an alarm out.
        return atOnboarding || location == Routes.alarmTest
            ? null
            : Routes.onboarding;
      }
      if (atOnboarding) return Routes.home;
      if (!plan.isLocked) {
        hasShownPlans = false;
        return null;
      }
      // A focus session stops apps, which is over with the free days.
      if (location == Routes.focus) return Routes.plan;
      if (location == Routes.home && !hasShownPlans) {
        hasShownPlans = true;
        return Routes.plan;
      }
      if (location == Routes.plan) hasShownPlans = true;
      return null;
    },
    routes: [
      GoRoute(
        path: Routes.home,
        builder: (context, state) => HomeScreen(
          plan: context.read<PlanViewModel>(),
          viewModel: context.read<HomeViewModel>(),
          settings: context.read<SettingsViewModel>(),
          chat: context.read<ChatViewModel>(),
        ),
      ),
      GoRoute(
        path: Routes.onboarding,
        builder: (context, state) => _Scoped<BlockedAppsViewModel>(
          create: (context) => BlockedAppsViewModel(
            blockerRepository: context.read<BlockerRepository>(),
            penaltyRepository: context.read<PenaltyRepository>(),
            noticeRepository: context.read<NoticeRepository>(),
          )..load(),
          builder: (context, apps) => _Undecorated(
            child: OnboardingScreen(
              settings: context.read<SettingsViewModel>(),
              apps: apps,
              plan: context.read<PlanViewModel>(),
              onSeePlans: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (context) => _Undecorated(
                    child: PaywallScreen(
                      viewModel: context.read<PlanViewModel>(),
                      companionName: context
                          .read<SettingsViewModel>()
                          .companionName,
                      progress: () async =>
                          (await context.read<PetRepository>().load(
                            DateTime.now(),
                          )).stats,
                      onClose: () => Navigator.of(context).pop(),
                    ),
                  ),
                ),
              ),
              onChooseKind: context.read<PetViewModel>().choose,
              onAddHabit: (title, icon) => context.read<HomeViewModel>().add(
                title,
                TaskKind.habit,
                icon: icon,
              ),
              onSkipApps: () => context
                  .read<BlockerRepository>()
                  .setBlockedPackages(const {}),
              onAskNotifications: context
                  .read<ReminderService>()
                  .requestPermission,
              onFinished: () {
                // The free days start counting here.
                context.read<PlanViewModel>().refresh();
                context.go(Routes.home);
              },
            ),
          ),
        ),
      ),
      GoRoute(
        path: Routes.plan,
        builder: (context, state) => _Undecorated(
          child: PaywallScreen(
            viewModel: context.read<PlanViewModel>(),
            companionName: context.read<SettingsViewModel>().companionName,
            progress: () async => (await context.read<PetRepository>().load(
              DateTime.now(),
            )).stats,
            onClose: () =>
                context.canPop() ? context.pop() : context.go(Routes.home),
          ),
        ),
      ),
      GoRoute(
        path: Routes.settings,
        pageBuilder: (context, state) => _barPage(
          state,
          (context) => _withBar(
            BarPlace.settings,
            SettingsScreen(
              viewModel: context.read<SettingsViewModel>(),
              plan: context.read<PlanViewModel>(),
              onOpenPet: () => context.push(Routes.pet),
              userData: context.read<UserDataRepository>(),
              lockScreen: context.read<LockScreenRepository>(),
              onOpenMemories: () => showMemoriesSheet(
                context,
                companionName: context.read<SettingsViewModel>().companionName,
              ),
            ),
          ),
        ),
      ),
      GoRoute(
        path: Routes.notes,
        builder: (context, state) =>
            NotesScreen(noteRepository: context.read<NoteRepository>()),
      ),
      GoRoute(
        path: Routes.calendar,
        builder: (context, state) => _Scoped<CalendarViewModel>(
          create: (context) => CalendarViewModel(
            eventRepository: context.read<EventRepository>(),
            taskRepository: context.read<TaskRepository>(),
            expenseRepository: context.read<ExpenseRepository>(),
            noteRepository: context.read<NoteRepository>(),
            focusRepository: context.read<FocusRepository>(),
            billRepository: context.read<BillRepository>(),
          )..load(),
          builder: (context, viewModel) {
            final settings = context.read<SettingsViewModel>();
            final language = AppLocalizations.of(context).localeName;
            return CalendarScreen(
              viewModel: viewModel,
              showsLunar: settings.showsLunarFor(language),
              currency: settings.currencyFor(language),
            );
          },
        ),
      ),
      GoRoute(
        path: Routes.notices,
        builder: (context, state) =>
            NoticesScreen(notices: context.read<NoticeRepository>()),
      ),
      GoRoute(
        path: Routes.apps,
        builder: (context, state) => _Scoped<BlockedAppsViewModel>(
          create: (context) => BlockedAppsViewModel(
            blockerRepository: context.read<BlockerRepository>(),
            penaltyRepository: context.read<PenaltyRepository>(),
            noticeRepository: context.read<NoticeRepository>(),
          )..load(),
          builder: (context, viewModel) =>
              BlockedAppsScreen(viewModel: viewModel),
        ),
      ),
      GoRoute(
        path: Routes.wallet,
        pageBuilder: (context, state) => _barPage(
          state,
          (context) => _Scoped<SpendingViewModel>(
            create: (context) => SpendingViewModel(
              expenseRepository: context.read<ExpenseRepository>(),
              billRepository: context.read<BillRepository>(),
            )..load(),
            builder: (context, spending) => _Scoped<WalletViewModel>(
              create: (context) => WalletViewModel(
                walletRepository: context.read<WalletRepository>(),
                photoPickerService: context.read<PhotoPickerService>(),
              )..load(),
              builder: (context, wallet) => _withBar(
                BarPlace.wallet,
                WalletScreen(
                  spending: spending,
                  wallet: wallet,
                  unlock: () => context.read<DeviceAuthService>().authenticate(
                    AppLocalizations.of(context).walletUnlockTitle,
                  ),
                  setPrivate: context
                      .read<DeviceAuthService>()
                      .setScreenPrivate,
                  initialTab: state.uri.queryParameters['tab'] == 'papers'
                      ? 1
                      : 0,
                ),
                onAddExpense: () {
                  if (mayAdd(context)) addExpenseInSheet(context, spending);
                },
              ),
            ),
          ),
        ),
      ),
      GoRoute(
        path: Routes.week,
        builder: (context, state) => _Scoped<WeekViewModel>(
          create: (context) =>
              WeekViewModel(weekRepository: context.read<WeekRepository>())
                ..load(),
          builder: (context, viewModel) => WeekScreen(
            viewModel: viewModel,
            companionName: context.read<SettingsViewModel>().companionName,
          ),
        ),
      ),
      GoRoute(
        path: Routes.pet,
        builder: (context, state) => _Scoped<SummaryViewModel>(
          create: (context) => SummaryViewModel(
            taskRepository: context.read<TaskRepository>(),
            gardenRepository: context.read<GardenRepository>(),
            blockerRepository: context.read<BlockerRepository>(),
          )..load(),
          builder: (context, summary) => _Scoped<CutbackViewModel>(
            create: (context) => CutbackViewModel(
              cutbackRepository: context.read<CutbackRepository>(),
              blockerRepository: context.read<BlockerRepository>(),
            )..load(),
            builder: (context, cutback) => PetScreen(
              viewModel: context.read<PetViewModel>(),
              companionName: context.read<SettingsViewModel>().companionName,
              opensAtGarden: state.uri.queryParameters['at'] == 'garden',
              today: TodaySection(
                summary: summary,
                cutback: cutback,
                pets: context.read<PetViewModel>(),
                onChooseApps: () => context.push(Routes.apps),
                onOpenWeek: () => context.push(Routes.week),
              ),
            ),
          ),
        ),
      ),
      GoRoute(
        path: Routes.focus,
        builder: (context, state) => FocusScreen(
          viewModel: context.read<FocusViewModel>(),
          companionName: context.read<SettingsViewModel>().companionName,
        ),
      ),
      GoRoute(
        path: Routes.alarmPattern,
        builder: (context, state) => _Scoped<AlarmViewModel>(
          key: ValueKey(state.pathParameters['task']),
          create: (context) => AlarmViewModel(
            taskId: int.tryParse(state.pathParameters['task']!) ?? 0,
            taskRepository: context.read<TaskRepository>(),
            wakeRepository: context.read<WakeRepository>(),
            mission:
                context.read<SettingsRepository>().alarmMission ??
                AlarmMission.standard,
            asksAwake:
                context.read<SettingsViewModel>().asksAwake &&
                defaultTargetPlatform == TargetPlatform.android,
          )..load(),
          builder: (context, viewModel) => AlarmScreen(
            viewModel: viewModel,
            motion: context.read<MotionService>(),
            onDone: () {
              // The item was ticked off by getting up.
              context.read<HomeViewModel>().load();
              context.go(Routes.home);
            },
          ),
        ),
      ),
      GoRoute(
        path: Routes.alarmTest,
        builder: (context, state) {
          final trial = state.extra is AlarmTrial
              ? state.extra! as AlarmTrial
              : AlarmTrial(
                  mission:
                      context.read<SettingsRepository>().alarmMission ??
                      AlarmMission.standard,
                );
          return _Scoped<AlarmViewModel>(
            create: (context) => AlarmViewModel(
              taskId: 0,
              taskRepository: context.read<TaskRepository>(),
              isTest: true,
              title: trial.title,
              mission: trial.mission,
              scanCode: trial.scanCode,
            ),
            builder: (context, viewModel) => AlarmScreen(
              viewModel: viewModel,
              motion: context.read<MotionService>(),
              onDone: context.pop,
            ),
          );
        },
      ),
      GoRoute(
        path: Routes.interceptPattern,
        builder: (context, state) => _Scoped<InterceptViewModel>(
          // A new interception gets a fresh countdown, even for the same app.
          key: ValueKey(state.extra),
          create: (context) => InterceptViewModel(
            package: state.pathParameters['package']!,
            blockerRepository: context.read<BlockerRepository>(),
            taskRepository: context.read<TaskRepository>(),
            gardenRepository: context.read<GardenRepository>(),
            surfaceService: context.read<SurfaceService>(),
            eventRepository: context.read<EventRepository>(),
            cutbackRepository: context.read<CutbackRepository>(),
            strictness: context.read<SettingsViewModel>().strictness,
            penaltyFactor: context.read<PenaltyRepository>().factor,
            window: context.read<BlockerRepository>().activeWindow,
            focusRemaining: context.read<FocusViewModel>().runningRemaining,
          )..load(),
          builder: (context, viewModel) => InterceptScreen(
            viewModel: viewModel,
            companionName: context.read<SettingsViewModel>().companionName,
            onOpenBreak: () => GoRouter.of(context)
              ..go(Routes.home)
              ..push(Routes.apps),
            // In a focus session the way back is the session.
            onDone: () => context.go(
              context.read<FocusViewModel>().stage == FocusStage.running
                  ? Routes.focus
                  : Routes.home,
            ),
          ),
        ),
      ),
    ],
  );
}

/// A page the bar leads to fades in, so the bar on it seems to stay put
/// while the rest changes.
Page<void> _barPage(GoRouterState state, WidgetBuilder builder) =>
    Features.assistant
    ? MaterialPage<void>(
        key: state.pageKey,
        child: Builder(builder: builder),
      )
    : CustomTransitionPage<void>(
        key: state.pageKey,
        transitionDuration: AppMotion.brisk,
        reverseTransitionDuration: AppMotion.quick,
        transitionsBuilder: (context, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
        child: PaintedPage(child: Builder(builder: builder)),
      );

/// [screen] with the bar at its foot. With the assistant on, today has a
/// message box instead of the bar.
Widget _withBar(BarPlace place, Widget screen, {VoidCallback? onAddExpense}) =>
    Features.assistant
    ? screen
    : BarPage(place: place, onAddExpense: onAddExpense, child: screen);

/// Shows the companion and its scenes plain, without its age or the time of
/// year: for the screens that introduce it.
class _Undecorated extends StatelessWidget {
  const _Undecorated({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final look = PetLookScope.maybeOf(context) ?? const PetLook();
    return SeasonScope(
      season: null,
      child: PetLookScope(
        look: PetLook(kind: look.kind, accessory: look.accessory),
        child: child,
      ),
    );
  }
}

/// Creates a view model for one screen and disposes it when the screen goes.
class _Scoped<T extends ChangeNotifier> extends StatelessWidget {
  const _Scoped({super.key, required this.create, required this.builder});

  final T Function(BuildContext context) create;
  final Widget Function(BuildContext context, T viewModel) builder;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider<T>(
    create: create,
    child: Builder(builder: (context) => builder(context, context.read<T>())),
  );
}
