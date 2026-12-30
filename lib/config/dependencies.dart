import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/repositories/blocker_repository.dart';
import '../data/repositories/garden_repository.dart';
import '../data/repositories/note_repository.dart';
import '../data/repositories/settings_repository.dart';
import '../data/repositories/sqlite_task_repository.dart';
import '../data/repositories/task_repository.dart';
import '../data/services/blocker_service.dart';
import '../data/services/database_service.dart';
import '../data/services/reminder_service.dart';
import '../l10n/app_localizations.dart';
import '../ui/features/home/view_models/home_view_model.dart';
import '../ui/features/settings/view_models/settings_view_model.dart';

/// Wires services → repositories → view models for the real app.
List<SingleChildWidget> appProviders(SharedPreferences preferences) => [
  Provider<SettingsRepository>(create: (_) => SettingsRepository(preferences)),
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
    create: (_) => defaultTargetPlatform == TargetPlatform.android
        ? MethodChannelBlockerService()
        : UnsupportedBlockerService(),
  ),
  Provider<TaskRepository>(
    create: (context) => SqliteTaskRepository(
      databaseService: context.read<DatabaseService>(),
      reminderService: context.read<ReminderService>(),
    ),
  ),
  Provider<NoteRepository>(
    create: (context) =>
        SqliteNoteRepository(databaseService: context.read<DatabaseService>()),
  ),
  Provider<BlockerRepository>(
    create: (context) => BlockerRepository(
      blockerService: context.read<BlockerService>(),
      databaseService: context.read<DatabaseService>(),
    ),
  ),
  Provider<GardenRepository>(
    create: (context) => SqliteGardenRepository(
      databaseService: context.read<DatabaseService>(),
    ),
  ),
  ChangeNotifierProvider<HomeViewModel>(
    create: (context) => HomeViewModel(
      taskRepository: context.read<TaskRepository>(),
      gardenRepository: context.read<GardenRepository>(),
    )..load(),
  ),
  ChangeNotifierProvider<SettingsViewModel>(
    create: (context) => SettingsViewModel(
      settingsRepository: context.read<SettingsRepository>(),
    ),
  ),
];

/// Reminder texts in the language the app is using right now: the user's
/// choice, else the device language, else English.
ReminderTexts _reminderTexts(String? chosenCode) {
  final wanted = chosenCode ?? PlatformDispatcher.instance.locale.languageCode;
  final locale = AppLocalizations.supportedLocales.firstWhere(
    (candidate) => candidate.languageCode == wanted,
    orElse: () => const Locale('en'),
  );
  final l10n = lookupAppLocalizations(locale);
  return (body: l10n.reminderBody, channelName: l10n.reminderChannelName);
}
