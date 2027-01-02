// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Socius';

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
  String get summaryResistedLabel => 'Times you skipped scrolling';

  @override
  String get summaryContinuedLabel => 'Times you scrolled anyway';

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
      'To notice when you open those apps, Socius needs two permissions: usage access, to know which app was opened, and display over other apps, to show the pause screen. It never reads what is on your screen, and nothing leaves your phone.';

  @override
  String get permissionSteps =>
      'Tap the button, find Socius and turn it on. Come back and tap once more for the second permission.';

  @override
  String get permissionOpenSettings => 'Open settings';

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
  String get collectionTitle => 'Collection';

  @override
  String collectionCount(int found, int total) {
    return '$found of $total';
  }

  @override
  String get greetingMorning => 'Good morning';

  @override
  String get greetingDay => 'Good afternoon';

  @override
  String get greetingEvening => 'Good evening';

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
  String get appsChoose => 'Choose apps';

  @override
  String appsChosenCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count apps or groups chosen',
      one: '1 app or group chosen',
      zero: 'Nothing chosen yet',
    );
    return '$_temp0';
  }

  @override
  String get appsSystemPickerBody =>
      'Your iPhone will ask for Screen Time access, then show its own list. Socius only learns how many you picked, never which ones.';

  @override
  String get screenTimeDenied =>
      'Screen Time access is off, so your companion cannot step in yet. Tap Choose apps again to allow it.';

  @override
  String get interceptTitleGeneric => 'Before you scroll…';

  @override
  String interceptPassGranted(int minutes) {
    return 'It\'s open for $minutes min. Switch back to it when you\'re ready.';
  }

  @override
  String get shieldSeeList => 'See my list';

  @override
  String get shieldOpenAnyway => 'Open anyway';

  @override
  String shieldWaitHint(String seconds, String minutes) {
    return 'Take a breath. Tap again in ${seconds}s to open it for $minutes min.';
  }

  @override
  String get shieldNudgeTitle => 'Your list is waiting';

  @override
  String get shieldNudgeBody => 'Nice one. Tap to pick something from today.';

  @override
  String chatOpen(String name) {
    return 'Chat with $name';
  }

  @override
  String get chatBack => 'Back to today';

  @override
  String get chatSend => 'Send';

  @override
  String get chatClear => 'Clear chat';

  @override
  String chatEmptyTitle(String name) {
    return 'Hi, I\'m $name';
  }

  @override
  String get chatEmptyBody => 'Tell me what to write down. Tap one to start:';

  @override
  String get chatStarterPlan => 'Plan my day';

  @override
  String get chatStarterUrge => 'I feel like scrolling';

  @override
  String get chatStarterCheer => 'How am I doing?';

  @override
  String chatThinking(String name) {
    return '$name is thinking';
  }

  @override
  String get chatErrorNetwork =>
      'I couldn\'t answer just now. Check the connection and try again.';

  @override
  String get chatErrorKey =>
      'The AI server said no. Check the server address in Settings.';

  @override
  String get chatOfflineReply =>
      'I did not get that one. Type @ to see what I can write down, or put it on your list:';

  @override
  String get chatOfferAdd => 'Add as a to-do';

  @override
  String chatActionAdded(String title) {
    return 'Added: $title';
  }

  @override
  String chatActionDone(String title) {
    return 'Done: $title';
  }

  @override
  String chatActionNote(String title) {
    return 'Note saved: $title';
  }

  @override
  String get chatPlanEmpty =>
      'Your list is empty. Tell me one small thing you\'d rather do than scroll and I\'ll add it.';

  @override
  String get chatPlanIntro => 'Here\'s what\'s still open today:';

  @override
  String chatPlanFirst(String title) {
    return 'Start with “$title”. Just the first two minutes.';
  }

  @override
  String get chatUrgeIntro =>
      'That pull passes in a few minutes. Breathe out slowly, once.';

  @override
  String chatUrgeTask(String title) {
    return 'Then give “$title” two minutes instead.';
  }

  @override
  String chatCheerLevel(int level, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'with a streak of $days days',
      one: 'with a streak of 1 day',
      zero: 'and today can start a new streak',
    );
    return 'You\'re level $level, $_temp0.';
  }

  @override
  String levelShort(int level) {
    return 'Lv $level';
  }

  @override
  String get levelRankSeed => 'Seed';

  @override
  String get levelRankSprout => 'Sprout';

  @override
  String get levelRankBud => 'Bud';

  @override
  String get levelRankGardener => 'Gardener';

  @override
  String get levelRankKeeper => 'Forest keeper';

  @override
  String xpGain(int xp) {
    return '+$xp XP';
  }

  @override
  String levelUp(int level) {
    return 'Level $level!';
  }

  @override
  String get settingsAiTitle => 'AI companion';

  @override
  String get settingsAiHelp =>
      'Your data stays on this device. To answer, your messages and what the companion needs to know go to this server.';

  @override
  String petOpen(String name) {
    return '$name\'s home';
  }

  @override
  String get petFeed => 'Feed';

  @override
  String petTreats(int count) {
    return 'Treats: $count';
  }

  @override
  String get petSectionCharacter => 'Character';

  @override
  String get petSectionOutfit => 'Outfit';

  @override
  String get petSectionHome => 'Home';

  @override
  String get petNone => 'None';

  @override
  String get petKindPebble => 'Pebble';

  @override
  String get petKindCat => 'Cat';

  @override
  String get petKindBunny => 'Bunny';

  @override
  String get petKindBear => 'Bear';

  @override
  String get petKindChick => 'Chick';

  @override
  String get accScarf => 'Scarf';

  @override
  String get accBowTie => 'Bow tie';

  @override
  String get accGlasses => 'Glasses';

  @override
  String get accRibbon => 'Ribbon';

  @override
  String get accCrown => 'Crown';

  @override
  String get accPartyHat => 'Party hat';

  @override
  String get homeTent => 'Tent';

  @override
  String get homeMushroom => 'Mushroom house';

  @override
  String get homeCabin => 'Cabin';

  @override
  String missionItemsDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Finish $count things',
      one: 'Finish one thing',
    );
    return '$_temp0';
  }

  @override
  String rewardTreats(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count treats',
      one: '1 treat',
    );
    return '$_temp0';
  }

  @override
  String interceptAttempt(int count) {
    return 'Attempt $count today';
  }

  @override
  String interceptLate(String name) {
    return 'It is late. $name is going to sleep, and so could you.';
  }

  @override
  String get breatheIn => 'Breathe in';

  @override
  String get breatheOut => 'Breathe out';

  @override
  String petSleeping(String name) {
    return '$name is asleep. See you tomorrow.';
  }

  @override
  String get appsSearch => 'Search apps';

  @override
  String get appsSectionTempting => 'Easy to lose time in';

  @override
  String get appsSectionAll => 'All other apps';

  @override
  String appsGuarding(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Guarding $count apps',
      one: 'Guarding 1 app',
    );
    return '$_temp0';
  }

  @override
  String get appsNoMatch => 'No app by that name.';

  @override
  String widgetOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count things still open',
      one: '1 thing still open',
    );
    return '$_temp0';
  }

  @override
  String get widgetAllDone => 'All done for today';

  @override
  String get widgetEmpty => 'Nothing planned yet';

  @override
  String get widgetAddHint => 'Tap to add one small thing.';

  @override
  String get widgetRest => 'Time to rest. The phone can wait.';

  @override
  String widgetWalked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Walked away $count times today',
      one: 'Walked away once today',
    );
    return '$_temp0';
  }

  @override
  String passTitle(String name) {
    return '$name is keeping time';
  }

  @override
  String passBody(String name) {
    return 'When the time is up, $name comes back.';
  }

  @override
  String get passChannel => 'Countdown after opening anyway';

  @override
  String get petKindPuppy => 'Puppy';

  @override
  String get petKindFox => 'Fox';

  @override
  String get petKindPenguin => 'Penguin';

  @override
  String get petKindAxolotl => 'Axolotl';

  @override
  String get petKindCloud => 'Cloud';

  @override
  String get petKindGhost => 'Ghost';

  @override
  String get petKindDrop => 'Droplet';

  @override
  String get obEggTitle => 'Choose an egg';

  @override
  String get obEggBody =>
      'Each one hatches into a different friend. You can switch any time.';

  @override
  String get obEggCta => 'Hatch it';

  @override
  String get obHatchTap => 'Tap the egg';

  @override
  String obHatched(String kind) {
    return '$kind has hatched!';
  }

  @override
  String get obFocusAsk => 'What would you like more time for?';

  @override
  String get obFocusBody => 'Pick as many as you like.';

  @override
  String get obAreaSleep => 'Sleeping well';

  @override
  String get obAreaMove => 'Moving my body';

  @override
  String get obAreaLearn => 'Reading and learning';

  @override
  String get obAreaFocus => 'Focused work';

  @override
  String get obAreaPeople => 'People I love';

  @override
  String get obAreaRest => 'Rest and calm';

  @override
  String get obPlanTitle => 'A small plan to start';

  @override
  String get obPlanBody =>
      'Tiny on purpose. Untick what you don’t want; you can change it any time.';

  @override
  String get obHabitWater => 'Drink a glass of water';

  @override
  String get obHabitSleep => 'Put the phone away before bed';

  @override
  String get obHabitMove => 'Walk for 10 minutes';

  @override
  String get obHabitLearn => 'Read 10 pages';

  @override
  String get obHabitFocus => '25 minutes of focused work';

  @override
  String get obHabitPeople => 'Message someone I love';

  @override
  String get obHabitRest => 'Breathe slowly for a minute';

  @override
  String obReadyTitle(String name) {
    return '$name is ready';
  }

  @override
  String obReadyBody(String name) {
    return '$name will never send notifications to pull you back in. It only shows up when you open the apps you chose.';
  }

  @override
  String get settingsTheme => 'Appearance';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get settingsCompanion => 'Companion';

  @override
  String get settingsChangeLook => 'Character, outfits and home';

  @override
  String get settingsAiServer => 'Server address';

  @override
  String memoriesTitle(String name) {
    return 'What $name remembers';
  }

  @override
  String get memoriesEmpty =>
      'Nothing yet. What you share in the chat will show up here, and you can remove any of it.';

  @override
  String chatActionExpense(String title) {
    return 'Spending noted: $title';
  }

  @override
  String chatActionUpdated(String title) {
    return 'Changed: $title';
  }

  @override
  String chatActionDeleted(String title) {
    return 'Deleted: $title';
  }

  @override
  String chatActionRemembered(String title) {
    return 'Remembered: $title';
  }

  @override
  String chatActionForgot(String title) {
    return 'Forgotten: $title';
  }

  @override
  String get spendingTitle => 'Spending';

  @override
  String get spendingToday => 'Spent today';

  @override
  String get spendingHint => 'coffee 4.50';

  @override
  String get spendingAdd => 'Note spending';

  @override
  String get spendingNeedAmount => 'Write what it was and how much';

  @override
  String get spendingEmptyTitle => 'Nothing noted this month';

  @override
  String get spendingEmptyBody =>
      'Type what you bought and how much, in one line.';

  @override
  String get catFood => 'Food & drink';

  @override
  String get catTransport => 'Transport';

  @override
  String get catShopping => 'Shopping';

  @override
  String get catBills => 'Bills';

  @override
  String get catFun => 'Fun';

  @override
  String get catHealth => 'Health';

  @override
  String get catOther => 'Other';

  @override
  String get walletTitle => 'Wallet';

  @override
  String get walletEmptyTitle => 'Nothing in your wallet yet';

  @override
  String get walletEmptyBody =>
      'Keep photos of your ID, tickets or letters here and find them by name.';

  @override
  String get walletCamera => 'Take photo';

  @override
  String get walletGallery => 'Choose photo';

  @override
  String get walletNameLabel => 'Name this photo';

  @override
  String get walletNameHint => 'ID card, front';

  @override
  String get walletSearch => 'Search by name';

  @override
  String get walletDeleteQuestion =>
      'Delete this photo from the wallet? It cannot be brought back.';

  @override
  String get walletPrivate =>
      'Photos stay in this app on this phone. They are never sent to the AI.';

  @override
  String get sectionToday => 'Today';

  @override
  String get tagTodo => 'To-do';

  @override
  String get voiceStart => 'Speak';

  @override
  String get voiceListening => 'Listening…';

  @override
  String get voiceTapToSpeak => 'Tap the microphone to speak';

  @override
  String get voiceAutoSend => 'Sent by itself when you stop speaking';

  @override
  String get voiceStop => 'Stop listening';

  @override
  String get voiceUnavailable =>
      'Voice input isn\'t available. Check the microphone permission.';

  @override
  String get settingsCurrency => 'Currency';

  @override
  String get settingsCalendar => 'Calendar';

  @override
  String get settingsLunar => 'Show the lunar date';

  @override
  String lunarDate(int day, String month) {
    return '$day/$month lunar';
  }

  @override
  String lunarLeapMonth(int month) {
    return '$month (leap)';
  }

  @override
  String get expensePhotoAdd => 'Add photo';

  @override
  String get expensePhotoRemove => 'Remove photo';

  @override
  String get expenseScan => 'Scan a bill';

  @override
  String get expenseScanning => 'Reading the bill…';

  @override
  String get expenseScanFailed =>
      'Could not read the total. Type it in instead.';

  @override
  String get expenseScanNoServer =>
      'Scanning needs the AI companion. Connect it in Settings.';

  @override
  String get expenseScanError =>
      'Could not reach the AI. The photo is still attached.';

  @override
  String get spendingDayEmpty => 'nothing spent';

  @override
  String get composerShortcuts => 'Shortcuts';

  @override
  String get chatNewDay => 'Today · a new chat starts every day';

  @override
  String get voiceNoSpeech => 'Heard nothing. Try again.';

  @override
  String get voiceNoPermission =>
      'The microphone is not allowed. Turn it on in the phone’s settings.';

  @override
  String get voiceLanguage =>
      'This phone has no speech recognition for this language yet.';

  @override
  String get voiceNetwork => 'Speech recognition needs the network.';

  @override
  String get walletCardLocal => 'Only on this phone';

  @override
  String get settingsScene => 'Scenery';

  @override
  String get sceneAuto => 'Automatic';

  @override
  String get sceneHills => 'Green hills';

  @override
  String get sceneRice => 'Rice fields';

  @override
  String get sceneBeach => 'Beach';

  @override
  String get sceneMountains => 'Mountains';

  @override
  String get sceneCity => 'City';

  @override
  String walletCardKeeper(String name) {
    return 'Kept by $name';
  }

  @override
  String walletCardCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos',
      one: '1 photo',
      zero: 'No photos yet',
    );
    return '$_temp0';
  }

  @override
  String get summaryMinutesLabel => 'minutes opened';

  @override
  String get alarmChip => 'Alarm';

  @override
  String get alarmBody => 'Rings until you do what you chose below.';

  @override
  String get alarmChannelName => 'Alarms';

  @override
  String get alarmDone => 'You are awake. Well done!';

  @override
  String get alarmContinue => 'Start the day';

  @override
  String get alarmWrong => 'Not that one. Try again.';

  @override
  String get repeatEveryDay => 'Every day';

  @override
  String get repeatRestDays => 'Tap a date to rest on it';

  @override
  String get focusTitle => 'Focus';

  @override
  String get focusStart => 'Start';

  @override
  String get focusStop => 'Stop';

  @override
  String get focusStopQuestion => 'Stop this session?';

  @override
  String get focusAgain => 'One more';

  @override
  String get focusLeftTitle => 'The session ended early';

  @override
  String get focusPrinciple =>
      'Leaving for another app for more than 15 seconds ends the session. Locking the phone is fine. The apps you pause stay shut until the time is up.';

  @override
  String interceptWaitClock(String time) {
    return 'Wait $time';
  }

  @override
  String interceptMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String alarmHint(int count) {
    return '$count right answers stop the ringing';
  }

  @override
  String repeatRestCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rest days',
      one: '1 rest day',
    );
    return '$_temp0';
  }

  @override
  String focusMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String focusDoneTitle(int minutes) {
    return '$minutes minutes of focus, done';
  }

  @override
  String focusToday(int sessions, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      sessions,
      locale: localeName,
      other: '$sessions sessions',
      one: '1 session',
    );
    return 'Today: $_temp0 · $minutes min';
  }

  @override
  String get awakeTitle => 'Are you up?';

  @override
  String get awakeBody =>
      'Tap to say yes. Otherwise the alarm rings once more in 2 minutes.';

  @override
  String get awakeAction => 'I am up';

  @override
  String get alarmTest => 'Try it';

  @override
  String get alarmTestBanner => 'Just trying it out · nothing rings';

  @override
  String get alarmEmergency => 'Emergency: hold for 5 seconds';

  @override
  String get alarmAskLater =>
      'In 5 minutes I will ask whether you are really up.';

  @override
  String get settingsLimits => 'Limits and alarms';

  @override
  String get settingsOpenLimit => 'Times a day paused apps may be opened';

  @override
  String get settingsOpenLimitOff => 'No limit';

  @override
  String get settingsAskAwake => 'Ask again after an alarm';

  @override
  String get settingsAskAwakeHint =>
      'After 5 minutes: \"Are you up?\" With no answer the alarm rings once more.';

  @override
  String interceptTimeUp(int minutes) {
    return 'Your $minutes minutes are up';
  }

  @override
  String interceptLimitReached(int count) {
    return 'Opened $count times today, which is the limit you set. See you tomorrow.';
  }

  @override
  String get interceptFocusing => 'In a focus session';

  @override
  String get interceptFocusTitle => 'This app opens when your session is over';

  @override
  String get interceptBackToFocus => 'Back to focus';

  @override
  String get calendarTitle => 'Calendar';

  @override
  String get calendarAdd => 'Add a day to remember';

  @override
  String get calendarUpcoming => 'Coming up';

  @override
  String get calendarNothing =>
      'Nothing here yet. Tap + to add a day to remember.';

  @override
  String get calendarNoJournal => 'Nothing was written down on this day.';

  @override
  String calendarSpent(String amount) {
    return 'Spent $amount';
  }

  @override
  String calendarFocus(int minutes) {
    return '$minutes min of focus';
  }

  @override
  String get eventTitleHint =>
      'What is it? Grandpa\'s memorial day, a birthday…';

  @override
  String get eventSolar => 'Solar';

  @override
  String get eventLunar => 'Lunar';

  @override
  String get eventDay => 'Day';

  @override
  String get eventMonth => 'Month';

  @override
  String get eventYearly => 'Every year';

  @override
  String get eventRemind => 'Remind me';

  @override
  String get eventRemindOnDay => 'On the day';

  @override
  String eventRemindDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days before',
      one: '1 day before',
    );
    return '$_temp0';
  }

  @override
  String get eventTime => 'Time';

  @override
  String get eventToday => 'Today';

  @override
  String get eventTomorrow => 'Tomorrow';

  @override
  String eventInDays(int days) {
    return 'in $days days';
  }

  @override
  String chatActionEvent(String label) {
    return 'On the calendar: $label';
  }

  @override
  String interceptEmergency(int left) {
    String _temp0 = intl.Intl.pluralLogic(
      left,
      locale: localeName,
      other: 'Emergency · $left left today',
      one: 'Emergency · 1 left today',
    );
    return '$_temp0';
  }

  @override
  String get interceptEmergencyTitle => 'Use an emergency pass?';

  @override
  String interceptEmergencyBody(int minutes, int left) {
    return 'Emergency passes left today: $left. Opens right away for $minutes minutes.';
  }

  @override
  String get interceptEmergencyConfirm => 'Open now';

  @override
  String interceptOpenShort(int minutes) {
    return 'Open $minutes min';
  }

  @override
  String get interceptEmergencyAdvice =>
      'Is it really urgent? Most things can wait five minutes.|Each shortcut makes the next one easier. Try not to make it a habit.|You set this pause for a reason. Please don\'t skip it unless you must.|Tomorrow\'s you would rather you waited.|This door is for real emergencies, not for boredom.|Try the wait instead: it is shorter than it feels.';

  @override
  String get settingsStrictness => 'How strict';

  @override
  String settingsStrictnessHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count emergency passes a day open a paused app at once.',
      one: '1 emergency pass a day opens a paused app at once.',
      zero: 'No emergency pass: every opening waits.',
    );
    return '$_temp0';
  }

  @override
  String get strictnessGentle => 'Gentle';

  @override
  String get strictnessBalanced => 'Balanced';

  @override
  String get strictnessStrict => 'Strict';

  @override
  String get strictnessLocked => 'Locked';

  @override
  String get undo => 'Undo';

  @override
  String deleteQuestion(String title) {
    return 'Delete “$title”?';
  }

  @override
  String eventDeleted(String title) {
    return 'Deleted “$title”';
  }

  @override
  String get calendarAddToDay => 'Add to this day';

  @override
  String get calendarHoldHint => 'Hold a day to add something to it';

  @override
  String get eventTitleLabel => 'Name';

  @override
  String get eventYear => 'Year';

  @override
  String get eventAllDay => 'All day';

  @override
  String get eventOtherTime => 'Other';

  @override
  String get eventPassed => 'That day has already passed';

  @override
  String get eventPresetMemorial => 'Memorial day';

  @override
  String get eventPresetBirthday => 'Birthday';

  @override
  String get eventPresetAnniversary => 'Anniversary';

  @override
  String get eventPresetAppointment => 'Appointment';

  @override
  String get walletScreenTitle => 'Wallet';

  @override
  String get walletMoneyTab => 'Money';

  @override
  String get walletPapersTab => 'Documents';

  @override
  String get chatMenu => 'Chat menu';

  @override
  String get chatHistory => 'Earlier chats';

  @override
  String get chatHistoryEmpty =>
      'No earlier chats yet. Each day\'s chat is kept here from tomorrow on.';

  @override
  String get chatSettings => 'Settings';

  @override
  String get walletEditPhoto => 'Crop and rotate';

  @override
  String get chatThinkingWords =>
      'Thinking|Musing|Cooking|Pondering|Brewing|Stirring|Noodling|Digging|Simmering|Connecting dots';

  @override
  String get walletLocked => 'Documents are locked';

  @override
  String get walletUnlock => 'Unlock';

  @override
  String get walletUnlockTitle => 'Unlock your documents';

  @override
  String get voiceMute => 'Stop reading aloud';

  @override
  String get voiceUnmute => 'Read answers aloud';

  @override
  String get tourDay => 'Your day';

  @override
  String get tourDayBody => 'To-dos and small habits in one list.';

  @override
  String get tourScroll => 'Scroll less';

  @override
  String get tourScrollBody => 'A pause before the apps that eat your time.';

  @override
  String get tourMoney => 'Money and dates';

  @override
  String get tourMoneyBody =>
      'Note what you spend. Never miss an important day.';

  @override
  String get tourChat => 'One line is enough';

  @override
  String get tourChatBody =>
      'Type or say “coffee 4.50” or “call mum 9am” and it is in place.';

  @override
  String obTrialTitle(int days) {
    return '$days days, everything open';
  }

  @override
  String get obTrialBody => 'No card. Nothing is charged on its own.';

  @override
  String obTrialCta(int days) {
    return 'Start my $days free days';
  }

  @override
  String obTrialThen(String price) {
    return 'Then from $price a month. See plans';
  }

  @override
  String get trialToday => 'Today';

  @override
  String get trialTodayBody => 'Everything is open.';

  @override
  String trialDay(int day) {
    return 'Day $day';
  }

  @override
  String get trialNoteBody => 'A quiet note inside the app. No notification.';

  @override
  String get trialEndBody => 'Choose a plan to keep going, or stop here.';

  @override
  String get planTitle => 'Your plan';

  @override
  String get planPro => 'Socius Pro';

  @override
  String get planProBody => 'Thank you. Everything is open.';

  @override
  String planTrialLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count free days left',
      one: 'Last free day',
      zero: 'Free days are over',
    );
    return '$_temp0';
  }

  @override
  String get planTrialBody =>
      'Everything stays open until then. Choose a plan whenever you like.';

  @override
  String get planTrialOver => 'Your free days are over';

  @override
  String planTrialOverBody(String name) {
    return 'Everything you saved is still here to read. Choose a plan to add more and to put $name back in front of your apps.';
  }

  @override
  String get planYearly => 'Yearly';

  @override
  String get planMonthly => 'Monthly';

  @override
  String planPerYear(String price) {
    return '$price a year';
  }

  @override
  String planPerMonth(String price) {
    return '$price a month';
  }

  @override
  String planSave(int percent) {
    return 'Save $percent%';
  }

  @override
  String get planContinueYearly => 'Continue with yearly';

  @override
  String get planContinueMonthly => 'Continue with monthly';

  @override
  String get planRenewNote =>
      'Renews until you cancel. Cancel any time in the store.';

  @override
  String get planRestore => 'Restore purchases';

  @override
  String get planRestoreNone => 'No purchase was found on this account.';

  @override
  String get planStoreUnavailable => 'The store is not available right now.';

  @override
  String get planFailed =>
      'The purchase did not go through. Nothing was charged.';

  @override
  String get planSeePlans => 'See plans';

  @override
  String get quickNoticeTitle => 'Quick note';

  @override
  String get quickNoticeBody => 'Type “coffee 45k” or “call mum tomorrow 9am”';

  @override
  String get quickNoticeAction => 'Write';

  @override
  String get quickNoticeHint => 'Spending or a to-do';

  @override
  String get settingsQuickNotice => 'Quick note in notifications';

  @override
  String get settingsQuickNoticeHint =>
      'A quiet pinned line to jot down spending or a to-do without opening the app.';

  @override
  String get chatQuickNoted => 'Noted.';

  @override
  String get settingsGeneral => 'General';

  @override
  String get settingsLook => 'Look';

  @override
  String get itemDay => 'Day';

  @override
  String get chatQuickKept =>
      'I can\'t get online right now. I kept this and will look at it once I\'m back.';

  @override
  String levelOpens(int count) {
    return 'Opens a day: $count';
  }

  @override
  String get levelOpensNone => 'Opens a day: no limit';

  @override
  String levelFirstWait(String time) {
    return 'First wait: $time';
  }

  @override
  String levelPasses(int count) {
    return 'Urgent skips a day: $count';
  }

  @override
  String get levelWaitGrows => 'Every open makes the next wait longer.';

  @override
  String dodgeRemoveWarning(String app) {
    return '$app is off the list. Putting it back within a day doubles your waits.';
  }

  @override
  String dodgeCaught(String app, int factor) {
    return '$app is back after a break from the list. Waits are ×$factor for 24 hours.';
  }

  @override
  String interceptPenalty(int factor) {
    return 'Waits are ×$factor for now: a paused app was taken off the list and put back.';
  }

  @override
  String get noticesTitle => 'Notifications';

  @override
  String get noticesEmpty => 'Nothing new.';

  @override
  String get noticesClear => 'Clear all';

  @override
  String noticeDodgeTitle(int factor) {
    return 'Waits are ×$factor';
  }

  @override
  String noticeDodgeBody(String app) {
    return '$app was taken off the list and put back. Waits stay longer for 24 hours.';
  }

  @override
  String get noticeQuickImportedTitle => 'Saved from the notification';

  @override
  String get noticeQuickReviewedTitle => 'Offline lines checked';

  @override
  String noticeLines(int count) {
    return 'Lines: $count';
  }

  @override
  String get appsHistory => 'History of the list';

  @override
  String appsHistoryAdded(String app) {
    return '$app added';
  }

  @override
  String appsHistoryRemoved(String app) {
    return '$app removed';
  }

  @override
  String appsHistoryCount(int count) {
    return 'Paused items changed to $count';
  }

  @override
  String get itemLate => 'Late';

  @override
  String get todayDone => 'Done';

  @override
  String get appsGuardingNone => 'No apps chosen yet';

  @override
  String get appsGuardingHint =>
      'Switch on the apps you lose time in. They show up here; tap one to let it go.';

  @override
  String get settingsSounds => 'Sounds';

  @override
  String get planHeroTitle => 'Take your time back from social media';

  @override
  String get planHeroPause =>
      'A pause before every open, so you choose instead of drifting in';

  @override
  String get planHeroLimit =>
      'A daily limit on opens, and waits that grow each time';

  @override
  String get planHeroLevels =>
      'Four levels of strictness, from gentle to locked';

  @override
  String get planStatWalks => 'times you walked away';

  @override
  String get planStatQuiet => 'days without scrolling';

  @override
  String get planAlso =>
      'Also inside: to-dos, habits, spending, calendar and notes.';

  @override
  String get chatErrorLimit =>
      'My AI answers are used up for now. Lines with @ still work.';

  @override
  String get chatErrorLimitPlans => 'See plans for more';

  @override
  String get chatErrorEmpty =>
      'I couldn\'t put an answer together. Try saying it another way.';

  @override
  String get expenseNote => 'What it was';

  @override
  String get expenseAmount => 'Amount';

  @override
  String get planPending =>
      'Your payment is waiting to be confirmed. Pro opens by itself once it goes through.';

  @override
  String get planLoading => 'Getting prices from the store…';

  @override
  String get planPricesFailed =>
      'The prices could not be loaded. Check your connection and try again.';

  @override
  String get planRetry => 'Try again';

  @override
  String get planTerms => 'Terms';

  @override
  String get planPrivacy => 'Privacy';

  @override
  String get planManage => 'Manage or cancel your plan';

  @override
  String planStartFree(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Start $n free days',
      one: 'Start 1 free day',
    );
    return '$_temp0';
  }

  @override
  String get planPopular => 'Most popular';

  @override
  String planNoteTrial(int n, String date, String price) {
    return 'Free for $n days. First charge on $date: $price. Renews until you cancel. Cancel any time in the store.';
  }

  @override
  String planNoteNow(String price) {
    return 'First charge today: $price. Renews until you cancel. Cancel any time in the store.';
  }

  @override
  String get planSoFar => 'What you have done so far';

  @override
  String get planStatDone => 'things done';

  @override
  String get planStatBlooms => 'days in flower';

  @override
  String obOfferTitleApps(String name, String apps) {
    return '$name will help you scroll less on $apps and get things done every day';
  }

  @override
  String obOfferTitle(String name) {
    return '$name will help you scroll less and get things done every day';
  }

  @override
  String obOfferTwo(String first, String second) {
    return '$first and $second';
  }

  @override
  String get obOfferFree => 'Today: free';

  @override
  String obOfferCharge(String date) {
    return '$date: first charge';
  }

  @override
  String obOfferNote(int day) {
    return 'Day $day: a note in the app';
  }

  @override
  String obOfferChoose(int day) {
    return 'Day $day: choose a plan or stop';
  }

  @override
  String get alarmMissionTitle => 'How to turn it off';

  @override
  String get alarmMissionBody =>
      'Choose what you do before the alarm goes quiet. Pick the easy one if puzzles are not for you.';

  @override
  String get missionHold => 'Press and hold';

  @override
  String missionHoldBody(int seconds) {
    return 'Hold one big button for $seconds seconds. Nothing to think about.';
  }

  @override
  String get missionShake => 'Shake the phone';

  @override
  String missionShakeBody(int count) {
    return 'Shake it $count times.';
  }

  @override
  String get missionSteps => 'Walk';

  @override
  String missionStepsBody(int count) {
    return 'Take $count steps with the phone in your hand.';
  }

  @override
  String get missionMatch => 'Match the picture';

  @override
  String missionMatchBody(int count) {
    return 'Tap the picture that is the same, $count times. No numbers, no words.';
  }

  @override
  String get missionMath => 'Sums';

  @override
  String missionMathBody(int count) {
    return 'Work out $count sums. Choose how hard.';
  }

  @override
  String get missionMathEasy => 'Easy';

  @override
  String get missionMathMedium => 'Medium';

  @override
  String get missionMathHard => 'Hard';

  @override
  String get missionScan => 'Scan a code';

  @override
  String get missionScanBody =>
      'Scan a barcode or QR code you chose, such as the one on your toothpaste. Works without internet.';

  @override
  String get missionScanChoose => 'Choose the code';

  @override
  String get missionScanChange => 'Change the code';

  @override
  String get missionScanSaved => 'Code saved';

  @override
  String get missionScanPrompt =>
      'Point the camera at the barcode or QR code you want to use.';

  @override
  String get missionScanNoCamera =>
      'The camera cannot be used. Allow it in the phone\'s settings, or choose another way.';

  @override
  String get missionTry => 'Try it now';

  @override
  String get alarmHoldButton => 'Hold to stop';

  @override
  String get alarmHoldHint =>
      'Keep your finger on the button until the ring is full';

  @override
  String get alarmShakeHint => 'Shake your phone';

  @override
  String get alarmStepsHint => 'Get up and walk';

  @override
  String get alarmMatchHint => 'Tap the picture that is the same';

  @override
  String get alarmScanHint => 'Scan the code you chose';

  @override
  String get alarmScanWrong => 'That is a different code';

  @override
  String get alarmCantDo => 'I can\'t do this right now';

  @override
  String get alarmFallback => 'Changed to matching pictures.';

  @override
  String get alarmEased => 'Made it a little easier.';

  @override
  String alarmCount(int done, int total) {
    return '$done of $total';
  }

  @override
  String get alarmRepeatNote =>
      'On this iPhone an alarm reminds you several times in a row instead of ringing without end.';

  @override
  String get settingsAlarmMission => 'Turning alarms off';

  @override
  String get wakeTitle => 'Getting up';

  @override
  String wakeStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days up on time in a row',
      one: '1 day up on time',
      zero: 'No days up on time yet',
    );
    return '$_temp0';
  }

  @override
  String get wakeEmpty => 'Alarms you answer will be listed here.';

  @override
  String wakeUpIn(String time) {
    return 'Up in $time';
  }

  @override
  String get wakeEmergency => 'Stopped as an emergency';

  @override
  String get obAlarmTitle => 'How do you want to turn alarms off?';

  @override
  String get obAlarmBody =>
      'An alarm keeps ringing until you do one small thing. Pick what suits you; you can change it any time.';

  @override
  String get widgetSpendToday => 'Today';

  @override
  String get widgetSpendMonth => 'This month';

  @override
  String get widgetQuickExpense => 'Spending';

  @override
  String get widgetQuickTodo => 'To-do';

  @override
  String get widgetQuickVoice => 'Speak';

  @override
  String journeyTitle(String name) {
    return '$name\'s journeys';
  }

  @override
  String journeyHomeHint(String name) {
    return 'Finish today\'s list, or make the plant flower, and $name sets off on a trip.';
  }

  @override
  String journeyDoneToday(String name) {
    return '$name has been out today. Another trip tomorrow.';
  }

  @override
  String journeyAway(String name, String time) {
    return '$name is out on a trip. Back at $time with a story for you';
  }

  @override
  String journeyBack(String name) {
    return '$name is back with a story';
  }

  @override
  String get journeyHear => 'Hear the story';

  @override
  String journeyFound(String name, String thing) {
    return '$name brought back: $thing';
  }

  @override
  String get journeyJustListen => 'Just listen';

  @override
  String get journeyStageBaby => 'Baby';

  @override
  String get journeyStageSmall => 'Little one';

  @override
  String get journeyStageBig => 'Big one';

  @override
  String get journeyStageGrown => 'Grown-up';

  @override
  String journeyGrow(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more trips until $name grows',
      one: '1 more trip until $name grows',
    );
    return '$_temp0';
  }

  @override
  String journeyGrownUp(String name) {
    return '$name is fully grown';
  }

  @override
  String journeyTrips(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count trips',
      one: '1 trip',
      zero: 'No trips yet',
    );
    return '$_temp0';
  }

  @override
  String get traitCurious => 'Curious';

  @override
  String get traitCalm => 'Calm';

  @override
  String get traitPlayful => 'Playful';

  @override
  String get traitCaring => 'Caring';

  @override
  String get traitBrave => 'Brave';

  @override
  String get journeyCharacter => 'Character';

  @override
  String journeyCharacterEmpty(String name) {
    return 'Answer $name\'s questions and its character takes shape.';
  }

  @override
  String journeyBook(int count, int total) {
    return 'Finds · $count of $total';
  }

  @override
  String get journeyUnknown => 'Not found yet';

  @override
  String journeyEnergy(int count, int max) {
    return 'Meals for the road · $count of $max';
  }

  @override
  String journeyEnergyHint(String name) {
    return 'A well-fed $name goes further and finds rarer things.';
  }

  @override
  String get tale0 =>
      'I followed a line of ants all the way to their hill. They carry things ten times their size and never complain.';

  @override
  String get tale1 =>
      'I sat by the pond until a frog trusted me enough to sit too. Neither of us said a word. It was perfect.';

  @override
  String get tale2 =>
      'The wind turned me around and I was lost for a while. Then I saw our hill and everything was fine again.';

  @override
  String get tale3 =>
      'I met a snail going the same way. We raced. I won\'t say who won.';

  @override
  String get tale4 =>
      'It rained, so I waited under a big leaf and listened. Rain sounds different on every leaf.';

  @override
  String get tale5 =>
      'I climbed the highest rock I could find. From up there a whole day looks small and doable.';

  @override
  String get tale6 =>
      'A bird taught me three notes of its song. I practised the whole way home.';

  @override
  String get tale7 =>
      'I found a place where the grass is so soft I nearly fell asleep. I am keeping it to show you one day.';

  @override
  String get tale8 =>
      'I helped a beetle back onto its feet. It walked off without a thank-you, which is fine.';

  @override
  String get tale9 =>
      'I watched the clouds, and one looked exactly like you finishing your list.';

  @override
  String get tale10 =>
      'I crossed the stream on stepping stones. The third one wobbled. I went anyway.';

  @override
  String get tale11 =>
      'I walked until the light turned golden, and then all I wanted was to come home and tell you.';

  @override
  String get find0 => 'A smooth river pebble';

  @override
  String get find1 => 'A feather';

  @override
  String get find2 => 'An acorn';

  @override
  String get find3 => 'A four-leaf clover';

  @override
  String get find4 => 'A seashell';

  @override
  String get find5 => 'A pine cone';

  @override
  String get find6 => 'A red button';

  @override
  String get find7 => 'A dried flower';

  @override
  String get find8 => 'A tiny lantern';

  @override
  String get find9 => 'A map with one corner missing';

  @override
  String get find10 => 'A star-shaped stone';

  @override
  String get find11 => 'A jar of morning mist';

  @override
  String get find12 => 'A silver bell';

  @override
  String get find13 => 'A leaf turned to stone';

  @override
  String get find14 => 'A compass that points home';

  @override
  String get find15 => 'A marble with a galaxy inside';

  @override
  String get ask0 =>
      'When you find a path you don\'t know, do you follow it or stop and look first?';

  @override
  String get ask0a => 'Follow it';

  @override
  String get ask0b => 'Stop and look';

  @override
  String get ask1 =>
      'What makes a good day better: a silly game, or doing something kind for someone?';

  @override
  String get ask1a => 'A silly game';

  @override
  String get ask1b => 'Something kind';

  @override
  String get ask2 =>
      'When something feels a little scary, do you go anyway or wait until it feels right?';

  @override
  String get ask2a => 'Go anyway';

  @override
  String get ask2b => 'Wait a little';

  @override
  String get ask3 =>
      'With one free hour, would you learn something new or just play?';

  @override
  String get ask3a => 'Learn something';

  @override
  String get ask3b => 'Just play';

  @override
  String get ask4 =>
      'A friend is having a bad day. Do you stay close, or go and fix what is wrong?';

  @override
  String get ask4a => 'Stay close';

  @override
  String get ask4b => 'Go and fix it';

  @override
  String get ask5 => 'How do you like your evenings: quiet, or full of fun?';

  @override
  String get ask5a => 'Quiet';

  @override
  String get ask5b => 'Full of fun';

  @override
  String get guardOffTitle => 'Pausing apps has stopped';

  @override
  String get guardOffBody =>
      'The permission was switched off. Tap to switch it back on.';

  @override
  String get reminderNoPermission =>
      'Saved, but notifications are switched off for this app, so the reminder cannot ring. Switch them on in the phone\'s settings.';

  @override
  String get widgetGuardTitle => 'Social media today';

  @override
  String get widgetGuardSaved => 'saved';

  @override
  String get widgetGuardWaited => 'waited';

  @override
  String get widgetGuardWalks => 'walked away';

  @override
  String get widgetGuardOpens => 'opened';

  @override
  String get widgetUnitMin => 'm';

  @override
  String get widgetUnitHour => 'h';

  @override
  String progressLess(String time) {
    return '$time less than yesterday by this hour';
  }

  @override
  String progressMore(String time) {
    return '$time more than yesterday by this hour';
  }

  @override
  String get progressSame => 'Same as yesterday by this hour';

  @override
  String get rewardNewOutfit => 'New outfit';

  @override
  String get rewardNewHome => 'New home';

  @override
  String get rewardTreatsEarned => 'Treats earned';

  @override
  String rewardGrew(String name) {
    return '$name grew';
  }

  @override
  String rewardOutfitUse(String name) {
    return '$name can wear it right now. Change it any time in its room.';
  }

  @override
  String rewardHomeUse(String name) {
    return 'It now stands in $name\'s garden, on the home screen too.';
  }

  @override
  String rewardTreatsUse(String name) {
    return 'Treats are $name’s food. Well fed, it sets off on trips and grows.';
  }

  @override
  String rewardGrewUse(String name) {
    return 'Every trip makes $name a little bigger.';
  }

  @override
  String get rewardWear => 'Wear it now';

  @override
  String get rewardMoveIn => 'Move in';

  @override
  String rewardFeed(String name) {
    return 'Feed $name';
  }

  @override
  String get rewardNice => 'Nice!';

  @override
  String get settingsLiveDay => 'Today in the Dynamic Island';

  @override
  String get settingsLiveDayHint =>
      'Keeps what is left today on the Lock Screen and in the Dynamic Island, with buttons to note an expense or add a to-do.';

  @override
  String liveFocusBody(String name) {
    return 'Phone down. $name is keeping watch.';
  }

  @override
  String get liveFocusDone => 'Session finished';

  @override
  String shieldLimitReached(String count) {
    return 'You have used today\'s $count openings. It opens again tomorrow.';
  }

  @override
  String get liveTick => 'Done';

  @override
  String journeyWidgetAway(String name) {
    return '$name is out on a trip';
  }

  @override
  String get alarmKitTitle => 'Time to get up';

  @override
  String get alarmKitOpen => 'Turn off in Socius';

  @override
  String get alarmKitUsage =>
      'Socius rings your alarms even when the phone is silent or in a Focus.';

  @override
  String get settingsDataTitle => 'Your data';

  @override
  String get settingsExport => 'Export my data';

  @override
  String get settingsExportHint =>
      'A file with your list, notes, spending and calendar, to keep or move elsewhere.';

  @override
  String get settingsDelete => 'Delete all my data';

  @override
  String get settingsDeleteHint =>
      'Removes everything this app keeps on this phone.';

  @override
  String get settingsDeleteQuestion => 'Delete everything?';

  @override
  String get settingsDeleteBody =>
      'Your list, notes, spending, calendar, garden and companion are removed from this phone. This cannot be undone. A paid plan is not cancelled by this.';

  @override
  String get settingsDeleteConfirm => 'Delete everything';

  @override
  String get settingsDeleteDone =>
      'Everything is deleted. Close the app and open it again to start fresh.';

  @override
  String get settingsSupport => 'Contact support';

  @override
  String settingsVersion(String version) {
    return 'Version $version';
  }

  @override
  String get expenseDeleted => 'Expense deleted';

  @override
  String get homeAllNotes => 'All notes';

  @override
  String get notesSearchHint => 'Search notes';

  @override
  String get notesEmpty => 'No notes yet.';

  @override
  String get notesNoMatch => 'Nothing matches.';

  @override
  String get noteDeleted => 'Note deleted';

  @override
  String get iconNames =>
      'Water|Book|Walk|Run|Calm|Sleep|Less phone|Food|Paw|Rabbit|Bird|Bee|Leaf|Sun|Heart|Star|Study|Writing|Work|Code|Music|Art|Bike|Gym|Cleaning|Shopping|Call|Medicine';

  @override
  String get blockWindows => 'Quiet hours';

  @override
  String get blockWindowsNeedApps =>
      'Choose at least one app first. Right now there is nothing to keep shut.';

  @override
  String get blockWindowSleep => 'Bedtime';

  @override
  String get blockWindowWork => 'Work hours';

  @override
  String get blockWindowStudy => 'Study time';

  @override
  String blockWindowSleepNow(String name) {
    return '$name is asleep';
  }

  @override
  String blockWindowWorkNow(String name) {
    return '$name is working';
  }

  @override
  String blockWindowStudyNow(String name) {
    return '$name is studying';
  }

  @override
  String blockWindowUntil(String time) {
    return 'Your paused apps open again at $time.';
  }

  @override
  String blockWindowFrom(String time) {
    return 'From $time';
  }

  @override
  String blockWindowTo(String time) {
    return 'To $time';
  }

  @override
  String focusStopKeeps(String name) {
    return 'These minutes are not counted. What $name is making stays half done and waits for next time.';
  }

  @override
  String focusLeftKeeps(String name) {
    return 'You went to another app, so these minutes are not counted. $name keeps the half-done thing for next time.';
  }

  @override
  String craftDone(String name, String thing) {
    return '$name made this: $thing. A bit crooked. Very proud.';
  }

  @override
  String craftHalfDone(String thing) {
    return 'Half done: $thing';
  }

  @override
  String craftShelfTitle(String name) {
    return 'Made by $name';
  }

  @override
  String craftShelfHint(String name) {
    return '$name finishes one thing in each focus session.';
  }

  @override
  String get craftUnknown => 'Not made yet';

  @override
  String craftTimes(String thing, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'made $count times',
      one: 'made once',
    );
    return '$thing, $_temp0';
  }

  @override
  String get craftNames =>
      'mug|teacup|mitten|jumper|bag|umbrella|blanket|tiny sofa|lamp|boat|bell|key ring|cake|toy car|rocket|watch|notebook|medal|birdhouse|robot';

  @override
  String get craftColours => 'pink|yellow|green|blue';

  @override
  String get weekReportOpen => 'A look back at last week';

  @override
  String get weekReportTitle => 'Last week';

  @override
  String weekReportPicture(String name) {
    return '$name in its little world';
  }

  @override
  String weekReportWalked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count times you were about to open a paused app, and didn\'t.',
      one: 'Once you were about to open a paused app, and didn\'t.',
    );
    return '$_temp0';
  }

  @override
  String weekReportMore(int count) {
    return '$count more than the week before.';
  }

  @override
  String get weekReportSame => 'The same as the week before.';

  @override
  String weekReportLess(int count) {
    return 'The week before it was $count.';
  }

  @override
  String weekReportRegained(String time) {
    return '$time less in paused apps than the week before. That time is yours again.';
  }

  @override
  String weekReportTime(String time, String before) {
    return '$time in paused apps. The week before it was $before.';
  }

  @override
  String weekReportHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours',
      one: '1 hour',
    );
    return '$_temp0';
  }

  @override
  String weekReportMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes',
      one: '1 minute',
    );
    return '$_temp0';
  }

  @override
  String weekReportOpened(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You opened paused apps $count times.',
      one: 'You opened a paused app once.',
    );
    return '$_temp0';
  }

  @override
  String weekReportOpenedMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Up to $minutes minutes in all.',
      one: 'Up to 1 minute in all.',
    );
    return '$_temp0';
  }

  @override
  String weekReportBloomed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'The plant flowered on $count days. I counted.',
      one: 'The plant flowered on one day. I saw it open.',
    );
    return '$_temp0';
  }

  @override
  String weekReportDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You finished $count things.',
      one: 'You finished one thing.',
    );
    return '$_temp0';
  }

  @override
  String weekReportFocused(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutes of focus.',
      one: '1 minute of focus.',
    );
    return '$_temp0';
  }

  @override
  String get weekReportStepTurnBack =>
      'This week, try turning back once while you wait.';

  @override
  String weekReportStepPlant(int count) {
    return '$count small things in a day make the plant flower. Start with one.';
  }

  @override
  String get weekReportStepKeep =>
      'Pick one thing that worked last week and do it again today.';

  @override
  String get weekReportOwn =>
      'I knitted a scarf. One end is longer than the other. I like it a lot.';

  @override
  String get weekReportQuiet => 'I have nothing written down for last week.';

  @override
  String get weekReportQuietOwn =>
      'I made a cup. The handle is crooked, but it holds water.';

  @override
  String get weekReportQuietStep => 'One small thing is enough for today.';

  @override
  String get weekCardOpen => 'Make a picture to share';

  @override
  String get weekCardShare => 'Share';

  @override
  String weekCardTitle(String name) {
    return 'A week with $name';
  }

  @override
  String get weekCardRegained => 'less in paused apps';

  @override
  String weekCardWalked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'times walked away',
      one: 'time walked away',
    );
    return '$_temp0';
  }

  @override
  String weekCardBloomed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'days in flower',
      one: 'day in flower',
    );
    return '$_temp0';
  }

  @override
  String weekCardDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'things done',
      one: 'thing done',
    );
    return '$_temp0';
  }

  @override
  String weekCardFocus(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'minutes of focus',
      one: 'minute of focus',
    );
    return '$_temp0';
  }

  @override
  String obMatchTitle(String name) {
    return '$name could be a good match for you';
  }

  @override
  String obMatchSleep(String name) {
    return '$name sleeps very well, and would like to go to bed early with you.';
  }

  @override
  String obMatchMove(String name) {
    return '$name is always up for a walk, just right for moving more.';
  }

  @override
  String obMatchLearn(String name) {
    return '$name is curious about everything, just right for reading and learning.';
  }

  @override
  String obMatchFocus(String name) {
    return '$name knows how to sit quietly beside you while you work.';
  }

  @override
  String obMatchPeople(String name) {
    return '$name likes to stay close to the ones it loves, just like you.';
  }

  @override
  String obMatchRest(String name) {
    return '$name takes its time and is never in a hurry, good company for resting.';
  }

  @override
  String obMatchAnyone(String name) {
    return '$name is easy-going and gets along with everyone.';
  }

  @override
  String get obEggOthers => 'Or choose another egg';

  @override
  String get obWorldLine =>
      'A small creature that lives in the landscape of this app. It knows your day well, but not everything outside.';

  @override
  String get obNameWhat => 'What would you like to call me?';

  @override
  String get obTimeAsk => 'About how many hours a day are you on your phone?';

  @override
  String get obTimeBody => 'A rough guess is fine.';

  @override
  String obTimeHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours hours',
      one: '1 hour',
    );
    return '$_temp0';
  }

  @override
  String obTimeYear(int days) {
    return 'That adds up to about $days full days a year, an estimate from your own number.';
  }

  @override
  String get accBeanie => 'Beanie';

  @override
  String get accFlowerCrown => 'Flower crown';

  @override
  String get accHeadphones => 'Headphones';

  @override
  String get accBandana => 'Bandana';

  @override
  String get homeTreehouse => 'Treehouse';

  @override
  String get homeIgloo => 'Igloo';

  @override
  String get talesByKind =>
      'I sat still beside a rock for an hour. A sparrow landed on the wrong one of us.|I found a warm wall and had to lie down on it. It took most of the trip. Worth it.|I ran across the whole field with my ears flying. Then I ran back, because it was that good.|I shook hands with a beehive. They were polite about it. I keep my distance now.|I jumped off a step and flapped. It was a short flight, but it was a flight.|I carried a stick home the whole way. At the gate it did not fit through. We are still talking about it.|I followed some tracks very quietly for a long time. They were mine.|I slid down the hill on my belly. At the bottom I walked up again, very seriously.|I said hello to a fish, and it said something back. I think it was about the weather.|I floated over a picnic and gave them some shade. Somebody said thank you to the tree.|I tried to scare a pumpkin. It did not move at all. Very brave, that pumpkin.|I hung from a leaf to see the world upside down. It is the same, only the ducks look surprised.';

  @override
  String get talesByStage =>
      'I went past the mill today, all by myself. The path goes on after it. I had always wondered.|I can reach the lowest branch now. There was nothing on it. I checked twice.|An old boat lay in the reeds, so I climbed in and played captain. A duck came aboard, then four more. We agreed on a course, and nobody rowed. When the sun got low I said we had arrived, and everyone got off quite satisfied.|I met a mole who was digging to the sea. It is a long way, I told him. He said he only digs until lunch, every day. I helped for a while and we got as far as a turnip. He was pleased. He had not planned for a turnip.|I went back to the pond from my first trips. I remembered it as enormous. It is quite small, and the frog is a grandfather now. He did not know me at first. Then he moved over a little, as he used to, and I sat down.|A very small hedgehog asked me the way to the edge of the forest. I knew it, so we walked there together, at his speed. It took all afternoon. He explained many things to me. About half of them were true.';

  @override
  String get situationTales =>
      'I knitted a scarf. One end is twice as wide as the other. I think it is magnificent.|I waved at someone in a field for a long while. It was a scarecrow. Let us keep that between us.|I made up a joke. Why did the snail carry a suitcase? It was moving house. No snail has laughed yet.|I made a cup out of clay. It is crooked and leaks on the left, so I drink from the right. It works perfectly.|I practised greeting the owl all day. When she came I said “enjoy your meal”. She was not eating.|I said good morning to a bush every day for a week, and watered it too. It was a hedgehog. He was very patient.';

  @override
  String get situationRecalls =>
      'I wore my scarf on the way. The wide end is for wind.|I passed the scarecrow again. This time I only nodded.|I told my suitcase joke to another snail. He is still thinking about it.|I took my crooked cup along. It now leaks on the right as well. I drink fast.|I met the owl. I said good evening, quite correctly. Then I walked into a door.|The hedgehog said good morning first today. I had the watering can with me. Habit.';

  @override
  String get situationOpen => 'Something small happened at home';

  @override
  String get situationClose => 'Thanks for telling me';

  @override
  String get journeyAbilities =>
      'Tells you about its trips|Now and then finds far-away things without a meal|Tells longer stories|May bring home two things';

  @override
  String journeyNextAbility(String stage, String ability) {
    return 'Next ($stage): $ability';
  }

  @override
  String get tasteNames =>
      'berries|warm bread|noodle soup|honey|pickles|carrots|quiet ponds|high hills|old libraries|busy markets|deep forests|the seaside|light rain|fresh snow|morning fog|strong wind|warm sun|thunder';

  @override
  String get tasteTitle => 'Likes and dislikes';

  @override
  String tasteLikes(String things) {
    return 'Likes: $things';
  }

  @override
  String tasteDislikes(String things) {
    return 'Not so keen on: $things';
  }

  @override
  String tasteMore(String name) {
    return 'You get to know $name trip by trip.';
  }

  @override
  String get petSectionRoom => 'Room';

  @override
  String get restTitle => 'Taking a few days off';

  @override
  String restBody(String name) {
    return 'Your streak stays as it is, and $name rests at home.';
  }

  @override
  String restLine(String name) {
    return '$name is resting at home. Take your time.';
  }

  @override
  String get restEnd => 'I’m back';

  @override
  String get seasonTitle => 'Seasonal decorations';

  @override
  String get seasonBody => 'A light touch in the scene, different each month.';

  @override
  String get seasonLocked => 'Part of Pro.';

  @override
  String voiceSpeaking(String name) {
    return '$name is speaking. Tap to cut in';
  }

  @override
  String get voiceInterrupt => 'Cut in and speak';

  @override
  String get alarmStopped => 'The alarm is off.';

  @override
  String get blockBreak => 'Turn blocking off for a while';

  @override
  String get blockBreakPick => 'Until…';

  @override
  String blockBreakOn(String time) {
    return 'Blocking is off until $time';
  }

  @override
  String get blockBreakEnd => 'Turn blocking back on';

  @override
  String blockBreakLog(String time) {
    return 'Blocking off for $time';
  }

  @override
  String get blockBreakEndLog => 'Blocking turned back on';

  @override
  String get creditsTitle => 'Credits today';

  @override
  String creditsLeft(int count) {
    return 'Credits left today: $count';
  }

  @override
  String get creditsUse => 'A chat message uses 1 to 5 credits.';

  @override
  String creditsRefill(String time) {
    return 'They fill up again at $time.';
  }

  @override
  String creditsPro(int count) {
    return 'Pro gives you $count a day.';
  }

  @override
  String get quickAddedSpending => 'Added to spending';

  @override
  String get quickAddedTodo => 'Added to your to-dos';

  @override
  String get quickFailed => 'Not added';

  @override
  String quickFailedBody(String text) {
    return '“$text” could not be read. Open the app to check it.';
  }

  @override
  String get quickNotYet => 'Not added yet';

  @override
  String get quickNotYetBody => 'Your line is kept. Open the app to add it.';

  @override
  String get quickResultChannel => 'Quick note results';

  @override
  String get emergencyOutTitle => 'No emergency passes left today';

  @override
  String get emergencyOutBody =>
      'New ones come at midnight. If you really need your apps today, you can turn blocking off for a while.';

  @override
  String get emergencyHowTo => 'How to turn blocking off';

  @override
  String get emergencyLast => 'This is your last one today.';

  @override
  String breakGuideChoose(String card) {
    return 'In “$card”, pick how long.';
  }

  @override
  String get breakGuideEnds =>
      'Blocking comes back by itself when the time is up.';

  @override
  String get breakGuideOpen => 'Take me there';

  @override
  String levelBreakWait(String time) {
    return 'Wait before blocking can be turned off: $time';
  }

  @override
  String get levelForGentle => 'A light nudge, good to start with';

  @override
  String get levelForBalanced => 'Enough of a pause for most days';

  @override
  String get levelForStrict => 'For when you open apps without thinking';

  @override
  String get levelForLocked => 'For exams, deadlines and real breaks';

  @override
  String get breakAskTitle => 'Turn blocking off?';

  @override
  String get breakAskBody =>
      'Take a breath first. The button opens when the time is up; keep this screen open.';

  @override
  String get breakAskConfirm => 'Turn off';

  @override
  String get petTabGarden => 'Garden';

  @override
  String get petTabCloset => 'Wardrobe';

  @override
  String petAbout(String name) {
    return 'More about $name';
  }

  @override
  String get storyNew => 'New in the garden';

  @override
  String storyBlooms(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count flowers have bloomed',
      one: '1 flower has bloomed',
    );
    return '$_temp0';
  }

  @override
  String storyNext(int count, String what) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more flowers',
      one: '1 more flower',
    );
    return '$_temp0: $what';
  }

  @override
  String get storyBareTitle => 'A bare piece of land';

  @override
  String storyBareText(String name) {
    return '$name has just arrived. Each day that blooms plants one flower here, for good.';
  }

  @override
  String get storyFirstTitle => 'The first flower';

  @override
  String storyFirstText(String name) {
    return 'It stands all alone, and $name looks at it every morning.';
  }

  @override
  String get storyButterflyTitle => 'Butterflies found the way';

  @override
  String storyButterflyText(String name) {
    return 'They saw the flowers from far off. $name tries to count them.';
  }

  @override
  String get storyFenceTitle => 'A little fence';

  @override
  String storyFenceText(String name) {
    return '$name built it, so nobody steps on the flowers.';
  }

  @override
  String get storyLanternTitle => 'A lantern by the path';

  @override
  String storyLanternText(String name) {
    return 'The garden has a light of its own at night. $name can find the way home.';
  }

  @override
  String get storyTreeTitle => 'The blossom tree';

  @override
  String storyTreeText(String name) {
    return 'What $name planted on the first day is now the tallest tree here. This garden is your doing.';
  }

  @override
  String get billWeekly => 'Weekly';

  @override
  String get billMonthly => 'Monthly';

  @override
  String get billYearly => 'Yearly';

  @override
  String get billRepeat => 'Repeat';

  @override
  String billPay(String name) {
    return 'Pay $name';
  }

  @override
  String get billDeleteOne => 'Only this one';

  @override
  String get billStop => 'Stop repeating';

  @override
  String get billStopHint => 'Every coming payment and its to-do go too';

  @override
  String billStopped(String name) {
    return '$name no longer repeats';
  }

  @override
  String get muteTitle => 'Mute their notifications';

  @override
  String get muteBody =>
      'Socius only looks at which app one comes from, never at what it says.';

  @override
  String get widgetGuardSpent => 'Spent';

  @override
  String get noticesReadAll => 'Mark all as read';

  @override
  String headsUpOne(String title, String time) {
    return '“$title” is coming up at $time. I’m here if you need a hand.';
  }

  @override
  String headsUpTwo(String title, String time) {
    return 'Just a little heads-up: “$title” at $time. You’ve still got time.';
  }

  @override
  String headsUpThree(String title, String time) {
    return '“$title” at $time. Shall we get ready?';
  }

  @override
  String get settingsHeadsUp => 'A message before things are due';

  @override
  String get settingsHeadsUpHint =>
      'Your companion writes 15 minutes before a to-do and an hour before an event.';

  @override
  String aiOnNote(String name) {
    return '$name answers with Claude, an AI by Anthropic. By continuing you agree that your messages and bill photos are sent there, with the to-dos, spending, calendar and memories needed to answer. You can turn this off in Settings.';
  }

  @override
  String aiConsentTitle(String name) {
    return 'Let $name read your messages?';
  }

  @override
  String aiConsentBody(String name) {
    return 'To answer, $name uses Claude, an AI by Anthropic. Your messages and bill photos are sent there, with what is needed to answer: your to-dos, spending, calendar and what you asked $name to remember. You can turn this off in Settings.';
  }

  @override
  String get aiConsentAllow => 'Allow';

  @override
  String get settingsAiUse => 'AI answers';

  @override
  String get settingsAiUseHint =>
      'Messages I cannot read myself go to Claude by Anthropic, with what is needed to answer. Lines with @ never do. You can turn this off; the app works without it.';

  @override
  String get billOnce => 'Once';

  @override
  String billStarts(String date) {
    return 'Starts $date';
  }

  @override
  String billNext(String date) {
    return 'Next payment: $date';
  }

  @override
  String get howBlooms =>
      'Make four good choices in one day and its plant flowers. Each day grows one flower at most.';

  @override
  String get treatsHowTitle => 'How to get treats';

  @override
  String get goodItem => 'Finish something on your list';

  @override
  String get goodWalk => 'Turn back from a paused app';

  @override
  String get goodFocus => 'Finish a focus session';

  @override
  String get growToday => 'Today\'s plant';

  @override
  String growLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more good choices and it flowers.',
      one: 'One more good choice and it flowers.',
    );
    return '$_temp0';
  }

  @override
  String get growDone =>
      'It has flowered. Tomorrow brings a new seed, and a new flower.';

  @override
  String get growHow =>
      'Each of these is one step. A day grows one flower at most, so more days mean more flowers.';

  @override
  String get flowerUnknownTitle => 'A flower you have not met yet';

  @override
  String get flowerUnknownBody =>
      'Every day hides one kind of flower in its seed. Bring the day to flower and you see which. Some are rarer than others.';

  @override
  String get obPermTitle => 'What your companion needs';

  @override
  String get obPermBody =>
      'You can change this later in your phone’s settings.';

  @override
  String get permNotifyTitle => 'Reminders and alarms';

  @override
  String get permNotifyBody =>
      'Without notifications your phone cannot remind you of anything on your list. Only what you set yourself is sent.';

  @override
  String get permNotifyOff =>
      'Notifications are off. You can turn them on in your phone’s settings.';

  @override
  String get permAllow => 'Allow';

  @override
  String get permGranted => 'Allowed';

  @override
  String get cutbackTitle => 'A little less each week';

  @override
  String get cutbackIntro =>
      'Choose where you want to end up. The goal goes down one step a week, and your companion keeps watch after you get there. It is a plan for a habit, not a medical treatment.';

  @override
  String get cutbackStart => 'Start today';

  @override
  String get cutbackNeedApps => 'First choose the apps you want to cut down.';

  @override
  String get cutbackRule =>
      'A hard few days? The goal waits, or goes back one step. You never start over.';

  @override
  String get cutbackStop => 'End the plan';

  @override
  String get cutbackStopBody =>
      'Your progress in this plan will be removed. The apps stay paused as they are.';

  @override
  String get missionToday => 'Today\'s mission';

  @override
  String missionWithin(String goal) {
    return 'At most $goal on the apps you chose';
  }

  @override
  String missionLeft(String left) {
    return '$left left today';
  }

  @override
  String get missionOver =>
      'Past today\'s goal. That happens. Tomorrow brings a new mission.';

  @override
  String get missionDone => 'Done for today';

  @override
  String missionDaysDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count missions done',
      one: '1 mission done',
    );
    return '$_temp0';
  }

  @override
  String get missionHow =>
      'One mission a day. It gets a little harder over the weeks. The days need not be in a row.';

  @override
  String get giftNext => 'Next gift';

  @override
  String giftAfter(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Comes after $count missions',
      one: 'Comes after 1 mission',
    );
    return '$_temp0';
  }

  @override
  String get rewardMissionDone => 'Mission done';

  @override
  String cutbackUsual(String time) {
    return 'Over the last 7 days you used these apps about $time a day.';
  }

  @override
  String get cutbackGuess =>
      'About how long do you use these apps on a normal day?';

  @override
  String get cutbackGuessNote =>
      'A rough guess is fine. If it was too low, it is put right after three days.';

  @override
  String get cutbackTarget => 'Where you want to end up';

  @override
  String cutbackPerDay(String time) {
    return '$time a day';
  }

  @override
  String cutbackWeeks(int count, String goal) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Today\'s goal: $goal. About $count weeks to get there.',
      one: 'Today\'s goal: $goal. About 1 week to get there.',
    );
    return '$_temp0';
  }

  @override
  String cutbackFromTo(String from, String to) {
    return 'From $from down to $to a day';
  }

  @override
  String cutbackWeek(int week) {
    return 'Week $week';
  }

  @override
  String get cutbackThen =>
      'After that you keep it there. If it creeps up again, the goal takes a step back and comes down with you once more.';

  @override
  String get cutbackDown => 'Last week went well, so the goal is a step lower.';

  @override
  String get cutbackStay =>
      'Last week was mixed, so the goal stays where it is.';

  @override
  String get cutbackUp =>
      'Last week was hard, so the goal took a step back. Nothing is lost.';

  @override
  String get cutbackThere => 'You are there. Now it is about keeping it.';

  @override
  String cutbackKept(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Kept for $count weeks. Your companion goes on watching with you.',
      one: 'Kept for 1 week. Your companion goes on watching with you.',
    );
    return '$_temp0';
  }

  @override
  String get cutbackChange => 'Change the target';

  @override
  String get cutbackRough =>
      'iPhone only tells roughly how long apps were used, so the minutes here are approximate.';

  @override
  String get commandSpendExample => '4.50 coffee';

  @override
  String get commandTodoExample => 'call mum tomorrow 9am';

  @override
  String get commandHabitExample => 'read every day 9pm';

  @override
  String get commandEventExample => 'mum’s birthday May 12';

  @override
  String get commandNoteExample => 'gift idea: a blue scarf';

  @override
  String get chatHelpIntro =>
      'Start with a sign and I write it down right away, without AI:';

  @override
  String chatHelpOwn(String words) {
    return '$words work too.';
  }

  @override
  String chatNeedAmount(String example) {
    return 'How much was it? Like this: $example';
  }

  @override
  String chatNeedDay(String example) {
    return 'Which day is it? Like this: $example';
  }

  @override
  String chatNeedWords(String example) {
    return 'Write it behind the sign: $example';
  }

  @override
  String chatUnread(String text) {
    return 'I could not read “$text”.';
  }

  @override
  String get quickAddedNote => 'Added to your notes';

  @override
  String get quickEveryDay => 'every day';

  @override
  String get chatHintSigns => 'Coffee 4.50, or type @';

  @override
  String get chatSigns => 'What I can write down';
}
