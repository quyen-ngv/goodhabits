// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'Socius';

  @override
  String get todaySectionTitle => 'Сегодня';

  @override
  String todayProgress(int done, int total) {
    return 'Готово $done из $total';
  }

  @override
  String get emptyTodayTitle => 'Пока нет планов';

  @override
  String get emptyTodayBody =>
      'Добавь одно маленькое дело, которое приятнее, чем листать ленту.';

  @override
  String get addItem => 'Добавить';

  @override
  String get addItemHint => 'Что хочешь сделать?';

  @override
  String get kindTodo => 'Дело';

  @override
  String get kindHabit => 'Привычка';

  @override
  String get habitRepeatsDaily => 'Каждый день';

  @override
  String streakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дня подряд',
      many: '$count дней подряд',
      few: '$count дня подряд',
      one: '$count день подряд',
    );
    return '$_temp0';
  }

  @override
  String get delete => 'Удалить';

  @override
  String get itemDeleted => 'Удалено';

  @override
  String get loadError => 'Что-то пошло не так. Попробуй ещё раз.';

  @override
  String get retry => 'Повторить';

  @override
  String get moodSleepy => 'Запланируем что-нибудь маленькое на сегодня?';

  @override
  String get moodWaiting => 'Я тут. С чего начнём?';

  @override
  String get moodHappy => 'Здорово. Дело идёт.';

  @override
  String get moodProud => 'Всё сделано. Сегодня ты молодец.';

  @override
  String get settingsTitle => 'Настройки';

  @override
  String get language => 'Язык';

  @override
  String get languageSystem => 'Как в системе';

  @override
  String get settingsApps => 'Что открывать реже';

  @override
  String get settingsCompanionName => 'Имя компаньона';

  @override
  String get save => 'Сохранить';

  @override
  String get next => 'Далее';

  @override
  String get notNow => 'Не сейчас';

  @override
  String get getStarted => 'Начать';

  @override
  String get notesTitle => 'Заметки';

  @override
  String get notesHint => 'Быстрая заметка…';

  @override
  String get notesEmptyTitle => 'Заметок пока нет';

  @override
  String get notesEmptyBody => 'Запиши мысль, чтобы она не крутилась в голове.';

  @override
  String get summaryTitle => 'Твой день';

  @override
  String get summaryResistedLabel => 'Раз без залипания в ленте';

  @override
  String get summaryContinuedLabel => 'Раз всё же залипли';

  @override
  String get reminderAdd => 'Напоминание';

  @override
  String reminderAt(String time) {
    return 'Напомнить в $time';
  }

  @override
  String get reminderRemove => 'Убрать напоминание';

  @override
  String get reminderBody => 'Сделаем это сейчас?';

  @override
  String get reminderChannelName => 'Напоминания';

  @override
  String get onboardingWelcomeTitle => 'Знакомься, твой компаньон';

  @override
  String get onboardingWelcomeBody =>
      'Он рядом, пока ты меньше листаешь и больше занимаешься тем, что тебе важно.';

  @override
  String get onboardingNameLabel => 'Придумай имя';

  @override
  String get appsTitle => 'Какие приложения открывать реже?';

  @override
  String get appsBody => 'Компаньон вмешается, когда ты их откроешь.';

  @override
  String get appsNoneInstalled =>
      'На этом телефоне нет поддерживаемых приложений.';

  @override
  String get blockerUnsupported =>
      'На этом устройстве пока нельзя останавливать приложения.';

  @override
  String get permissionTitle => 'Разреши компаньону вмешиваться';

  @override
  String get permissionBody =>
      'Чтобы замечать, когда ты открываешь эти приложения, Socius нужны два разрешения: доступ к истории использования, чтобы знать, что открыто, и показ поверх других приложений, чтобы показать экран паузы. Он не читает то, что на экране, и ничего не покидает твой телефон.';

  @override
  String get permissionSteps =>
      'Нажми кнопку, найди Socius и включи. Вернись и нажми ещё раз для второго разрешения.';

  @override
  String get permissionOpenSettings => 'Настройки';

  @override
  String get permissionMissing =>
      'Разрешение выключено, и компаньон пока не может вмешаться.';

  @override
  String interceptTitle(String app) {
    return 'Прежде чем открыть $app…';
  }

  @override
  String get interceptSuggest => 'Может, лучше что-то из этого?';

  @override
  String get interceptNoSuggestions => 'Вдохни. Точно хочешь сейчас листать?';

  @override
  String get interceptLeave => 'Не буду';

  @override
  String interceptContinue(String app, int minutes) {
    return '$app на $minutes мин';
  }

  @override
  String interceptWait(int seconds) {
    return 'Подожди $seconds с';
  }

  @override
  String get gardenTitle => 'Твой сад';

  @override
  String gardenBloomDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дня в цвету',
      many: '$count дней в цвету',
      few: '$count дня в цвету',
      one: '$count день в цвету',
      zero: 'Цветов пока нет',
    );
    return '$_temp0';
  }

  @override
  String get flowerDaisy => 'Ромашка';

  @override
  String get flowerCosmos => 'Космея';

  @override
  String get flowerTulip => 'Тюльпан';

  @override
  String get flowerForgetMeNot => 'Незабудка';

  @override
  String get flowerSunflower => 'Подсолнух';

  @override
  String get flowerMoonflower => 'Лунный цветок';

  @override
  String seedStepsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ещё $count шага до цветка',
      many: 'Ещё $count шагов до цветка',
      few: 'Ещё $count шага до цветка',
      one: 'Ещё $count шаг до цветка',
    );
    return '$_temp0';
  }

  @override
  String get seedBloomed => 'Сегодня расцвёл';

  @override
  String get collectionTitle => 'Коллекция';

  @override
  String collectionCount(int found, int total) {
    return '$found из $total';
  }

  @override
  String get greetingMorning => 'Доброе утро';

  @override
  String get greetingDay => 'Добрый день';

  @override
  String get greetingEvening => 'Добрый вечер';

  @override
  String get composerHint => 'Дело или привычка…';

  @override
  String get editItem => 'Изменить';

  @override
  String get saveItem => 'Сохранить';

  @override
  String get iconLabel => 'Значок';

  @override
  String get ideasLabel => 'Быстрые идеи';

  @override
  String get presetWater => 'Пить воду';

  @override
  String get presetRead => 'Читать 10 минут';

  @override
  String get presetWalk => 'Прогуляться';

  @override
  String get presetCalm => 'Подышать 5 минут';

  @override
  String get presetSleep => 'В кровати к 23:00';

  @override
  String get presetPhone => '30 минут без телефона';

  @override
  String get appsChoose => 'Выбрать приложения';

  @override
  String appsChosenCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Выбрано приложений и групп: $count',
      one: 'Выбрано: 1 приложение или группа',
      zero: 'Пока ничего не выбрано',
    );
    return '$_temp0';
  }

  @override
  String get appsSystemPickerBody =>
      'iPhone попросит доступ к «Экранному времени» и покажет свой список. Socius узнает только, сколько выбрано, но не что именно.';

  @override
  String get screenTimeDenied =>
      'Доступ к «Экранному времени» выключен, и компаньон пока не может вмешаться. Нажми «Выбрать приложения», чтобы разрешить.';

  @override
  String get interceptTitleGeneric => 'Прежде чем листать…';

  @override
  String interceptPassGranted(int minutes) {
    return 'Открыто на $minutes мин. Вернись туда, когда захочешь.';
  }

  @override
  String get shieldSeeList => 'Мой список';

  @override
  String get shieldOpenAnyway => 'Всё равно открыть';

  @override
  String shieldWaitHint(String seconds, String minutes) {
    return 'Вдохни. Нажми снова через $seconds с, чтобы открыть на $minutes мин.';
  }

  @override
  String get shieldNudgeTitle => 'Твой список ждёт';

  @override
  String get shieldNudgeBody => 'Отлично. Нажми и выбери дело на сегодня.';

  @override
  String chatOpen(String name) {
    return 'Чат с $name';
  }

  @override
  String get chatBack => 'К сегодня';

  @override
  String get chatSend => 'Отправить';

  @override
  String get chatClear => 'Очистить чат';

  @override
  String chatEmptyTitle(String name) {
    return 'Привет, я $name';
  }

  @override
  String get chatEmptyBody =>
      'Скажи, что записать. Нажми на строку, чтобы начать:';

  @override
  String get chatStarterPlan => 'Спланируй мой день';

  @override
  String get chatStarterUrge => 'Тянет полистать';

  @override
  String get chatStarterCheer => 'Как мои успехи?';

  @override
  String chatThinking(String name) {
    return '$name думает';
  }

  @override
  String get chatErrorNetwork =>
      'Не получилось ответить. Проверь связь и попробуй ещё раз.';

  @override
  String get chatErrorKey =>
      'ИИ-сервер отказал. Проверь адрес сервера в настройках.';

  @override
  String get chatOfflineReply =>
      'Не получилось понять. Введи @, чтобы увидеть, что я могу записать, или добавь это в список:';

  @override
  String get chatOfferAdd => 'Добавить в дела';

  @override
  String chatActionAdded(String title) {
    return 'Добавлено: $title';
  }

  @override
  String chatActionDone(String title) {
    return 'Сделано: $title';
  }

  @override
  String chatActionNote(String title) {
    return 'Заметка сохранена: $title';
  }

  @override
  String get chatPlanEmpty =>
      'Список пуст. Назови одно маленькое дело вместо ленты, и я его добавлю.';

  @override
  String get chatPlanIntro => 'Вот что ещё осталось на сегодня:';

  @override
  String chatPlanFirst(String title) {
    return 'Начни с «$title». Всего две первые минуты.';
  }

  @override
  String get chatUrgeIntro =>
      'Эта тяга пройдёт за пару минут. Сделай один медленный выдох.';

  @override
  String chatUrgeTask(String title) {
    return 'А потом удели две минуты делу «$title».';
  }

  @override
  String chatCheerLevel(int level, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'серия — $days дня',
      many: 'серия — $days дней',
      few: 'серия — $days дня',
      one: 'серия — $days день',
      zero: 'и сегодня можно начать новую серию',
    );
    return 'У тебя уровень $level, $_temp0.';
  }

  @override
  String levelShort(int level) {
    return 'Ур. $level';
  }

  @override
  String get levelRankSeed => 'Семечко';

  @override
  String get levelRankSprout => 'Росток';

  @override
  String get levelRankBud => 'Бутон';

  @override
  String get levelRankGardener => 'Садовник';

  @override
  String get levelRankKeeper => 'Хранитель леса';

  @override
  String xpGain(int xp) {
    return '+$xp XP';
  }

  @override
  String levelUp(int level) {
    return 'Уровень $level!';
  }

  @override
  String get settingsAiTitle => 'ИИ-компаньон';

  @override
  String get settingsAiHelp =>
      'Данные хранятся на этом устройстве. Чтобы ответить, на этот сервер уходят твои сообщения и то, что нужно знать компаньону.';

  @override
  String petOpen(String name) {
    return 'Дом: $name';
  }

  @override
  String get petFeed => 'Угостить';

  @override
  String petTreats(int count) {
    return 'Лакомства: $count';
  }

  @override
  String get petSectionCharacter => 'Персонаж';

  @override
  String get petSectionOutfit => 'Наряд';

  @override
  String get petSectionHome => 'Домик';

  @override
  String get petNone => 'Нет';

  @override
  String get petKindPebble => 'Камушек';

  @override
  String get petKindCat => 'Котик';

  @override
  String get petKindBunny => 'Зайчик';

  @override
  String get petKindBear => 'Мишка';

  @override
  String get petKindChick => 'Цыплёнок';

  @override
  String get accScarf => 'Шарф';

  @override
  String get accBowTie => 'Бабочка';

  @override
  String get accGlasses => 'Очки';

  @override
  String get accRibbon => 'Бантик';

  @override
  String get accCrown => 'Корона';

  @override
  String get accPartyHat => 'Колпак';

  @override
  String get homeTent => 'Палатка';

  @override
  String get homeMushroom => 'Домик-гриб';

  @override
  String get homeCabin => 'Избушка';

  @override
  String missionItemsDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Сделай $count дела',
      many: 'Сделай $count дел',
      few: 'Сделай $count дела',
      one: 'Сделай $count дело',
    );
    return '$_temp0';
  }

  @override
  String rewardTreats(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count лакомства',
      many: '$count лакомств',
      few: '$count лакомства',
      one: '$count лакомство',
    );
    return '$_temp0';
  }

  @override
  String interceptAttempt(int count) {
    return 'Попытка $count за сегодня';
  }

  @override
  String interceptLate(String name) {
    return 'Уже поздно. $name идёт спать, и тебе бы тоже.';
  }

  @override
  String get breatheIn => 'Вдох';

  @override
  String get breatheOut => 'Выдох';

  @override
  String petSleeping(String name) {
    return '$name спит. До завтра.';
  }

  @override
  String get appsSearch => 'Поиск приложений';

  @override
  String get appsSectionTempting => 'Тут легко залипнуть';

  @override
  String get appsSectionAll => 'Остальные приложения';

  @override
  String appsGuarding(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Под охраной: $count',
    );
    return '$_temp0';
  }

  @override
  String get appsNoMatch => 'Приложение не найдено.';

  @override
  String widgetOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Осталось: $count дела',
      many: 'Осталось: $count дел',
      few: 'Осталось: $count дела',
      one: 'Осталось: $count дело',
    );
    return '$_temp0';
  }

  @override
  String get widgetAllDone => 'На сегодня всё';

  @override
  String get widgetEmpty => 'Пока нет планов';

  @override
  String get widgetAddHint => 'Нажми и добавь одно дело.';

  @override
  String get widgetRest => 'Пора отдохнуть. Телефон подождёт.';

  @override
  String widgetWalked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Сегодня $count отказа от ленты',
      many: 'Сегодня $count отказов от ленты',
      few: 'Сегодня $count отказа от ленты',
      one: 'Сегодня $count отказ от ленты',
    );
    return '$_temp0';
  }

  @override
  String passTitle(String name) {
    return '$name следит за временем';
  }

  @override
  String passBody(String name) {
    return 'Когда время выйдет, $name вернётся.';
  }

  @override
  String get passChannel => 'Отсчёт после открытия';

  @override
  String get petKindPuppy => 'Щенок';

  @override
  String get petKindFox => 'Лисёнок';

  @override
  String get petKindPenguin => 'Пингвин';

  @override
  String get petKindAxolotl => 'Аксолотль';

  @override
  String get petKindCloud => 'Облачко';

  @override
  String get petKindGhost => 'Призрак';

  @override
  String get petKindDrop => 'Капелька';

  @override
  String get obEggTitle => 'Выбери яйцо';

  @override
  String get obEggBody =>
      'Из каждого вылупится свой друг. Поменять можно когда угодно.';

  @override
  String get obEggCta => 'Высиживаем';

  @override
  String get obHatchTap => 'Нажми на яйцо';

  @override
  String obHatched(String kind) {
    return 'Встречай: $kind!';
  }

  @override
  String get obFocusAsk => 'На что хочется больше времени?';

  @override
  String get obFocusBody => 'Выбирай сколько угодно.';

  @override
  String get obAreaSleep => 'Хороший сон';

  @override
  String get obAreaMove => 'Движение';

  @override
  String get obAreaLearn => 'Чтение и учёба';

  @override
  String get obAreaFocus => 'Работа без отвлечений';

  @override
  String get obAreaPeople => 'Близкие люди';

  @override
  String get obAreaRest => 'Отдых и покой';

  @override
  String get obPlanTitle => 'Маленький план для начала';

  @override
  String get obPlanBody =>
      'Специально крошечный. Сними галочку с лишнего, изменить можно всегда.';

  @override
  String get obHabitWater => 'Выпить стакан воды';

  @override
  String get obHabitSleep => 'Убрать телефон перед сном';

  @override
  String get obHabitMove => 'Гулять 10 минут';

  @override
  String get obHabitLearn => 'Прочитать 10 страниц';

  @override
  String get obHabitFocus => '25 минут работы без отвлечений';

  @override
  String get obHabitPeople => 'Написать близкому человеку';

  @override
  String get obHabitRest => 'Минуту медленно подышать';

  @override
  String obReadyTitle(String name) {
    return '$name уже тут';
  }

  @override
  String obReadyBody(String name) {
    return '$name не будет слать уведомления, чтобы тебя вернуть. Появляется, только когда ты открываешь выбранные приложения.';
  }

  @override
  String get settingsTheme => 'Оформление';

  @override
  String get themeSystem => 'Системное';

  @override
  String get themeLight => 'Светлое';

  @override
  String get themeDark => 'Тёмное';

  @override
  String get settingsCompanion => 'Компаньон';

  @override
  String get settingsChangeLook => 'Персонаж, наряды и домик';

  @override
  String get settingsAiServer => 'Адрес сервера';

  @override
  String memoriesTitle(String name) {
    return 'Что помнит $name';
  }

  @override
  String get memoriesEmpty =>
      'Пока пусто. Здесь появится то, чем ты делишься в чате, и всё это можно удалить.';

  @override
  String chatActionExpense(String title) {
    return 'Трата записана: $title';
  }

  @override
  String chatActionUpdated(String title) {
    return 'Изменено: $title';
  }

  @override
  String chatActionDeleted(String title) {
    return 'Удалено: $title';
  }

  @override
  String chatActionRemembered(String title) {
    return 'Запомнено: $title';
  }

  @override
  String chatActionForgot(String title) {
    return 'Забыто: $title';
  }

  @override
  String get spendingTitle => 'Траты';

  @override
  String get spendingToday => 'Потрачено сегодня';

  @override
  String get spendingHint => 'кофе 150';

  @override
  String get spendingAdd => 'Записать трату';

  @override
  String get spendingNeedAmount => 'Напиши, что это и сколько';

  @override
  String get spendingEmptyTitle => 'В этом месяце записей нет';

  @override
  String get spendingEmptyBody =>
      'Напиши одной строкой, что купили и за сколько.';

  @override
  String get catFood => 'Еда и напитки';

  @override
  String get catTransport => 'Транспорт';

  @override
  String get catShopping => 'Покупки';

  @override
  String get catBills => 'Счета';

  @override
  String get catFun => 'Досуг';

  @override
  String get catHealth => 'Здоровье';

  @override
  String get catOther => 'Другое';

  @override
  String get walletTitle => 'Кошелёк';

  @override
  String get walletEmptyTitle => 'В кошельке пока пусто';

  @override
  String get walletEmptyBody =>
      'Храни здесь фото документов, билетов или записок и находи их по названию.';

  @override
  String get walletCamera => 'Сделать фото';

  @override
  String get walletGallery => 'Выбрать фото';

  @override
  String get walletNameLabel => 'Назови это фото';

  @override
  String get walletNameHint => 'Паспорт, разворот';

  @override
  String get walletSearch => 'Поиск по названию';

  @override
  String get walletDeleteQuestion =>
      'Удалить это фото из кошелька? Вернуть его не получится.';

  @override
  String get walletPrivate =>
      'Фото остаются в приложении на этом телефоне. Они никогда не отправляются ИИ.';

  @override
  String get sectionToday => 'Сегодня';

  @override
  String get tagTodo => 'Дело';

  @override
  String get voiceStart => 'Сказать';

  @override
  String get voiceListening => 'Слушаю…';

  @override
  String get voiceTapToSpeak => 'Нажми на микрофон и говори';

  @override
  String get voiceAutoSend => 'Отправится само, когда ты замолчишь';

  @override
  String get voiceStop => 'Не слушать';

  @override
  String get voiceUnavailable =>
      'Голосовой ввод недоступен. Проверь доступ к микрофону.';

  @override
  String get settingsCurrency => 'Валюта';

  @override
  String get settingsCalendar => 'Календарь';

  @override
  String get settingsLunar => 'Показывать лунную дату';

  @override
  String lunarDate(int day, String month) {
    return '$day/$month по лунному';
  }

  @override
  String lunarLeapMonth(int month) {
    return '$month (високосн.)';
  }

  @override
  String get expensePhotoAdd => 'Добавить фото';

  @override
  String get expensePhotoRemove => 'Убрать фото';

  @override
  String get expenseScan => 'Сканировать чек';

  @override
  String get expenseScanning => 'Читаю чек…';

  @override
  String get expenseScanFailed =>
      'Не удалось прочитать сумму. Введи её вручную.';

  @override
  String get expenseScanNoServer =>
      'Для сканирования нужен ИИ-компаньон. Подключи его в настройках.';

  @override
  String get expenseScanError => 'Нет связи с ИИ. Фото всё равно прикреплено.';

  @override
  String get spendingDayEmpty => 'трат нет';

  @override
  String get composerShortcuts => 'Быстрые действия';

  @override
  String get chatNewDay => 'Сегодня · каждый день новый чат';

  @override
  String get voiceNoSpeech => 'Ничего не слышно. Попробуй ещё раз.';

  @override
  String get voiceNoPermission =>
      'Нет доступа к микрофону. Включи его в настройках телефона.';

  @override
  String get voiceLanguage =>
      'На этом телефоне пока нет распознавания речи для этого языка.';

  @override
  String get voiceNetwork => 'Для распознавания речи нужна сеть.';

  @override
  String get walletCardLocal => 'Только на этом телефоне';

  @override
  String get settingsScene => 'Пейзаж';

  @override
  String get sceneAuto => 'Авто';

  @override
  String get sceneHills => 'Зелёные холмы';

  @override
  String get sceneRice => 'Рисовые поля';

  @override
  String get sceneBeach => 'Пляж';

  @override
  String get sceneMountains => 'Горы';

  @override
  String get sceneCity => 'Город';

  @override
  String walletCardKeeper(String name) {
    return 'Хранитель: $name';
  }

  @override
  String walletCardCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count фото',
      one: '1 фото',
      zero: 'Фото пока нет',
    );
    return '$_temp0';
  }

  @override
  String get summaryMinutesLabel => 'минут в приложениях';

  @override
  String get alarmChip => 'Будильник';

  @override
  String get alarmBody => 'Звонит, пока не выполнено выбранное ниже.';

  @override
  String get alarmChannelName => 'Будильники';

  @override
  String get alarmDone => 'С пробуждением. Молодец!';

  @override
  String get alarmContinue => 'Начать день';

  @override
  String get alarmWrong => 'Не то. Попробуйте ещё раз.';

  @override
  String get repeatEveryDay => 'Каждый день';

  @override
  String get repeatRestDays => 'Нажми на дату, чтобы отдохнуть';

  @override
  String get focusTitle => 'Фокус';

  @override
  String get focusStart => 'Старт';

  @override
  String get focusStop => 'Стоп';

  @override
  String get focusStopQuestion => 'Остановить сессию?';

  @override
  String get focusAgain => 'Ещё раз';

  @override
  String get focusLeftTitle => 'Сессия прервалась';

  @override
  String get focusPrinciple =>
      'Если уйти в другое приложение дольше чем на 15 секунд, сессия прервётся. Блокировать телефон можно. Приложения на паузе закрыты до конца.';

  @override
  String interceptWaitClock(String time) {
    return 'Подожди $time';
  }

  @override
  String interceptMinutes(int minutes) {
    return '$minutes мин';
  }

  @override
  String alarmHint(int count) {
    return 'Верных ответов, чтобы выключить звонок: $count';
  }

  @override
  String repeatRestCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дня отдыха',
      many: '$count дней отдыха',
      few: '$count дня отдыха',
      one: '$count день отдыха',
    );
    return '$_temp0';
  }

  @override
  String focusMinutes(int minutes) {
    return '$minutes мин';
  }

  @override
  String focusDoneTitle(int minutes) {
    return 'Минут фокуса: $minutes. Готово';
  }

  @override
  String focusToday(int sessions, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      sessions,
      locale: localeName,
      other: '$sessions сессии',
      many: '$sessions сессий',
      few: '$sessions сессии',
      one: '$sessions сессия',
    );
    return 'Сегодня: $_temp0 · $minutes мин';
  }

  @override
  String get awakeTitle => 'Уже не спишь?';

  @override
  String get awakeBody =>
      'Нажми, чтобы подтвердить. Иначе будильник зазвонит снова через 2 минуты.';

  @override
  String get awakeAction => 'Не сплю';

  @override
  String get alarmTest => 'Попробовать';

  @override
  String get alarmTestBanner => 'Просто проба · ничего не звонит';

  @override
  String get alarmEmergency => 'Экстренно: держи 5 секунд';

  @override
  String get alarmAskLater => 'Через 5 минут спрошу, точно ли ты не спишь.';

  @override
  String get settingsLimits => 'Лимиты и будильники';

  @override
  String get settingsOpenLimit =>
      'Сколько раз в день можно открывать приложения на паузе';

  @override
  String get settingsOpenLimitOff => 'Без лимита';

  @override
  String get settingsAskAwake => 'Переспрашивать после будильника';

  @override
  String get settingsAskAwakeHint =>
      'Через 5 минут: «Уже не спишь?» Без ответа будильник зазвонит ещё раз.';

  @override
  String interceptTimeUp(int minutes) {
    return 'Время вышло: $minutes мин';
  }

  @override
  String interceptLimitReached(int count) {
    return 'Сегодня открыто $count раз — это твой лимит. До завтра.';
  }

  @override
  String get interceptFocusing => 'Идёт фокус-сессия';

  @override
  String get interceptFocusTitle => 'Приложение откроется после сессии';

  @override
  String get interceptBackToFocus => 'Вернуться к фокусу';

  @override
  String get calendarTitle => 'Календарь';

  @override
  String get calendarAdd => 'Добавить памятный день';

  @override
  String get calendarUpcoming => 'Скоро';

  @override
  String get calendarNothing =>
      'Пока пусто. Нажми +, чтобы добавить памятный день.';

  @override
  String get calendarNoJournal => 'В этот день ничего не записано.';

  @override
  String calendarSpent(String amount) {
    return 'Потрачено $amount';
  }

  @override
  String calendarFocus(int minutes) {
    return '$minutes мин фокуса';
  }

  @override
  String get eventTitleHint => 'Что это? День памяти дедушки, день рождения…';

  @override
  String get eventSolar => 'Солнечный';

  @override
  String get eventLunar => 'Лунный';

  @override
  String get eventDay => 'День';

  @override
  String get eventMonth => 'Месяц';

  @override
  String get eventYearly => 'Каждый год';

  @override
  String get eventRemind => 'Напомнить';

  @override
  String get eventRemindOnDay => 'В этот день';

  @override
  String eventRemindDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'За $days дня',
      many: 'За $days дней',
      few: 'За $days дня',
      one: 'За $days день',
    );
    return '$_temp0';
  }

  @override
  String get eventTime => 'Время';

  @override
  String get eventToday => 'Сегодня';

  @override
  String get eventTomorrow => 'Завтра';

  @override
  String eventInDays(int days) {
    return 'через $days дн.';
  }

  @override
  String chatActionEvent(String label) {
    return 'В календаре: $label';
  }

  @override
  String interceptEmergency(int left) {
    String _temp0 = intl.Intl.pluralLogic(
      left,
      locale: localeName,
      other: 'Экстренно · сегодня осталось: $left',
      one: 'Экстренно · сегодня остался 1',
    );
    return '$_temp0';
  }

  @override
  String get interceptEmergencyTitle => 'Использовать экстренный пропуск?';

  @override
  String interceptEmergencyBody(int minutes, int left) {
    return 'Экстренных пропусков на сегодня: $left. Откроется сразу на $minutes мин.';
  }

  @override
  String get interceptEmergencyConfirm => 'Открыть сейчас';

  @override
  String interceptOpenShort(int minutes) {
    return 'Открыть: $minutes мин';
  }

  @override
  String get interceptEmergencyAdvice =>
      'Это правда срочно? Почти всё может подождать пять минут.|Каждый обход делает следующий проще. Не вводи это в привычку.|Эта пауза стоит не просто так. Не пропускай без нужды.|Завтра ты скажешь себе спасибо за ожидание.|Эта дверь для настоящих срочных случаев, а не от скуки.|Лучше подожди: это быстрее, чем кажется.';

  @override
  String get settingsStrictness => 'Строгость';

  @override
  String settingsStrictnessHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count экстренного пропуска в день открывают приложение сразу.',
      many: '$count экстренных пропусков в день открывают приложение сразу.',
      few: '$count экстренных пропуска в день открывают приложение сразу.',
      one: '$count экстренный пропуск в день открывает приложение сразу.',
      zero: 'Без экстренных пропусков: ждать придётся всегда.',
    );
    return '$_temp0';
  }

  @override
  String get strictnessGentle => 'Мягко';

  @override
  String get strictnessBalanced => 'Умеренно';

  @override
  String get strictnessStrict => 'Строго';

  @override
  String get strictnessLocked => 'Под замком';

  @override
  String get undo => 'Отменить';

  @override
  String deleteQuestion(String title) {
    return 'Удалить «$title»?';
  }

  @override
  String eventDeleted(String title) {
    return 'Удалено: «$title»';
  }

  @override
  String get calendarAddToDay => 'Добавить на этот день';

  @override
  String get calendarHoldHint => 'Удерживай день, чтобы что-то добавить';

  @override
  String get eventTitleLabel => 'Название';

  @override
  String get eventYear => 'Год';

  @override
  String get eventAllDay => 'Весь день';

  @override
  String get eventOtherTime => 'Другое';

  @override
  String get eventPassed => 'Этот день уже прошёл';

  @override
  String get eventPresetMemorial => 'День памяти';

  @override
  String get eventPresetBirthday => 'День рождения';

  @override
  String get eventPresetAnniversary => 'Годовщина';

  @override
  String get eventPresetAppointment => 'Встреча';

  @override
  String get walletScreenTitle => 'Кошелёк';

  @override
  String get walletMoneyTab => 'Деньги';

  @override
  String get walletPapersTab => 'Документы';

  @override
  String get chatMenu => 'Меню чата';

  @override
  String get chatHistory => 'Прошлые чаты';

  @override
  String get chatHistoryEmpty =>
      'Прошлых чатов пока нет. С завтрашнего дня чат каждого дня будет храниться здесь.';

  @override
  String get chatSettings => 'Настройки';

  @override
  String get walletEditPhoto => 'Обрезать и повернуть';

  @override
  String get chatThinkingWords =>
      'Думаю|Размышляю|Стряпаю|Обмозговываю|Завариваю|Помешиваю|Кумекаю|Копаюсь|Томлю на огне|Соединяю точки';

  @override
  String get walletLocked => 'Документы закрыты';

  @override
  String get walletUnlock => 'Открыть';

  @override
  String get walletUnlockTitle => 'Открой свои документы';

  @override
  String get voiceMute => 'Не читать вслух';

  @override
  String get voiceUnmute => 'Читать ответы вслух';

  @override
  String get tourDay => 'Твой день';

  @override
  String get tourDayBody => 'Дела и маленькие привычки в одном списке.';

  @override
  String get tourScroll => 'Меньше ленты';

  @override
  String get tourScrollBody => 'Пауза перед приложениями, что съедают время.';

  @override
  String get tourMoney => 'Деньги и даты';

  @override
  String get tourMoneyBody => 'Записывай траты. Не пропускай важные дни.';

  @override
  String get tourChat => 'Хватит одной строки';

  @override
  String get tourChatBody =>
      'Напишите или скажите «кофе 300 руб» или «позвонить маме в 9», и всё на месте.';

  @override
  String obTrialTitle(int days) {
    return '$days дн. всё открыто';
  }

  @override
  String get obTrialBody => 'Без карты. Само ничего не спишется.';

  @override
  String obTrialCta(int days) {
    return 'Начать: $days дн. бесплатно';
  }

  @override
  String obTrialThen(String price) {
    return 'Потом от $price в месяц. Тарифы';
  }

  @override
  String get trialToday => 'Сегодня';

  @override
  String get trialTodayBody => 'Всё открыто.';

  @override
  String trialDay(int day) {
    return 'День $day';
  }

  @override
  String get trialNoteBody => 'Тихая заметка в приложении. Без уведомлений.';

  @override
  String get trialEndBody => 'Выбери тариф, чтобы продолжить, или остановись.';

  @override
  String get planTitle => 'Твой тариф';

  @override
  String get planPro => 'Socius Pro';

  @override
  String get planProBody => 'Спасибо. Всё открыто.';

  @override
  String planTrialLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Осталось $count бесплатного дня',
      many: 'Осталось $count бесплатных дней',
      few: 'Осталось $count бесплатных дня',
      one: 'Остался $count бесплатный день',
      zero: 'Бесплатные дни кончились',
    );
    return '$_temp0';
  }

  @override
  String get planTrialBody =>
      'До тех пор всё открыто. Тариф можно выбрать когда угодно.';

  @override
  String get planTrialOver => 'Бесплатные дни кончились';

  @override
  String planTrialOverBody(String name) {
    return 'Всё, что вы сохранили, по-прежнему можно смотреть. Выберите план, чтобы добавлять новое и вернуть $name на стражу ваших приложений.';
  }

  @override
  String get planYearly => 'На год';

  @override
  String get planMonthly => 'На месяц';

  @override
  String planPerYear(String price) {
    return '$price в год';
  }

  @override
  String planPerMonth(String price) {
    return '$price в месяц';
  }

  @override
  String planSave(int percent) {
    return 'Выгода $percent%';
  }

  @override
  String get planContinueYearly => 'Оформить на год';

  @override
  String get planContinueMonthly => 'Оформить на месяц';

  @override
  String get planRenewNote =>
      'Продлевается, пока не отменишь. Отменить можно в магазине.';

  @override
  String get planRestore => 'Восстановить покупки';

  @override
  String get planRestoreNone => 'На этом аккаунте покупок не найдено.';

  @override
  String get planStoreUnavailable => 'Магазин сейчас недоступен.';

  @override
  String get planFailed => 'Покупка не прошла. Деньги не списаны.';

  @override
  String get planSeePlans => 'Тарифы';

  @override
  String get quickNoticeTitle => 'Быстрая заметка';

  @override
  String get quickNoticeBody =>
      'Напишите «кофе 300 руб» или «позвонить маме завтра в 9»';

  @override
  String get quickNoticeAction => 'Написать';

  @override
  String get quickNoticeHint => 'Трата или дело';

  @override
  String get settingsQuickNotice => 'Быстрая заметка в уведомлениях';

  @override
  String get settingsQuickNoticeHint =>
      'Тихая закреплённая строка, чтобы записать трату или дело, не открывая приложение.';

  @override
  String get chatQuickNoted => 'Записано.';

  @override
  String get settingsGeneral => 'Общее';

  @override
  String get settingsLook => 'Вид';

  @override
  String get itemDay => 'День';

  @override
  String get chatQuickKept =>
      'Сейчас не получается выйти в сеть. Я это сохранил и посмотрю, как только вернусь.';

  @override
  String levelOpens(int count) {
    return 'Открытий в день: $count';
  }

  @override
  String get levelOpensNone => 'Открытий в день: без лимита';

  @override
  String levelFirstWait(String time) {
    return 'Первое ожидание: $time';
  }

  @override
  String levelPasses(int count) {
    return 'Срочных открытий в день: $count';
  }

  @override
  String get levelWaitGrows => 'Каждое открытие удлиняет следующее ожидание.';

  @override
  String dodgeRemoveWarning(String app) {
    return '$app убрано из списка. Если вернуть в течение суток, ожидание удвоится.';
  }

  @override
  String dodgeCaught(String app, int factor) {
    return '$app снова в списке после перерыва. Ожидание ×$factor на 24 часа.';
  }

  @override
  String interceptPenalty(int factor) {
    return 'Ожидание сейчас ×$factor: приложение убрали из списка и вернули обратно.';
  }

  @override
  String get noticesTitle => 'Уведомления';

  @override
  String get noticesEmpty => 'Пока ничего нового.';

  @override
  String get noticesClear => 'Очистить всё';

  @override
  String noticeDodgeTitle(int factor) {
    return 'Ожидание ×$factor';
  }

  @override
  String noticeDodgeBody(String app) {
    return '$app убрали из списка и вернули обратно. Ожидание будет дольше 24 часа.';
  }

  @override
  String get noticeQuickImportedTitle => 'Сохранено из уведомления';

  @override
  String get noticeQuickReviewedTitle => 'Офлайн-записи проверены';

  @override
  String noticeLines(int count) {
    return 'Строк: $count';
  }

  @override
  String get appsHistory => 'История списка';

  @override
  String appsHistoryAdded(String app) {
    return '$app: добавлено';
  }

  @override
  String appsHistoryRemoved(String app) {
    return '$app: убрано';
  }

  @override
  String appsHistoryCount(int count) {
    return 'Приложений на паузе стало $count';
  }

  @override
  String get itemLate => 'Просрочено';

  @override
  String get todayDone => 'Готово';

  @override
  String get appsGuardingNone => 'Приложения ещё не выбраны';

  @override
  String get appsGuardingHint =>
      'Включите приложения, на которые уходит время. Они появятся здесь; нажмите на одно, чтобы убрать.';

  @override
  String get settingsSounds => 'Звуки';

  @override
  String get planHeroTitle => 'Верните себе время, которое забирают соцсети';

  @override
  String get planHeroPause =>
      'Пауза перед каждым открытием: вы решаете сами, а не заходите по привычке';

  @override
  String get planHeroLimit =>
      'Дневной лимит открытий, и ожидание с каждым разом дольше';

  @override
  String get planHeroLevels => 'Четыре уровня строгости, от мягкого до замка';

  @override
  String get planStatWalks => 'раз вы удержались';

  @override
  String get planStatQuiet => 'дней без ленты';

  @override
  String get planAlso =>
      'Также внутри: дела, привычки, расходы, календарь и заметки.';

  @override
  String get chatErrorLimit =>
      'Ответы ИИ пока закончились. Строки с @ работают по-прежнему.';

  @override
  String get chatErrorLimitPlans => 'Тарифы с большим лимитом';

  @override
  String get chatErrorEmpty =>
      'У меня не получилось ответить. Попробуйте сказать иначе.';

  @override
  String get expenseNote => 'На что';

  @override
  String get expenseAmount => 'Сумма';

  @override
  String get planPending =>
      'Платёж ожидает подтверждения. Pro откроется сам, как только он пройдёт.';

  @override
  String get planLoading => 'Получаем цены из магазина…';

  @override
  String get planPricesFailed =>
      'Не удалось загрузить цены. Проверьте соединение и попробуйте ещё раз.';

  @override
  String get planRetry => 'Повторить';

  @override
  String get planTerms => 'Условия';

  @override
  String get planPrivacy => 'Конфиденциальность';

  @override
  String get planManage => 'Управлять подпиской или отменить';

  @override
  String planStartFree(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Начать $n бесплатных дня',
      many: 'Начать $n бесплатных дней',
      few: 'Начать $n бесплатных дня',
      one: 'Начать $n бесплатный день',
    );
    return '$_temp0';
  }

  @override
  String get planPopular => 'Выбирают чаще';

  @override
  String planNoteTrial(int n, String date, String price) {
    return '$n дн. бесплатно. Первое списание $date: $price. Продлевается, пока вы не отмените. Отменить можно в магазине в любой момент.';
  }

  @override
  String planNoteNow(String price) {
    return 'Первое списание сегодня: $price. Продлевается, пока вы не отмените. Отменить можно в магазине в любой момент.';
  }

  @override
  String get planSoFar => 'Что уже получилось';

  @override
  String get planStatDone => 'дел сделано';

  @override
  String get planStatBlooms => 'дней с цветком';

  @override
  String obOfferTitleApps(String name, String apps) {
    return '$name поможет меньше листать $apps и каждый день успевать важное';
  }

  @override
  String obOfferTitle(String name) {
    return '$name поможет меньше листать ленту и каждый день успевать важное';
  }

  @override
  String obOfferTwo(String first, String second) {
    return '$first и $second';
  }

  @override
  String get obOfferFree => 'Сегодня: бесплатно';

  @override
  String obOfferCharge(String date) {
    return '$date: первое списание';
  }

  @override
  String obOfferNote(int day) {
    return 'День $day: напоминание в приложении';
  }

  @override
  String obOfferChoose(int day) {
    return 'День $day: выберите тариф или остановитесь';
  }

  @override
  String get alarmMissionTitle => 'Как выключить';

  @override
  String get alarmMissionBody =>
      'Выберите, что нужно сделать, чтобы будильник замолчал. Если головоломки не для вас, возьмите простой вариант.';

  @override
  String get missionHold => 'Удерживать';

  @override
  String missionHoldBody(int seconds) {
    return 'Удерживайте большую кнопку $seconds с. Думать не нужно.';
  }

  @override
  String get missionShake => 'Встряхнуть телефон';

  @override
  String missionShakeBody(int count) {
    return 'Встряхните $count раз(а).';
  }

  @override
  String get missionSteps => 'Пройтись';

  @override
  String missionStepsBody(int count) {
    return 'Сделайте $count шагов с телефоном в руке.';
  }

  @override
  String get missionMatch => 'Найти картинку';

  @override
  String missionMatchBody(int count) {
    return 'Нажимайте на такую же картинку, раз: $count. Без цифр и слов.';
  }

  @override
  String get missionMath => 'Примеры';

  @override
  String missionMathBody(int count) {
    return 'Решите примеры ($count). Выберите сложность.';
  }

  @override
  String get missionMathEasy => 'Легко';

  @override
  String get missionMathMedium => 'Средне';

  @override
  String get missionMathHard => 'Сложно';

  @override
  String get missionScan => 'Сканировать код';

  @override
  String get missionScanBody =>
      'Отсканируйте выбранный штрихкод или QR-код, например на зубной пасте. Работает без интернета.';

  @override
  String get missionScanChoose => 'Выбрать код';

  @override
  String get missionScanChange => 'Изменить код';

  @override
  String get missionScanSaved => 'Код сохранён';

  @override
  String get missionScanPrompt =>
      'Наведите камеру на штрихкод или QR-код, который хотите использовать.';

  @override
  String get missionScanNoCamera =>
      'Камера недоступна. Разрешите доступ в настройках телефона или выберите другой способ.';

  @override
  String get missionTry => 'Попробовать';

  @override
  String get alarmHoldButton => 'Удерживайте, чтобы выключить';

  @override
  String get alarmHoldHint => 'Не отпускайте кнопку, пока круг не заполнится';

  @override
  String get alarmShakeHint => 'Встряхивайте телефон';

  @override
  String get alarmStepsHint => 'Встаньте и пройдитесь';

  @override
  String get alarmMatchHint => 'Нажмите на такую же картинку';

  @override
  String get alarmScanHint => 'Отсканируйте выбранный код';

  @override
  String get alarmScanWrong => 'Это другой код';

  @override
  String get alarmCantDo => 'Сейчас не получается';

  @override
  String get alarmFallback => 'Заменено на поиск картинок.';

  @override
  String get alarmEased => 'Сделали чуть проще.';

  @override
  String alarmCount(int done, int total) {
    return '$done из $total';
  }

  @override
  String get alarmRepeatNote =>
      'На этом iPhone будильник напоминает несколько раз подряд, а не звонит без конца.';

  @override
  String get settingsAlarmMission => 'Выключение будильника';

  @override
  String get wakeTitle => 'Подъём';

  @override
  String wakeStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дня подряд подъём вовремя',
      many: '$count дней подряд подъём вовремя',
      few: '$count дня подряд подъём вовремя',
      one: '$count день подряд подъём вовремя',
      zero: 'Пока нет дней с подъёмом вовремя',
    );
    return '$_temp0';
  }

  @override
  String get wakeEmpty => 'Здесь появятся будильники, на которые вы ответили.';

  @override
  String wakeUpIn(String time) {
    return 'Подъём за $time';
  }

  @override
  String get wakeEmergency => 'Выключен экстренно';

  @override
  String get obAlarmTitle => 'Как вы хотите выключать будильник?';

  @override
  String get obAlarmBody =>
      'Будильник звонит, пока не сделано одно маленькое действие. Выберите подходящее — это всегда можно изменить.';

  @override
  String get widgetSpendToday => 'Сегодня';

  @override
  String get widgetSpendMonth => 'В этом месяце';

  @override
  String get widgetQuickExpense => 'Расход';

  @override
  String get widgetQuickTodo => 'Дело';

  @override
  String get widgetQuickVoice => 'Сказать';

  @override
  String journeyTitle(String name) {
    return 'Путешествия: $name';
  }

  @override
  String journeyHomeHint(String name) {
    return 'Выполни все дела на сегодня или дай растению зацвести — и $name отправится в путь.';
  }

  @override
  String journeyDoneToday(String name) {
    return '$name сегодня уже погулял. Завтра новое путешествие.';
  }

  @override
  String journeyAway(String name, String time) {
    return '$name гуляет. Вернётся в $time с историей для тебя';
  }

  @override
  String journeyBack(String name) {
    return '$name уже дома и хочет кое-что рассказать';
  }

  @override
  String get journeyHear => 'Послушать историю';

  @override
  String journeyFound(String name, String thing) {
    return '$name приносит: $thing';
  }

  @override
  String get journeyJustListen => 'Просто послушать';

  @override
  String get journeyStageBaby => 'Малыш';

  @override
  String get journeyStageSmall => 'Кроха';

  @override
  String get journeyStageBig => 'Большой';

  @override
  String get journeyStageGrown => 'Взрослый';

  @override
  String journeyGrow(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ещё $count путешествия — и $name подрастёт',
      many: 'Ещё $count путешествий — и $name подрастёт',
      few: 'Ещё $count путешествия — и $name подрастёт',
      one: 'Ещё $count путешествие — и $name подрастёт',
    );
    return '$_temp0';
  }

  @override
  String journeyGrownUp(String name) {
    return '$name уже совсем взрослый';
  }

  @override
  String journeyTrips(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count путешествия',
      many: '$count путешествий',
      few: '$count путешествия',
      one: '$count путешествие',
      zero: 'Путешествий пока нет',
    );
    return '$_temp0';
  }

  @override
  String get traitCurious => 'Любознательный';

  @override
  String get traitCalm => 'Спокойный';

  @override
  String get traitPlayful => 'Игривый';

  @override
  String get traitCaring => 'Заботливый';

  @override
  String get traitBrave => 'Смелый';

  @override
  String get journeyCharacter => 'Характер';

  @override
  String journeyCharacterEmpty(String name) {
    return 'Отвечай на вопросы, которые задаёт $name, — так сложится характер.';
  }

  @override
  String journeyBook(int count, int total) {
    return 'Находки · $count из $total';
  }

  @override
  String get journeyUnknown => 'Ещё не найдено';

  @override
  String journeyEnergy(int count, int max) {
    return 'Еда в дорогу · $count из $max';
  }

  @override
  String journeyEnergyHint(String name) {
    return 'Сытый $name уходит дальше и находит более редкие вещи.';
  }

  @override
  String get tale0 =>
      'Я шёл за муравьями до самого муравейника. Они носят вещи в десять раз больше себя и не жалуются.';

  @override
  String get tale1 =>
      'Я сидел у пруда, пока лягушка не решилась сесть рядом. Мы оба молчали. Было чудесно.';

  @override
  String get tale2 =>
      'Ветер меня закружил, и я немного заблудился. А потом увидел наш холм — и всё снова стало хорошо.';

  @override
  String get tale3 =>
      'Я встретил улитку, нам было по пути. Мы бежали наперегонки. Кто победил, не скажу.';

  @override
  String get tale4 =>
      'Шёл дождь, и я ждал под большим листом и слушал. На каждом листе дождь звучит по-своему.';

  @override
  String get tale5 =>
      'Я залез на самый высокий камень. Оттуда целый день кажется маленьким и вполне посильным.';

  @override
  String get tale6 =>
      'Птичка научила меня трём нотам своей песни. Я повторял их всю дорогу домой.';

  @override
  String get tale7 =>
      'Я нашёл место с такой мягкой травой, что чуть не уснул. Когда-нибудь покажу тебе.';

  @override
  String get tale8 =>
      'Я помог жуку встать на лапки. Он ушёл, не сказав спасибо, ну и ладно.';

  @override
  String get tale9 =>
      'Я смотрел на облака, и одно было точь-в-точь как ты, когда все дела сделаны.';

  @override
  String get tale10 =>
      'Я перебирался через ручей по камням. Третий шатался. Но я всё равно пошёл.';

  @override
  String get tale11 =>
      'Я шёл, пока свет не стал золотым, и тогда захотел только домой — рассказать тебе.';

  @override
  String get find0 => 'Гладкий речной камешек';

  @override
  String get find1 => 'Пёрышко';

  @override
  String get find2 => 'Жёлудь';

  @override
  String get find3 => 'Четырёхлистный клевер';

  @override
  String get find4 => 'Ракушка';

  @override
  String get find5 => 'Шишка';

  @override
  String get find6 => 'Красная пуговица';

  @override
  String get find7 => 'Засушенный цветок';

  @override
  String get find8 => 'Крошечный фонарик';

  @override
  String get find9 => 'Карта без одного уголка';

  @override
  String get find10 => 'Камень в форме звезды';

  @override
  String get find11 => 'Баночка утреннего тумана';

  @override
  String get find12 => 'Серебряный колокольчик';

  @override
  String get find13 => 'Окаменевший листок';

  @override
  String get find14 => 'Компас, который показывает дорогу домой';

  @override
  String get find15 => 'Стеклянный шарик с галактикой внутри';

  @override
  String get ask0 =>
      'Если тебе попалась незнакомая тропинка, ты идёшь по ней или сначала осмотришься?';

  @override
  String get ask0a => 'Иду';

  @override
  String get ask0b => 'Осмотрюсь';

  @override
  String get ask1 =>
      'Что делает хороший день ещё лучше: весёлая игра или доброе дело для кого-то?';

  @override
  String get ask1a => 'Игра';

  @override
  String get ask1b => 'Доброе дело';

  @override
  String get ask2 =>
      'Если немного страшно, ты всё равно идёшь или ждёшь, пока станет спокойнее?';

  @override
  String get ask2a => 'Всё равно иду';

  @override
  String get ask2b => 'Подожду';

  @override
  String get ask3 =>
      'Есть свободный час: узнаешь что-то новое или просто поиграешь?';

  @override
  String get ask3a => 'Учиться';

  @override
  String get ask3b => 'Играть';

  @override
  String get ask4 =>
      'У друга плохой день. Ты побудешь рядом или пойдёшь всё исправлять?';

  @override
  String get ask4a => 'Побуду рядом';

  @override
  String get ask4b => 'Пойду исправлять';

  @override
  String get ask5 => 'Какие вечера тебе нравятся: тихие или весёлые?';

  @override
  String get ask5a => 'Тихие';

  @override
  String get ask5b => 'Весёлые';

  @override
  String get guardOffTitle => 'Пауза приложений остановилась';

  @override
  String get guardOffBody =>
      'Разрешение было отключено. Нажми, чтобы включить снова.';

  @override
  String get reminderNoPermission =>
      'Сохранено, но уведомления для этого приложения выключены, и напоминание не сработает. Включи их в настройках телефона.';

  @override
  String get widgetGuardTitle => 'Соцсети сегодня';

  @override
  String get widgetGuardSaved => 'сэкономлено';

  @override
  String get widgetGuardWaited => 'ожидание';

  @override
  String get widgetGuardWalks => 'удержались';

  @override
  String get widgetGuardOpens => 'открыто';

  @override
  String get widgetUnitMin => ' мин';

  @override
  String get widgetUnitHour => ' ч';

  @override
  String progressLess(String time) {
    return 'На $time меньше, чем вчера к этому часу';
  }

  @override
  String progressMore(String time) {
    return 'На $time больше, чем вчера к этому часу';
  }

  @override
  String get progressSame => 'Как вчера к этому часу';

  @override
  String get rewardNewOutfit => 'Новый наряд';

  @override
  String get rewardNewHome => 'Новый домик';

  @override
  String get rewardTreatsEarned => 'Лакомства получены';

  @override
  String rewardGrew(String name) {
    return '$name подрос';
  }

  @override
  String rewardOutfitUse(String name) {
    return '$name может надеть это прямо сейчас. Сменить можно в любой момент в комнате.';
  }

  @override
  String rewardHomeUse(String name) {
    return 'Теперь он стоит в саду, где живёт $name, и виден на главном экране.';
  }

  @override
  String rewardTreatsUse(String name) {
    return 'Лакомства — это еда $name. Сытый, он отправляется в путешествия и растёт.';
  }

  @override
  String rewardGrewUse(String name) {
    return 'Каждое путешествие делает $name чуть больше.';
  }

  @override
  String get rewardWear => 'Надеть сейчас';

  @override
  String get rewardMoveIn => 'Заселиться';

  @override
  String rewardFeed(String name) {
    return 'Покормить $name';
  }

  @override
  String get rewardNice => 'Здорово!';

  @override
  String get settingsLiveDay => 'Сегодня в Dynamic Island';

  @override
  String get settingsLiveDayHint =>
      'Показывает, что ещё осталось на сегодня, на экране блокировки и в Dynamic Island, с кнопками, чтобы записать расход или добавить дело.';

  @override
  String liveFocusBody(String name) {
    return 'Отложи телефон. $name на страже.';
  }

  @override
  String get liveFocusDone => 'Сеанс завершён';

  @override
  String shieldLimitReached(String count) {
    return 'Лимит открытий на сегодня исчерпан ($count). Завтра снова откроется.';
  }

  @override
  String get liveTick => 'Готово';

  @override
  String journeyWidgetAway(String name) {
    return '$name исследует мир';
  }

  @override
  String get alarmKitTitle => 'Пора вставать';

  @override
  String get alarmKitOpen => 'Выключить в Socius';

  @override
  String get alarmKitUsage =>
      'Socius включает твои будильники, даже если телефон в беззвучном режиме или включено фокусирование.';

  @override
  String get settingsDataTitle => 'Твои данные';

  @override
  String get settingsExport => 'Экспортировать мои данные';

  @override
  String get settingsExportHint =>
      'Файл с твоим списком, заметками, расходами и календарём — чтобы сохранить или перенести.';

  @override
  String get settingsDelete => 'Удалить все мои данные';

  @override
  String get settingsDeleteHint =>
      'Стирает всё, что приложение хранит на этом телефоне.';

  @override
  String get settingsDeleteQuestion => 'Удалить всё?';

  @override
  String get settingsDeleteBody =>
      'Список, заметки, расходы, календарь, сад и компаньон будут удалены с этого телефона. Это нельзя отменить. Платная подписка при этом не отменяется.';

  @override
  String get settingsDeleteConfirm => 'Удалить всё';

  @override
  String get settingsDeleteDone =>
      'Всё удалено. Закрой приложение и открой снова, чтобы начать заново.';

  @override
  String get settingsSupport => 'Написать в поддержку';

  @override
  String settingsVersion(String version) {
    return 'Версия $version';
  }

  @override
  String get expenseDeleted => 'Расход удалён';

  @override
  String get homeAllNotes => 'Все заметки';

  @override
  String get notesSearchHint => 'Поиск заметок';

  @override
  String get notesEmpty => 'Заметок пока нет.';

  @override
  String get notesNoMatch => 'Ничего не найдено.';

  @override
  String get noteDeleted => 'Заметка удалена';

  @override
  String get iconNames =>
      'Вода|Книга|Прогулка|Бег|Покой|Сон|Меньше телефона|Еда|Лапка|Кролик|Птица|Пчела|Лист|Солнце|Сердце|Звезда|Учёба|Письмо|Работа|Программирование|Музыка|Рисование|Велосипед|Спортзал|Уборка|Покупки|Звонок|Лекарство';

  @override
  String get blockWindows => 'Тихие часы';

  @override
  String get blockWindowsNeedApps =>
      'Сначала выбери хотя бы одно приложение. Пока закрывать нечего.';

  @override
  String get blockWindowSleep => 'Время сна';

  @override
  String get blockWindowWork => 'Рабочие часы';

  @override
  String get blockWindowStudy => 'Время учёбы';

  @override
  String blockWindowSleepNow(String name) {
    return '$name спит';
  }

  @override
  String blockWindowWorkNow(String name) {
    return '$name работает';
  }

  @override
  String blockWindowStudyNow(String name) {
    return '$name учится';
  }

  @override
  String blockWindowUntil(String time) {
    return 'Приложения на паузе снова откроются в $time.';
  }

  @override
  String blockWindowFrom(String time) {
    return 'С $time';
  }

  @override
  String blockWindowTo(String time) {
    return 'До $time';
  }

  @override
  String focusStopKeeps(String name) {
    return 'Эти минуты не засчитываются. То, что мастерит $name, останется наполовину готовым до следующего раза.';
  }

  @override
  String focusLeftKeeps(String name) {
    return 'Открылось другое приложение, так что эти минуты не в счёт. $name сохранит начатую вещицу до следующего раза.';
  }

  @override
  String craftDone(String name, String thing) {
    return 'Смотри, что получилось у $name: $thing. Чуть кривовато. Зато гордости полно.';
  }

  @override
  String craftHalfDone(String thing) {
    return 'Наполовину готово: $thing';
  }

  @override
  String craftShelfTitle(String name) {
    return 'Поделки: $name';
  }

  @override
  String craftShelfHint(String name) {
    return 'За каждую фокус-сессию $name доделывает одну вещицу.';
  }

  @override
  String get craftUnknown => 'Ещё не сделано';

  @override
  String craftTimes(String thing, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'сделано $count раза',
      many: 'сделано $count раз',
      few: 'сделано $count раза',
      one: 'сделано $count раз',
    );
    return '$thing, $_temp0';
  }

  @override
  String get craftNames =>
      'кружка|чайная чашка|варежка|свитер|сумка|зонтик|плед|крошечный диван|лампа|лодка|колокольчик|брелок|торт|игрушечная машинка|ракета|часы|блокнот|медаль|скворечник|робот';

  @override
  String get craftColours => 'розовый|жёлтый|зелёный|голубой';

  @override
  String get weekReportOpen => 'Оглянуться на прошлую неделю';

  @override
  String get weekReportTitle => 'Прошлая неделя';

  @override
  String weekReportPicture(String name) {
    return '$name в своём маленьком мире';
  }

  @override
  String weekReportWalked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count раза рука тянулась к приложению на паузе, но оно так и не открылось.',
      many:
          '$count раз рука тянулась к приложению на паузе, но оно так и не открылось.',
      few:
          '$count раза рука тянулась к приложению на паузе, но оно так и не открылось.',
      one:
          '$count раз рука тянулась к приложению на паузе, но оно так и не открылось.',
    );
    return '$_temp0';
  }

  @override
  String weekReportMore(int count) {
    return 'На $count больше, чем неделей раньше.';
  }

  @override
  String get weekReportSame => 'Столько же, сколько неделей раньше.';

  @override
  String weekReportLess(int count) {
    return 'Неделей раньше было $count.';
  }

  @override
  String weekReportRegained(String time) {
    return 'В приложениях на паузе времени меньше, чем неделей раньше. Разница: $time. Это время снова твоё.';
  }

  @override
  String weekReportTime(String time, String before) {
    return 'Время в приложениях на паузе: $time. Неделей раньше: $before.';
  }

  @override
  String weekReportHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count часа',
      many: '$count часов',
      few: '$count часа',
      one: '$count час',
    );
    return '$_temp0';
  }

  @override
  String weekReportMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count минуты',
      many: '$count минут',
      few: '$count минуты',
      one: '$count минута',
    );
    return '$_temp0';
  }

  @override
  String weekReportOpened(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Приложения на паузе открывались $count раза.',
      many: 'Приложения на паузе открывались $count раз.',
      few: 'Приложения на паузе открывались $count раза.',
      one: 'Приложения на паузе открывались $count раз.',
    );
    return '$_temp0';
  }

  @override
  String weekReportOpenedMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Всего не больше $minutes минут.',
      many: 'Всего не больше $minutes минут.',
      few: 'Всего не больше $minutes минут.',
      one: 'Всего не больше $minutes минуты.',
    );
    return '$_temp0';
  }

  @override
  String weekReportBloomed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Дней, когда растение цвело: $count. Я считаю!',
      many: 'Дней, когда растение цвело: $count. Я считаю!',
      few: 'Дней, когда растение цвело: $count. Я считаю!',
      one: 'Дней, когда растение цвело: $count. Я считаю!',
    );
    return '$_temp0';
  }

  @override
  String weekReportDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Сделано $count дела.',
      many: 'Сделано $count дел.',
      few: 'Сделано $count дела.',
      one: 'Сделано $count дело.',
    );
    return '$_temp0';
  }

  @override
  String weekReportFocused(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes минуты фокуса.',
      many: '$minutes минут фокуса.',
      few: '$minutes минуты фокуса.',
      one: '$minutes минута фокуса.',
    );
    return '$_temp0';
  }

  @override
  String get weekReportStepTurnBack =>
      'На этой неделе попробуй разок уйти, пока идёт ожидание.';

  @override
  String weekReportStepPlant(int count) {
    return '$count маленьких дела за день, и растение зацветёт. Начни с одного.';
  }

  @override
  String get weekReportStepKeep =>
      'Выбери одно, что получилось на прошлой неделе, и повтори сегодня.';

  @override
  String get weekReportOwn =>
      'У меня готов вязаный шарф. Один конец длиннее другого. Мне очень нравится.';

  @override
  String get weekReportQuiet => 'За прошлую неделю у меня ничего не записано.';

  @override
  String get weekReportQuietOwn =>
      'У меня готова чашка. Ручка кривовата, но воду она держит.';

  @override
  String get weekReportQuietStep =>
      'На сегодня хватит и одного маленького дела.';

  @override
  String get weekCardOpen => 'Сделать картинку, чтобы поделиться';

  @override
  String get weekCardShare => 'Поделиться';

  @override
  String weekCardTitle(String name) {
    return 'Неделя вместе с $name';
  }

  @override
  String get weekCardRegained => 'меньше в приложениях на паузе';

  @override
  String weekCardWalked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'раза мимо',
      many: 'раз мимо',
      few: 'раза мимо',
      one: 'раз мимо',
    );
    return '$_temp0';
  }

  @override
  String weekCardBloomed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'дня в цвету',
      many: 'дней в цвету',
      few: 'дня в цвету',
      one: 'день в цвету',
    );
    return '$_temp0';
  }

  @override
  String weekCardDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'дела сделано',
      many: 'дел сделано',
      few: 'дела сделано',
      one: 'дело сделано',
    );
    return '$_temp0';
  }

  @override
  String weekCardFocus(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'минуты фокуса',
      many: 'минут фокуса',
      few: 'минуты фокуса',
      one: 'минута фокуса',
    );
    return '$_temp0';
  }

  @override
  String obMatchTitle(String name) {
    return '$name может тебе подойти';
  }

  @override
  String obMatchSleep(String name) {
    return '$name отлично спит и не прочь ложиться пораньше вместе с тобой.';
  }

  @override
  String obMatchMove(String name) {
    return '$name всегда не прочь прогуляться, в самый раз, чтобы больше двигаться.';
  }

  @override
  String obMatchLearn(String name) {
    return '$name интересуется всем на свете, в самый раз, чтобы читать и учиться.';
  }

  @override
  String obMatchFocus(String name) {
    return '$name умеет тихо сидеть рядом, пока ты работаешь.';
  }

  @override
  String obMatchPeople(String name) {
    return '$name любит быть рядом с теми, кто дорог. Совсем как ты.';
  }

  @override
  String obMatchRest(String name) {
    return '$name никуда не спешит, отличная компания для отдыха.';
  }

  @override
  String obMatchAnyone(String name) {
    return 'У $name лёгкий характер и дружба со всеми.';
  }

  @override
  String get obEggOthers => 'Или выбери другое яйцо';

  @override
  String get obWorldLine =>
      'Маленькое существо, которое живёт в пейзаже этого приложения. Оно хорошо знает твой день, но не всё, что происходит снаружи.';

  @override
  String get obNameWhat => 'Как тебе хочется меня называть?';

  @override
  String get obTimeAsk =>
      'Сколько примерно часов в день ты проводишь в телефоне?';

  @override
  String get obTimeBody => 'Хватит примерной оценки.';

  @override
  String obTimeHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours часа',
      many: '$hours часов',
      few: '$hours часа',
      one: '$hours час',
    );
    return '$_temp0';
  }

  @override
  String obTimeYear(int days) {
    return 'За год набегает примерно столько полных суток: $days. Это оценка по твоему числу.';
  }

  @override
  String get accBeanie => 'Шапочка';

  @override
  String get accFlowerCrown => 'Венок';

  @override
  String get accHeadphones => 'Наушники';

  @override
  String get accBandana => 'Косынка';

  @override
  String get homeTreehouse => 'Домик на дереве';

  @override
  String get homeIgloo => 'Иглу';

  @override
  String get talesByKind =>
      'Сижу я целый час не шевелясь рядом с камнем. И воробей садится не на того из нас.|Нахожу тёплую стенку и просто не могу на неё не лечь. На это уходит почти вся прогулка. Оно того стоит.|Бегу через всё поле, уши по ветру. А потом бегу обратно, потому что уж очень здорово.|Жму лапу пчелиному улью. Пчёлы ведут себя вежливо. Но теперь держусь подальше.|Прыгаю со ступеньки и машу крыльями. Полёт короткий, но это полёт.|Тащу палку домой всю дорогу. А в калитку она не пролезает. Мы с ней всё ещё это обсуждаем.|Долго и тихонько иду по чьим-то следам. Оказывается, по своим.|Съезжаю с горки на пузе. А внизу разворачиваюсь и очень серьёзно иду обратно наверх.|Здороваюсь с рыбкой, а она что-то отвечает. Кажется, про погоду.|Проплываю над пикником и даю им немного тени. Кто-то говорит спасибо дереву.|Пробую напугать тыкву. Она даже не шелохнулась. Очень храбрая тыква.|Повисаю на листике, чтобы увидеть мир вверх ногами. Всё то же самое, только у уток удивлённый вид.';

  @override
  String get talesByStage =>
      'Сегодня хожу за мельницу, без провожатых. Дорожка идёт и дальше. Мне всегда было интересно.|Теперь я достаю до нижней ветки. На ней ничего нет. Проверено дважды.|В камышах лежит старая лодка, я забираюсь в неё и играю в капитана. Поднимается на борт утка, потом ещё четыре. Мы договариваемся о курсе, и никто не гребёт. Когда солнце садится, я объявляю, что мы приплыли, и все сходят на берег очень довольные.|Встречаю крота, который роет ход к морю. Это далеко, говорю. А он отвечает, что роет только до обеда, каждый день. Я немного помогаю, и мы докапываемся до репки. Крот рад. Репка в его планы не входила.|Возвращаюсь к пруду из самых первых прогулок. Мне он помнится огромным. А он совсем маленький, и лягушонок теперь дедушка. Сначала он меня не узнаёт. Потом подвигается, как раньше, и я сажусь рядом.|Совсем крошечный ёжик спрашивает у меня дорогу к опушке. Я знаю, где это, и мы идём вместе, с его скоростью. Уходит весь день до вечера. Он мне многое объясняет. Примерно половина — правда.';

  @override
  String get situationTales =>
      'У меня готов вязаный шарф. Один конец вдвое шире другого. По-моему, он великолепен.|Долго машу кому-то в поле. А это пугало. Пусть это останется между нами.|У меня есть новая шутка. Зачем улитке чемодан? Она переезжает в новый дом. Пока ни одна улитка не смеялась.|Леплю чашку из глины. Она кривая и течёт слева, так что пью справа. Работает отлично.|Весь день репетирую, как поздороваться с совой. Она приходит, а я говорю «приятного аппетита». А она и не ест.|Целую неделю каждый день желаю доброго утра кустику и даже поливаю его. Оказывается, это ёж. Очень терпеливый.';

  @override
  String get situationRecalls =>
      'В дорогу беру свой шарф. Широкий конец — от ветра.|Снова прохожу мимо пугала. На этот раз только киваю.|Рассказываю шутку про чемодан другой улитке. Она всё ещё думает.|Беру с собой кривую чашку. Теперь она течёт и справа. Пью быстро.|Встречаю сову и говорю «добрый вечер», всё совершенно правильно. А потом врезаюсь в дверь.|Сегодня ёж здоровается первым. А у меня с собой лейка. Привычка.';

  @override
  String get situationOpen => 'Дома кое-что случилось';

  @override
  String get situationClose => 'Спасибо за рассказ';

  @override
  String get journeyAbilities =>
      'Рассказывает о своих путешествиях|Иногда находит вещи из дальних краёв даже без еды|Рассказывает истории подлиннее|Может принести сразу две вещи';

  @override
  String journeyNextAbility(String stage, String ability) {
    return 'Дальше ($stage): $ability';
  }

  @override
  String get tasteNames =>
      'ягоды|тёплый хлеб|суп с лапшой|мёд|соленья|морковку|тихие пруды|высокие холмы|старые библиотеки|шумные рынки|густые леса|морское побережье|мелкий дождь|свежий снег|утренний туман|сильный ветер|тёплое солнце|гром';

  @override
  String get tasteTitle => 'Любит и не любит';

  @override
  String tasteLikes(String things) {
    return 'Любит: $things';
  }

  @override
  String tasteDislikes(String things) {
    return 'Не очень любит: $things';
  }

  @override
  String tasteMore(String name) {
    return 'С каждым путешествием ты узнаёшь $name лучше.';
  }

  @override
  String get petSectionRoom => 'Комната';

  @override
  String get restTitle => 'Несколько дней отдыха';

  @override
  String restBody(String name) {
    return 'Серия остаётся как есть, а $name отдыхает дома.';
  }

  @override
  String restLine(String name) {
    return '$name отдыхает дома. Не торопись.';
  }

  @override
  String get restEnd => 'Я снова тут';

  @override
  String get seasonTitle => 'Сезонные украшения';

  @override
  String get seasonBody => 'Лёгкий штрих в пейзаже, каждый месяц новый.';

  @override
  String get seasonLocked => 'Входит в Pro.';

  @override
  String voiceSpeaking(String name) {
    return '$name говорит. Нажми, чтобы перебить';
  }

  @override
  String get voiceInterrupt => 'Перебить и сказать';

  @override
  String get alarmStopped => 'Будильник выключен.';

  @override
  String get blockBreak => 'Отключить блокировку на время';

  @override
  String get blockBreakPick => 'До…';

  @override
  String blockBreakOn(String time) {
    return 'Блокировка отключена до $time';
  }

  @override
  String get blockBreakEnd => 'Включить блокировку';

  @override
  String blockBreakLog(String time) {
    return 'Блокировка отключена: $time';
  }

  @override
  String get blockBreakEndLog => 'Блокировка снова включена';

  @override
  String get creditsTitle => 'Кредиты на сегодня';

  @override
  String creditsLeft(int count) {
    return 'Осталось кредитов на сегодня: $count';
  }

  @override
  String get creditsUse => 'Одно сообщение в чате тратит от 1 до 5 кредитов.';

  @override
  String creditsRefill(String time) {
    return 'Снова пополнятся в $time.';
  }

  @override
  String creditsPro(int count) {
    return 'С Pro — $count в день.';
  }

  @override
  String get quickAddedSpending => 'Добавлено в расходы';

  @override
  String get quickAddedTodo => 'Добавлено в дела';

  @override
  String get quickFailed => 'Не добавлено';

  @override
  String quickFailedBody(String text) {
    return 'Не удалось разобрать «$text». Откройте приложение и проверьте.';
  }

  @override
  String get quickNotYet => 'Пока не добавлено';

  @override
  String get quickNotYetBody =>
      'Запись сохранена. Откройте приложение, чтобы добавить её.';

  @override
  String get quickResultChannel => 'Результат быстрой записи';

  @override
  String get emergencyOutTitle => 'Экстренных пропусков на сегодня не осталось';

  @override
  String get emergencyOutBody =>
      'Новые появятся в полночь. Если приложения сегодня правда нужны, блокировку можно отключить на время.';

  @override
  String get emergencyHowTo => 'Как отключить блокировку';

  @override
  String get emergencyLast => 'Это последний на сегодня.';

  @override
  String breakGuideChoose(String card) {
    return 'В разделе «$card» выбери время.';
  }

  @override
  String get breakGuideEnds => 'Когда время выйдет, блокировка включится сама.';

  @override
  String get breakGuideOpen => 'Перейти';

  @override
  String levelBreakWait(String time) {
    return 'Ожидание перед отключением блокировки: $time';
  }

  @override
  String get levelForGentle => 'Лёгкое напоминание, хорошо для начала';

  @override
  String get levelForBalanced => 'Достаточная пауза для обычных дней';

  @override
  String get levelForStrict => 'Когда открываешь приложения не думая';

  @override
  String get levelForLocked => 'Для экзаменов, дедлайнов и настоящего отдыха';

  @override
  String get breakAskTitle => 'Отключить блокировку?';

  @override
  String get breakAskBody =>
      'Сначала сделай вдох. Кнопка станет доступна, когда время выйдет; не закрывай этот экран.';

  @override
  String get breakAskConfirm => 'Отключить';

  @override
  String get petTabGarden => 'Сад';

  @override
  String get petTabCloset => 'Гардероб';

  @override
  String petAbout(String name) {
    return 'Подробнее о $name';
  }

  @override
  String get storyNew => 'В саду обновление';

  @override
  String storyBlooms(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Расцвело $count цветов',
      few: 'Расцвело $count цветка',
      one: 'Расцвёл $count цветок',
    );
    return '$_temp0';
  }

  @override
  String storyNext(int count, String what) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ещё $count цветов',
      few: 'Ещё $count цветка',
      one: 'Ещё $count цветок',
    );
    return '$_temp0: $what';
  }

  @override
  String get storyBareTitle => 'Пустой участок';

  @override
  String storyBareText(String name) {
    return '$name только что здесь. Каждый день, который расцвёл, сажает здесь один цветок, навсегда.';
  }

  @override
  String get storyFirstTitle => 'Первый цветок';

  @override
  String storyFirstText(String name) {
    return 'Он стоит совсем один, и $name смотрит на него каждое утро.';
  }

  @override
  String get storyButterflyTitle => 'Прилетели бабочки';

  @override
  String storyButterflyText(String name) {
    return 'Они увидели цветы издалека. $name пробует их сосчитать.';
  }

  @override
  String get storyFenceTitle => 'Маленький забор';

  @override
  String storyFenceText(String name) {
    return 'Теперь никто не наступит на цветы. $name может спать спокойно.';
  }

  @override
  String get storyLanternTitle => 'Фонарь у тропинки';

  @override
  String storyLanternText(String name) {
    return 'Ночью у сада теперь свой свет. $name всегда найдёт дорогу домой.';
  }

  @override
  String get storyTreeTitle => 'Цветущее дерево';

  @override
  String storyTreeText(String name) {
    return 'Росток первого дня стал здесь самым высоким деревом. $name гордится: этот сад вырастили вы.';
  }

  @override
  String get billWeekly => 'Неделя';

  @override
  String get billMonthly => 'Месяц';

  @override
  String get billYearly => 'Год';

  @override
  String get billRepeat => 'Повторять';

  @override
  String billPay(String name) {
    return 'Оплатить: $name';
  }

  @override
  String get billDeleteOne => 'Только этот';

  @override
  String get billStop => 'Больше не повторять';

  @override
  String get billStopHint => 'Все будущие платежи и их задачи тоже исчезнут';

  @override
  String billStopped(String name) {
    return '$name больше не повторяется';
  }

  @override
  String get muteTitle => 'Отключить их уведомления';

  @override
  String get muteBody =>
      'Socius видит только, от какого приложения уведомление, и не читает его.';

  @override
  String get widgetGuardSpent => 'Потрачено';

  @override
  String get noticesReadAll => 'Отметить всё как прочитанное';

  @override
  String headsUpOne(String title, String time) {
    return 'Скоро «$title», в $time. Я рядом, если что.';
  }

  @override
  String headsUpTwo(String title, String time) {
    return 'Маленькое напоминание: «$title» в $time. Время ещё есть.';
  }

  @override
  String headsUpThree(String title, String time) {
    return '«$title» в $time. Начнём собираться?';
  }

  @override
  String get settingsHeadsUp => 'Сообщение заранее';

  @override
  String get settingsHeadsUpHint =>
      'Компаньон пишет за 15 минут до дела и за час до события.';

  @override
  String aiOnNote(String name) {
    return '$name отвечает с помощью Claude, ИИ компании Anthropic. Продолжая, вы соглашаетесь, что туда отправляются ваши сообщения и фото чеков, а также нужные для ответа дела, расходы, календарь и воспоминания. Это можно отключить в настройках.';
  }

  @override
  String aiConsentTitle(String name) {
    return 'Разрешить $name читать ваши сообщения?';
  }

  @override
  String aiConsentBody(String name) {
    return 'Для ответов $name использует Claude, ИИ компании Anthropic. Туда отправляются ваши сообщения и фото чеков, а также то, что нужно для ответа: дела, расходы, календарь и то, что вы просили $name запомнить. Это можно отключить в настройках.';
  }

  @override
  String get aiConsentAllow => 'Разрешить';

  @override
  String get settingsAiUse => 'Ответы ИИ';

  @override
  String get settingsAiUseHint =>
      'Непонятные сообщения отправляются в Claude от Anthropic вместе с нужным для ответа. Строки с @ — никогда. Без этого приложение тоже работает.';

  @override
  String get billOnce => 'Один раз';

  @override
  String billStarts(String date) {
    return 'Начало: $date';
  }

  @override
  String billNext(String date) {
    return 'Следующий платёж: $date';
  }

  @override
  String get howBlooms =>
      'Сделай за день четыре хороших выбора, и цветок этого дня распустится. В день распускается не больше одного.';

  @override
  String get treatsHowTitle => 'Как получить лакомства';

  @override
  String get goodItem => 'Закончи дело из списка';

  @override
  String get goodWalk => 'Выйди из приложения на паузе';

  @override
  String get goodFocus => 'Заверши сеанс фокуса';

  @override
  String get growToday => 'Сегодняшний цветок';

  @override
  String growLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ещё $count хорошего выбора, и он расцветёт.',
      many: 'Ещё $count хороших выборов, и он расцветёт.',
      few: 'Ещё $count хороших выбора, и он расцветёт.',
      one: 'Ещё $count хороший выбор, и он расцветёт.',
    );
    return '$_temp0';
  }

  @override
  String get growDone => 'Он расцвёл. Завтра будет новое семя и новый цветок.';

  @override
  String get growHow =>
      'Каждое из них это один шаг. В день вырастает не больше одного цветка: больше дней, больше цветов.';

  @override
  String get flowerUnknownTitle => 'Ещё не встреченный цветок';

  @override
  String get flowerUnknownBody =>
      'Семя каждого дня прячет один вид цветка. Дай ему расцвести и увидишь какой. Некоторые встречаются реже.';

  @override
  String get obPermTitle => 'Что нужно твоему компаньону';

  @override
  String get obPermBody => 'Это можно изменить позже в настройках телефона.';

  @override
  String get permNotifyTitle => 'Напоминания и будильники';

  @override
  String get permNotifyBody =>
      'Без уведомлений телефон не сможет напомнить о делах из списка. Приходит только то, что ты настроишь.';

  @override
  String get permNotifyOff =>
      'Уведомления выключены. Их можно включить в настройках телефона.';

  @override
  String get permAllow => 'Разрешить';

  @override
  String get permGranted => 'Разрешено';

  @override
  String get cutbackTitle => 'Каждую неделю чуть меньше';

  @override
  String get cutbackIntro =>
      'Выберите, к чему хотите прийти. Цель снижается на шаг в неделю, а спутник присматривает и потом. Это план для привычки, а не лечение.';

  @override
  String get cutbackStart => 'Начать сегодня';

  @override
  String get cutbackNeedApps =>
      'Сначала выберите приложения, которыми хотите пользоваться меньше.';

  @override
  String get cutbackRule =>
      'Выдались трудные дни? Цель подождёт или вернётся на шаг назад. Начинать сначала не придётся.';

  @override
  String get cutbackStop => 'Завершить план';

  @override
  String get cutbackStopBody =>
      'Прогресс этого плана будет удалён. Приложения останутся на паузе, как сейчас.';

  @override
  String get missionToday => 'Задание на сегодня';

  @override
  String missionWithin(String goal) {
    return 'Не больше $goal в выбранных приложениях';
  }

  @override
  String missionLeft(String left) {
    return 'На сегодня осталось $left';
  }

  @override
  String get missionOver =>
      'Сегодняшняя цель превышена. Так бывает. Завтра будет новое задание.';

  @override
  String get missionDone => 'На сегодня готово';

  @override
  String missionDaysDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Выполнено $count задания',
      many: 'Выполнено $count заданий',
      few: 'Выполнено $count задания',
      one: 'Выполнено $count задание',
    );
    return '$_temp0';
  }

  @override
  String get missionHow =>
      'Одно задание в день. С неделями оно становится чуть сложнее. Дни не обязаны идти подряд.';

  @override
  String get giftNext => 'Следующий подарок';

  @override
  String giftAfter(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'После $count заданий',
      many: 'После $count заданий',
      few: 'После $count заданий',
      one: 'После $count задания',
    );
    return '$_temp0';
  }

  @override
  String get rewardMissionDone => 'Задание выполнено';

  @override
  String cutbackUsual(String time) {
    return 'За последние 7 дней вы провели в этих приложениях около $time в день.';
  }

  @override
  String get cutbackGuess =>
      'Сколько примерно вы проводите в этих приложениях в обычный день?';

  @override
  String get cutbackGuessNote =>
      'Хватит примерной оценки. Если она занижена, через три дня её поправим.';

  @override
  String get cutbackTarget => 'К чему вы хотите прийти';

  @override
  String cutbackPerDay(String time) {
    return '$time в день';
  }

  @override
  String cutbackWeeks(int count, String goal) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Цель на сегодня: $goal. Путь займёт около $count недель.',
      many: 'Цель на сегодня: $goal. Путь займёт около $count недель.',
      few: 'Цель на сегодня: $goal. Путь займёт около $count недель.',
      one: 'Цель на сегодня: $goal. Путь займёт около $count недели.',
    );
    return '$_temp0';
  }

  @override
  String cutbackFromTo(String from, String to) {
    return 'С $from до $to в день';
  }

  @override
  String cutbackWeek(int week) {
    return 'Неделя $week';
  }

  @override
  String get cutbackThen =>
      'Дальше вы держитесь этого уровня. Если время снова вырастет, цель отступит на шаг и опять пойдёт вниз вместе с вами.';

  @override
  String get cutbackDown => 'Прошлая неделя удалась, поэтому цель на шаг ниже.';

  @override
  String get cutbackStay =>
      'Прошлая неделя была разной, поэтому цель остаётся прежней.';

  @override
  String get cutbackUp =>
      'Прошлая неделя была трудной, поэтому цель отступила на шаг. Ничего не потеряно.';

  @override
  String get cutbackThere => 'Вы у цели. Теперь главное — удержать.';

  @override
  String cutbackKept(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Держитесь $count недели. Спутник остаётся рядом.',
      many: 'Держитесь $count недель. Спутник остаётся рядом.',
      few: 'Держитесь $count недели. Спутник остаётся рядом.',
      one: 'Держитесь $count неделю. Спутник остаётся рядом.',
    );
    return '$_temp0';
  }

  @override
  String get cutbackChange => 'Изменить цель';

  @override
  String get cutbackRough =>
      'iPhone сообщает время использования лишь примерно, поэтому минуты здесь приблизительные.';

  @override
  String get commandSpendExample => '300 руб кофе';

  @override
  String get commandTodoExample => 'позвонить маме завтра в 9';

  @override
  String get commandHabitExample => 'читать каждый день в 21:00';

  @override
  String get commandEventExample => 'день рождения мамы 12 мая';

  @override
  String get commandNoteExample => 'идея подарка: синий шарф';

  @override
  String get chatHelpIntro => 'Начни со знака, и я сразу запишу, без ИИ:';

  @override
  String chatHelpOwn(String words) {
    return 'Можно и так: $words.';
  }

  @override
  String chatNeedAmount(String example) {
    return 'Сколько это стоило? Вот так: $example';
  }

  @override
  String chatNeedDay(String example) {
    return 'В какой день? Вот так: $example';
  }

  @override
  String chatNeedWords(String example) {
    return 'Напиши это после знака: $example';
  }

  @override
  String chatUnread(String text) {
    return 'Не получилось прочитать «$text».';
  }

  @override
  String get quickAddedNote => 'Добавлено в заметки';

  @override
  String get quickEveryDay => 'каждый день';

  @override
  String get chatHintSigns => 'Кофе 300 руб или введи @';

  @override
  String get chatSigns => 'Что я могу записать';
}
