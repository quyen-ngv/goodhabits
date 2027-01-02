import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_it.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_nl.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_sv.dart';
import 'app_localizations_vi.dart';
import 'app_localizations_zh.dart';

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
    Locale('it'),
    Locale('ja'),
    Locale('ko'),
    Locale('nl'),
    Locale('pt'),
    Locale('ru'),
    Locale('sv'),
    Locale('vi'),
    Locale('zh'),
  ];

  /// Working name of the app
  ///
  /// In en, this message translates to:
  /// **'Socius'**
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

  /// Disclosure explaining why the permissions is needed
  ///
  /// In en, this message translates to:
  /// **'To notice when you open those apps, Socius needs two permissions: usage access, to know which app was opened, and display over other apps, to show the pause screen. It never reads what is on your screen, and nothing leaves your phone.'**
  String get permissionBody;

  /// How to grant the permissions
  ///
  /// In en, this message translates to:
  /// **'Tap the button, find Socius and turn it on. Come back and tap once more for the second permission.'**
  String get permissionSteps;

  /// Button that opens the system settings
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get permissionOpenSettings;

  /// Status when the permissions is not granted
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

  /// Button that opens the system's own app picker (iOS)
  ///
  /// In en, this message translates to:
  /// **'Choose apps'**
  String get appsChoose;

  /// How many apps, app categories and websites are chosen in the system's picker (iOS)
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing chosen yet} =1{1 app or group chosen} other{{count} apps or groups chosen}}'**
  String appsChosenCount(int count);

  /// Explains the system picker and its privacy (iOS)
  ///
  /// In en, this message translates to:
  /// **'Your iPhone will ask for Screen Time access, then show its own list. Socius only learns how many you picked, never which ones.'**
  String get appsSystemPickerBody;

  /// Shown after the user declined Screen Time access (iOS)
  ///
  /// In en, this message translates to:
  /// **'Screen Time access is off, so your companion cannot step in yet. Tap Choose apps again to allow it.'**
  String get screenTimeDenied;

  /// Title of the pause screen when the name of the app is not known
  ///
  /// In en, this message translates to:
  /// **'Before you scroll…'**
  String get interceptTitleGeneric;

  /// Shown after choosing to open the paused app anyway, where the app cannot be opened for the user (iOS)
  ///
  /// In en, this message translates to:
  /// **'It\'s open for {minutes} min. Switch back to it when you\'re ready.'**
  String interceptPassGranted(int minutes);

  /// Main button on the system's pause screen: opens Companion (iOS)
  ///
  /// In en, this message translates to:
  /// **'See my list'**
  String get shieldSeeList;

  /// Second button on the system's pause screen (iOS)
  ///
  /// In en, this message translates to:
  /// **'Open anyway'**
  String get shieldOpenAnyway;

  /// Shown on the system's pause screen after the first tap on open anyway (iOS)
  ///
  /// In en, this message translates to:
  /// **'Take a breath. Tap again in {seconds}s to open it for {minutes} min.'**
  String shieldWaitHint(String seconds, String minutes);

  /// Title of the notification sent after the user skipped a paused app (iOS)
  ///
  /// In en, this message translates to:
  /// **'Your list is waiting'**
  String get shieldNudgeTitle;

  /// Text of the notification sent after the user skipped a paused app (iOS)
  ///
  /// In en, this message translates to:
  /// **'Nice one. Tap to pick something from today.'**
  String get shieldNudgeBody;

  /// Label of the action that opens the chat
  ///
  /// In en, this message translates to:
  /// **'Chat with {name}'**
  String chatOpen(String name);

  /// Button that leaves the chat and shows today again
  ///
  /// In en, this message translates to:
  /// **'Back to today'**
  String get chatBack;

  /// Send button of the message box
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get chatSend;

  /// Menu action that deletes the conversation
  ///
  /// In en, this message translates to:
  /// **'Clear chat'**
  String get chatClear;

  /// Heading of the empty chat
  ///
  /// In en, this message translates to:
  /// **'Hi, I\'m {name}'**
  String chatEmptyTitle(String name);

  /// Text under the heading of the empty chat
  ///
  /// In en, this message translates to:
  /// **'Tell me what to write down. Tap one to start:'**
  String get chatEmptyBody;

  /// Ready-made message: ask for a plan of the day
  ///
  /// In en, this message translates to:
  /// **'Plan my day'**
  String get chatStarterPlan;

  /// Ready-made message: the user feels like scrolling
  ///
  /// In en, this message translates to:
  /// **'I feel like scrolling'**
  String get chatStarterUrge;

  /// Ready-made message: ask how one is doing
  ///
  /// In en, this message translates to:
  /// **'How am I doing?'**
  String get chatStarterCheer;

  /// Screen reader label while the companion writes
  ///
  /// In en, this message translates to:
  /// **'{name} is thinking'**
  String chatThinking(String name);

  /// Chat message when the answer could not be fetched
  ///
  /// In en, this message translates to:
  /// **'I couldn\'t answer just now. Check the connection and try again.'**
  String get chatErrorNetwork;

  /// Chat message when the AI key was refused
  ///
  /// In en, this message translates to:
  /// **'The AI server said no. Check the server address in Settings.'**
  String get chatErrorKey;

  /// Companion's answer to free text when no AI is connected
  ///
  /// In en, this message translates to:
  /// **'I did not get that one. Type @ to see what I can write down, or put it on your list:'**
  String get chatOfflineReply;

  /// Button under a chat message that adds the text as a to-do
  ///
  /// In en, this message translates to:
  /// **'Add as a to-do'**
  String get chatOfferAdd;

  /// Card in the chat: the companion added this item
  ///
  /// In en, this message translates to:
  /// **'Added: {title}'**
  String chatActionAdded(String title);

  /// Card in the chat: the companion ticked this item
  ///
  /// In en, this message translates to:
  /// **'Done: {title}'**
  String chatActionDone(String title);

  /// Card in the chat: the companion saved this note
  ///
  /// In en, this message translates to:
  /// **'Note saved: {title}'**
  String chatActionNote(String title);

  /// On-device answer to 'Plan my day' with an empty list
  ///
  /// In en, this message translates to:
  /// **'Your list is empty. Tell me one small thing you\'d rather do than scroll and I\'ll add it.'**
  String get chatPlanEmpty;

  /// On-device answer to 'Plan my day': line above the open items
  ///
  /// In en, this message translates to:
  /// **'Here\'s what\'s still open today:'**
  String get chatPlanIntro;

  /// On-device answer to 'Plan my day': which item to start with
  ///
  /// In en, this message translates to:
  /// **'Start with “{title}”. Just the first two minutes.'**
  String chatPlanFirst(String title);

  /// On-device answer to 'I feel like scrolling'
  ///
  /// In en, this message translates to:
  /// **'That pull passes in a few minutes. Breathe out slowly, once.'**
  String get chatUrgeIntro;

  /// On-device answer to 'I feel like scrolling': an item to do instead
  ///
  /// In en, this message translates to:
  /// **'Then give “{title}” two minutes instead.'**
  String chatUrgeTask(String title);

  /// On-device answer to 'How am I doing?'
  ///
  /// In en, this message translates to:
  /// **'You\'re level {level}, {days, plural, =0{and today can start a new streak} =1{with a streak of 1 day} other{with a streak of {days} days}}.'**
  String chatCheerLevel(int level, int days);

  /// Short level badge
  ///
  /// In en, this message translates to:
  /// **'Lv {level}'**
  String levelShort(int level);

  /// Name of the first rank
  ///
  /// In en, this message translates to:
  /// **'Seed'**
  String get levelRankSeed;

  /// Name of the second rank
  ///
  /// In en, this message translates to:
  /// **'Sprout'**
  String get levelRankSprout;

  /// Name of the third rank
  ///
  /// In en, this message translates to:
  /// **'Bud'**
  String get levelRankBud;

  /// Name of the fourth rank
  ///
  /// In en, this message translates to:
  /// **'Gardener'**
  String get levelRankGardener;

  /// Name of the fifth rank
  ///
  /// In en, this message translates to:
  /// **'Forest keeper'**
  String get levelRankKeeper;

  /// Experience just earned
  ///
  /// In en, this message translates to:
  /// **'+{xp} XP'**
  String xpGain(int xp);

  /// Shown when a new level is reached
  ///
  /// In en, this message translates to:
  /// **'Level {level}!'**
  String levelUp(int level);

  /// Heading of the AI section in settings
  ///
  /// In en, this message translates to:
  /// **'AI companion'**
  String get settingsAiTitle;

  /// Explanation under the AI key field
  ///
  /// In en, this message translates to:
  /// **'Your data stays on this device. To answer, your messages and what the companion needs to know go to this server.'**
  String get settingsAiHelp;

  /// Label of the companion on Home; it opens the companion's room
  ///
  /// In en, this message translates to:
  /// **'{name}\'s home'**
  String petOpen(String name);

  /// Button that gives the companion a treat
  ///
  /// In en, this message translates to:
  /// **'Feed'**
  String get petFeed;

  /// How many treats are left
  ///
  /// In en, this message translates to:
  /// **'Treats: {count}'**
  String petTreats(int count);

  /// Heading above the characters to choose from
  ///
  /// In en, this message translates to:
  /// **'Character'**
  String get petSectionCharacter;

  /// Heading above the things the companion can wear
  ///
  /// In en, this message translates to:
  /// **'Outfit'**
  String get petSectionOutfit;

  /// Heading above the homes
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get petSectionHome;

  /// Choice that wears nothing or has no home
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get petNone;

  /// Character name
  ///
  /// In en, this message translates to:
  /// **'Pebble'**
  String get petKindPebble;

  /// Character name
  ///
  /// In en, this message translates to:
  /// **'Cat'**
  String get petKindCat;

  /// Character name
  ///
  /// In en, this message translates to:
  /// **'Bunny'**
  String get petKindBunny;

  /// Character name
  ///
  /// In en, this message translates to:
  /// **'Bear'**
  String get petKindBear;

  /// Character name
  ///
  /// In en, this message translates to:
  /// **'Chick'**
  String get petKindChick;

  /// Thing to wear
  ///
  /// In en, this message translates to:
  /// **'Scarf'**
  String get accScarf;

  /// Thing to wear
  ///
  /// In en, this message translates to:
  /// **'Bow tie'**
  String get accBowTie;

  /// Thing to wear
  ///
  /// In en, this message translates to:
  /// **'Glasses'**
  String get accGlasses;

  /// Thing to wear
  ///
  /// In en, this message translates to:
  /// **'Ribbon'**
  String get accRibbon;

  /// Thing to wear
  ///
  /// In en, this message translates to:
  /// **'Crown'**
  String get accCrown;

  /// Thing to wear
  ///
  /// In en, this message translates to:
  /// **'Party hat'**
  String get accPartyHat;

  /// A home
  ///
  /// In en, this message translates to:
  /// **'Tent'**
  String get homeTent;

  /// A home
  ///
  /// In en, this message translates to:
  /// **'Mushroom house'**
  String get homeMushroom;

  /// A home
  ///
  /// In en, this message translates to:
  /// **'Cabin'**
  String get homeCabin;

  /// Mission: items finished
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Finish one thing} other{Finish {count} things}}'**
  String missionItemsDone(int count);

  /// A reward of treats
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 treat} other{{count} treats}}'**
  String rewardTreats(int count);

  /// On the pause screen: how many times today the user came to a paused app, this one included
  ///
  /// In en, this message translates to:
  /// **'Attempt {count} today'**
  String interceptAttempt(int count);

  /// On the pause screen late at night
  ///
  /// In en, this message translates to:
  /// **'It is late. {name} is going to sleep, and so could you.'**
  String interceptLate(String name);

  /// Under the breathing ring on the pause screen
  ///
  /// In en, this message translates to:
  /// **'Breathe in'**
  String get breatheIn;

  /// Under the breathing ring on the pause screen
  ///
  /// In en, this message translates to:
  /// **'Breathe out'**
  String get breatheOut;

  /// Hint over the companion in its room at night
  ///
  /// In en, this message translates to:
  /// **'{name} is asleep. See you tomorrow.'**
  String petSleeping(String name);

  /// Hint in the search box above the list of installed apps
  ///
  /// In en, this message translates to:
  /// **'Search apps'**
  String get appsSearch;

  /// Heading above the apps that are easy to lose time in
  ///
  /// In en, this message translates to:
  /// **'Easy to lose time in'**
  String get appsSectionTempting;

  /// Heading above every other installed app
  ///
  /// In en, this message translates to:
  /// **'All other apps'**
  String get appsSectionAll;

  /// Above the icons of the apps the companion steps in front of
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Guarding 1 app} other{Guarding {count} apps}}'**
  String appsGuarding(int count);

  /// Shown when the search finds no app
  ///
  /// In en, this message translates to:
  /// **'No app by that name.'**
  String get appsNoMatch;

  /// Home-screen widget headline: items still open today
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 thing still open} other{{count} things still open}}'**
  String widgetOpen(int count);

  /// Home-screen widget headline when everything is done
  ///
  /// In en, this message translates to:
  /// **'All done for today'**
  String get widgetAllDone;

  /// Home-screen widget headline when nothing is planned
  ///
  /// In en, this message translates to:
  /// **'Nothing planned yet'**
  String get widgetEmpty;

  /// Home-screen widget line when nothing is planned
  ///
  /// In en, this message translates to:
  /// **'Tap to add one small thing.'**
  String get widgetAddHint;

  /// Home-screen widget line when everything is done
  ///
  /// In en, this message translates to:
  /// **'Time to rest. The phone can wait.'**
  String get widgetRest;

  /// Home-screen widget small line: times the user walked away from a paused app today
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Walked away once today} other{Walked away {count} times today}}'**
  String widgetWalked(int count);

  /// Title of the countdown shown while a paused app is open for a few minutes
  ///
  /// In en, this message translates to:
  /// **'{name} is keeping time'**
  String passTitle(String name);

  /// Text of that countdown
  ///
  /// In en, this message translates to:
  /// **'When the time is up, {name} comes back.'**
  String passBody(String name);

  /// Name of the notification category for that countdown
  ///
  /// In en, this message translates to:
  /// **'Countdown after opening anyway'**
  String get passChannel;

  /// Character name
  ///
  /// In en, this message translates to:
  /// **'Puppy'**
  String get petKindPuppy;

  /// Character name
  ///
  /// In en, this message translates to:
  /// **'Fox'**
  String get petKindFox;

  /// Character name
  ///
  /// In en, this message translates to:
  /// **'Penguin'**
  String get petKindPenguin;

  /// Character name
  ///
  /// In en, this message translates to:
  /// **'Axolotl'**
  String get petKindAxolotl;

  /// Character name
  ///
  /// In en, this message translates to:
  /// **'Cloud'**
  String get petKindCloud;

  /// Character name
  ///
  /// In en, this message translates to:
  /// **'Ghost'**
  String get petKindGhost;

  /// Character name
  ///
  /// In en, this message translates to:
  /// **'Droplet'**
  String get petKindDrop;

  /// Title: choose the egg the companion hatches from
  ///
  /// In en, this message translates to:
  /// **'Choose an egg'**
  String get obEggTitle;

  /// Under the egg title
  ///
  /// In en, this message translates to:
  /// **'Each one hatches into a different friend. You can switch any time.'**
  String get obEggBody;

  /// Button: go on to hatch the chosen egg
  ///
  /// In en, this message translates to:
  /// **'Hatch it'**
  String get obEggCta;

  /// Hint under the egg waiting to hatch
  ///
  /// In en, this message translates to:
  /// **'Tap the egg'**
  String get obHatchTap;

  /// Shown when the egg has hatched; kind is the name of the character, like Cat
  ///
  /// In en, this message translates to:
  /// **'{kind} has hatched!'**
  String obHatched(String kind);

  /// Question: what the user wants more time for
  ///
  /// In en, this message translates to:
  /// **'What would you like more time for?'**
  String get obFocusAsk;

  /// Under the question
  ///
  /// In en, this message translates to:
  /// **'Pick as many as you like.'**
  String get obFocusBody;

  /// Answer
  ///
  /// In en, this message translates to:
  /// **'Sleeping well'**
  String get obAreaSleep;

  /// Answer
  ///
  /// In en, this message translates to:
  /// **'Moving my body'**
  String get obAreaMove;

  /// Answer
  ///
  /// In en, this message translates to:
  /// **'Reading and learning'**
  String get obAreaLearn;

  /// Answer
  ///
  /// In en, this message translates to:
  /// **'Focused work'**
  String get obAreaFocus;

  /// Answer
  ///
  /// In en, this message translates to:
  /// **'People I love'**
  String get obAreaPeople;

  /// Answer
  ///
  /// In en, this message translates to:
  /// **'Rest and calm'**
  String get obAreaRest;

  /// Title of the suggested first habits
  ///
  /// In en, this message translates to:
  /// **'A small plan to start'**
  String get obPlanTitle;

  /// Under the plan title
  ///
  /// In en, this message translates to:
  /// **'Tiny on purpose. Untick what you don’t want; you can change it any time.'**
  String get obPlanBody;

  /// A starter habit
  ///
  /// In en, this message translates to:
  /// **'Drink a glass of water'**
  String get obHabitWater;

  /// A starter habit
  ///
  /// In en, this message translates to:
  /// **'Put the phone away before bed'**
  String get obHabitSleep;

  /// A starter habit
  ///
  /// In en, this message translates to:
  /// **'Walk for 10 minutes'**
  String get obHabitMove;

  /// A starter habit
  ///
  /// In en, this message translates to:
  /// **'Read 10 pages'**
  String get obHabitLearn;

  /// A starter habit
  ///
  /// In en, this message translates to:
  /// **'25 minutes of focused work'**
  String get obHabitFocus;

  /// A starter habit
  ///
  /// In en, this message translates to:
  /// **'Message someone I love'**
  String get obHabitPeople;

  /// A starter habit
  ///
  /// In en, this message translates to:
  /// **'Breathe slowly for a minute'**
  String get obHabitRest;

  /// Last screen of the walk-through
  ///
  /// In en, this message translates to:
  /// **'{name} is ready'**
  String obReadyTitle(String name);

  /// Last screen: the promise not to nag
  ///
  /// In en, this message translates to:
  /// **'{name} will never send notifications to pull you back in. It only shows up when you open the apps you chose.'**
  String obReadyBody(String name);

  /// Settings section: light or dark look
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsTheme;

  /// Theme choice: follow the device
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// Theme choice
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// Theme choice
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// Settings section about the companion
  ///
  /// In en, this message translates to:
  /// **'Companion'**
  String get settingsCompanion;

  /// Settings row that opens the companion's room
  ///
  /// In en, this message translates to:
  /// **'Character, outfits and home'**
  String get settingsChangeLook;

  /// No description provided for @settingsAiServer.
  ///
  /// In en, this message translates to:
  /// **'Server address'**
  String get settingsAiServer;

  /// No description provided for @memoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'What {name} remembers'**
  String memoriesTitle(String name);

  /// No description provided for @memoriesEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing yet. What you share in the chat will show up here, and you can remove any of it.'**
  String get memoriesEmpty;

  /// No description provided for @chatActionExpense.
  ///
  /// In en, this message translates to:
  /// **'Spending noted: {title}'**
  String chatActionExpense(String title);

  /// No description provided for @chatActionUpdated.
  ///
  /// In en, this message translates to:
  /// **'Changed: {title}'**
  String chatActionUpdated(String title);

  /// No description provided for @chatActionDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted: {title}'**
  String chatActionDeleted(String title);

  /// No description provided for @chatActionRemembered.
  ///
  /// In en, this message translates to:
  /// **'Remembered: {title}'**
  String chatActionRemembered(String title);

  /// No description provided for @chatActionForgot.
  ///
  /// In en, this message translates to:
  /// **'Forgotten: {title}'**
  String chatActionForgot(String title);

  /// No description provided for @spendingTitle.
  ///
  /// In en, this message translates to:
  /// **'Spending'**
  String get spendingTitle;

  /// No description provided for @spendingToday.
  ///
  /// In en, this message translates to:
  /// **'Spent today'**
  String get spendingToday;

  /// No description provided for @spendingHint.
  ///
  /// In en, this message translates to:
  /// **'coffee 4.50'**
  String get spendingHint;

  /// No description provided for @spendingAdd.
  ///
  /// In en, this message translates to:
  /// **'Note spending'**
  String get spendingAdd;

  /// No description provided for @spendingNeedAmount.
  ///
  /// In en, this message translates to:
  /// **'Write what it was and how much'**
  String get spendingNeedAmount;

  /// No description provided for @spendingEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing noted this month'**
  String get spendingEmptyTitle;

  /// No description provided for @spendingEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Type what you bought and how much, in one line.'**
  String get spendingEmptyBody;

  /// No description provided for @catFood.
  ///
  /// In en, this message translates to:
  /// **'Food & drink'**
  String get catFood;

  /// No description provided for @catTransport.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get catTransport;

  /// No description provided for @catShopping.
  ///
  /// In en, this message translates to:
  /// **'Shopping'**
  String get catShopping;

  /// No description provided for @catBills.
  ///
  /// In en, this message translates to:
  /// **'Bills'**
  String get catBills;

  /// No description provided for @catFun.
  ///
  /// In en, this message translates to:
  /// **'Fun'**
  String get catFun;

  /// No description provided for @catHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get catHealth;

  /// No description provided for @catOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get catOther;

  /// No description provided for @walletTitle.
  ///
  /// In en, this message translates to:
  /// **'Wallet'**
  String get walletTitle;

  /// No description provided for @walletEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing in your wallet yet'**
  String get walletEmptyTitle;

  /// No description provided for @walletEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Keep photos of your ID, tickets or letters here and find them by name.'**
  String get walletEmptyBody;

  /// No description provided for @walletCamera.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get walletCamera;

  /// No description provided for @walletGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose photo'**
  String get walletGallery;

  /// No description provided for @walletNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name this photo'**
  String get walletNameLabel;

  /// No description provided for @walletNameHint.
  ///
  /// In en, this message translates to:
  /// **'ID card, front'**
  String get walletNameHint;

  /// No description provided for @walletSearch.
  ///
  /// In en, this message translates to:
  /// **'Search by name'**
  String get walletSearch;

  /// No description provided for @walletDeleteQuestion.
  ///
  /// In en, this message translates to:
  /// **'Delete this photo from the wallet? It cannot be brought back.'**
  String get walletDeleteQuestion;

  /// No description provided for @walletPrivate.
  ///
  /// In en, this message translates to:
  /// **'Photos stay in this app on this phone. They are never sent to the AI.'**
  String get walletPrivate;

  /// No description provided for @sectionToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get sectionToday;

  /// No description provided for @tagTodo.
  ///
  /// In en, this message translates to:
  /// **'To-do'**
  String get tagTodo;

  /// No description provided for @voiceStart.
  ///
  /// In en, this message translates to:
  /// **'Speak'**
  String get voiceStart;

  /// No description provided for @voiceListening.
  ///
  /// In en, this message translates to:
  /// **'Listening…'**
  String get voiceListening;

  /// No description provided for @voiceTapToSpeak.
  ///
  /// In en, this message translates to:
  /// **'Tap the microphone to speak'**
  String get voiceTapToSpeak;

  /// No description provided for @voiceAutoSend.
  ///
  /// In en, this message translates to:
  /// **'Sent by itself when you stop speaking'**
  String get voiceAutoSend;

  /// No description provided for @voiceStop.
  ///
  /// In en, this message translates to:
  /// **'Stop listening'**
  String get voiceStop;

  /// No description provided for @voiceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Voice input isn\'t available. Check the microphone permission.'**
  String get voiceUnavailable;

  /// No description provided for @settingsCurrency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get settingsCurrency;

  /// No description provided for @settingsCalendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get settingsCalendar;

  /// No description provided for @settingsLunar.
  ///
  /// In en, this message translates to:
  /// **'Show the lunar date'**
  String get settingsLunar;

  /// No description provided for @lunarDate.
  ///
  /// In en, this message translates to:
  /// **'{day}/{month} lunar'**
  String lunarDate(int day, String month);

  /// No description provided for @lunarLeapMonth.
  ///
  /// In en, this message translates to:
  /// **'{month} (leap)'**
  String lunarLeapMonth(int month);

  /// No description provided for @expensePhotoAdd.
  ///
  /// In en, this message translates to:
  /// **'Add photo'**
  String get expensePhotoAdd;

  /// No description provided for @expensePhotoRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get expensePhotoRemove;

  /// No description provided for @expenseScan.
  ///
  /// In en, this message translates to:
  /// **'Scan a bill'**
  String get expenseScan;

  /// No description provided for @expenseScanning.
  ///
  /// In en, this message translates to:
  /// **'Reading the bill…'**
  String get expenseScanning;

  /// No description provided for @expenseScanFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not read the total. Type it in instead.'**
  String get expenseScanFailed;

  /// No description provided for @expenseScanNoServer.
  ///
  /// In en, this message translates to:
  /// **'Scanning needs the AI companion. Connect it in Settings.'**
  String get expenseScanNoServer;

  /// No description provided for @expenseScanError.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the AI. The photo is still attached.'**
  String get expenseScanError;

  /// No description provided for @spendingDayEmpty.
  ///
  /// In en, this message translates to:
  /// **'nothing spent'**
  String get spendingDayEmpty;

  /// No description provided for @composerShortcuts.
  ///
  /// In en, this message translates to:
  /// **'Shortcuts'**
  String get composerShortcuts;

  /// No description provided for @chatNewDay.
  ///
  /// In en, this message translates to:
  /// **'Today · a new chat starts every day'**
  String get chatNewDay;

  /// No description provided for @voiceNoSpeech.
  ///
  /// In en, this message translates to:
  /// **'Heard nothing. Try again.'**
  String get voiceNoSpeech;

  /// No description provided for @voiceNoPermission.
  ///
  /// In en, this message translates to:
  /// **'The microphone is not allowed. Turn it on in the phone’s settings.'**
  String get voiceNoPermission;

  /// No description provided for @voiceLanguage.
  ///
  /// In en, this message translates to:
  /// **'This phone has no speech recognition for this language yet.'**
  String get voiceLanguage;

  /// No description provided for @voiceNetwork.
  ///
  /// In en, this message translates to:
  /// **'Speech recognition needs the network.'**
  String get voiceNetwork;

  /// No description provided for @walletCardLocal.
  ///
  /// In en, this message translates to:
  /// **'Only on this phone'**
  String get walletCardLocal;

  /// No description provided for @settingsScene.
  ///
  /// In en, this message translates to:
  /// **'Scenery'**
  String get settingsScene;

  /// No description provided for @sceneAuto.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get sceneAuto;

  /// No description provided for @sceneHills.
  ///
  /// In en, this message translates to:
  /// **'Green hills'**
  String get sceneHills;

  /// No description provided for @sceneRice.
  ///
  /// In en, this message translates to:
  /// **'Rice fields'**
  String get sceneRice;

  /// No description provided for @sceneBeach.
  ///
  /// In en, this message translates to:
  /// **'Beach'**
  String get sceneBeach;

  /// No description provided for @sceneMountains.
  ///
  /// In en, this message translates to:
  /// **'Mountains'**
  String get sceneMountains;

  /// No description provided for @sceneCity.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get sceneCity;

  /// No description provided for @walletCardKeeper.
  ///
  /// In en, this message translates to:
  /// **'Kept by {name}'**
  String walletCardKeeper(String name);

  /// No description provided for @walletCardCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No photos yet} =1{1 photo} other{{count} photos}}'**
  String walletCardCount(int count);

  /// No description provided for @summaryMinutesLabel.
  ///
  /// In en, this message translates to:
  /// **'minutes opened'**
  String get summaryMinutesLabel;

  /// No description provided for @alarmChip.
  ///
  /// In en, this message translates to:
  /// **'Alarm'**
  String get alarmChip;

  /// No description provided for @alarmBody.
  ///
  /// In en, this message translates to:
  /// **'Rings until you do what you chose below.'**
  String get alarmBody;

  /// No description provided for @alarmChannelName.
  ///
  /// In en, this message translates to:
  /// **'Alarms'**
  String get alarmChannelName;

  /// No description provided for @alarmDone.
  ///
  /// In en, this message translates to:
  /// **'You are awake. Well done!'**
  String get alarmDone;

  /// No description provided for @alarmContinue.
  ///
  /// In en, this message translates to:
  /// **'Start the day'**
  String get alarmContinue;

  /// No description provided for @alarmWrong.
  ///
  /// In en, this message translates to:
  /// **'Not that one. Try again.'**
  String get alarmWrong;

  /// No description provided for @repeatEveryDay.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get repeatEveryDay;

  /// No description provided for @repeatRestDays.
  ///
  /// In en, this message translates to:
  /// **'Tap a date to rest on it'**
  String get repeatRestDays;

  /// No description provided for @focusTitle.
  ///
  /// In en, this message translates to:
  /// **'Focus'**
  String get focusTitle;

  /// No description provided for @focusStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get focusStart;

  /// No description provided for @focusStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get focusStop;

  /// No description provided for @focusStopQuestion.
  ///
  /// In en, this message translates to:
  /// **'Stop this session?'**
  String get focusStopQuestion;

  /// No description provided for @focusAgain.
  ///
  /// In en, this message translates to:
  /// **'One more'**
  String get focusAgain;

  /// No description provided for @focusLeftTitle.
  ///
  /// In en, this message translates to:
  /// **'The session ended early'**
  String get focusLeftTitle;

  /// No description provided for @focusPrinciple.
  ///
  /// In en, this message translates to:
  /// **'Leaving for another app for more than 15 seconds ends the session. Locking the phone is fine. The apps you pause stay shut until the time is up.'**
  String get focusPrinciple;

  /// No description provided for @interceptWaitClock.
  ///
  /// In en, this message translates to:
  /// **'Wait {time}'**
  String interceptWaitClock(String time);

  /// No description provided for @interceptMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String interceptMinutes(int minutes);

  /// No description provided for @alarmHint.
  ///
  /// In en, this message translates to:
  /// **'{count} right answers stop the ringing'**
  String alarmHint(int count);

  /// No description provided for @repeatRestCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 rest day} other{{count} rest days}}'**
  String repeatRestCount(int count);

  /// No description provided for @focusMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String focusMinutes(int minutes);

  /// No description provided for @focusDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'{minutes} minutes of focus, done'**
  String focusDoneTitle(int minutes);

  /// No description provided for @focusToday.
  ///
  /// In en, this message translates to:
  /// **'Today: {sessions, plural, =1{1 session} other{{sessions} sessions}} · {minutes} min'**
  String focusToday(int sessions, int minutes);

  /// No description provided for @awakeTitle.
  ///
  /// In en, this message translates to:
  /// **'Are you up?'**
  String get awakeTitle;

  /// No description provided for @awakeBody.
  ///
  /// In en, this message translates to:
  /// **'Tap to say yes. Otherwise the alarm rings once more in 2 minutes.'**
  String get awakeBody;

  /// No description provided for @awakeAction.
  ///
  /// In en, this message translates to:
  /// **'I am up'**
  String get awakeAction;

  /// No description provided for @alarmTest.
  ///
  /// In en, this message translates to:
  /// **'Try it'**
  String get alarmTest;

  /// No description provided for @alarmTestBanner.
  ///
  /// In en, this message translates to:
  /// **'Just trying it out · nothing rings'**
  String get alarmTestBanner;

  /// No description provided for @alarmEmergency.
  ///
  /// In en, this message translates to:
  /// **'Emergency: hold for 5 seconds'**
  String get alarmEmergency;

  /// No description provided for @alarmAskLater.
  ///
  /// In en, this message translates to:
  /// **'In 5 minutes I will ask whether you are really up.'**
  String get alarmAskLater;

  /// No description provided for @settingsLimits.
  ///
  /// In en, this message translates to:
  /// **'Limits and alarms'**
  String get settingsLimits;

  /// No description provided for @settingsOpenLimit.
  ///
  /// In en, this message translates to:
  /// **'Times a day paused apps may be opened'**
  String get settingsOpenLimit;

  /// No description provided for @settingsOpenLimitOff.
  ///
  /// In en, this message translates to:
  /// **'No limit'**
  String get settingsOpenLimitOff;

  /// No description provided for @settingsAskAwake.
  ///
  /// In en, this message translates to:
  /// **'Ask again after an alarm'**
  String get settingsAskAwake;

  /// No description provided for @settingsAskAwakeHint.
  ///
  /// In en, this message translates to:
  /// **'After 5 minutes: \"Are you up?\" With no answer the alarm rings once more.'**
  String get settingsAskAwakeHint;

  /// No description provided for @interceptTimeUp.
  ///
  /// In en, this message translates to:
  /// **'Your {minutes} minutes are up'**
  String interceptTimeUp(int minutes);

  /// No description provided for @interceptLimitReached.
  ///
  /// In en, this message translates to:
  /// **'Opened {count} times today, which is the limit you set. See you tomorrow.'**
  String interceptLimitReached(int count);

  /// No description provided for @interceptFocusing.
  ///
  /// In en, this message translates to:
  /// **'In a focus session'**
  String get interceptFocusing;

  /// No description provided for @interceptFocusTitle.
  ///
  /// In en, this message translates to:
  /// **'This app opens when your session is over'**
  String get interceptFocusTitle;

  /// No description provided for @interceptBackToFocus.
  ///
  /// In en, this message translates to:
  /// **'Back to focus'**
  String get interceptBackToFocus;

  /// No description provided for @calendarTitle.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get calendarTitle;

  /// No description provided for @calendarAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a day to remember'**
  String get calendarAdd;

  /// No description provided for @calendarUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Coming up'**
  String get calendarUpcoming;

  /// No description provided for @calendarNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet. Tap + to add a day to remember.'**
  String get calendarNothing;

  /// No description provided for @calendarNoJournal.
  ///
  /// In en, this message translates to:
  /// **'Nothing was written down on this day.'**
  String get calendarNoJournal;

  /// No description provided for @calendarSpent.
  ///
  /// In en, this message translates to:
  /// **'Spent {amount}'**
  String calendarSpent(String amount);

  /// No description provided for @calendarFocus.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min of focus'**
  String calendarFocus(int minutes);

  /// No description provided for @eventTitleHint.
  ///
  /// In en, this message translates to:
  /// **'What is it? Grandpa\'s memorial day, a birthday…'**
  String get eventTitleHint;

  /// No description provided for @eventSolar.
  ///
  /// In en, this message translates to:
  /// **'Solar'**
  String get eventSolar;

  /// No description provided for @eventLunar.
  ///
  /// In en, this message translates to:
  /// **'Lunar'**
  String get eventLunar;

  /// No description provided for @eventDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get eventDay;

  /// No description provided for @eventMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get eventMonth;

  /// No description provided for @eventYearly.
  ///
  /// In en, this message translates to:
  /// **'Every year'**
  String get eventYearly;

  /// No description provided for @eventRemind.
  ///
  /// In en, this message translates to:
  /// **'Remind me'**
  String get eventRemind;

  /// No description provided for @eventRemindOnDay.
  ///
  /// In en, this message translates to:
  /// **'On the day'**
  String get eventRemindOnDay;

  /// No description provided for @eventRemindDays.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{1 day before} other{{days} days before}}'**
  String eventRemindDays(int days);

  /// No description provided for @eventTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get eventTime;

  /// No description provided for @eventToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get eventToday;

  /// No description provided for @eventTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get eventTomorrow;

  /// No description provided for @eventInDays.
  ///
  /// In en, this message translates to:
  /// **'in {days} days'**
  String eventInDays(int days);

  /// No description provided for @chatActionEvent.
  ///
  /// In en, this message translates to:
  /// **'On the calendar: {label}'**
  String chatActionEvent(String label);

  /// No description provided for @interceptEmergency.
  ///
  /// In en, this message translates to:
  /// **'{left, plural, =1{Emergency · 1 left today} other{Emergency · {left} left today}}'**
  String interceptEmergency(int left);

  /// No description provided for @interceptEmergencyTitle.
  ///
  /// In en, this message translates to:
  /// **'Use an emergency pass?'**
  String get interceptEmergencyTitle;

  /// No description provided for @interceptEmergencyBody.
  ///
  /// In en, this message translates to:
  /// **'Emergency passes left today: {left}. Opens right away for {minutes} minutes.'**
  String interceptEmergencyBody(int minutes, int left);

  /// No description provided for @interceptEmergencyConfirm.
  ///
  /// In en, this message translates to:
  /// **'Open now'**
  String get interceptEmergencyConfirm;

  /// Short button label: open the paused app for so many minutes
  ///
  /// In en, this message translates to:
  /// **'Open {minutes} min'**
  String interceptOpenShort(int minutes);

  /// Lines asking the user not to use the emergency pass, separated by |; one is shown each time
  ///
  /// In en, this message translates to:
  /// **'Is it really urgent? Most things can wait five minutes.|Each shortcut makes the next one easier. Try not to make it a habit.|You set this pause for a reason. Please don\'t skip it unless you must.|Tomorrow\'s you would rather you waited.|This door is for real emergencies, not for boredom.|Try the wait instead: it is shorter than it feels.'**
  String get interceptEmergencyAdvice;

  /// No description provided for @settingsStrictness.
  ///
  /// In en, this message translates to:
  /// **'How strict'**
  String get settingsStrictness;

  /// No description provided for @settingsStrictnessHint.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No emergency pass: every opening waits.} =1{1 emergency pass a day opens a paused app at once.} other{{count} emergency passes a day open a paused app at once.}}'**
  String settingsStrictnessHint(int count);

  /// No description provided for @strictnessGentle.
  ///
  /// In en, this message translates to:
  /// **'Gentle'**
  String get strictnessGentle;

  /// No description provided for @strictnessBalanced.
  ///
  /// In en, this message translates to:
  /// **'Balanced'**
  String get strictnessBalanced;

  /// No description provided for @strictnessStrict.
  ///
  /// In en, this message translates to:
  /// **'Strict'**
  String get strictnessStrict;

  /// No description provided for @strictnessLocked.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get strictnessLocked;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// Asks before a to-do, event or expense is deleted
  ///
  /// In en, this message translates to:
  /// **'Delete “{title}”?'**
  String deleteQuestion(String title);

  /// No description provided for @eventDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted “{title}”'**
  String eventDeleted(String title);

  /// No description provided for @calendarAddToDay.
  ///
  /// In en, this message translates to:
  /// **'Add to this day'**
  String get calendarAddToDay;

  /// No description provided for @calendarHoldHint.
  ///
  /// In en, this message translates to:
  /// **'Hold a day to add something to it'**
  String get calendarHoldHint;

  /// No description provided for @eventTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get eventTitleLabel;

  /// No description provided for @eventYear.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get eventYear;

  /// No description provided for @eventAllDay.
  ///
  /// In en, this message translates to:
  /// **'All day'**
  String get eventAllDay;

  /// No description provided for @eventOtherTime.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get eventOtherTime;

  /// No description provided for @eventPassed.
  ///
  /// In en, this message translates to:
  /// **'That day has already passed'**
  String get eventPassed;

  /// No description provided for @eventPresetMemorial.
  ///
  /// In en, this message translates to:
  /// **'Memorial day'**
  String get eventPresetMemorial;

  /// No description provided for @eventPresetBirthday.
  ///
  /// In en, this message translates to:
  /// **'Birthday'**
  String get eventPresetBirthday;

  /// No description provided for @eventPresetAnniversary.
  ///
  /// In en, this message translates to:
  /// **'Anniversary'**
  String get eventPresetAnniversary;

  /// No description provided for @eventPresetAppointment.
  ///
  /// In en, this message translates to:
  /// **'Appointment'**
  String get eventPresetAppointment;

  /// No description provided for @walletScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Wallet'**
  String get walletScreenTitle;

  /// No description provided for @walletMoneyTab.
  ///
  /// In en, this message translates to:
  /// **'Money'**
  String get walletMoneyTab;

  /// No description provided for @walletPapersTab.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get walletPapersTab;

  /// Tooltip of the three-dot menu in the chat
  ///
  /// In en, this message translates to:
  /// **'Chat menu'**
  String get chatMenu;

  /// Menu action and title of the screen with the chats of earlier days
  ///
  /// In en, this message translates to:
  /// **'Earlier chats'**
  String get chatHistory;

  /// Shown when no earlier chat is kept
  ///
  /// In en, this message translates to:
  /// **'No earlier chats yet. Each day\'s chat is kept here from tomorrow on.'**
  String get chatHistoryEmpty;

  /// Menu action in the chat that opens Settings
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get chatSettings;

  /// Button that opens the crop and rotate screen for a wallet photo
  ///
  /// In en, this message translates to:
  /// **'Crop and rotate'**
  String get walletEditPhoto;

  /// Ways to say that the companion is thinking, separated by |, shown one after the other while it works on an answer
  ///
  /// In en, this message translates to:
  /// **'Thinking|Musing|Cooking|Pondering|Brewing|Stirring|Noodling|Digging|Simmering|Connecting dots'**
  String get chatThinkingWords;

  /// Shown on the papers tab of the wallet before it is unlocked
  ///
  /// In en, this message translates to:
  /// **'Documents are locked'**
  String get walletLocked;

  /// Button that asks for the fingerprint or screen lock
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get walletUnlock;

  /// Title of the system prompt that asks for the fingerprint or screen lock
  ///
  /// In en, this message translates to:
  /// **'Unlock your documents'**
  String get walletUnlockTitle;

  /// Button on the voice screen that stops answers being read aloud
  ///
  /// In en, this message translates to:
  /// **'Stop reading aloud'**
  String get voiceMute;

  /// Button on the voice screen that lets answers be read aloud
  ///
  /// In en, this message translates to:
  /// **'Read answers aloud'**
  String get voiceUnmute;

  /// Plans and free trial text
  ///
  /// In en, this message translates to:
  /// **'Your day'**
  String get tourDay;

  /// Plans and free trial text
  ///
  /// In en, this message translates to:
  /// **'To-dos and small habits in one list.'**
  String get tourDayBody;

  /// Plans and free trial text
  ///
  /// In en, this message translates to:
  /// **'Scroll less'**
  String get tourScroll;

  /// Plans and free trial text
  ///
  /// In en, this message translates to:
  /// **'A pause before the apps that eat your time.'**
  String get tourScrollBody;

  /// Plans and free trial text
  ///
  /// In en, this message translates to:
  /// **'Money and dates'**
  String get tourMoney;

  /// Plans and free trial text
  ///
  /// In en, this message translates to:
  /// **'Note what you spend. Never miss an important day.'**
  String get tourMoneyBody;

  /// Plans and free trial text
  ///
  /// In en, this message translates to:
  /// **'One line is enough'**
  String get tourChat;

  /// Plans and free trial text
  ///
  /// In en, this message translates to:
  /// **'Type or say “coffee 4.50” or “call mum 9am” and it is in place.'**
  String get tourChatBody;

  /// Title of the walk-through page about the free trial
  ///
  /// In en, this message translates to:
  /// **'{days} days, everything open'**
  String obTrialTitle(int days);

  /// Plans and free trial text
  ///
  /// In en, this message translates to:
  /// **'No card. Nothing is charged on its own.'**
  String get obTrialBody;

  /// Button that starts the free trial
  ///
  /// In en, this message translates to:
  /// **'Start my {days} free days'**
  String obTrialCta(int days);

  /// Quiet line under the trial steps; opens the plans
  ///
  /// In en, this message translates to:
  /// **'Then from {price} a month. See plans'**
  String obTrialThen(String price);

  /// Plans and free trial text
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get trialToday;

  /// Plans and free trial text
  ///
  /// In en, this message translates to:
  /// **'Everything is open.'**
  String get trialTodayBody;

  /// Label of a later day on the trial timeline
  ///
  /// In en, this message translates to:
  /// **'Day {day}'**
  String trialDay(int day);

  /// Plans and free trial text
  ///
  /// In en, this message translates to:
  /// **'A quiet note inside the app. No notification.'**
  String get trialNoteBody;

  /// Plans and free trial text
  ///
  /// In en, this message translates to:
  /// **'Choose a plan to keep going, or stop here.'**
  String get trialEndBody;

  /// Plans and free trial text
  ///
  /// In en, this message translates to:
  /// **'Your plan'**
  String get planTitle;

  /// Plans and free trial text
  ///
  /// In en, this message translates to:
  /// **'Socius Pro'**
  String get planPro;

  /// Plans and free trial text
  ///
  /// In en, this message translates to:
  /// **'Thank you. Everything is open.'**
  String get planProBody;

  /// How many free trial days are left
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Free days are over} =1{Last free day} other{{count} free days left}}'**
  String planTrialLeft(int count);

  /// Plans and free trial text
  ///
  /// In en, this message translates to:
  /// **'Everything stays open until then. Choose a plan whenever you like.'**
  String get planTrialBody;

  /// Plans and free trial text
  ///
  /// In en, this message translates to:
  /// **'Your free days are over'**
  String get planTrialOver;

  /// Text on the plans screen once the trial is over
  ///
  /// In en, this message translates to:
  /// **'Everything you saved is still here to read. Choose a plan to add more and to put {name} back in front of your apps.'**
  String planTrialOverBody(String name);

  /// Plans and free trial text
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get planYearly;

  /// Plans and free trial text
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get planMonthly;

  /// Price of the yearly plan
  ///
  /// In en, this message translates to:
  /// **'{price} a year'**
  String planPerYear(String price);

  /// Price for one month
  ///
  /// In en, this message translates to:
  /// **'{price} a month'**
  String planPerMonth(String price);

  /// Badge on the yearly plan
  ///
  /// In en, this message translates to:
  /// **'Save {percent}%'**
  String planSave(int percent);

  /// Plans and free trial text
  ///
  /// In en, this message translates to:
  /// **'Continue with yearly'**
  String get planContinueYearly;

  /// Plans and free trial text
  ///
  /// In en, this message translates to:
  /// **'Continue with monthly'**
  String get planContinueMonthly;

  /// Plans and free trial text
  ///
  /// In en, this message translates to:
  /// **'Renews until you cancel. Cancel any time in the store.'**
  String get planRenewNote;

  /// Plans and free trial text
  ///
  /// In en, this message translates to:
  /// **'Restore purchases'**
  String get planRestore;

  /// Plans and free trial text
  ///
  /// In en, this message translates to:
  /// **'No purchase was found on this account.'**
  String get planRestoreNone;

  /// Plans and free trial text
  ///
  /// In en, this message translates to:
  /// **'The store is not available right now.'**
  String get planStoreUnavailable;

  /// Plans and free trial text
  ///
  /// In en, this message translates to:
  /// **'The purchase did not go through. Nothing was charged.'**
  String get planFailed;

  /// Plans and free trial text
  ///
  /// In en, this message translates to:
  /// **'See plans'**
  String get planSeePlans;

  /// Quick note and settings text
  ///
  /// In en, this message translates to:
  /// **'Quick note'**
  String get quickNoticeTitle;

  /// Quick note and settings text
  ///
  /// In en, this message translates to:
  /// **'Type “coffee 45k” or “call mum tomorrow 9am”'**
  String get quickNoticeBody;

  /// Quick note and settings text
  ///
  /// In en, this message translates to:
  /// **'Write'**
  String get quickNoticeAction;

  /// Quick note and settings text
  ///
  /// In en, this message translates to:
  /// **'Spending or a to-do'**
  String get quickNoticeHint;

  /// Quick note and settings text
  ///
  /// In en, this message translates to:
  /// **'Quick note in notifications'**
  String get settingsQuickNotice;

  /// Quick note and settings text
  ///
  /// In en, this message translates to:
  /// **'A quiet pinned line to jot down spending or a to-do without opening the app.'**
  String get settingsQuickNoticeHint;

  /// Quick note and settings text
  ///
  /// In en, this message translates to:
  /// **'Noted.'**
  String get chatQuickNoted;

  /// Quick note and settings text
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get settingsGeneral;

  /// Quick note and settings text
  ///
  /// In en, this message translates to:
  /// **'Look'**
  String get settingsLook;

  /// Quick note and settings text
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get itemDay;

  /// Quick note and settings text
  ///
  /// In en, this message translates to:
  /// **'I can\'t get online right now. I kept this and will look at it once I\'m back.'**
  String get chatQuickKept;

  /// Levels, notices and penalty
  ///
  /// In en, this message translates to:
  /// **'Opens a day: {count}'**
  String levelOpens(int count);

  /// Levels, notices and penalty
  ///
  /// In en, this message translates to:
  /// **'Opens a day: no limit'**
  String get levelOpensNone;

  /// Levels, notices and penalty
  ///
  /// In en, this message translates to:
  /// **'First wait: {time}'**
  String levelFirstWait(String time);

  /// Levels, notices and penalty
  ///
  /// In en, this message translates to:
  /// **'Urgent skips a day: {count}'**
  String levelPasses(int count);

  /// Levels, notices and penalty
  ///
  /// In en, this message translates to:
  /// **'Every open makes the next wait longer.'**
  String get levelWaitGrows;

  /// Levels, notices and penalty
  ///
  /// In en, this message translates to:
  /// **'{app} is off the list. Putting it back within a day doubles your waits.'**
  String dodgeRemoveWarning(String app);

  /// Levels, notices and penalty
  ///
  /// In en, this message translates to:
  /// **'{app} is back after a break from the list. Waits are ×{factor} for 24 hours.'**
  String dodgeCaught(String app, int factor);

  /// Levels, notices and penalty
  ///
  /// In en, this message translates to:
  /// **'Waits are ×{factor} for now: a paused app was taken off the list and put back.'**
  String interceptPenalty(int factor);

  /// Levels, notices and penalty
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get noticesTitle;

  /// Levels, notices and penalty
  ///
  /// In en, this message translates to:
  /// **'Nothing new.'**
  String get noticesEmpty;

  /// Levels, notices and penalty
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get noticesClear;

  /// Levels, notices and penalty
  ///
  /// In en, this message translates to:
  /// **'Waits are ×{factor}'**
  String noticeDodgeTitle(int factor);

  /// Levels, notices and penalty
  ///
  /// In en, this message translates to:
  /// **'{app} was taken off the list and put back. Waits stay longer for 24 hours.'**
  String noticeDodgeBody(String app);

  /// Levels, notices and penalty
  ///
  /// In en, this message translates to:
  /// **'Saved from the notification'**
  String get noticeQuickImportedTitle;

  /// Levels, notices and penalty
  ///
  /// In en, this message translates to:
  /// **'Offline lines checked'**
  String get noticeQuickReviewedTitle;

  /// Levels, notices and penalty
  ///
  /// In en, this message translates to:
  /// **'Lines: {count}'**
  String noticeLines(int count);

  /// History of the paused apps list
  ///
  /// In en, this message translates to:
  /// **'History of the list'**
  String get appsHistory;

  /// History of the paused apps list
  ///
  /// In en, this message translates to:
  /// **'{app} added'**
  String appsHistoryAdded(String app);

  /// History of the paused apps list
  ///
  /// In en, this message translates to:
  /// **'{app} removed'**
  String appsHistoryRemoved(String app);

  /// History of the paused apps list
  ///
  /// In en, this message translates to:
  /// **'Paused items changed to {count}'**
  String appsHistoryCount(int count);

  /// Next to the time of an item that is not done although its time has passed
  ///
  /// In en, this message translates to:
  /// **'Late'**
  String get itemLate;

  /// Tooltip of the ring that ticks an item off
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get todayDone;

  /// Card of chosen apps while none is chosen
  ///
  /// In en, this message translates to:
  /// **'No apps chosen yet'**
  String get appsGuardingNone;

  /// Card of chosen apps while none is chosen
  ///
  /// In en, this message translates to:
  /// **'Switch on the apps you lose time in. They show up here; tap one to let it go.'**
  String get appsGuardingHint;

  /// Settings switch for sound effects
  ///
  /// In en, this message translates to:
  /// **'Sounds'**
  String get settingsSounds;

  /// Plans screen: what the app is for, cutting down on social media
  ///
  /// In en, this message translates to:
  /// **'Take your time back from social media'**
  String get planHeroTitle;

  /// Plans screen: what the app is for, cutting down on social media
  ///
  /// In en, this message translates to:
  /// **'A pause before every open, so you choose instead of drifting in'**
  String get planHeroPause;

  /// Plans screen: what the app is for, cutting down on social media
  ///
  /// In en, this message translates to:
  /// **'A daily limit on opens, and waits that grow each time'**
  String get planHeroLimit;

  /// Plans screen: what the app is for, cutting down on social media
  ///
  /// In en, this message translates to:
  /// **'Four levels of strictness, from gentle to locked'**
  String get planHeroLevels;

  /// Plans screen: what the app is for, cutting down on social media
  ///
  /// In en, this message translates to:
  /// **'times you walked away'**
  String get planStatWalks;

  /// Plans screen: what the app is for, cutting down on social media
  ///
  /// In en, this message translates to:
  /// **'days without scrolling'**
  String get planStatQuiet;

  /// Plans screen: what the app is for, cutting down on social media
  ///
  /// In en, this message translates to:
  /// **'Also inside: to-dos, habits, spending, calendar and notes.'**
  String get planAlso;

  /// Chat: the day's allowance of AI answers is used up
  ///
  /// In en, this message translates to:
  /// **'My AI answers are used up for now. Lines with @ still work.'**
  String get chatErrorLimit;

  /// Chat: button under the message that the day's AI answers are used up, for someone without a plan
  ///
  /// In en, this message translates to:
  /// **'See plans for more'**
  String get chatErrorLimitPlans;

  /// Chat: the AI was reached but gave no usable answer
  ///
  /// In en, this message translates to:
  /// **'I couldn\'t put an answer together. Try saying it another way.'**
  String get chatErrorEmpty;

  /// Expense sheet when editing: label of the field for what was bought
  ///
  /// In en, this message translates to:
  /// **'What it was'**
  String get expenseNote;

  /// Expense sheet when editing: label of the field for the amount of money
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get expenseAmount;

  /// No description provided for @planPending.
  ///
  /// In en, this message translates to:
  /// **'Your payment is waiting to be confirmed. Pro opens by itself once it goes through.'**
  String get planPending;

  /// No description provided for @planLoading.
  ///
  /// In en, this message translates to:
  /// **'Getting prices from the store…'**
  String get planLoading;

  /// No description provided for @planPricesFailed.
  ///
  /// In en, this message translates to:
  /// **'The prices could not be loaded. Check your connection and try again.'**
  String get planPricesFailed;

  /// No description provided for @planRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get planRetry;

  /// No description provided for @planTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms'**
  String get planTerms;

  /// No description provided for @planPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get planPrivacy;

  /// No description provided for @planManage.
  ///
  /// In en, this message translates to:
  /// **'Manage or cancel your plan'**
  String get planManage;

  /// No description provided for @planStartFree.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Start 1 free day} other{Start {n} free days}}'**
  String planStartFree(int n);

  /// No description provided for @planPopular.
  ///
  /// In en, this message translates to:
  /// **'Most popular'**
  String get planPopular;

  /// No description provided for @planNoteTrial.
  ///
  /// In en, this message translates to:
  /// **'Free for {n} days. First charge on {date}: {price}. Renews until you cancel. Cancel any time in the store.'**
  String planNoteTrial(int n, String date, String price);

  /// No description provided for @planNoteNow.
  ///
  /// In en, this message translates to:
  /// **'First charge today: {price}. Renews until you cancel. Cancel any time in the store.'**
  String planNoteNow(String price);

  /// No description provided for @planSoFar.
  ///
  /// In en, this message translates to:
  /// **'What you have done so far'**
  String get planSoFar;

  /// No description provided for @planStatDone.
  ///
  /// In en, this message translates to:
  /// **'things done'**
  String get planStatDone;

  /// No description provided for @planStatBlooms.
  ///
  /// In en, this message translates to:
  /// **'days in flower'**
  String get planStatBlooms;

  /// No description provided for @obOfferTitleApps.
  ///
  /// In en, this message translates to:
  /// **'{name} will help you scroll less on {apps} and get things done every day'**
  String obOfferTitleApps(String name, String apps);

  /// No description provided for @obOfferTitle.
  ///
  /// In en, this message translates to:
  /// **'{name} will help you scroll less and get things done every day'**
  String obOfferTitle(String name);

  /// No description provided for @obOfferTwo.
  ///
  /// In en, this message translates to:
  /// **'{first} and {second}'**
  String obOfferTwo(String first, String second);

  /// No description provided for @obOfferFree.
  ///
  /// In en, this message translates to:
  /// **'Today: free'**
  String get obOfferFree;

  /// No description provided for @obOfferCharge.
  ///
  /// In en, this message translates to:
  /// **'{date}: first charge'**
  String obOfferCharge(String date);

  /// No description provided for @obOfferNote.
  ///
  /// In en, this message translates to:
  /// **'Day {day}: a note in the app'**
  String obOfferNote(int day);

  /// No description provided for @obOfferChoose.
  ///
  /// In en, this message translates to:
  /// **'Day {day}: choose a plan or stop'**
  String obOfferChoose(int day);

  /// No description provided for @alarmMissionTitle.
  ///
  /// In en, this message translates to:
  /// **'How to turn it off'**
  String get alarmMissionTitle;

  /// No description provided for @alarmMissionBody.
  ///
  /// In en, this message translates to:
  /// **'Choose what you do before the alarm goes quiet. Pick the easy one if puzzles are not for you.'**
  String get alarmMissionBody;

  /// No description provided for @missionHold.
  ///
  /// In en, this message translates to:
  /// **'Press and hold'**
  String get missionHold;

  /// No description provided for @missionHoldBody.
  ///
  /// In en, this message translates to:
  /// **'Hold one big button for {seconds} seconds. Nothing to think about.'**
  String missionHoldBody(int seconds);

  /// No description provided for @missionShake.
  ///
  /// In en, this message translates to:
  /// **'Shake the phone'**
  String get missionShake;

  /// No description provided for @missionShakeBody.
  ///
  /// In en, this message translates to:
  /// **'Shake it {count} times.'**
  String missionShakeBody(int count);

  /// No description provided for @missionSteps.
  ///
  /// In en, this message translates to:
  /// **'Walk'**
  String get missionSteps;

  /// No description provided for @missionStepsBody.
  ///
  /// In en, this message translates to:
  /// **'Take {count} steps with the phone in your hand.'**
  String missionStepsBody(int count);

  /// No description provided for @missionMatch.
  ///
  /// In en, this message translates to:
  /// **'Match the picture'**
  String get missionMatch;

  /// No description provided for @missionMatchBody.
  ///
  /// In en, this message translates to:
  /// **'Tap the picture that is the same, {count} times. No numbers, no words.'**
  String missionMatchBody(int count);

  /// No description provided for @missionMath.
  ///
  /// In en, this message translates to:
  /// **'Sums'**
  String get missionMath;

  /// No description provided for @missionMathBody.
  ///
  /// In en, this message translates to:
  /// **'Work out {count} sums. Choose how hard.'**
  String missionMathBody(int count);

  /// No description provided for @missionMathEasy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get missionMathEasy;

  /// No description provided for @missionMathMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get missionMathMedium;

  /// No description provided for @missionMathHard.
  ///
  /// In en, this message translates to:
  /// **'Hard'**
  String get missionMathHard;

  /// No description provided for @missionScan.
  ///
  /// In en, this message translates to:
  /// **'Scan a code'**
  String get missionScan;

  /// No description provided for @missionScanBody.
  ///
  /// In en, this message translates to:
  /// **'Scan a barcode or QR code you chose, such as the one on your toothpaste. Works without internet.'**
  String get missionScanBody;

  /// No description provided for @missionScanChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose the code'**
  String get missionScanChoose;

  /// No description provided for @missionScanChange.
  ///
  /// In en, this message translates to:
  /// **'Change the code'**
  String get missionScanChange;

  /// No description provided for @missionScanSaved.
  ///
  /// In en, this message translates to:
  /// **'Code saved'**
  String get missionScanSaved;

  /// No description provided for @missionScanPrompt.
  ///
  /// In en, this message translates to:
  /// **'Point the camera at the barcode or QR code you want to use.'**
  String get missionScanPrompt;

  /// No description provided for @missionScanNoCamera.
  ///
  /// In en, this message translates to:
  /// **'The camera cannot be used. Allow it in the phone\'s settings, or choose another way.'**
  String get missionScanNoCamera;

  /// No description provided for @missionTry.
  ///
  /// In en, this message translates to:
  /// **'Try it now'**
  String get missionTry;

  /// No description provided for @alarmHoldButton.
  ///
  /// In en, this message translates to:
  /// **'Hold to stop'**
  String get alarmHoldButton;

  /// No description provided for @alarmHoldHint.
  ///
  /// In en, this message translates to:
  /// **'Keep your finger on the button until the ring is full'**
  String get alarmHoldHint;

  /// No description provided for @alarmShakeHint.
  ///
  /// In en, this message translates to:
  /// **'Shake your phone'**
  String get alarmShakeHint;

  /// No description provided for @alarmStepsHint.
  ///
  /// In en, this message translates to:
  /// **'Get up and walk'**
  String get alarmStepsHint;

  /// No description provided for @alarmMatchHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the picture that is the same'**
  String get alarmMatchHint;

  /// No description provided for @alarmScanHint.
  ///
  /// In en, this message translates to:
  /// **'Scan the code you chose'**
  String get alarmScanHint;

  /// No description provided for @alarmScanWrong.
  ///
  /// In en, this message translates to:
  /// **'That is a different code'**
  String get alarmScanWrong;

  /// No description provided for @alarmCantDo.
  ///
  /// In en, this message translates to:
  /// **'I can\'t do this right now'**
  String get alarmCantDo;

  /// No description provided for @alarmFallback.
  ///
  /// In en, this message translates to:
  /// **'Changed to matching pictures.'**
  String get alarmFallback;

  /// No description provided for @alarmEased.
  ///
  /// In en, this message translates to:
  /// **'Made it a little easier.'**
  String get alarmEased;

  /// No description provided for @alarmCount.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total}'**
  String alarmCount(int done, int total);

  /// No description provided for @alarmRepeatNote.
  ///
  /// In en, this message translates to:
  /// **'On this iPhone an alarm reminds you several times in a row instead of ringing without end.'**
  String get alarmRepeatNote;

  /// No description provided for @settingsAlarmMission.
  ///
  /// In en, this message translates to:
  /// **'Turning alarms off'**
  String get settingsAlarmMission;

  /// No description provided for @wakeTitle.
  ///
  /// In en, this message translates to:
  /// **'Getting up'**
  String get wakeTitle;

  /// No description provided for @wakeStreak.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No days up on time yet} =1{1 day up on time} other{{count} days up on time in a row}}'**
  String wakeStreak(int count);

  /// No description provided for @wakeEmpty.
  ///
  /// In en, this message translates to:
  /// **'Alarms you answer will be listed here.'**
  String get wakeEmpty;

  /// No description provided for @wakeUpIn.
  ///
  /// In en, this message translates to:
  /// **'Up in {time}'**
  String wakeUpIn(String time);

  /// No description provided for @wakeEmergency.
  ///
  /// In en, this message translates to:
  /// **'Stopped as an emergency'**
  String get wakeEmergency;

  /// No description provided for @obAlarmTitle.
  ///
  /// In en, this message translates to:
  /// **'How do you want to turn alarms off?'**
  String get obAlarmTitle;

  /// No description provided for @obAlarmBody.
  ///
  /// In en, this message translates to:
  /// **'An alarm keeps ringing until you do one small thing. Pick what suits you; you can change it any time.'**
  String get obAlarmBody;

  /// No description provided for @widgetSpendToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get widgetSpendToday;

  /// No description provided for @widgetSpendMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get widgetSpendMonth;

  /// No description provided for @widgetQuickExpense.
  ///
  /// In en, this message translates to:
  /// **'Spending'**
  String get widgetQuickExpense;

  /// No description provided for @widgetQuickTodo.
  ///
  /// In en, this message translates to:
  /// **'To-do'**
  String get widgetQuickTodo;

  /// No description provided for @widgetQuickVoice.
  ///
  /// In en, this message translates to:
  /// **'Speak'**
  String get widgetQuickVoice;

  /// No description provided for @journeyTitle.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s journeys'**
  String journeyTitle(String name);

  /// No description provided for @journeyHomeHint.
  ///
  /// In en, this message translates to:
  /// **'Finish today\'s list, or make the plant flower, and {name} sets off on a trip.'**
  String journeyHomeHint(String name);

  /// No description provided for @journeyDoneToday.
  ///
  /// In en, this message translates to:
  /// **'{name} has been out today. Another trip tomorrow.'**
  String journeyDoneToday(String name);

  /// No description provided for @journeyAway.
  ///
  /// In en, this message translates to:
  /// **'{name} is out on a trip. Back at {time} with a story for you'**
  String journeyAway(String name, String time);

  /// No description provided for @journeyBack.
  ///
  /// In en, this message translates to:
  /// **'{name} is back with a story'**
  String journeyBack(String name);

  /// No description provided for @journeyHear.
  ///
  /// In en, this message translates to:
  /// **'Hear the story'**
  String get journeyHear;

  /// No description provided for @journeyFound.
  ///
  /// In en, this message translates to:
  /// **'{name} brought back: {thing}'**
  String journeyFound(String name, String thing);

  /// No description provided for @journeyJustListen.
  ///
  /// In en, this message translates to:
  /// **'Just listen'**
  String get journeyJustListen;

  /// No description provided for @journeyStageBaby.
  ///
  /// In en, this message translates to:
  /// **'Baby'**
  String get journeyStageBaby;

  /// No description provided for @journeyStageSmall.
  ///
  /// In en, this message translates to:
  /// **'Little one'**
  String get journeyStageSmall;

  /// No description provided for @journeyStageBig.
  ///
  /// In en, this message translates to:
  /// **'Big one'**
  String get journeyStageBig;

  /// No description provided for @journeyStageGrown.
  ///
  /// In en, this message translates to:
  /// **'Grown-up'**
  String get journeyStageGrown;

  /// No description provided for @journeyGrow.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 more trip until {name} grows} other{{count} more trips until {name} grows}}'**
  String journeyGrow(int count, String name);

  /// No description provided for @journeyGrownUp.
  ///
  /// In en, this message translates to:
  /// **'{name} is fully grown'**
  String journeyGrownUp(String name);

  /// No description provided for @journeyTrips.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No trips yet} =1{1 trip} other{{count} trips}}'**
  String journeyTrips(int count);

  /// No description provided for @traitCurious.
  ///
  /// In en, this message translates to:
  /// **'Curious'**
  String get traitCurious;

  /// No description provided for @traitCalm.
  ///
  /// In en, this message translates to:
  /// **'Calm'**
  String get traitCalm;

  /// No description provided for @traitPlayful.
  ///
  /// In en, this message translates to:
  /// **'Playful'**
  String get traitPlayful;

  /// No description provided for @traitCaring.
  ///
  /// In en, this message translates to:
  /// **'Caring'**
  String get traitCaring;

  /// No description provided for @traitBrave.
  ///
  /// In en, this message translates to:
  /// **'Brave'**
  String get traitBrave;

  /// No description provided for @journeyCharacter.
  ///
  /// In en, this message translates to:
  /// **'Character'**
  String get journeyCharacter;

  /// No description provided for @journeyCharacterEmpty.
  ///
  /// In en, this message translates to:
  /// **'Answer {name}\'s questions and its character takes shape.'**
  String journeyCharacterEmpty(String name);

  /// No description provided for @journeyBook.
  ///
  /// In en, this message translates to:
  /// **'Finds · {count} of {total}'**
  String journeyBook(int count, int total);

  /// No description provided for @journeyUnknown.
  ///
  /// In en, this message translates to:
  /// **'Not found yet'**
  String get journeyUnknown;

  /// No description provided for @journeyEnergy.
  ///
  /// In en, this message translates to:
  /// **'Meals for the road · {count} of {max}'**
  String journeyEnergy(int count, int max);

  /// No description provided for @journeyEnergyHint.
  ///
  /// In en, this message translates to:
  /// **'A well-fed {name} goes further and finds rarer things.'**
  String journeyEnergyHint(String name);

  /// No description provided for @tale0.
  ///
  /// In en, this message translates to:
  /// **'I followed a line of ants all the way to their hill. They carry things ten times their size and never complain.'**
  String get tale0;

  /// No description provided for @tale1.
  ///
  /// In en, this message translates to:
  /// **'I sat by the pond until a frog trusted me enough to sit too. Neither of us said a word. It was perfect.'**
  String get tale1;

  /// No description provided for @tale2.
  ///
  /// In en, this message translates to:
  /// **'The wind turned me around and I was lost for a while. Then I saw our hill and everything was fine again.'**
  String get tale2;

  /// No description provided for @tale3.
  ///
  /// In en, this message translates to:
  /// **'I met a snail going the same way. We raced. I won\'t say who won.'**
  String get tale3;

  /// No description provided for @tale4.
  ///
  /// In en, this message translates to:
  /// **'It rained, so I waited under a big leaf and listened. Rain sounds different on every leaf.'**
  String get tale4;

  /// No description provided for @tale5.
  ///
  /// In en, this message translates to:
  /// **'I climbed the highest rock I could find. From up there a whole day looks small and doable.'**
  String get tale5;

  /// No description provided for @tale6.
  ///
  /// In en, this message translates to:
  /// **'A bird taught me three notes of its song. I practised the whole way home.'**
  String get tale6;

  /// No description provided for @tale7.
  ///
  /// In en, this message translates to:
  /// **'I found a place where the grass is so soft I nearly fell asleep. I am keeping it to show you one day.'**
  String get tale7;

  /// No description provided for @tale8.
  ///
  /// In en, this message translates to:
  /// **'I helped a beetle back onto its feet. It walked off without a thank-you, which is fine.'**
  String get tale8;

  /// No description provided for @tale9.
  ///
  /// In en, this message translates to:
  /// **'I watched the clouds, and one looked exactly like you finishing your list.'**
  String get tale9;

  /// No description provided for @tale10.
  ///
  /// In en, this message translates to:
  /// **'I crossed the stream on stepping stones. The third one wobbled. I went anyway.'**
  String get tale10;

  /// No description provided for @tale11.
  ///
  /// In en, this message translates to:
  /// **'I walked until the light turned golden, and then all I wanted was to come home and tell you.'**
  String get tale11;

  /// No description provided for @find0.
  ///
  /// In en, this message translates to:
  /// **'A smooth river pebble'**
  String get find0;

  /// No description provided for @find1.
  ///
  /// In en, this message translates to:
  /// **'A feather'**
  String get find1;

  /// No description provided for @find2.
  ///
  /// In en, this message translates to:
  /// **'An acorn'**
  String get find2;

  /// No description provided for @find3.
  ///
  /// In en, this message translates to:
  /// **'A four-leaf clover'**
  String get find3;

  /// No description provided for @find4.
  ///
  /// In en, this message translates to:
  /// **'A seashell'**
  String get find4;

  /// No description provided for @find5.
  ///
  /// In en, this message translates to:
  /// **'A pine cone'**
  String get find5;

  /// No description provided for @find6.
  ///
  /// In en, this message translates to:
  /// **'A red button'**
  String get find6;

  /// No description provided for @find7.
  ///
  /// In en, this message translates to:
  /// **'A dried flower'**
  String get find7;

  /// No description provided for @find8.
  ///
  /// In en, this message translates to:
  /// **'A tiny lantern'**
  String get find8;

  /// No description provided for @find9.
  ///
  /// In en, this message translates to:
  /// **'A map with one corner missing'**
  String get find9;

  /// No description provided for @find10.
  ///
  /// In en, this message translates to:
  /// **'A star-shaped stone'**
  String get find10;

  /// No description provided for @find11.
  ///
  /// In en, this message translates to:
  /// **'A jar of morning mist'**
  String get find11;

  /// No description provided for @find12.
  ///
  /// In en, this message translates to:
  /// **'A silver bell'**
  String get find12;

  /// No description provided for @find13.
  ///
  /// In en, this message translates to:
  /// **'A leaf turned to stone'**
  String get find13;

  /// No description provided for @find14.
  ///
  /// In en, this message translates to:
  /// **'A compass that points home'**
  String get find14;

  /// No description provided for @find15.
  ///
  /// In en, this message translates to:
  /// **'A marble with a galaxy inside'**
  String get find15;

  /// No description provided for @ask0.
  ///
  /// In en, this message translates to:
  /// **'When you find a path you don\'t know, do you follow it or stop and look first?'**
  String get ask0;

  /// No description provided for @ask0a.
  ///
  /// In en, this message translates to:
  /// **'Follow it'**
  String get ask0a;

  /// No description provided for @ask0b.
  ///
  /// In en, this message translates to:
  /// **'Stop and look'**
  String get ask0b;

  /// No description provided for @ask1.
  ///
  /// In en, this message translates to:
  /// **'What makes a good day better: a silly game, or doing something kind for someone?'**
  String get ask1;

  /// No description provided for @ask1a.
  ///
  /// In en, this message translates to:
  /// **'A silly game'**
  String get ask1a;

  /// No description provided for @ask1b.
  ///
  /// In en, this message translates to:
  /// **'Something kind'**
  String get ask1b;

  /// No description provided for @ask2.
  ///
  /// In en, this message translates to:
  /// **'When something feels a little scary, do you go anyway or wait until it feels right?'**
  String get ask2;

  /// No description provided for @ask2a.
  ///
  /// In en, this message translates to:
  /// **'Go anyway'**
  String get ask2a;

  /// No description provided for @ask2b.
  ///
  /// In en, this message translates to:
  /// **'Wait a little'**
  String get ask2b;

  /// No description provided for @ask3.
  ///
  /// In en, this message translates to:
  /// **'With one free hour, would you learn something new or just play?'**
  String get ask3;

  /// No description provided for @ask3a.
  ///
  /// In en, this message translates to:
  /// **'Learn something'**
  String get ask3a;

  /// No description provided for @ask3b.
  ///
  /// In en, this message translates to:
  /// **'Just play'**
  String get ask3b;

  /// No description provided for @ask4.
  ///
  /// In en, this message translates to:
  /// **'A friend is having a bad day. Do you stay close, or go and fix what is wrong?'**
  String get ask4;

  /// No description provided for @ask4a.
  ///
  /// In en, this message translates to:
  /// **'Stay close'**
  String get ask4a;

  /// No description provided for @ask4b.
  ///
  /// In en, this message translates to:
  /// **'Go and fix it'**
  String get ask4b;

  /// No description provided for @ask5.
  ///
  /// In en, this message translates to:
  /// **'How do you like your evenings: quiet, or full of fun?'**
  String get ask5;

  /// No description provided for @ask5a.
  ///
  /// In en, this message translates to:
  /// **'Quiet'**
  String get ask5a;

  /// No description provided for @ask5b.
  ///
  /// In en, this message translates to:
  /// **'Full of fun'**
  String get ask5b;

  /// No description provided for @guardOffTitle.
  ///
  /// In en, this message translates to:
  /// **'Pausing apps has stopped'**
  String get guardOffTitle;

  /// No description provided for @guardOffBody.
  ///
  /// In en, this message translates to:
  /// **'The permission was switched off. Tap to switch it back on.'**
  String get guardOffBody;

  /// No description provided for @reminderNoPermission.
  ///
  /// In en, this message translates to:
  /// **'Saved, but notifications are switched off for this app, so the reminder cannot ring. Switch them on in the phone\'s settings.'**
  String get reminderNoPermission;

  /// Home-screen widget about social media use: a label under or beside a number, or a short unit after a number
  ///
  /// In en, this message translates to:
  /// **'Social media today'**
  String get widgetGuardTitle;

  /// Home-screen widget about social media use: a label under or beside a number, or a short unit after a number
  ///
  /// In en, this message translates to:
  /// **'saved'**
  String get widgetGuardSaved;

  /// Home-screen widget about social media use: a label under or beside a number, or a short unit after a number
  ///
  /// In en, this message translates to:
  /// **'waited'**
  String get widgetGuardWaited;

  /// Home-screen widget about social media use: a label under or beside a number, or a short unit after a number
  ///
  /// In en, this message translates to:
  /// **'walked away'**
  String get widgetGuardWalks;

  /// Home-screen widget about social media use: a label under or beside a number, or a short unit after a number
  ///
  /// In en, this message translates to:
  /// **'opened'**
  String get widgetGuardOpens;

  /// Home-screen widget about social media use: a label under or beside a number, or a short unit after a number
  ///
  /// In en, this message translates to:
  /// **'m'**
  String get widgetUnitMin;

  /// Home-screen widget about social media use: a label under or beside a number, or a short unit after a number
  ///
  /// In en, this message translates to:
  /// **'h'**
  String get widgetUnitHour;

  /// Overview of social media use on the Your day screen
  ///
  /// In en, this message translates to:
  /// **'{time} less than yesterday by this hour'**
  String progressLess(String time);

  /// Overview of social media use on the Your day screen
  ///
  /// In en, this message translates to:
  /// **'{time} more than yesterday by this hour'**
  String progressMore(String time);

  /// Overview of social media use on the Your day screen
  ///
  /// In en, this message translates to:
  /// **'Same as yesterday by this hour'**
  String get progressSame;

  /// The celebration shown when something is earned for the companion
  ///
  /// In en, this message translates to:
  /// **'New outfit'**
  String get rewardNewOutfit;

  /// The celebration shown when something is earned for the companion
  ///
  /// In en, this message translates to:
  /// **'New home'**
  String get rewardNewHome;

  /// The celebration shown when something is earned for the companion
  ///
  /// In en, this message translates to:
  /// **'Treats earned'**
  String get rewardTreatsEarned;

  /// The celebration shown when something is earned for the companion
  ///
  /// In en, this message translates to:
  /// **'{name} grew'**
  String rewardGrew(String name);

  /// The celebration shown when something is earned for the companion
  ///
  /// In en, this message translates to:
  /// **'{name} can wear it right now. Change it any time in its room.'**
  String rewardOutfitUse(String name);

  /// The celebration shown when something is earned for the companion
  ///
  /// In en, this message translates to:
  /// **'It now stands in {name}\'s garden, on the home screen too.'**
  String rewardHomeUse(String name);

  /// The celebration shown when something is earned for the companion
  ///
  /// In en, this message translates to:
  /// **'Treats are {name}’s food. Well fed, it sets off on trips and grows.'**
  String rewardTreatsUse(String name);

  /// The celebration shown when something is earned for the companion
  ///
  /// In en, this message translates to:
  /// **'Every trip makes {name} a little bigger.'**
  String rewardGrewUse(String name);

  /// The celebration shown when something is earned for the companion
  ///
  /// In en, this message translates to:
  /// **'Wear it now'**
  String get rewardWear;

  /// The celebration shown when something is earned for the companion
  ///
  /// In en, this message translates to:
  /// **'Move in'**
  String get rewardMoveIn;

  /// The celebration shown when something is earned for the companion
  ///
  /// In en, this message translates to:
  /// **'Feed {name}'**
  String rewardFeed(String name);

  /// The celebration shown when something is earned for the companion
  ///
  /// In en, this message translates to:
  /// **'Nice!'**
  String get rewardNice;

  /// No description provided for @settingsLiveDay.
  ///
  /// In en, this message translates to:
  /// **'Today in the Dynamic Island'**
  String get settingsLiveDay;

  /// No description provided for @settingsLiveDayHint.
  ///
  /// In en, this message translates to:
  /// **'Keeps what is left today on the Lock Screen and in the Dynamic Island, with buttons to note an expense or add a to-do.'**
  String get settingsLiveDayHint;

  /// No description provided for @liveFocusBody.
  ///
  /// In en, this message translates to:
  /// **'Phone down. {name} is keeping watch.'**
  String liveFocusBody(String name);

  /// No description provided for @liveFocusDone.
  ///
  /// In en, this message translates to:
  /// **'Session finished'**
  String get liveFocusDone;

  /// No description provided for @shieldLimitReached.
  ///
  /// In en, this message translates to:
  /// **'You have used today\'s {count} openings. It opens again tomorrow.'**
  String shieldLimitReached(String count);

  /// No description provided for @liveTick.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get liveTick;

  /// No description provided for @journeyWidgetAway.
  ///
  /// In en, this message translates to:
  /// **'{name} is out on a trip'**
  String journeyWidgetAway(String name);

  /// No description provided for @alarmKitTitle.
  ///
  /// In en, this message translates to:
  /// **'Time to get up'**
  String get alarmKitTitle;

  /// No description provided for @alarmKitOpen.
  ///
  /// In en, this message translates to:
  /// **'Turn off in Socius'**
  String get alarmKitOpen;

  /// No description provided for @alarmKitUsage.
  ///
  /// In en, this message translates to:
  /// **'Socius rings your alarms even when the phone is silent or in a Focus.'**
  String get alarmKitUsage;

  /// No description provided for @settingsDataTitle.
  ///
  /// In en, this message translates to:
  /// **'Your data'**
  String get settingsDataTitle;

  /// No description provided for @settingsExport.
  ///
  /// In en, this message translates to:
  /// **'Export my data'**
  String get settingsExport;

  /// No description provided for @settingsExportHint.
  ///
  /// In en, this message translates to:
  /// **'A file with your list, notes, spending and calendar, to keep or move elsewhere.'**
  String get settingsExportHint;

  /// No description provided for @settingsDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete all my data'**
  String get settingsDelete;

  /// No description provided for @settingsDeleteHint.
  ///
  /// In en, this message translates to:
  /// **'Removes everything this app keeps on this phone.'**
  String get settingsDeleteHint;

  /// No description provided for @settingsDeleteQuestion.
  ///
  /// In en, this message translates to:
  /// **'Delete everything?'**
  String get settingsDeleteQuestion;

  /// No description provided for @settingsDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'Your list, notes, spending, calendar, garden and companion are removed from this phone. This cannot be undone. A paid plan is not cancelled by this.'**
  String get settingsDeleteBody;

  /// No description provided for @settingsDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete everything'**
  String get settingsDeleteConfirm;

  /// No description provided for @settingsDeleteDone.
  ///
  /// In en, this message translates to:
  /// **'Everything is deleted. Close the app and open it again to start fresh.'**
  String get settingsDeleteDone;

  /// No description provided for @settingsSupport.
  ///
  /// In en, this message translates to:
  /// **'Contact support'**
  String get settingsSupport;

  /// No description provided for @settingsVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String settingsVersion(String version);

  /// No description provided for @expenseDeleted.
  ///
  /// In en, this message translates to:
  /// **'Expense deleted'**
  String get expenseDeleted;

  /// No description provided for @homeAllNotes.
  ///
  /// In en, this message translates to:
  /// **'All notes'**
  String get homeAllNotes;

  /// No description provided for @notesSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search notes'**
  String get notesSearchHint;

  /// No description provided for @notesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No notes yet.'**
  String get notesEmpty;

  /// No description provided for @notesNoMatch.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches.'**
  String get notesNoMatch;

  /// No description provided for @noteDeleted.
  ///
  /// In en, this message translates to:
  /// **'Note deleted'**
  String get noteDeleted;

  /// Names read by screen readers for the pictures a task can carry. 28 names separated by |, in exactly this order; do not add or remove any.
  ///
  /// In en, this message translates to:
  /// **'Water|Book|Walk|Run|Calm|Sleep|Less phone|Food|Paw|Rabbit|Bird|Bee|Leaf|Sun|Heart|Star|Study|Writing|Work|Code|Music|Art|Bike|Gym|Cleaning|Shopping|Call|Medicine'**
  String get iconNames;

  /// Title of the weekly hours in which paused apps stay shut
  ///
  /// In en, this message translates to:
  /// **'Quiet hours'**
  String get blockWindows;

  /// Shown when quiet hours are switched on with no app chosen
  ///
  /// In en, this message translates to:
  /// **'Choose at least one app first. Right now there is nothing to keep shut.'**
  String get blockWindowsNeedApps;

  /// Name of the quiet hours for sleeping
  ///
  /// In en, this message translates to:
  /// **'Bedtime'**
  String get blockWindowSleep;

  /// Name of the quiet hours for working
  ///
  /// In en, this message translates to:
  /// **'Work hours'**
  String get blockWindowWork;

  /// Name of the quiet hours for studying
  ///
  /// In en, this message translates to:
  /// **'Study time'**
  String get blockWindowStudy;

  /// Title of the pause screen during bedtime
  ///
  /// In en, this message translates to:
  /// **'{name} is asleep'**
  String blockWindowSleepNow(String name);

  /// Title of the pause screen during work hours
  ///
  /// In en, this message translates to:
  /// **'{name} is working'**
  String blockWindowWorkNow(String name);

  /// Title of the pause screen during study time
  ///
  /// In en, this message translates to:
  /// **'{name} is studying'**
  String blockWindowStudyNow(String name);

  /// When the quiet hours end
  ///
  /// In en, this message translates to:
  /// **'Your paused apps open again at {time}.'**
  String blockWindowUntil(String time);

  /// Button with the start time of quiet hours
  ///
  /// In en, this message translates to:
  /// **'From {time}'**
  String blockWindowFrom(String time);

  /// Button with the end time of quiet hours
  ///
  /// In en, this message translates to:
  /// **'To {time}'**
  String blockWindowTo(String time);

  /// Shown when the user is about to stop a focus session. Calm, no blame: nothing is lost.
  ///
  /// In en, this message translates to:
  /// **'These minutes are not counted. What {name} is making stays half done and waits for next time.'**
  String focusStopKeeps(String name);

  /// Shown when a focus session ended because the user went to another app. Calm, no blame.
  ///
  /// In en, this message translates to:
  /// **'You went to another app, so these minutes are not counted. {name} keeps the half-done thing for next time.'**
  String focusLeftKeeps(String name);

  /// Shown after a finished focus session and in its notification. The companion is clumsy at handicraft and proud of it. thing is one of craftNames.
  ///
  /// In en, this message translates to:
  /// **'{name} made this: {thing}. A bit crooked. Very proud.'**
  String craftDone(String name, String thing);

  /// Names the thing the companion has not finished yet. thing is one of craftNames.
  ///
  /// In en, this message translates to:
  /// **'Half done: {thing}'**
  String craftHalfDone(String thing);

  /// Title of the collection of things the companion made, and name of the button that opens it.
  ///
  /// In en, this message translates to:
  /// **'Made by {name}'**
  String craftShelfTitle(String name);

  /// One line under the title of the collection.
  ///
  /// In en, this message translates to:
  /// **'{name} finishes one thing in each focus session.'**
  String craftShelfHint(String name);

  /// An empty place in the collection of things the companion made.
  ///
  /// In en, this message translates to:
  /// **'Not made yet'**
  String get craftUnknown;

  /// Read by screen readers for a thing in the collection. thing is its name and its colour.
  ///
  /// In en, this message translates to:
  /// **'{thing}, {count, plural, =1{made once} other{made {count} times}}'**
  String craftTimes(String thing, int count);

  /// Small things the companion makes out of wool. Exactly 20 names separated by |, in exactly this order, written as in the middle of a sentence and without an article.
  ///
  /// In en, this message translates to:
  /// **'mug|teacup|mitten|jumper|bag|umbrella|blanket|tiny sofa|lamp|boat|bell|key ring|cake|toy car|rocket|watch|notebook|medal|birdhouse|robot'**
  String get craftNames;

  /// Colours of wool, shown after the name of a thing: 'mug, pink'. Exactly 4 separated by |, in exactly this order.
  ///
  /// In en, this message translates to:
  /// **'pink|yellow|green|blue'**
  String get craftColours;

  /// Row that opens the story of the last finished week
  ///
  /// In en, this message translates to:
  /// **'A look back at last week'**
  String get weekReportOpen;

  /// Title of the screen where the companion tells about the last finished week
  ///
  /// In en, this message translates to:
  /// **'Last week'**
  String get weekReportTitle;

  /// Screen reader label of the drawing of the companion
  ///
  /// In en, this message translates to:
  /// **'{name} in its little world'**
  String weekReportPicture(String name);

  /// The companion tells how often the user walked away from a paused app last week
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Once you were about to open a paused app, and didn\'t.} other{{count} times you were about to open a paused app, and didn\'t.}}'**
  String weekReportWalked(int count);

  /// Follows a number of last week: how much higher it was than the week before. Neutral, not praise
  ///
  /// In en, this message translates to:
  /// **'{count} more than the week before.'**
  String weekReportMore(int count);

  /// Follows a number of last week that equals the week before
  ///
  /// In en, this message translates to:
  /// **'The same as the week before.'**
  String get weekReportSame;

  /// Follows a number of last week that was higher the week before. States it once, without judging
  ///
  /// In en, this message translates to:
  /// **'The week before it was {count}.'**
  String weekReportLess(int count);

  /// Time is words such as 1 hour 20 minutes
  ///
  /// In en, this message translates to:
  /// **'{time} less in paused apps than the week before. That time is yours again.'**
  String weekReportRegained(String time);

  /// Said when the time did not go down. States it once, without judging
  ///
  /// In en, this message translates to:
  /// **'{time} in paused apps. The week before it was {before}.'**
  String weekReportTime(String time, String before);

  /// Part of a length of time
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hour} other{{count} hours}}'**
  String weekReportHours(int count);

  /// Part of a length of time, may follow the hours
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 minute} other{{count} minutes}}'**
  String weekReportMinutes(int count);

  /// How often paused apps were opened last week, without judging
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{You opened a paused app once.} other{You opened paused apps {count} times.}}'**
  String weekReportOpened(int count);

  /// Follows weekReportOpened: the minutes asked for, added up
  ///
  /// In en, this message translates to:
  /// **'{minutes, plural, =1{Up to 1 minute in all.} other{Up to {minutes} minutes in all.}}'**
  String weekReportOpenedMinutes(int minutes);

  /// On how many days of last week the plant flowered
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{The plant flowered on one day. I saw it open.} other{The plant flowered on {count} days. I counted.}}'**
  String weekReportBloomed(int count);

  /// Items finished last week
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{You finished one thing.} other{You finished {count} things.}}'**
  String weekReportDone(int count);

  /// Minutes of finished focus sessions last week
  ///
  /// In en, this message translates to:
  /// **'{minutes, plural, =1{1 minute of focus.} other{{minutes} minutes of focus.}}'**
  String weekReportFocused(int minutes);

  /// Small next step: leave a paused app during the waiting time
  ///
  /// In en, this message translates to:
  /// **'This week, try turning back once while you wait.'**
  String get weekReportStepTurnBack;

  /// Small next step; count is always 4
  ///
  /// In en, this message translates to:
  /// **'{count} small things in a day make the plant flower. Start with one.'**
  String weekReportStepPlant(int count);

  /// Small next step after a good week
  ///
  /// In en, this message translates to:
  /// **'Pick one thing that worked last week and do it again today.'**
  String get weekReportStepKeep;

  /// The companion tells what it did itself; it is a little clumsy and proud of it
  ///
  /// In en, this message translates to:
  /// **'I knitted a scarf. One end is longer than the other. I like it a lot.'**
  String get weekReportOwn;

  /// First line for a week without any data. Calm, no blame
  ///
  /// In en, this message translates to:
  /// **'I have nothing written down for last week.'**
  String get weekReportQuiet;

  /// Second line for a week without any data: what the companion did itself
  ///
  /// In en, this message translates to:
  /// **'I made a cup. The handle is crooked, but it holds water.'**
  String get weekReportQuietOwn;

  /// Last line for a week without any data
  ///
  /// In en, this message translates to:
  /// **'One small thing is enough for today.'**
  String get weekReportQuietStep;

  /// Button that shows the picture of the week before sharing it
  ///
  /// In en, this message translates to:
  /// **'Make a picture to share'**
  String get weekCardOpen;

  /// Button under the picture of the week
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get weekCardShare;

  /// Title on the picture to share; name is the companion's
  ///
  /// In en, this message translates to:
  /// **'A week with {name}'**
  String weekCardTitle(String name);

  /// On the picture to share, under a length of time such as 1h 20m. Very short
  ///
  /// In en, this message translates to:
  /// **'less in paused apps'**
  String get weekCardRegained;

  /// On the picture to share, under the number. Do not repeat the number. Very short
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{time walked away} other{times walked away}}'**
  String weekCardWalked(int count);

  /// On the picture to share, under the number. Do not repeat the number. Very short
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{day in flower} other{days in flower}}'**
  String weekCardBloomed(int count);

  /// On the picture to share, under the number. Do not repeat the number. Very short
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{thing done} other{things done}}'**
  String weekCardDone(int count);

  /// On the picture to share, under the number. Do not repeat the number. Very short
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{minute of focus} other{minutes of focus}}'**
  String weekCardFocus(int count);

  /// Title of the egg page in the first run, when the suggested companion is chosen
  ///
  /// In en, this message translates to:
  /// **'{name} could be a good match for you'**
  String obMatchTitle(String name);

  /// Why this companion fits someone who wants to sleep well
  ///
  /// In en, this message translates to:
  /// **'{name} sleeps very well, and would like to go to bed early with you.'**
  String obMatchSleep(String name);

  /// Why this companion fits someone who wants to move more
  ///
  /// In en, this message translates to:
  /// **'{name} is always up for a walk, just right for moving more.'**
  String obMatchMove(String name);

  /// Why this companion fits someone who wants to read and learn
  ///
  /// In en, this message translates to:
  /// **'{name} is curious about everything, just right for reading and learning.'**
  String obMatchLearn(String name);

  /// Why this companion fits someone who wants focused work
  ///
  /// In en, this message translates to:
  /// **'{name} knows how to sit quietly beside you while you work.'**
  String obMatchFocus(String name);

  /// Why this companion fits someone who wants time for loved ones
  ///
  /// In en, this message translates to:
  /// **'{name} likes to stay close to the ones it loves, just like you.'**
  String obMatchPeople(String name);

  /// Why this companion fits someone who wants rest
  ///
  /// In en, this message translates to:
  /// **'{name} takes its time and is never in a hurry, good company for resting.'**
  String obMatchRest(String name);

  /// Why this companion is suggested when the user did not say what matters
  ///
  /// In en, this message translates to:
  /// **'{name} is easy-going and gets along with everyone.'**
  String obMatchAnyone(String name);

  /// Heading above the grid of all eggs
  ///
  /// In en, this message translates to:
  /// **'Or choose another egg'**
  String get obEggOthers;

  /// Says what the companion is, right after it hatched
  ///
  /// In en, this message translates to:
  /// **'A small creature that lives in the landscape of this app. It knows your day well, but not everything outside.'**
  String get obWorldLine;

  /// The companion asks for its name; a suggested name is already in the field below
  ///
  /// In en, this message translates to:
  /// **'What would you like to call me?'**
  String get obNameWhat;

  /// Title of the page that asks for hours of phone use a day
  ///
  /// In en, this message translates to:
  /// **'About how many hours a day are you on your phone?'**
  String get obTimeAsk;

  /// Below the question about hours a day
  ///
  /// In en, this message translates to:
  /// **'A rough guess is fine.'**
  String get obTimeBody;

  /// What a screen reader says for one of the numbers to pick
  ///
  /// In en, this message translates to:
  /// **'{hours, plural, =1{1 hour} other{{hours} hours}}'**
  String obTimeHours(int hours);

  /// Hours a day turned into whole days of 24 hours a year; calm, never a warning. days is 15 or more
  ///
  /// In en, this message translates to:
  /// **'That adds up to about {days} full days a year, an estimate from your own number.'**
  String obTimeYear(int days);

  /// Outfit: a knitted hat
  ///
  /// In en, this message translates to:
  /// **'Beanie'**
  String get accBeanie;

  /// Outfit: a wreath of flowers on the head
  ///
  /// In en, this message translates to:
  /// **'Flower crown'**
  String get accFlowerCrown;

  /// Outfit
  ///
  /// In en, this message translates to:
  /// **'Headphones'**
  String get accHeadphones;

  /// Outfit: a kerchief round the neck
  ///
  /// In en, this message translates to:
  /// **'Bandana'**
  String get accBandana;

  /// Home
  ///
  /// In en, this message translates to:
  /// **'Treehouse'**
  String get homeTreehouse;

  /// Home
  ///
  /// In en, this message translates to:
  /// **'Igloo'**
  String get homeIgloo;

  /// Trip stories told in the first person by the companion, one each for: pebble, cat, bunny, bear, chick, puppy, fox, penguin, axolotl, cloud, ghost, water drop. Entries are separated by "|": keep their number and order, and use no other "|".
  ///
  /// In en, this message translates to:
  /// **'I sat still beside a rock for an hour. A sparrow landed on the wrong one of us.|I found a warm wall and had to lie down on it. It took most of the trip. Worth it.|I ran across the whole field with my ears flying. Then I ran back, because it was that good.|I shook hands with a beehive. They were polite about it. I keep my distance now.|I jumped off a step and flapped. It was a short flight, but it was a flight.|I carried a stick home the whole way. At the gate it did not fit through. We are still talking about it.|I followed some tracks very quietly for a long time. They were mine.|I slid down the hill on my belly. At the bottom I walked up again, very seriously.|I said hello to a fish, and it said something back. I think it was about the weather.|I floated over a picnic and gave them some shade. Somebody said thank you to the tree.|I tried to scare a pumpkin. It did not move at all. Very brave, that pumpkin.|I hung from a leaf to see the world upside down. It is the same, only the ducks look surprised.'**
  String get talesByKind;

  /// Trip stories told by the companion: two when small, two when big, two when fully grown. Entries are separated by "|": keep their number and order, and use no other "|".
  ///
  /// In en, this message translates to:
  /// **'I went past the mill today, all by myself. The path goes on after it. I had always wondered.|I can reach the lowest branch now. There was nothing on it. I checked twice.|An old boat lay in the reeds, so I climbed in and played captain. A duck came aboard, then four more. We agreed on a course, and nobody rowed. When the sun got low I said we had arrived, and everyone got off quite satisfied.|I met a mole who was digging to the sea. It is a long way, I told him. He said he only digs until lunch, every day. I helped for a while and we got as far as a turnip. He was pleased. He had not planned for a turnip.|I went back to the pond from my first trips. I remembered it as enormous. It is quite small, and the frog is a grandfather now. He did not know me at first. Then he moved over a little, as he used to, and I sat down.|A very small hedgehog asked me the way to the edge of the forest. I knew it, so we walked there together, at his speed. It took all afternoon. He explained many things to me. About half of them were true.'**
  String get talesByStage;

  /// Small things that happened to the companion at home, told once. Entries are separated by "|": keep their number and order, and use no other "|".
  ///
  /// In en, this message translates to:
  /// **'I knitted a scarf. One end is twice as wide as the other. I think it is magnificent.|I waved at someone in a field for a long while. It was a scarecrow. Let us keep that between us.|I made up a joke. Why did the snail carry a suitcase? It was moving house. No snail has laughed yet.|I made a cup out of clay. It is crooked and leaks on the left, so I drink from the right. It works perfectly.|I practised greeting the owl all day. When she came I said “enjoy your meal”. She was not eating.|I said good morning to a bush every day for a week, and watered it too. It was a hedgehog. He was very patient.'**
  String get situationTales;

  /// How it comes back later to each of the things in situationTales. Entries are separated by "|": keep their number and order, and use no other "|".
  ///
  /// In en, this message translates to:
  /// **'I wore my scarf on the way. The wide end is for wind.|I passed the scarecrow again. This time I only nodded.|I told my suitcase joke to another snail. He is still thinking about it.|I took my crooked cup along. It now leaks on the right as well. I drink fast.|I met the owl. I said good evening, quite correctly. Then I walked into a door.|The hedgehog said good morning first today. I had the watering can with me. Habit.'**
  String get situationRecalls;

  /// Button that opens a short anecdote of the companion
  ///
  /// In en, this message translates to:
  /// **'Something small happened at home'**
  String get situationOpen;

  /// Closes the anecdote
  ///
  /// In en, this message translates to:
  /// **'Thanks for telling me'**
  String get situationClose;

  /// What the companion can do as a baby, when small, big and fully grown. Entries are separated by "|": keep their number and order, and use no other "|".
  ///
  /// In en, this message translates to:
  /// **'Tells you about its trips|Now and then finds far-away things without a meal|Tells longer stories|May bring home two things'**
  String get journeyAbilities;

  /// The next ability, with the name of the stage that brings it
  ///
  /// In en, this message translates to:
  /// **'Next ({stage}): {ability}'**
  String journeyNextAbility(String stage, String ability);

  /// Things the companion likes or not, used in a list in the middle of a line: 6 foods, 6 places, 6 kinds of weather. Entries are separated by "|": keep their number and order, and use no other "|".
  ///
  /// In en, this message translates to:
  /// **'berries|warm bread|noodle soup|honey|pickles|carrots|quiet ponds|high hills|old libraries|busy markets|deep forests|the seaside|light rain|fresh snow|morning fog|strong wind|warm sun|thunder'**
  String get tasteNames;

  /// Heading
  ///
  /// In en, this message translates to:
  /// **'Likes and dislikes'**
  String get tasteTitle;

  /// No description provided for @tasteLikes.
  ///
  /// In en, this message translates to:
  /// **'Likes: {things}'**
  String tasteLikes(String things);

  /// No description provided for @tasteDislikes.
  ///
  /// In en, this message translates to:
  /// **'Not so keen on: {things}'**
  String tasteDislikes(String things);

  /// While some tastes are not known yet
  ///
  /// In en, this message translates to:
  /// **'You get to know {name} trip by trip.'**
  String tasteMore(String name);

  /// Heading over two switches in the companion’s room
  ///
  /// In en, this message translates to:
  /// **'Room'**
  String get petSectionRoom;

  /// Switch: pauses the day streak
  ///
  /// In en, this message translates to:
  /// **'Taking a few days off'**
  String get restTitle;

  /// No description provided for @restBody.
  ///
  /// In en, this message translates to:
  /// **'Your streak stays as it is, and {name} rests at home.'**
  String restBody(String name);

  /// While days off are on
  ///
  /// In en, this message translates to:
  /// **'{name} is resting at home. Take your time.'**
  String restLine(String name);

  /// Button that ends the days off
  ///
  /// In en, this message translates to:
  /// **'I’m back'**
  String get restEnd;

  /// Switch
  ///
  /// In en, this message translates to:
  /// **'Seasonal decorations'**
  String get seasonTitle;

  /// No description provided for @seasonBody.
  ///
  /// In en, this message translates to:
  /// **'A light touch in the scene, different each month.'**
  String get seasonBody;

  /// Under the seasonal switch when there is no plan
  ///
  /// In en, this message translates to:
  /// **'Part of Pro.'**
  String get seasonLocked;

  /// Under the companion on the voice screen while it says its answer out loud
  ///
  /// In en, this message translates to:
  /// **'{name} is speaking. Tap to cut in'**
  String voiceSpeaking(String name);

  /// Label of the microphone key while the companion is speaking: stops it and listens
  ///
  /// In en, this message translates to:
  /// **'Cut in and speak'**
  String get voiceInterrupt;

  /// Shown after an alarm was turned off without its mission
  ///
  /// In en, this message translates to:
  /// **'The alarm is off.'**
  String get alarmStopped;

  /// Title of the choice of how long to switch blocking of apps off
  ///
  /// In en, this message translates to:
  /// **'Turn blocking off for a while'**
  String get blockBreak;

  /// Button that picks the time of day until which blocking is off
  ///
  /// In en, this message translates to:
  /// **'Until…'**
  String get blockBreakPick;

  /// Shown while blocking is switched off
  ///
  /// In en, this message translates to:
  /// **'Blocking is off until {time}'**
  String blockBreakOn(String time);

  /// Button that switches blocking on again before its time
  ///
  /// In en, this message translates to:
  /// **'Turn blocking back on'**
  String get blockBreakEnd;

  /// History of the paused apps list: blocking was switched off for this long, e.g. 30m
  ///
  /// In en, this message translates to:
  /// **'Blocking off for {time}'**
  String blockBreakLog(String time);

  /// History of the paused apps list: blocking was switched on again
  ///
  /// In en, this message translates to:
  /// **'Blocking turned back on'**
  String get blockBreakEndLog;

  /// Heading over how many credits for the chat are left today
  ///
  /// In en, this message translates to:
  /// **'Credits today'**
  String get creditsTitle;

  /// Read out for the small number in the chat
  ///
  /// In en, this message translates to:
  /// **'Credits left today: {count}'**
  String creditsLeft(int count);

  /// Under the credits: what one message costs
  ///
  /// In en, this message translates to:
  /// **'A chat message uses 1 to 5 credits.'**
  String get creditsUse;

  /// Under the credits, after creditsUse: time of day they start over
  ///
  /// In en, this message translates to:
  /// **'They fill up again at {time}.'**
  String creditsRefill(String time);

  /// Under the credits, last: what the paid plan gives
  ///
  /// In en, this message translates to:
  /// **'Pro gives you {count} a day.'**
  String creditsPro(int count);

  /// Notification: a typed line became an expense; the amount follows
  ///
  /// In en, this message translates to:
  /// **'Added to spending'**
  String get quickAddedSpending;

  /// Notification: a typed line became a to-do; its title follows
  ///
  /// In en, this message translates to:
  /// **'Added to your to-dos'**
  String get quickAddedTodo;

  /// Notification title: a typed line could not be read
  ///
  /// In en, this message translates to:
  /// **'Not added'**
  String get quickFailed;

  /// Notification text with the typed line
  ///
  /// In en, this message translates to:
  /// **'“{text}” could not be read. Open the app to check it.'**
  String quickFailedBody(String text);

  /// Notification title: the typed line waits until the app is opened
  ///
  /// In en, this message translates to:
  /// **'Not added yet'**
  String get quickNotYet;

  /// Notification text under quickNotYet
  ///
  /// In en, this message translates to:
  /// **'Your line is kept. Open the app to add it.'**
  String get quickNotYetBody;

  /// Name of the notification channel in the system settings
  ///
  /// In en, this message translates to:
  /// **'Quick note results'**
  String get quickResultChannel;

  /// No description provided for @emergencyOutTitle.
  ///
  /// In en, this message translates to:
  /// **'No emergency passes left today'**
  String get emergencyOutTitle;

  /// No description provided for @emergencyOutBody.
  ///
  /// In en, this message translates to:
  /// **'New ones come at midnight. If you really need your apps today, you can turn blocking off for a while.'**
  String get emergencyOutBody;

  /// No description provided for @emergencyHowTo.
  ///
  /// In en, this message translates to:
  /// **'How to turn blocking off'**
  String get emergencyHowTo;

  /// No description provided for @emergencyLast.
  ///
  /// In en, this message translates to:
  /// **'This is your last one today.'**
  String get emergencyLast;

  /// No description provided for @breakGuideChoose.
  ///
  /// In en, this message translates to:
  /// **'In “{card}”, pick how long.'**
  String breakGuideChoose(String card);

  /// No description provided for @breakGuideEnds.
  ///
  /// In en, this message translates to:
  /// **'Blocking comes back by itself when the time is up.'**
  String get breakGuideEnds;

  /// No description provided for @breakGuideOpen.
  ///
  /// In en, this message translates to:
  /// **'Take me there'**
  String get breakGuideOpen;

  /// No description provided for @levelBreakWait.
  ///
  /// In en, this message translates to:
  /// **'Wait before blocking can be turned off: {time}'**
  String levelBreakWait(String time);

  /// No description provided for @levelForGentle.
  ///
  /// In en, this message translates to:
  /// **'A light nudge, good to start with'**
  String get levelForGentle;

  /// No description provided for @levelForBalanced.
  ///
  /// In en, this message translates to:
  /// **'Enough of a pause for most days'**
  String get levelForBalanced;

  /// No description provided for @levelForStrict.
  ///
  /// In en, this message translates to:
  /// **'For when you open apps without thinking'**
  String get levelForStrict;

  /// No description provided for @levelForLocked.
  ///
  /// In en, this message translates to:
  /// **'For exams, deadlines and real breaks'**
  String get levelForLocked;

  /// No description provided for @breakAskTitle.
  ///
  /// In en, this message translates to:
  /// **'Turn blocking off?'**
  String get breakAskTitle;

  /// No description provided for @breakAskBody.
  ///
  /// In en, this message translates to:
  /// **'Take a breath first. The button opens when the time is up; keep this screen open.'**
  String get breakAskBody;

  /// No description provided for @breakAskConfirm.
  ///
  /// In en, this message translates to:
  /// **'Turn off'**
  String get breakAskConfirm;

  /// No description provided for @petTabGarden.
  ///
  /// In en, this message translates to:
  /// **'Garden'**
  String get petTabGarden;

  /// No description provided for @petTabCloset.
  ///
  /// In en, this message translates to:
  /// **'Wardrobe'**
  String get petTabCloset;

  /// Hint over the companion in its room
  ///
  /// In en, this message translates to:
  /// **'More about {name}'**
  String petAbout(String name);

  /// The story of the garden that grows around the companion, one chapter at a time
  ///
  /// In en, this message translates to:
  /// **'New in the garden'**
  String get storyNew;

  /// The story of the garden that grows around the companion, one chapter at a time
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 flower has bloomed} other{{count} flowers have bloomed}}'**
  String storyBlooms(int count);

  /// The story of the garden that grows around the companion, one chapter at a time
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 more flower} other{{count} more flowers}}: {what}'**
  String storyNext(int count, String what);

  /// The story of the garden that grows around the companion, one chapter at a time
  ///
  /// In en, this message translates to:
  /// **'A bare piece of land'**
  String get storyBareTitle;

  /// The story of the garden that grows around the companion, one chapter at a time
  ///
  /// In en, this message translates to:
  /// **'{name} has just arrived. Each day that blooms plants one flower here, for good.'**
  String storyBareText(String name);

  /// The story of the garden that grows around the companion, one chapter at a time
  ///
  /// In en, this message translates to:
  /// **'The first flower'**
  String get storyFirstTitle;

  /// The story of the garden that grows around the companion, one chapter at a time
  ///
  /// In en, this message translates to:
  /// **'It stands all alone, and {name} looks at it every morning.'**
  String storyFirstText(String name);

  /// The story of the garden that grows around the companion, one chapter at a time
  ///
  /// In en, this message translates to:
  /// **'Butterflies found the way'**
  String get storyButterflyTitle;

  /// The story of the garden that grows around the companion, one chapter at a time
  ///
  /// In en, this message translates to:
  /// **'They saw the flowers from far off. {name} tries to count them.'**
  String storyButterflyText(String name);

  /// The story of the garden that grows around the companion, one chapter at a time
  ///
  /// In en, this message translates to:
  /// **'A little fence'**
  String get storyFenceTitle;

  /// The story of the garden that grows around the companion, one chapter at a time
  ///
  /// In en, this message translates to:
  /// **'{name} built it, so nobody steps on the flowers.'**
  String storyFenceText(String name);

  /// The story of the garden that grows around the companion, one chapter at a time
  ///
  /// In en, this message translates to:
  /// **'A lantern by the path'**
  String get storyLanternTitle;

  /// The story of the garden that grows around the companion, one chapter at a time
  ///
  /// In en, this message translates to:
  /// **'The garden has a light of its own at night. {name} can find the way home.'**
  String storyLanternText(String name);

  /// The story of the garden that grows around the companion, one chapter at a time
  ///
  /// In en, this message translates to:
  /// **'The blossom tree'**
  String get storyTreeTitle;

  /// The story of the garden that grows around the companion, one chapter at a time
  ///
  /// In en, this message translates to:
  /// **'What {name} planted on the first day is now the tallest tree here. This garden is your doing.'**
  String storyTreeText(String name);

  /// How often it is paid
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get billWeekly;

  /// How often it is paid
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get billMonthly;

  /// How often it is paid
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get billYearly;

  /// How often an expense comes back, while it is only once
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get billRepeat;

  /// Title of the to-do to pay a bill
  ///
  /// In en, this message translates to:
  /// **'Pay {name}'**
  String billPay(String name);

  /// Deletes one payment of a repeating expense
  ///
  /// In en, this message translates to:
  /// **'Only this one'**
  String get billDeleteOne;

  /// Ends a repeating expense
  ///
  /// In en, this message translates to:
  /// **'Stop repeating'**
  String get billStop;

  /// Under the button that ends a repeating expense
  ///
  /// In en, this message translates to:
  /// **'Every coming payment and its to-do go too'**
  String get billStopHint;

  /// Toast after a repeating expense was ended
  ///
  /// In en, this message translates to:
  /// **'{name} no longer repeats'**
  String billStopped(String name);

  /// Switch that hides notifications of the apps to cut down
  ///
  /// In en, this message translates to:
  /// **'Mute their notifications'**
  String get muteTitle;

  /// Under that switch
  ///
  /// In en, this message translates to:
  /// **'Socius only looks at which app one comes from, never at what it says.'**
  String get muteBody;

  /// Home-screen widget: small label above the time spent on social media today, such as 1h 5m
  ///
  /// In en, this message translates to:
  /// **'Spent'**
  String get widgetGuardSpent;

  /// Notices, messages before something is due, and the use of AI
  ///
  /// In en, this message translates to:
  /// **'Mark all as read'**
  String get noticesReadAll;

  /// A notification from the companion 15 minutes before a to-do or an hour before an event
  ///
  /// In en, this message translates to:
  /// **'“{title}” is coming up at {time}. I’m here if you need a hand.'**
  String headsUpOne(String title, String time);

  /// Notices, messages before something is due, and the use of AI
  ///
  /// In en, this message translates to:
  /// **'Just a little heads-up: “{title}” at {time}. You’ve still got time.'**
  String headsUpTwo(String title, String time);

  /// Notices, messages before something is due, and the use of AI
  ///
  /// In en, this message translates to:
  /// **'“{title}” at {time}. Shall we get ready?'**
  String headsUpThree(String title, String time);

  /// Notices, messages before something is due, and the use of AI
  ///
  /// In en, this message translates to:
  /// **'A message before things are due'**
  String get settingsHeadsUp;

  /// Notices, messages before something is due, and the use of AI
  ///
  /// In en, this message translates to:
  /// **'Your companion writes 15 minutes before a to-do and an hour before an event.'**
  String get settingsHeadsUpHint;

  /// Small print on the page where the companion is named; going on is the permission
  ///
  /// In en, this message translates to:
  /// **'{name} answers with Claude, an AI by Anthropic. By continuing you agree that your messages and bill photos are sent there, with the to-dos, spending, calendar and memories needed to answer. You can turn this off in Settings.'**
  String aiOnNote(String name);

  /// Notices, messages before something is due, and the use of AI
  ///
  /// In en, this message translates to:
  /// **'Let {name} read your messages?'**
  String aiConsentTitle(String name);

  /// Notices, messages before something is due, and the use of AI
  ///
  /// In en, this message translates to:
  /// **'To answer, {name} uses Claude, an AI by Anthropic. Your messages and bill photos are sent there, with what is needed to answer: your to-dos, spending, calendar and what you asked {name} to remember. You can turn this off in Settings.'**
  String aiConsentBody(String name);

  /// Notices, messages before something is due, and the use of AI
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get aiConsentAllow;

  /// Notices, messages before something is due, and the use of AI
  ///
  /// In en, this message translates to:
  /// **'AI answers'**
  String get settingsAiUse;

  /// Notices, messages before something is due, and the use of AI
  ///
  /// In en, this message translates to:
  /// **'Messages I cannot read myself go to Claude by Anthropic, with what is needed to answer. Lines with @ never do. You can turn this off; the app works without it.'**
  String get settingsAiUseHint;

  /// No description provided for @billOnce.
  ///
  /// In en, this message translates to:
  /// **'Once'**
  String get billOnce;

  /// No description provided for @billStarts.
  ///
  /// In en, this message translates to:
  /// **'Starts {date}'**
  String billStarts(String date);

  /// No description provided for @billNext.
  ///
  /// In en, this message translates to:
  /// **'Next payment: {date}'**
  String billNext(String date);

  /// No description provided for @howBlooms.
  ///
  /// In en, this message translates to:
  /// **'Make four good choices in one day and its plant flowers. Each day grows one flower at most.'**
  String get howBlooms;

  /// No description provided for @treatsHowTitle.
  ///
  /// In en, this message translates to:
  /// **'How to get treats'**
  String get treatsHowTitle;

  /// No description provided for @goodItem.
  ///
  /// In en, this message translates to:
  /// **'Finish something on your list'**
  String get goodItem;

  /// No description provided for @goodWalk.
  ///
  /// In en, this message translates to:
  /// **'Turn back from a paused app'**
  String get goodWalk;

  /// No description provided for @goodFocus.
  ///
  /// In en, this message translates to:
  /// **'Finish a focus session'**
  String get goodFocus;

  /// No description provided for @growToday.
  ///
  /// In en, this message translates to:
  /// **'Today\'s plant'**
  String get growToday;

  /// No description provided for @growLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{One more good choice and it flowers.} other{{count} more good choices and it flowers.}}'**
  String growLeft(int count);

  /// No description provided for @growDone.
  ///
  /// In en, this message translates to:
  /// **'It has flowered. Tomorrow brings a new seed, and a new flower.'**
  String get growDone;

  /// No description provided for @growHow.
  ///
  /// In en, this message translates to:
  /// **'Each of these is one step. A day grows one flower at most, so more days mean more flowers.'**
  String get growHow;

  /// No description provided for @flowerUnknownTitle.
  ///
  /// In en, this message translates to:
  /// **'A flower you have not met yet'**
  String get flowerUnknownTitle;

  /// No description provided for @flowerUnknownBody.
  ///
  /// In en, this message translates to:
  /// **'Every day hides one kind of flower in its seed. Bring the day to flower and you see which. Some are rarer than others.'**
  String get flowerUnknownBody;

  /// No description provided for @obPermTitle.
  ///
  /// In en, this message translates to:
  /// **'What your companion needs'**
  String get obPermTitle;

  /// No description provided for @obPermBody.
  ///
  /// In en, this message translates to:
  /// **'You can change this later in your phone’s settings.'**
  String get obPermBody;

  /// No description provided for @permNotifyTitle.
  ///
  /// In en, this message translates to:
  /// **'Reminders and alarms'**
  String get permNotifyTitle;

  /// No description provided for @permNotifyBody.
  ///
  /// In en, this message translates to:
  /// **'Without notifications your phone cannot remind you of anything on your list. Only what you set yourself is sent.'**
  String get permNotifyBody;

  /// No description provided for @permNotifyOff.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off. You can turn them on in your phone’s settings.'**
  String get permNotifyOff;

  /// No description provided for @permAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get permAllow;

  /// No description provided for @permGranted.
  ///
  /// In en, this message translates to:
  /// **'Allowed'**
  String get permGranted;

  /// No description provided for @cutbackTitle.
  ///
  /// In en, this message translates to:
  /// **'A little less each week'**
  String get cutbackTitle;

  /// No description provided for @cutbackIntro.
  ///
  /// In en, this message translates to:
  /// **'Choose where you want to end up. The goal goes down one step a week, and your companion keeps watch after you get there. It is a plan for a habit, not a medical treatment.'**
  String get cutbackIntro;

  /// No description provided for @cutbackStart.
  ///
  /// In en, this message translates to:
  /// **'Start today'**
  String get cutbackStart;

  /// No description provided for @cutbackNeedApps.
  ///
  /// In en, this message translates to:
  /// **'First choose the apps you want to cut down.'**
  String get cutbackNeedApps;

  /// No description provided for @cutbackRule.
  ///
  /// In en, this message translates to:
  /// **'A hard few days? The goal waits, or goes back one step. You never start over.'**
  String get cutbackRule;

  /// No description provided for @cutbackStop.
  ///
  /// In en, this message translates to:
  /// **'End the plan'**
  String get cutbackStop;

  /// No description provided for @cutbackStopBody.
  ///
  /// In en, this message translates to:
  /// **'Your progress in this plan will be removed. The apps stay paused as they are.'**
  String get cutbackStopBody;

  /// No description provided for @missionToday.
  ///
  /// In en, this message translates to:
  /// **'Today\'s mission'**
  String get missionToday;

  /// No description provided for @missionWithin.
  ///
  /// In en, this message translates to:
  /// **'At most {goal} on the apps you chose'**
  String missionWithin(String goal);

  /// No description provided for @missionLeft.
  ///
  /// In en, this message translates to:
  /// **'{left} left today'**
  String missionLeft(String left);

  /// No description provided for @missionOver.
  ///
  /// In en, this message translates to:
  /// **'Past today\'s goal. That happens. Tomorrow brings a new mission.'**
  String get missionOver;

  /// No description provided for @missionDone.
  ///
  /// In en, this message translates to:
  /// **'Done for today'**
  String get missionDone;

  /// No description provided for @missionDaysDone.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 mission done} other{{count} missions done}}'**
  String missionDaysDone(int count);

  /// No description provided for @missionHow.
  ///
  /// In en, this message translates to:
  /// **'One mission a day. It gets a little harder over the weeks. The days need not be in a row.'**
  String get missionHow;

  /// No description provided for @giftNext.
  ///
  /// In en, this message translates to:
  /// **'Next gift'**
  String get giftNext;

  /// No description provided for @giftAfter.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Comes after 1 mission} other{Comes after {count} missions}}'**
  String giftAfter(int count);

  /// No description provided for @rewardMissionDone.
  ///
  /// In en, this message translates to:
  /// **'Mission done'**
  String get rewardMissionDone;

  /// No description provided for @cutbackUsual.
  ///
  /// In en, this message translates to:
  /// **'Over the last 7 days you used these apps about {time} a day.'**
  String cutbackUsual(String time);

  /// No description provided for @cutbackGuess.
  ///
  /// In en, this message translates to:
  /// **'About how long do you use these apps on a normal day?'**
  String get cutbackGuess;

  /// No description provided for @cutbackGuessNote.
  ///
  /// In en, this message translates to:
  /// **'A rough guess is fine. If it was too low, it is put right after three days.'**
  String get cutbackGuessNote;

  /// No description provided for @cutbackTarget.
  ///
  /// In en, this message translates to:
  /// **'Where you want to end up'**
  String get cutbackTarget;

  /// No description provided for @cutbackPerDay.
  ///
  /// In en, this message translates to:
  /// **'{time} a day'**
  String cutbackPerDay(String time);

  /// No description provided for @cutbackWeeks.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Today\'s goal: {goal}. About 1 week to get there.} other{Today\'s goal: {goal}. About {count} weeks to get there.}}'**
  String cutbackWeeks(int count, String goal);

  /// No description provided for @cutbackFromTo.
  ///
  /// In en, this message translates to:
  /// **'From {from} down to {to} a day'**
  String cutbackFromTo(String from, String to);

  /// No description provided for @cutbackWeek.
  ///
  /// In en, this message translates to:
  /// **'Week {week}'**
  String cutbackWeek(int week);

  /// No description provided for @cutbackThen.
  ///
  /// In en, this message translates to:
  /// **'After that you keep it there. If it creeps up again, the goal takes a step back and comes down with you once more.'**
  String get cutbackThen;

  /// No description provided for @cutbackDown.
  ///
  /// In en, this message translates to:
  /// **'Last week went well, so the goal is a step lower.'**
  String get cutbackDown;

  /// No description provided for @cutbackStay.
  ///
  /// In en, this message translates to:
  /// **'Last week was mixed, so the goal stays where it is.'**
  String get cutbackStay;

  /// No description provided for @cutbackUp.
  ///
  /// In en, this message translates to:
  /// **'Last week was hard, so the goal took a step back. Nothing is lost.'**
  String get cutbackUp;

  /// No description provided for @cutbackThere.
  ///
  /// In en, this message translates to:
  /// **'You are there. Now it is about keeping it.'**
  String get cutbackThere;

  /// No description provided for @cutbackKept.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Kept for 1 week. Your companion goes on watching with you.} other{Kept for {count} weeks. Your companion goes on watching with you.}}'**
  String cutbackKept(int count);

  /// No description provided for @cutbackChange.
  ///
  /// In en, this message translates to:
  /// **'Change the target'**
  String get cutbackChange;

  /// No description provided for @cutbackRough.
  ///
  /// In en, this message translates to:
  /// **'iPhone only tells roughly how long apps were used, so the minutes here are approximate.'**
  String get cutbackRough;

  /// No description provided for @commandSpendExample.
  ///
  /// In en, this message translates to:
  /// **'4.50 coffee'**
  String get commandSpendExample;

  /// No description provided for @commandTodoExample.
  ///
  /// In en, this message translates to:
  /// **'call mum tomorrow 9am'**
  String get commandTodoExample;

  /// No description provided for @commandHabitExample.
  ///
  /// In en, this message translates to:
  /// **'read every day 9pm'**
  String get commandHabitExample;

  /// No description provided for @commandEventExample.
  ///
  /// In en, this message translates to:
  /// **'mum’s birthday May 12'**
  String get commandEventExample;

  /// No description provided for @commandNoteExample.
  ///
  /// In en, this message translates to:
  /// **'gift idea: a blue scarf'**
  String get commandNoteExample;

  /// No description provided for @chatHelpIntro.
  ///
  /// In en, this message translates to:
  /// **'Start with a sign and I write it down right away, without AI:'**
  String get chatHelpIntro;

  /// The same signs in the language of the app
  ///
  /// In en, this message translates to:
  /// **'{words} work too.'**
  String chatHelpOwn(String words);

  /// Spending without an amount
  ///
  /// In en, this message translates to:
  /// **'How much was it? Like this: {example}'**
  String chatNeedAmount(String example);

  /// An event without a day
  ///
  /// In en, this message translates to:
  /// **'Which day is it? Like this: {example}'**
  String chatNeedDay(String example);

  /// A sign with nothing behind it
  ///
  /// In en, this message translates to:
  /// **'Write it behind the sign: {example}'**
  String chatNeedWords(String example);

  /// A line that is none of the things that can be noted
  ///
  /// In en, this message translates to:
  /// **'I could not read “{text}”.'**
  String chatUnread(String text);

  /// No description provided for @quickAddedNote.
  ///
  /// In en, this message translates to:
  /// **'Added to your notes'**
  String get quickAddedNote;

  /// No description provided for @quickEveryDay.
  ///
  /// In en, this message translates to:
  /// **'every day'**
  String get quickEveryDay;

  /// No description provided for @chatHintSigns.
  ///
  /// In en, this message translates to:
  /// **'Coffee 4.50, or type @'**
  String get chatHintSigns;

  /// No description provided for @chatSigns.
  ///
  /// In en, this message translates to:
  /// **'What I can write down'**
  String get chatSigns;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'de',
    'en',
    'es',
    'fr',
    'it',
    'ja',
    'ko',
    'nl',
    'pt',
    'ru',
    'sv',
    'vi',
    'zh',
  ].contains(locale.languageCode);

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
    case 'it':
      return AppLocalizationsIt();
    case 'ja':
      return AppLocalizationsJa();
    case 'ko':
      return AppLocalizationsKo();
    case 'nl':
      return AppLocalizationsNl();
    case 'pt':
      return AppLocalizationsPt();
    case 'ru':
      return AppLocalizationsRu();
    case 'sv':
      return AppLocalizationsSv();
    case 'vi':
      return AppLocalizationsVi();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
