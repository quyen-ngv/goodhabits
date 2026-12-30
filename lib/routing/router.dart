import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../data/repositories/blocker_repository.dart';
import '../data/repositories/garden_repository.dart';
import '../data/repositories/note_repository.dart';
import '../data/repositories/settings_repository.dart';
import '../data/repositories/task_repository.dart';
import '../ui/features/blocking/view_models/blocked_apps_view_model.dart';
import '../ui/features/blocking/view_models/intercept_view_model.dart';
import '../ui/features/blocking/views/blocked_apps_screen.dart';
import '../ui/features/blocking/views/intercept_screen.dart';
import '../ui/features/home/view_models/home_view_model.dart';
import '../ui/features/home/views/home_screen.dart';
import '../ui/features/notes/view_models/notes_view_model.dart';
import '../ui/features/notes/views/notes_screen.dart';
import '../ui/features/onboarding/views/onboarding_screen.dart';
import '../ui/features/settings/view_models/settings_view_model.dart';
import '../ui/features/settings/views/settings_screen.dart';
import '../ui/features/summary/view_models/summary_view_model.dart';
import '../ui/features/summary/views/summary_screen.dart';
import 'routes.dart';

GoRouter createRouter(SettingsRepository settingsRepository) => GoRouter(
  initialLocation: Routes.home,
  redirect: (context, state) {
    final atOnboarding = state.matchedLocation == Routes.onboarding;
    if (!settingsRepository.isOnboardingDone) {
      return atOnboarding ? null : Routes.onboarding;
    }
    return atOnboarding ? Routes.home : null;
  },
  routes: [
    GoRoute(
      path: Routes.home,
      builder: (context, state) => HomeScreen(
        viewModel: context.read<HomeViewModel>(),
        settings: context.read<SettingsViewModel>(),
      ),
    ),
    GoRoute(
      path: Routes.onboarding,
      builder: (context, state) => _Scoped<BlockedAppsViewModel>(
        create: (context) => BlockedAppsViewModel(
          blockerRepository: context.read<BlockerRepository>(),
        )..load(),
        builder: (context, apps) => OnboardingScreen(
          settings: context.read<SettingsViewModel>(),
          apps: apps,
          onFinished: () => context.go(Routes.home),
        ),
      ),
    ),
    GoRoute(
      path: Routes.settings,
      builder: (context, state) =>
          SettingsScreen(viewModel: context.read<SettingsViewModel>()),
    ),
    GoRoute(
      path: Routes.apps,
      builder: (context, state) => _Scoped<BlockedAppsViewModel>(
        create: (context) => BlockedAppsViewModel(
          blockerRepository: context.read<BlockerRepository>(),
        )..load(),
        builder: (context, viewModel) =>
            BlockedAppsScreen(viewModel: viewModel),
      ),
    ),
    GoRoute(
      path: Routes.notes,
      builder: (context, state) => _Scoped<NotesViewModel>(
        create: (context) =>
            NotesViewModel(noteRepository: context.read<NoteRepository>())
              ..load(),
        builder: (context, viewModel) => NotesScreen(viewModel: viewModel),
      ),
    ),
    GoRoute(
      path: Routes.summary,
      builder: (context, state) => _Scoped<SummaryViewModel>(
        create: (context) => SummaryViewModel(
          taskRepository: context.read<TaskRepository>(),
          gardenRepository: context.read<GardenRepository>(),
          blockerRepository: context.read<BlockerRepository>(),
        )..load(),
        builder: (context, viewModel) => SummaryScreen(viewModel: viewModel),
      ),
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
        )..load(),
        builder: (context, viewModel) => InterceptScreen(
          viewModel: viewModel,
          companionName: context.read<SettingsViewModel>().companionName,
          onDone: () => context.go(Routes.home),
        ),
      ),
    ),
  ],
);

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
