import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_vi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('vi'),
  ];

  /// Working name of the app
  ///
  /// In en, this message translates to:
  /// **'Companion'**
  String get appTitle;

  /// Heading above today's list of tasks and habits
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get todaySectionTitle;

  /// Progress for today's list
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} done'**
  String todayProgress(int done, int total);

  /// Empty state title for today's list
  ///
  /// In en, this message translates to:
  /// **'Nothing planned yet'**
  String get emptyTodayTitle;

  /// Empty state guidance for today's list
  ///
  /// In en, this message translates to:
  /// **'Add one small thing you would rather do than scroll.'**
  String get emptyTodayBody;

  /// Button that opens the add sheet and confirms adding
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get addItem;

  /// Label of the title field in the add sheet
  ///
  /// In en, this message translates to:
  /// **'What do you want to do?'**
  String get addItemHint;

  /// A one-off task
  ///
  /// In en, this message translates to:
  /// **'To-do'**
  String get kindTodo;

  /// A task that repeats every day
  ///
  /// In en, this message translates to:
  /// **'Habit'**
  String get kindHabit;

  /// Label shown under a habit
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get habitRepeatsDaily;

  /// Current streak of a habit
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day in a row} other{{count} days in a row}}'**
  String streakDays(int count);

  /// Delete action for a list item
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// Confirmation after deleting an item
  ///
  /// In en, this message translates to:
  /// **'Deleted'**
  String get itemDeleted;

  /// Generic error when something cannot be loaded or saved
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get loadError;

  /// Retry button
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// Companion line when nothing is planned
  ///
  /// In en, this message translates to:
  /// **'Shall we plan a little something for today?'**
  String get moodSleepy;

  /// Companion line when nothing is done yet
  ///
  /// In en, this message translates to:
  /// **'I\'m here. Which one first?'**
  String get moodWaiting;

  /// Companion line when some items are done
  ///
  /// In en, this message translates to:
  /// **'Nice. You\'re moving.'**
  String get moodHappy;

  /// Companion line when everything is done
  ///
  /// In en, this message translates to:
  /// **'All done. You showed up today.'**
  String get moodProud;

  /// Title of the settings screen
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// Language section in settings
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// Option to follow the device language
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get languageSystem;

  /// Settings entry that opens the list of apps the companion steps in front of
  ///
  /// In en, this message translates to:
  /// **'Apps to cut down'**
  String get settingsApps;

  /// Label of the field for the companion's name
  ///
  /// In en, this message translates to:
  /// **'Companion\'s name'**
  String get settingsCompanionName;

  /// Save button
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// Go to the next onboarding step
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// Skip an optional step
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// Finish onboarding
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get getStarted;

  /// Title of the quick notes screen
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notesTitle;

  /// Placeholder of the note input
  ///
  /// In en, this message translates to:
  /// **'Write a quick note…'**
  String get notesHint;

  /// Empty state title for notes
  ///
  /// In en, this message translates to:
  /// **'No notes yet'**
  String get notesEmptyTitle;

  /// Empty state guidance for notes
  ///
  /// In en, this message translates to:
  /// **'Jot down a thought so it stops circling in your head.'**
  String get notesEmptyBody;

  /// Title of the end-of-day summary screen
  ///
  /// In en, this message translates to:
  /// **'Your day'**
  String get summaryTitle;

  /// Label under the number of finished items
  ///
  /// In en, this message translates to:
  /// **'Done today'**
  String get summaryDoneLabel;

  /// Label under the number of times the user chose not to open a paused app
  ///
  /// In en, this message translates to:
  /// **'Times you skipped scrolling'**
  String get summaryResistedLabel;

  /// Label under the number of times the user opened a paused app anyway
  ///
  /// In en, this message translates to:
  /// **'Times you scrolled anyway'**
  String get summaryContinuedLabel;

  /// Encouraging closing line of the summary
  ///
  /// In en, this message translates to:
  /// **'You showed up today. That counts.'**
  String get summaryClosing;

  /// Button that opens the time picker for a daily reminder
  ///
  /// In en, this message translates to:
  /// **'Add a reminder'**
  String get reminderAdd;

  /// Shows the chosen reminder time
  ///
  /// In en, this message translates to:
  /// **'Reminder at {time}'**
  String reminderAt(String time);

  /// Clears the chosen reminder time
  ///
  /// In en, this message translates to:
  /// **'Remove reminder'**
  String get reminderRemove;

  /// Text of a reminder notification, in the companion's voice
  ///
  /// In en, this message translates to:
  /// **'Shall we do this now?'**
  String get reminderBody;

  /// Name of the notification category shown in system settings
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get reminderChannelName;

  /// Title of the first onboarding step
  ///
  /// In en, this message translates to:
  /// **'Meet your companion'**
  String get onboardingWelcomeTitle;

  /// Body of the first onboarding step
  ///
  /// In en, this message translates to:
  /// **'It keeps you company while you scroll less and do more of what matters to you.'**
  String get onboardingWelcomeBody;

  /// Label of the companion name field in onboarding
  ///
  /// In en, this message translates to:
  /// **'Give it a name'**
  String get onboardingNameLabel;

  /// Title above the list of apps to cut down
  ///
  /// In en, this message translates to:
  /// **'Which apps do you want to use less?'**
  String get appsTitle;

  /// Explanation under the apps title
  ///
  /// In en, this message translates to:
  /// **'Your companion will step in when you open them.'**
  String get appsBody;

  /// Shown when no supported social app is installed
  ///
  /// In en, this message translates to:
  /// **'None of the supported apps are installed on this phone.'**
  String get appsNoneInstalled;

  /// Shown on platforms where blocking is not built yet
  ///
  /// In en, this message translates to:
  /// **'Stepping in front of apps is not available on this device yet.'**
  String get blockerUnsupported;

  /// Title of the permission step
  ///
  /// In en, this message translates to:
  /// **'Let your companion step in'**
  String get permissionTitle;

  /// Disclosure explaining why the accessibility permission is needed
  ///
  /// In en, this message translates to:
  /// **'To notice when you open those apps, Companion needs the Accessibility permission. It only sees which app is open, never what is on your screen, and nothing leaves your phone.'**
  String get permissionBody;

  /// How to grant the accessibility permission
  ///
  /// In en, this message translates to:
  /// **'In the settings that open, find Companion under installed apps and turn it on.'**
  String get permissionSteps;

  /// Button that opens the system accessibility settings
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get permissionOpenSettings;

  /// Status when the accessibility permission is granted
  ///
  /// In en, this message translates to:
  /// **'Permission is on'**
  String get permissionGranted;

  /// Status when the accessibility permission is not granted
  ///
  /// In en, this message translates to:
  /// **'Permission is off, so your companion cannot step in yet.'**
  String get permissionMissing;

  /// Title of the screen shown when the user opens a paused app
  ///
  /// In en, this message translates to:
  /// **'Before you open {app}…'**
  String interceptTitle(String app);

  /// Introduces suggestions from the user's list
  ///
  /// In en, this message translates to:
  /// **'How about one of these instead?'**
  String get interceptSuggest;

  /// Shown when there is nothing open on the list to suggest
  ///
  /// In en, this message translates to:
  /// **'Take a breath. Do you really want to scroll right now?'**
  String get interceptNoSuggestions;

  /// Button to not open the paused app
  ///
  /// In en, this message translates to:
  /// **'I\'ll skip it'**
  String get interceptLeave;

  /// Button to open the paused app anyway for a limited time
  ///
  /// In en, this message translates to:
  /// **'Open {app} for {minutes} min'**
  String interceptContinue(String app, int minutes);

  /// Countdown shown before the open-anyway button is available
  ///
  /// In en, this message translates to:
  /// **'Wait {seconds}s'**
  String interceptWait(int seconds);

  /// Heading above the last four weeks of plants
  ///
  /// In en, this message translates to:
  /// **'Your garden'**
  String get gardenTitle;

  /// How many of the shown days grew a flower
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No flowers yet} =1{1 day in flower} other{{count} days in flower}}'**
  String gardenBloomDays(int count);

  /// Explains how the daily plant grows
  ///
  /// In en, this message translates to:
  /// **'Each thing you finish, and each time you skip the scroll, grows today\'s plant one step. Four steps and it flowers.'**
  String get gardenRule;

  /// Shown on the pause screen as a reason not to open the app
  ///
  /// In en, this message translates to:
  /// **'Walk away now and today\'s plant grows a step.'**
  String get interceptPlantHint;

  /// Name of a flower in the collection
  ///
  /// In en, this message translates to:
  /// **'Daisy'**
  String get flowerDaisy;

  /// No description provided for @flowerCosmos.
  ///
  /// In en, this message translates to:
  /// **'Cosmos'**
  String get flowerCosmos;

  /// No description provided for @flowerTulip.
  ///
  /// In en, this message translates to:
  /// **'Tulip'**
  String get flowerTulip;

  /// No description provided for @flowerForgetMeNot.
  ///
  /// In en, this message translates to:
  /// **'Forget-me-not'**
  String get flowerForgetMeNot;

  /// No description provided for @flowerSunflower.
  ///
  /// In en, this message translates to:
  /// **'Sunflower'**
  String get flowerSunflower;

  /// No description provided for @flowerMoonflower.
  ///
  /// In en, this message translates to:
  /// **'Moonflower'**
  String get flowerMoonflower;

  /// Today's plant before it flowers: which flower it will be is unknown
  ///
  /// In en, this message translates to:
  /// **'Mystery seed'**
  String get seedMystery;

  /// How far today's plant is from flowering
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 more step and it flowers} other{{count} more steps and it flowers}}'**
  String seedStepsLeft(int count);

  /// Shown under the flower's name once today's plant has flowered
  ///
  /// In en, this message translates to:
  /// **'In flower today'**
  String get seedBloomed;

  /// Shown when today's flower is one the user had never grown
  ///
  /// In en, this message translates to:
  /// **'New in your collection'**
  String get seedNew;

  /// Label of the streak number on the summary screen
  ///
  /// In en, this message translates to:
  /// **'Days in a row with a growing plant'**
  String get summaryStreakLabel;

  /// Heading above the flowers the user has grown
  ///
  /// In en, this message translates to:
  /// **'Collection'**
  String get collectionTitle;

  /// How many kinds of flower have been found
  ///
  /// In en, this message translates to:
  /// **'{found} of {total}'**
  String collectionCount(int found, int total);

  /// Explains the flower collection
  ///
  /// In en, this message translates to:
  /// **'Each day hides a seed. Let it flower to see what it is.'**
  String get collectionHint;

  /// Greeting at the top of the home screen, 5 to 11
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get greetingMorning;

  /// Greeting at the top of the home screen, 11 to 17
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get greetingDay;

  /// Greeting at the top of the home screen, evening and night
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get greetingEvening;

  /// Heading above the habits that come back every day
  ///
  /// In en, this message translates to:
  /// **'Daily habits'**
  String get sectionHabits;

  /// Heading above the one-off tasks
  ///
  /// In en, this message translates to:
  /// **'To-dos'**
  String get sectionTodos;

  /// Placeholder of the bar at the bottom that opens the add sheet
  ///
  /// In en, this message translates to:
  /// **'Add a task or habit…'**
  String get composerHint;

  /// Opens the sheet that edits a task or habit
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get editItem;

  /// Confirms the edits to a task or habit
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveItem;

  /// Heading above the icon picker
  ///
  /// In en, this message translates to:
  /// **'Icon'**
  String get iconLabel;

  /// Heading above ready-made habits the user can pick
  ///
  /// In en, this message translates to:
  /// **'Quick ideas'**
  String get ideasLabel;

  /// A ready-made habit
  ///
  /// In en, this message translates to:
  /// **'Drink water'**
  String get presetWater;

  /// No description provided for @presetRead.
  ///
  /// In en, this message translates to:
  /// **'Read 10 minutes'**
  String get presetRead;

  /// No description provided for @presetWalk.
  ///
  /// In en, this message translates to:
  /// **'Go for a walk'**
  String get presetWalk;

  /// No description provided for @presetCalm.
  ///
  /// In en, this message translates to:
  /// **'Breathe for 5 minutes'**
  String get presetCalm;

  /// No description provided for @presetSleep.
  ///
  /// In en, this message translates to:
  /// **'In bed by 11'**
  String get presetSleep;

  /// No description provided for @presetPhone.
  ///
  /// In en, this message translates to:
  /// **'30 minutes without my phone'**
  String get presetPhone;

  /// Short hint under the list about ticking and reordering
  ///
  /// In en, this message translates to:
  /// **'Tap to tick off. Hold and drag to reorder.'**
  String get listHint;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['de', 'en', 'es', 'fr', 'vi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'vi':
      return AppLocalizationsVi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
