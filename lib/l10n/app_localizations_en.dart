// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Companion';

  @override
  String get todaySectionTitle => 'Today';

  @override
  String todayProgress(int done, int total) {
    return '$done of $total done';
  }

  @override
  String get emptyTodayTitle => 'Nothing planned yet';

  @override
  String get emptyTodayBody =>
      'Add one small thing you would rather do than scroll.';

  @override
  String get addItem => 'Add';

  @override
  String get addItemHint => 'What do you want to do?';

  @override
  String get kindTodo => 'To-do';

  @override
  String get kindHabit => 'Habit';

  @override
  String get habitRepeatsDaily => 'Every day';

  @override
  String streakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days in a row',
      one: '1 day in a row',
    );
    return '$_temp0';
  }

  @override
  String get delete => 'Delete';

  @override
  String get itemDeleted => 'Deleted';

  @override
  String get loadError => 'Something went wrong. Please try again.';

  @override
  String get retry => 'Try again';

  @override
  String get moodSleepy => 'Shall we plan a little something for today?';

  @override
  String get moodWaiting => 'I\'m here. Which one first?';

  @override
  String get moodHappy => 'Nice. You\'re moving.';

  @override
  String get moodProud => 'All done. You showed up today.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get language => 'Language';

  @override
  String get languageSystem => 'System default';

  @override
  String get settingsApps => 'Apps to cut down';

  @override
  String get settingsCompanionName => 'Companion\'s name';

  @override
  String get save => 'Save';

  @override
  String get next => 'Next';

  @override
  String get notNow => 'Not now';

  @override
  String get getStarted => 'Get started';

  @override
  String get notesTitle => 'Notes';

  @override
  String get notesHint => 'Write a quick note…';

  @override
  String get notesEmptyTitle => 'No notes yet';

  @override
  String get notesEmptyBody =>
      'Jot down a thought so it stops circling in your head.';

  @override
  String get summaryTitle => 'Your day';

  @override
  String get summaryDoneLabel => 'Done today';

  @override
  String get summaryResistedLabel => 'Times you skipped scrolling';

  @override
  String get summaryContinuedLabel => 'Times you scrolled anyway';

  @override
  String get summaryClosing => 'You showed up today. That counts.';

  @override
  String get reminderAdd => 'Add a reminder';

  @override
  String reminderAt(String time) {
    return 'Reminder at $time';
  }

  @override
  String get reminderRemove => 'Remove reminder';

  @override
  String get reminderBody => 'Shall we do this now?';

  @override
  String get reminderChannelName => 'Reminders';

  @override
  String get onboardingWelcomeTitle => 'Meet your companion';

  @override
  String get onboardingWelcomeBody =>
      'It keeps you company while you scroll less and do more of what matters to you.';

  @override
  String get onboardingNameLabel => 'Give it a name';

  @override
  String get appsTitle => 'Which apps do you want to use less?';

  @override
  String get appsBody => 'Your companion will step in when you open them.';

  @override
  String get appsNoneInstalled =>
      'None of the supported apps are installed on this phone.';

  @override
  String get blockerUnsupported =>
      'Stepping in front of apps is not available on this device yet.';

  @override
  String get permissionTitle => 'Let your companion step in';

  @override
  String get permissionBody =>
      'To notice when you open those apps, Companion needs the Accessibility permission. It only sees which app is open, never what is on your screen, and nothing leaves your phone.';

  @override
  String get permissionSteps =>
      'In the settings that open, find Companion under installed apps and turn it on.';

  @override
  String get permissionOpenSettings => 'Open settings';

  @override
  String get permissionGranted => 'Permission is on';

  @override
  String get permissionMissing =>
      'Permission is off, so your companion cannot step in yet.';

  @override
  String interceptTitle(String app) {
    return 'Before you open $app…';
  }

  @override
  String get interceptSuggest => 'How about one of these instead?';

  @override
  String get interceptNoSuggestions =>
      'Take a breath. Do you really want to scroll right now?';

  @override
  String get interceptLeave => 'I\'ll skip it';

  @override
  String interceptContinue(String app, int minutes) {
    return 'Open $app for $minutes min';
  }

  @override
  String interceptWait(int seconds) {
    return 'Wait ${seconds}s';
  }

  @override
  String get gardenTitle => 'Your garden';

  @override
  String gardenBloomDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days in flower',
      one: '1 day in flower',
      zero: 'No flowers yet',
    );
    return '$_temp0';
  }

  @override
  String get gardenRule =>
      'Each thing you finish, and each time you skip the scroll, grows today\'s plant one step. Four steps and it flowers.';

  @override
  String get interceptPlantHint =>
      'Walk away now and today\'s plant grows a step.';

  @override
  String get flowerDaisy => 'Daisy';

  @override
  String get flowerCosmos => 'Cosmos';

  @override
  String get flowerTulip => 'Tulip';

  @override
  String get flowerForgetMeNot => 'Forget-me-not';

  @override
  String get flowerSunflower => 'Sunflower';

  @override
  String get flowerMoonflower => 'Moonflower';

  @override
  String get seedMystery => 'Mystery seed';

  @override
  String seedStepsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more steps and it flowers',
      one: '1 more step and it flowers',
    );
    return '$_temp0';
  }

  @override
  String get seedBloomed => 'In flower today';

  @override
  String get seedNew => 'New in your collection';

  @override
  String get summaryStreakLabel => 'Days in a row with a growing plant';

  @override
  String get collectionTitle => 'Collection';

  @override
  String collectionCount(int found, int total) {
    return '$found of $total';
  }

  @override
  String get collectionHint =>
      'Each day hides a seed. Let it flower to see what it is.';

  @override
  String get greetingMorning => 'Good morning';

  @override
  String get greetingDay => 'Good afternoon';

  @override
  String get greetingEvening => 'Good evening';

  @override
  String get sectionHabits => 'Daily habits';

  @override
  String get sectionTodos => 'To-dos';

  @override
  String get composerHint => 'Add a task or habit…';

  @override
  String get editItem => 'Edit';

  @override
  String get saveItem => 'Save';

  @override
  String get iconLabel => 'Icon';

  @override
  String get ideasLabel => 'Quick ideas';

  @override
  String get presetWater => 'Drink water';

  @override
  String get presetRead => 'Read 10 minutes';

  @override
  String get presetWalk => 'Go for a walk';

  @override
  String get presetCalm => 'Breathe for 5 minutes';

  @override
  String get presetSleep => 'In bed by 11';

  @override
  String get presetPhone => '30 minutes without my phone';

  @override
  String get listHint => 'Tap to tick off. Hold and drag to reorder.';
}
