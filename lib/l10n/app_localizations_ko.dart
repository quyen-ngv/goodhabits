// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get appTitle => 'Socius';

  @override
  String get todaySectionTitle => '오늘';

  @override
  String todayProgress(int done, int total) {
    return '$total개 중 $done개 완료';
  }

  @override
  String get emptyTodayTitle => '아직 계획이 없어요';

  @override
  String get emptyTodayBody => '스크롤 대신 하고 싶은 작은 일 하나를 추가해 보세요.';

  @override
  String get addItem => '추가';

  @override
  String get addItemHint => '뭘 하고 싶어요?';

  @override
  String get kindTodo => '할 일';

  @override
  String get kindHabit => '습관';

  @override
  String get habitRepeatsDaily => '매일';

  @override
  String streakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count일 연속',
    );
    return '$_temp0';
  }

  @override
  String get delete => '삭제';

  @override
  String get itemDeleted => '삭제했어요';

  @override
  String get loadError => '문제가 생겼어요. 다시 시도해 주세요.';

  @override
  String get retry => '다시 시도';

  @override
  String get moodSleepy => '오늘은 뭐 하나 작게 계획해 볼까요?';

  @override
  String get moodWaiting => '나 여기 있어요. 뭐부터 할까요?';

  @override
  String get moodHappy => '좋아요. 잘 가고 있어요.';

  @override
  String get moodProud => '다 했네요. 오늘도 해냈어요.';

  @override
  String get settingsTitle => '설정';

  @override
  String get language => '언어';

  @override
  String get languageSystem => '시스템 설정';

  @override
  String get settingsApps => '줄이고 싶은 앱';

  @override
  String get settingsCompanionName => '친구 이름';

  @override
  String get save => '저장';

  @override
  String get next => '다음';

  @override
  String get notNow => '나중에';

  @override
  String get getStarted => '시작하기';

  @override
  String get notesTitle => '메모';

  @override
  String get notesHint => '짧게 메모해 보세요…';

  @override
  String get notesEmptyTitle => '아직 메모가 없어요';

  @override
  String get notesEmptyBody => '머릿속에 맴도는 생각을 적어 두세요.';

  @override
  String get summaryTitle => '오늘 하루';

  @override
  String get summaryResistedLabel => '스크롤을 참은 횟수';

  @override
  String get summaryContinuedLabel => '그래도 스크롤한 횟수';

  @override
  String get reminderAdd => '알림 추가';

  @override
  String reminderAt(String time) {
    return '$time에 알림';
  }

  @override
  String get reminderRemove => '알림 삭제';

  @override
  String get reminderBody => '지금 해 볼까요?';

  @override
  String get reminderChannelName => '알림';

  @override
  String get onboardingWelcomeTitle => '새 친구를 만나 보세요';

  @override
  String get onboardingWelcomeBody => '덜 스크롤하고 소중한 일을 더 하는 동안 곁에 있어 줄게요.';

  @override
  String get onboardingNameLabel => '이름 지어 주기';

  @override
  String get appsTitle => '어떤 앱을 덜 쓰고 싶어요?';

  @override
  String get appsBody => '이 앱들을 열면 친구가 나타나요.';

  @override
  String get appsNoneInstalled => '이 휴대폰에는 지원하는 앱이 없어요.';

  @override
  String get blockerUnsupported => '이 기기에서는 아직 앱 앞에 나타날 수 없어요.';

  @override
  String get permissionTitle => '친구가 나타날 수 있게 해 주세요';

  @override
  String get permissionBody =>
      '이 앱들을 여는지 알려면 Socius에 두 가지 권한이 필요해요. 어떤 앱을 열었는지 아는 \'사용 정보 접근\'과, 멈춤 화면을 띄우는 \'다른 앱 위에 표시\'예요. 화면 내용은 절대 읽지 않고, 어떤 것도 휴대폰 밖으로 나가지 않아요.';

  @override
  String get permissionSteps =>
      '버튼을 누르고 Socius를 찾아 켜 주세요. 돌아와서 한 번 더 누르면 두 번째 권한이에요.';

  @override
  String get permissionOpenSettings => '설정 열기';

  @override
  String get permissionMissing => '권한이 꺼져 있어서 친구가 아직 나타날 수 없어요.';

  @override
  String interceptTitle(String app) {
    return '$app 열기 전에…';
  }

  @override
  String get interceptSuggest => '대신 이런 건 어때요?';

  @override
  String get interceptNoSuggestions => '숨 한 번 쉬어요. 지금 정말 스크롤하고 싶어요?';

  @override
  String get interceptLeave => '안 열게요';

  @override
  String interceptContinue(String app, int minutes) {
    return '$app $minutes분 열기';
  }

  @override
  String interceptWait(int seconds) {
    return '$seconds초 대기';
  }

  @override
  String get gardenTitle => '내 정원';

  @override
  String gardenBloomDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '꽃 핀 날 $count일',
      zero: '아직 꽃이 없어요',
    );
    return '$_temp0';
  }

  @override
  String get flowerDaisy => '데이지';

  @override
  String get flowerCosmos => '코스모스';

  @override
  String get flowerTulip => '튤립';

  @override
  String get flowerForgetMeNot => '물망초';

  @override
  String get flowerSunflower => '해바라기';

  @override
  String get flowerMoonflower => '달맞이꽃';

  @override
  String seedStepsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count단계만 더 가면 꽃이 펴요',
    );
    return '$_temp0';
  }

  @override
  String get seedBloomed => '오늘 꽃이 폈어요';

  @override
  String get collectionTitle => '도감';

  @override
  String collectionCount(int found, int total) {
    return '$total개 중 $found개';
  }

  @override
  String get greetingMorning => '좋은 아침이에요';

  @override
  String get greetingDay => '좋은 오후예요';

  @override
  String get greetingEvening => '좋은 저녁이에요';

  @override
  String get composerHint => '할 일이나 습관 추가…';

  @override
  String get editItem => '수정';

  @override
  String get saveItem => '저장';

  @override
  String get iconLabel => '아이콘';

  @override
  String get ideasLabel => '추천';

  @override
  String get presetWater => '물 마시기';

  @override
  String get presetRead => '10분 읽기';

  @override
  String get presetWalk => '산책하기';

  @override
  String get presetCalm => '5분 심호흡';

  @override
  String get presetSleep => '11시 전에 눕기';

  @override
  String get presetPhone => '30분 폰 없이 지내기';

  @override
  String get appsChoose => '앱 선택';

  @override
  String appsChosenCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '앱·그룹 $count개 선택',
      zero: '아직 선택 안 함',
    );
    return '$_temp0';
  }

  @override
  String get appsSystemPickerBody =>
      'iPhone이 스크린 타임 접근을 요청한 뒤 목록을 보여 줘요. Socius는 몇 개를 골랐는지만 알고, 무엇인지는 몰라요.';

  @override
  String get screenTimeDenied =>
      '스크린 타임 접근이 꺼져 있어서 친구가 아직 나타날 수 없어요. \'앱 선택\'을 다시 눌러 허용해 주세요.';

  @override
  String get interceptTitleGeneric => '스크롤하기 전에…';

  @override
  String interceptPassGranted(int minutes) {
    return '$minutes분 동안 열려 있어요. 준비되면 그 앱으로 돌아가세요.';
  }

  @override
  String get shieldSeeList => '내 목록 보기';

  @override
  String get shieldOpenAnyway => '그래도 열기';

  @override
  String shieldWaitHint(String seconds, String minutes) {
    return '숨 한 번 쉬어요. $seconds초 뒤 다시 누르면 $minutes분 열려요.';
  }

  @override
  String get shieldNudgeTitle => '목록이 기다리고 있어요';

  @override
  String get shieldNudgeBody => '잘했어요. 눌러서 오늘 할 일을 골라 보세요.';

  @override
  String chatOpen(String name) {
    return '$name와(과) 대화';
  }

  @override
  String get chatBack => '오늘로 돌아가기';

  @override
  String get chatSend => '보내기';

  @override
  String get chatClear => '대화 지우기';

  @override
  String chatEmptyTitle(String name) {
    return '안녕, 난 $name';
  }

  @override
  String get chatEmptyBody => '무엇을 적을까요? 하나를 눌러 시작하세요:';

  @override
  String get chatStarterPlan => '오늘 계획 짜기';

  @override
  String get chatStarterUrge => '스크롤하고 싶어';

  @override
  String get chatStarterCheer => '나 잘하고 있어?';

  @override
  String chatThinking(String name) {
    return '$name 생각 중';
  }

  @override
  String get chatErrorNetwork => '지금은 답하지 못했어요. 연결을 확인하고 다시 해 주세요.';

  @override
  String get chatErrorKey => 'AI 서버가 거절했어요. 설정에서 서버 주소를 확인해 주세요.';

  @override
  String get chatOfflineReply =>
      '잘 이해하지 못했어요. @를 입력하면 적을 수 있는 것이 보여요. 목록에 넣을 수도 있어요:';

  @override
  String get chatOfferAdd => '할 일로 추가';

  @override
  String chatActionAdded(String title) {
    return '추가: $title';
  }

  @override
  String chatActionDone(String title) {
    return '완료: $title';
  }

  @override
  String chatActionNote(String title) {
    return '메모 저장: $title';
  }

  @override
  String get chatPlanEmpty => '목록이 비었어요. 스크롤 대신 하고 싶은 작은 일을 말해 주면 추가할게요.';

  @override
  String get chatPlanIntro => '오늘 아직 남은 일이에요:';

  @override
  String chatPlanFirst(String title) {
    return '“$title”부터 시작해요. 딱 2분만요.';
  }

  @override
  String get chatUrgeIntro => '그 충동은 몇 분이면 지나가요. 천천히 숨을 한 번 내쉬어요.';

  @override
  String chatUrgeTask(String title) {
    return '그리고 “$title”에 2분만 써 봐요.';
  }

  @override
  String chatCheerLevel(int level, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days일 연속이에요',
      zero: '오늘부터 새 연속 기록을 시작할 수 있어요',
    );
    return '지금 레벨 $level, $_temp0.';
  }

  @override
  String levelShort(int level) {
    return 'Lv $level';
  }

  @override
  String get levelRankSeed => '씨앗';

  @override
  String get levelRankSprout => '새싹';

  @override
  String get levelRankBud => '꽃봉오리';

  @override
  String get levelRankGardener => '정원사';

  @override
  String get levelRankKeeper => '숲지기';

  @override
  String xpGain(int xp) {
    return '+$xp XP';
  }

  @override
  String levelUp(int level) {
    return '레벨 $level!';
  }

  @override
  String get settingsAiTitle => 'AI 친구';

  @override
  String get settingsAiHelp =>
      '데이터는 이 기기에 남아요. 답변을 위해 메시지와 친구가 알아야 할 내용만 이 서버로 보내요.';

  @override
  String petOpen(String name) {
    return '$name의 집';
  }

  @override
  String get petFeed => '간식 주기';

  @override
  String petTreats(int count) {
    return '간식: $count';
  }

  @override
  String get petSectionCharacter => '캐릭터';

  @override
  String get petSectionOutfit => '꾸미기';

  @override
  String get petSectionHome => '집';

  @override
  String get petNone => '없음';

  @override
  String get petKindPebble => '조약돌';

  @override
  String get petKindCat => '고양이';

  @override
  String get petKindBunny => '토끼';

  @override
  String get petKindBear => '곰';

  @override
  String get petKindChick => '병아리';

  @override
  String get accScarf => '목도리';

  @override
  String get accBowTie => '나비넥타이';

  @override
  String get accGlasses => '안경';

  @override
  String get accRibbon => '리본';

  @override
  String get accCrown => '왕관';

  @override
  String get accPartyHat => '고깔모자';

  @override
  String get homeTent => '텐트';

  @override
  String get homeMushroom => '버섯집';

  @override
  String get homeCabin => '오두막';

  @override
  String missionItemsDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '할 일 $count개 끝내기',
    );
    return '$_temp0';
  }

  @override
  String rewardTreats(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '간식 $count개',
    );
    return '$_temp0';
  }

  @override
  String interceptAttempt(int count) {
    return '오늘 $count번째 시도';
  }

  @override
  String interceptLate(String name) {
    return '늦었어요. $name도 자러 가요. 당신도 그만 자요.';
  }

  @override
  String get breatheIn => '들이쉬기';

  @override
  String get breatheOut => '내쉬기';

  @override
  String petSleeping(String name) {
    return '$name은(는) 자고 있어요. 내일 봐요.';
  }

  @override
  String get appsSearch => '앱 검색';

  @override
  String get appsSectionTempting => '시간 뺏기기 쉬운 앱';

  @override
  String get appsSectionAll => '다른 모든 앱';

  @override
  String appsGuarding(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '앱 $count개 지키는 중',
    );
    return '$_temp0';
  }

  @override
  String get appsNoMatch => '그런 이름의 앱이 없어요.';

  @override
  String widgetOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '남은 일 $count개',
    );
    return '$_temp0';
  }

  @override
  String get widgetAllDone => '오늘 할 일 끝';

  @override
  String get widgetEmpty => '아직 계획이 없어요';

  @override
  String get widgetAddHint => '눌러서 작은 일 하나 추가해요.';

  @override
  String get widgetRest => '이제 쉬어요. 폰은 나중에.';

  @override
  String widgetWalked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '오늘 $count번 참음',
    );
    return '$_temp0';
  }

  @override
  String passTitle(String name) {
    return '$name이(가) 시간을 보고 있어요';
  }

  @override
  String passBody(String name) {
    return '시간이 다 되면 $name이(가) 돌아와요.';
  }

  @override
  String get passChannel => '그래도 열기 후 카운트다운';

  @override
  String get petKindPuppy => '강아지';

  @override
  String get petKindFox => '여우';

  @override
  String get petKindPenguin => '펭귄';

  @override
  String get petKindAxolotl => '우파루파';

  @override
  String get petKindCloud => '구름';

  @override
  String get petKindGhost => '유령';

  @override
  String get petKindDrop => '물방울';

  @override
  String get obEggTitle => '알을 골라요';

  @override
  String get obEggBody => '알마다 다른 친구가 태어나요. 언제든 바꿀 수 있어요.';

  @override
  String get obEggCta => '부화시키기';

  @override
  String get obHatchTap => '알을 톡 눌러요';

  @override
  String obHatched(String kind) {
    return '$kind 탄생!';
  }

  @override
  String get obFocusAsk => '어떤 일에 시간을 더 쓰고 싶어요?';

  @override
  String get obFocusBody => '원하는 만큼 골라요.';

  @override
  String get obAreaSleep => '푹 자기';

  @override
  String get obAreaMove => '몸 움직이기';

  @override
  String get obAreaLearn => '읽고 배우기';

  @override
  String get obAreaFocus => '집중해서 일하기';

  @override
  String get obAreaPeople => '소중한 사람들';

  @override
  String get obAreaRest => '휴식과 평온';

  @override
  String get obPlanTitle => '작게 시작하는 계획';

  @override
  String get obPlanBody => '일부러 작게 잡았어요. 원치 않는 건 해제하세요. 언제든 바꿀 수 있어요.';

  @override
  String get obHabitWater => '물 한 잔 마시기';

  @override
  String get obHabitSleep => '자기 전에 폰 치우기';

  @override
  String get obHabitMove => '10분 걷기';

  @override
  String get obHabitLearn => '10쪽 읽기';

  @override
  String get obHabitFocus => '25분 집중하기';

  @override
  String get obHabitPeople => '소중한 사람에게 연락하기';

  @override
  String get obHabitRest => '1분 천천히 호흡하기';

  @override
  String obReadyTitle(String name) {
    return '$name 준비 완료';
  }

  @override
  String obReadyBody(String name) {
    return '$name은(는) 다시 부르려고 알림을 보내지 않아요. 고른 앱을 열 때만 나타나요.';
  }

  @override
  String get settingsTheme => '화면 모드';

  @override
  String get themeSystem => '시스템';

  @override
  String get themeLight => '라이트';

  @override
  String get themeDark => '다크';

  @override
  String get settingsCompanion => '친구';

  @override
  String get settingsChangeLook => '캐릭터, 옷, 집';

  @override
  String get settingsAiServer => '서버 주소';

  @override
  String memoriesTitle(String name) {
    return '$name의 기억';
  }

  @override
  String get memoriesEmpty => '아직 없어요. 대화에서 알려 준 내용이 여기 보이고, 언제든 지울 수 있어요.';

  @override
  String chatActionExpense(String title) {
    return '지출 기록: $title';
  }

  @override
  String chatActionUpdated(String title) {
    return '변경: $title';
  }

  @override
  String chatActionDeleted(String title) {
    return '삭제: $title';
  }

  @override
  String chatActionRemembered(String title) {
    return '기억했어요: $title';
  }

  @override
  String chatActionForgot(String title) {
    return '잊었어요: $title';
  }

  @override
  String get spendingTitle => '지출';

  @override
  String get spendingToday => '오늘 지출';

  @override
  String get spendingHint => '커피 4500';

  @override
  String get spendingAdd => '지출 기록';

  @override
  String get spendingNeedAmount => '항목과 금액을 적어 주세요';

  @override
  String get spendingEmptyTitle => '이번 달 기록이 없어요';

  @override
  String get spendingEmptyBody => '산 것과 금액을 한 줄로 적어요.';

  @override
  String get catFood => '식비';

  @override
  String get catTransport => '교통';

  @override
  String get catShopping => '쇼핑';

  @override
  String get catBills => '공과금';

  @override
  String get catFun => '여가';

  @override
  String get catHealth => '건강';

  @override
  String get catOther => '기타';

  @override
  String get walletTitle => '지갑';

  @override
  String get walletEmptyTitle => '지갑이 비어 있어요';

  @override
  String get walletEmptyBody => '신분증, 티켓, 메모 사진을 보관하고 이름으로 찾아요.';

  @override
  String get walletCamera => '사진 찍기';

  @override
  String get walletGallery => '사진 선택';

  @override
  String get walletNameLabel => '사진 이름';

  @override
  String get walletNameHint => '신분증 앞면';

  @override
  String get walletSearch => '이름으로 검색';

  @override
  String get walletDeleteQuestion => '이 사진을 지갑에서 삭제할까요? 되돌릴 수 없어요.';

  @override
  String get walletPrivate => '사진은 이 휴대폰의 앱에만 남아요. AI로 보내지 않아요.';

  @override
  String get sectionToday => '오늘';

  @override
  String get tagTodo => '할 일';

  @override
  String get voiceStart => '말하기';

  @override
  String get voiceListening => '듣는 중…';

  @override
  String get voiceTapToSpeak => '마이크를 누르고 말해요';

  @override
  String get voiceAutoSend => '말을 멈추면 자동으로 보내요';

  @override
  String get voiceStop => '듣기 중지';

  @override
  String get voiceUnavailable => '음성 입력을 쓸 수 없어요. 마이크 권한을 확인해 주세요.';

  @override
  String get settingsCurrency => '통화';

  @override
  String get settingsCalendar => '달력';

  @override
  String get settingsLunar => '음력 날짜 표시';

  @override
  String lunarDate(int day, String month) {
    return '음력 $month/$day';
  }

  @override
  String lunarLeapMonth(int month) {
    return '$month(윤)';
  }

  @override
  String get expensePhotoAdd => '사진 추가';

  @override
  String get expensePhotoRemove => '사진 삭제';

  @override
  String get expenseScan => '영수증 스캔';

  @override
  String get expenseScanning => '영수증 읽는 중…';

  @override
  String get expenseScanFailed => '합계를 읽지 못했어요. 직접 입력해 주세요.';

  @override
  String get expenseScanNoServer => '스캔하려면 AI 친구가 필요해요. 설정에서 연결해 주세요.';

  @override
  String get expenseScanError => 'AI에 연결하지 못했어요. 사진은 첨부돼 있어요.';

  @override
  String get spendingDayEmpty => '지출 없음';

  @override
  String get composerShortcuts => '바로가기';

  @override
  String get chatNewDay => '오늘 · 대화는 매일 새로 시작해요';

  @override
  String get voiceNoSpeech => '아무 말도 안 들렸어요. 다시 해 주세요.';

  @override
  String get voiceNoPermission => '마이크가 허용되지 않았어요. 휴대폰 설정에서 켜 주세요.';

  @override
  String get voiceLanguage => '이 휴대폰은 아직 이 언어의 음성 인식을 지원하지 않아요.';

  @override
  String get voiceNetwork => '음성 인식에는 네트워크가 필요해요.';

  @override
  String get walletCardLocal => '이 휴대폰에만 저장';

  @override
  String get settingsScene => '배경 풍경';

  @override
  String get sceneAuto => '자동';

  @override
  String get sceneHills => '초록 언덕';

  @override
  String get sceneRice => '논';

  @override
  String get sceneBeach => '해변';

  @override
  String get sceneMountains => '산';

  @override
  String get sceneCity => '도시';

  @override
  String walletCardKeeper(String name) {
    return '$name이(가) 보관 중';
  }

  @override
  String walletCardCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '사진 $count장',
      zero: '사진 없음',
    );
    return '$_temp0';
  }

  @override
  String get summaryMinutesLabel => '열어 본 시간(분)';

  @override
  String get alarmChip => '알람';

  @override
  String get alarmBody => '아래에서 고른 것을 할 때까지 울려요.';

  @override
  String get alarmChannelName => '알람';

  @override
  String get alarmDone => '잘 일어났어요!';

  @override
  String get alarmContinue => '하루 시작';

  @override
  String get alarmWrong => '그건 아니에요. 다시 해 보세요.';

  @override
  String get repeatEveryDay => '매일';

  @override
  String get repeatRestDays => '쉴 날짜를 눌러요';

  @override
  String get focusTitle => '집중';

  @override
  String get focusStart => '시작';

  @override
  String get focusStop => '중지';

  @override
  String get focusStopQuestion => '이번 집중을 멈출까요?';

  @override
  String get focusAgain => '한 번 더';

  @override
  String get focusLeftTitle => '집중이 일찍 끝났어요';

  @override
  String get focusPrinciple =>
      '15초 넘게 다른 앱을 쓰면 집중이 끝나요. 화면 잠금은 괜찮아요. 멈춤 앱은 시간이 끝날 때까지 닫혀 있어요.';

  @override
  String interceptWaitClock(String time) {
    return '$time 대기';
  }

  @override
  String interceptMinutes(int minutes) {
    return '$minutes분';
  }

  @override
  String alarmHint(int count) {
    return '$count개를 맞히면 알람이 멈춰요';
  }

  @override
  String repeatRestCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '쉬는 날 $count일',
    );
    return '$_temp0';
  }

  @override
  String focusMinutes(int minutes) {
    return '$minutes분';
  }

  @override
  String focusDoneTitle(int minutes) {
    return '$minutes분 집중 완료';
  }

  @override
  String focusToday(int sessions, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      sessions,
      locale: localeName,
      other: '$sessions회',
    );
    return '오늘: $_temp0 · $minutes분';
  }

  @override
  String get awakeTitle => '일어났어요?';

  @override
  String get awakeBody => '일어났으면 눌러요. 아니면 2분 뒤 알람이 다시 울려요.';

  @override
  String get awakeAction => '일어났어요';

  @override
  String get alarmTest => '해 보기';

  @override
  String get alarmTestBanner => '연습 중 · 소리는 안 나요';

  @override
  String get alarmEmergency => '긴급: 5초간 길게 누르기';

  @override
  String get alarmAskLater => '5분 뒤에 정말 일어났는지 물어볼게요.';

  @override
  String get settingsLimits => '제한과 알람';

  @override
  String get settingsOpenLimit => '멈춤 앱 하루 열기 횟수';

  @override
  String get settingsOpenLimitOff => '제한 없음';

  @override
  String get settingsAskAwake => '알람 후 다시 확인';

  @override
  String get settingsAskAwakeHint =>
      '5분 뒤 \"일어났어요?\"라고 물어요. 답이 없으면 알람이 다시 울려요.';

  @override
  String interceptTimeUp(int minutes) {
    return '$minutes분이 다 됐어요';
  }

  @override
  String interceptLimitReached(int count) {
    return '오늘 $count번 열어 정한 한도에 닿았어요. 내일 봐요.';
  }

  @override
  String get interceptFocusing => '집중 중';

  @override
  String get interceptFocusTitle => '이 앱은 집중이 끝나면 열려요';

  @override
  String get interceptBackToFocus => '집중으로 돌아가기';

  @override
  String get calendarTitle => '달력';

  @override
  String get calendarAdd => '기억할 날 추가';

  @override
  String get calendarUpcoming => '다가오는 날';

  @override
  String get calendarNothing => '아직 없어요. +를 눌러 기억할 날을 추가해요.';

  @override
  String get calendarNoJournal => '이 날은 적어 둔 게 없어요.';

  @override
  String calendarSpent(String amount) {
    return '$amount 지출';
  }

  @override
  String calendarFocus(int minutes) {
    return '집중 $minutes분';
  }

  @override
  String get eventTitleHint => '무슨 날이에요? 할아버지 제사, 생일…';

  @override
  String get eventSolar => '양력';

  @override
  String get eventLunar => '음력';

  @override
  String get eventDay => '일';

  @override
  String get eventMonth => '월';

  @override
  String get eventYearly => '매년';

  @override
  String get eventRemind => '알림';

  @override
  String get eventRemindOnDay => '당일';

  @override
  String eventRemindDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days일 전',
    );
    return '$_temp0';
  }

  @override
  String get eventTime => '시간';

  @override
  String get eventToday => '오늘';

  @override
  String get eventTomorrow => '내일';

  @override
  String eventInDays(int days) {
    return '$days일 후';
  }

  @override
  String chatActionEvent(String label) {
    return '달력에 추가: $label';
  }

  @override
  String interceptEmergency(int left) {
    String _temp0 = intl.Intl.pluralLogic(
      left,
      locale: localeName,
      other: '긴급 · 오늘 $left회 남음',
    );
    return '$_temp0';
  }

  @override
  String get interceptEmergencyTitle => '긴급 패스를 쓸까요?';

  @override
  String interceptEmergencyBody(int minutes, int left) {
    return '오늘 남은 긴급 패스: $left. 바로 $minutes분 열려요.';
  }

  @override
  String get interceptEmergencyConfirm => '지금 열기';

  @override
  String interceptOpenShort(int minutes) {
    return '$minutes분 열기';
  }

  @override
  String get interceptEmergencyAdvice =>
      '정말 급해요? 대부분은 5분쯤 기다려도 괜찮아요.|지름길은 쓸수록 쉬워져요. 버릇이 되지 않게 해요.|이유가 있어서 만든 멈춤이에요. 꼭 필요할 때만 건너뛰어요.|내일의 당신은 기다렸길 바랄 거예요.|이 문은 심심할 때가 아니라 진짜 급할 때용이에요.|그냥 기다려 봐요. 생각보다 짧아요.';

  @override
  String get settingsStrictness => '엄격함';

  @override
  String settingsStrictnessHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '하루 $count번은 긴급 패스로 바로 열 수 있어요.',
      zero: '긴급 패스 없음: 열 때마다 기다려요.',
    );
    return '$_temp0';
  }

  @override
  String get strictnessGentle => '순하게';

  @override
  String get strictnessBalanced => '보통';

  @override
  String get strictnessStrict => '엄격';

  @override
  String get strictnessLocked => '잠금';

  @override
  String get undo => '실행 취소';

  @override
  String deleteQuestion(String title) {
    return '“$title” 삭제할까요?';
  }

  @override
  String eventDeleted(String title) {
    return '“$title” 삭제됨';
  }

  @override
  String get calendarAddToDay => '이 날에 추가';

  @override
  String get calendarHoldHint => '날짜를 길게 눌러 추가해요';

  @override
  String get eventTitleLabel => '이름';

  @override
  String get eventYear => '년';

  @override
  String get eventAllDay => '하루 종일';

  @override
  String get eventOtherTime => '기타';

  @override
  String get eventPassed => '이미 지난 날이에요';

  @override
  String get eventPresetMemorial => '기일';

  @override
  String get eventPresetBirthday => '생일';

  @override
  String get eventPresetAnniversary => '기념일';

  @override
  String get eventPresetAppointment => '약속';

  @override
  String get walletScreenTitle => '지갑';

  @override
  String get walletMoneyTab => '돈';

  @override
  String get walletPapersTab => '서류';

  @override
  String get chatMenu => '대화 메뉴';

  @override
  String get chatHistory => '지난 대화';

  @override
  String get chatHistoryEmpty => '아직 지난 대화가 없어요. 내일부터 매일의 대화가 여기 남아요.';

  @override
  String get chatSettings => '설정';

  @override
  String get walletEditPhoto => '자르기·회전';

  @override
  String get chatThinkingWords =>
      '생각 중|곰곰이|요리 중|고민 중|우려내는 중|휘젓는 중|끄적이는 중|파헤치는 중|보글보글|연결하는 중';

  @override
  String get walletLocked => '서류가 잠겨 있어요';

  @override
  String get walletUnlock => '잠금 해제';

  @override
  String get walletUnlockTitle => '서류 잠금 해제';

  @override
  String get voiceMute => '읽어 주기 끄기';

  @override
  String get voiceUnmute => '답변 읽어 주기';

  @override
  String get tourDay => '나의 하루';

  @override
  String get tourDayBody => '할 일과 작은 습관을 한 목록에.';

  @override
  String get tourScroll => '덜 스크롤';

  @override
  String get tourScrollBody => '시간 잡아먹는 앱 앞에서 잠깐 멈춤.';

  @override
  String get tourMoney => '돈과 날짜';

  @override
  String get tourMoneyBody => '지출을 적고 중요한 날을 놓치지 마요.';

  @override
  String get tourChat => '한 줄이면 끝';

  @override
  String get tourChatBody => '“커피 5000원”, “9시 엄마께 전화”라고 쓰거나 말하면 제자리에 들어가요.';

  @override
  String obTrialTitle(int days) {
    return '$days일간 모두 열림';
  }

  @override
  String get obTrialBody => '카드 필요 없어요. 자동 결제도 없어요.';

  @override
  String obTrialCta(int days) {
    return '$days일 무료 시작';
  }

  @override
  String obTrialThen(String price) {
    return '이후 월 $price부터. 요금제 보기';
  }

  @override
  String get trialToday => '오늘';

  @override
  String get trialTodayBody => '모든 기능이 열려요.';

  @override
  String trialDay(int day) {
    return '$day일차';
  }

  @override
  String get trialNoteBody => '앱 안에 조용히 안내해요. 알림은 없어요.';

  @override
  String get trialEndBody => '요금제를 골라 계속하거나 여기서 멈춰요.';

  @override
  String get planTitle => '내 요금제';

  @override
  String get planPro => 'Socius Pro';

  @override
  String get planProBody => '고마워요. 모든 기능이 열려 있어요.';

  @override
  String planTrialLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '무료 $count일 남음',
      one: '무료 마지막 날',
      zero: '무료 기간 종료',
    );
    return '$_temp0';
  }

  @override
  String get planTrialBody => '그때까지 모두 쓸 수 있어요. 요금제는 언제든 골라요.';

  @override
  String get planTrialOver => '무료 기간이 끝났어요';

  @override
  String planTrialOverBody(String name) {
    return '저장한 내용은 계속 볼 수 있어요. 새로 추가하고 $name이(가) 다시 앱 앞을 지키게 하려면 플랜을 선택하세요.';
  }

  @override
  String get planYearly => '연간';

  @override
  String get planMonthly => '월간';

  @override
  String planPerYear(String price) {
    return '연 $price';
  }

  @override
  String planPerMonth(String price) {
    return '월 $price';
  }

  @override
  String planSave(int percent) {
    return '$percent% 절약';
  }

  @override
  String get planContinueYearly => '연간으로 계속';

  @override
  String get planContinueMonthly => '월간으로 계속';

  @override
  String get planRenewNote => '해지 전까지 자동 갱신돼요. 스토어에서 언제든 해지할 수 있어요.';

  @override
  String get planRestore => '구매 복원';

  @override
  String get planRestoreNone => '이 계정에서 구매 내역을 찾지 못했어요.';

  @override
  String get planStoreUnavailable => '지금은 스토어를 이용할 수 없어요.';

  @override
  String get planFailed => '구매가 완료되지 않았어요. 청구된 금액은 없어요.';

  @override
  String get planSeePlans => '요금제 보기';

  @override
  String get quickNoticeTitle => '빠른 메모';

  @override
  String get quickNoticeBody => '“커피 5000원” 또는 “내일 9시 엄마께 전화”라고 입력';

  @override
  String get quickNoticeAction => '쓰기';

  @override
  String get quickNoticeHint => '지출 또는 할 일';

  @override
  String get settingsQuickNotice => '알림에서 빠른 메모';

  @override
  String get settingsQuickNoticeHint =>
      '앱을 열지 않고 지출이나 할 일을 적을 수 있는 조용한 고정 한 줄이에요.';

  @override
  String get chatQuickNoted => '적었어요.';

  @override
  String get settingsGeneral => '일반';

  @override
  String get settingsLook => '모양';

  @override
  String get itemDay => '날짜';

  @override
  String get chatQuickKept => '지금은 연결이 안 돼요. 이건 보관해 두었다가 연결되면 바로 볼게요.';

  @override
  String levelOpens(int count) {
    return '하루 열기 횟수: $count';
  }

  @override
  String get levelOpensNone => '하루 열기 횟수: 제한 없음';

  @override
  String levelFirstWait(String time) {
    return '첫 대기 시간: $time';
  }

  @override
  String levelPasses(int count) {
    return '하루 긴급 열기: $count';
  }

  @override
  String get levelWaitGrows => '열 때마다 다음 대기가 길어져요.';

  @override
  String dodgeRemoveWarning(String app) {
    return '$app을(를) 목록에서 뺐어요. 하루 안에 다시 넣으면 대기 시간이 두 배가 돼요.';
  }

  @override
  String dodgeCaught(String app, int factor) {
    return '$app이(가) 빠졌다가 다시 목록에 들어왔어요. 24시간 동안 대기 시간 ×$factor.';
  }

  @override
  String interceptPenalty(int factor) {
    return '지금 대기 시간은 ×$factor예요. 멈춘 앱을 목록에서 뺐다가 다시 넣었기 때문이에요.';
  }

  @override
  String get noticesTitle => '알림';

  @override
  String get noticesEmpty => '새 소식이 없어요.';

  @override
  String get noticesClear => '모두 지우기';

  @override
  String noticeDodgeTitle(int factor) {
    return '대기 시간 ×$factor';
  }

  @override
  String noticeDodgeBody(String app) {
    return '$app을(를) 목록에서 뺐다가 다시 넣었어요. 24시간 동안 대기가 길어져요.';
  }

  @override
  String get noticeQuickImportedTitle => '알림에서 저장했어요';

  @override
  String get noticeQuickReviewedTitle => '오프라인 메모를 확인했어요';

  @override
  String noticeLines(int count) {
    return '$count줄';
  }

  @override
  String get appsHistory => '목록 기록';

  @override
  String appsHistoryAdded(String app) {
    return '$app 추가';
  }

  @override
  String appsHistoryRemoved(String app) {
    return '$app 제외';
  }

  @override
  String appsHistoryCount(int count) {
    return '멈춘 항목이 $count개로 바뀜';
  }

  @override
  String get itemLate => '시간 지남';

  @override
  String get todayDone => '완료';

  @override
  String get appsGuardingNone => '아직 선택한 앱이 없어요';

  @override
  String get appsGuardingHint => '시간을 뺏기는 앱을 켜 주세요. 여기에 표시되며, 누르면 해제됩니다.';

  @override
  String get settingsSounds => '소리';

  @override
  String get planHeroTitle => 'SNS에서 내 시간을 되찾으세요';

  @override
  String get planHeroPause => '열기 전 잠깐 멈춤. 습관이 아니라 스스로 선택하게 됩니다';

  @override
  String get planHeroLimit => '하루 열기 횟수 제한, 기다림은 매번 길어집니다';

  @override
  String get planHeroLevels => '부드러움부터 잠금까지 네 단계의 엄격함';

  @override
  String get planStatWalks => '번 참았어요';

  @override
  String get planStatQuiet => '일 스크롤 없이';

  @override
  String get planAlso => '함께 제공: 할 일, 습관, 지출, 캘린더, 메모.';

  @override
  String get chatErrorLimit => 'AI 답장을 지금은 다 썼어요. @가 있는 줄은 계속 쓸 수 있어요.';

  @override
  String get chatErrorLimitPlans => '더 쓰려면 요금제 보기';

  @override
  String get chatErrorEmpty => '답을 만들지 못했어요. 다르게 말해 보세요.';

  @override
  String get expenseNote => '내용';

  @override
  String get expenseAmount => '금액';

  @override
  String get planPending => '결제가 확인을 기다리고 있어요. 완료되면 Pro가 자동으로 열립니다.';

  @override
  String get planLoading => '스토어에서 가격을 가져오는 중…';

  @override
  String get planPricesFailed => '가격을 불러오지 못했어요. 연결을 확인하고 다시 시도해 주세요.';

  @override
  String get planRetry => '다시 시도';

  @override
  String get planTerms => '이용약관';

  @override
  String get planPrivacy => '개인정보';

  @override
  String get planManage => '플랜 관리 또는 해지';

  @override
  String planStartFree(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n일 무료로 시작하기',
    );
    return '$_temp0';
  }

  @override
  String get planPopular => '가장 인기';

  @override
  String planNoteTrial(int n, String date, String price) {
    return '$n일 동안 무료예요. 첫 결제는 $date, $price이에요. 해지 전까지 자동 갱신돼요. 스토어에서 언제든 해지할 수 있어요.';
  }

  @override
  String planNoteNow(String price) {
    return '첫 결제는 오늘, $price이에요. 해지 전까지 자동 갱신돼요. 스토어에서 언제든 해지할 수 있어요.';
  }

  @override
  String get planSoFar => '지금까지 해낸 것';

  @override
  String get planStatDone => '해낸 일';

  @override
  String get planStatBlooms => '꽃이 핀 날';

  @override
  String obOfferTitleApps(String name, String apps) {
    return '$name이(가) $apps 스크롤은 줄이고 매일 할 일을 해내도록 도와줄게요';
  }

  @override
  String obOfferTitle(String name) {
    return '$name이(가) 스크롤은 줄이고 매일 할 일을 해내도록 도와줄게요';
  }

  @override
  String obOfferTwo(String first, String second) {
    return '$first, $second';
  }

  @override
  String get obOfferFree => '오늘: 무료';

  @override
  String obOfferCharge(String date) {
    return '$date: 첫 결제';
  }

  @override
  String obOfferNote(int day) {
    return '$day일째: 앱 안에서 알림';
  }

  @override
  String obOfferChoose(int day) {
    return '$day일째: 요금제를 고르거나 그만두기';
  }

  @override
  String get alarmMissionTitle => '알람 끄는 방법';

  @override
  String get alarmMissionBody => '알람이 조용해지기 전에 할 일을 고르세요. 퍼즐이 싫다면 쉬운 걸 고르면 돼요.';

  @override
  String get missionHold => '길게 누르기';

  @override
  String missionHoldBody(int seconds) {
    return '큰 버튼을 $seconds초 동안 누르고 있으면 돼요. 생각할 필요 없어요.';
  }

  @override
  String get missionShake => '휴대폰 흔들기';

  @override
  String missionShakeBody(int count) {
    return '$count번 흔드세요.';
  }

  @override
  String get missionSteps => '걷기';

  @override
  String missionStepsBody(int count) {
    return '휴대폰을 손에 들고 $count걸음 걸으세요.';
  }

  @override
  String get missionMatch => '그림 맞추기';

  @override
  String missionMatchBody(int count) {
    return '똑같은 그림을 $count번 눌러요. 숫자도 글자도 없어요.';
  }

  @override
  String get missionMath => '계산';

  @override
  String missionMathBody(int count) {
    return '계산 문제 $count개를 풀어요. 난이도를 고르세요.';
  }

  @override
  String get missionMathEasy => '쉬움';

  @override
  String get missionMathMedium => '보통';

  @override
  String get missionMathHard => '어려움';

  @override
  String get missionScan => '코드 스캔';

  @override
  String get missionScanBody =>
      '치약에 있는 것처럼 미리 고른 바코드나 QR 코드를 스캔해요. 인터넷 없이도 돼요.';

  @override
  String get missionScanChoose => '코드 고르기';

  @override
  String get missionScanChange => '코드 바꾸기';

  @override
  String get missionScanSaved => '코드를 저장했어요';

  @override
  String get missionScanPrompt => '사용할 바코드나 QR 코드에 카메라를 비추세요.';

  @override
  String get missionScanNoCamera =>
      '카메라를 사용할 수 없어요. 휴대폰 설정에서 허용하거나 다른 방법을 고르세요.';

  @override
  String get missionTry => '지금 해 보기';

  @override
  String get alarmHoldButton => '길게 눌러 끄기';

  @override
  String get alarmHoldHint => '원이 다 찰 때까지 버튼에서 손을 떼지 마세요';

  @override
  String get alarmShakeHint => '휴대폰을 흔드세요';

  @override
  String get alarmStepsHint => '일어나서 걸어 보세요';

  @override
  String get alarmMatchHint => '똑같은 그림을 누르세요';

  @override
  String get alarmScanHint => '고른 코드를 스캔하세요';

  @override
  String get alarmScanWrong => '다른 코드예요';

  @override
  String get alarmCantDo => '지금은 할 수 없어요';

  @override
  String get alarmFallback => '그림 맞추기로 바꿨어요.';

  @override
  String get alarmEased => '조금 더 쉽게 했어요.';

  @override
  String alarmCount(int done, int total) {
    return '$done / $total';
  }

  @override
  String get alarmRepeatNote => '이 iPhone에서는 알람이 끝없이 울리지 않고 연달아 여러 번 알려 줘요.';

  @override
  String get settingsAlarmMission => '알람 끄는 방법';

  @override
  String get wakeTitle => '기상';

  @override
  String wakeStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count일 연속 제시간 기상',
      zero: '아직 제시간에 일어난 날이 없어요',
    );
    return '$_temp0';
  }

  @override
  String get wakeEmpty => '끈 알람이 여기에 표시돼요.';

  @override
  String wakeUpIn(String time) {
    return '$time 만에 기상';
  }

  @override
  String get wakeEmergency => '긴급 종료함';

  @override
  String get obAlarmTitle => '알람을 어떻게 끄고 싶어요?';

  @override
  String get obAlarmBody =>
      '작은 일 하나를 할 때까지 알람이 계속 울려요. 나에게 맞는 걸 고르세요. 언제든 바꿀 수 있어요.';

  @override
  String get widgetSpendToday => '오늘';

  @override
  String get widgetSpendMonth => '이번 달';

  @override
  String get widgetQuickExpense => '지출';

  @override
  String get widgetQuickTodo => '할 일';

  @override
  String get widgetQuickVoice => '말하기';

  @override
  String journeyTitle(String name) {
    return '$name의 여행';
  }

  @override
  String journeyHomeHint(String name) {
    return '오늘 목록을 다 끝내거나 식물에 꽃을 피우면 $name이(가) 여행을 떠나요.';
  }

  @override
  String journeyDoneToday(String name) {
    return '$name은(는) 오늘 이미 다녀왔어요. 내일 또 가요.';
  }

  @override
  String journeyAway(String name, String time) {
    return '$name이(가) 놀러 나갔어요. $time에 이야기를 들고 돌아와요';
  }

  @override
  String journeyBack(String name) {
    return '$name이(가) 이야기를 가지고 돌아왔어요';
  }

  @override
  String get journeyHear => '이야기 듣기';

  @override
  String journeyFound(String name, String thing) {
    return '$name이(가) 가져온 것: $thing';
  }

  @override
  String get journeyJustListen => '그냥 듣기';

  @override
  String get journeyStageBaby => '아기';

  @override
  String get journeyStageSmall => '꼬마';

  @override
  String get journeyStageBig => '큰 친구';

  @override
  String get journeyStageGrown => '어른';

  @override
  String journeyGrow(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '여행을 $count번 더 다녀오면 $name이(가) 자라요',
    );
    return '$_temp0';
  }

  @override
  String journeyGrownUp(String name) {
    return '$name은(는) 다 자랐어요';
  }

  @override
  String journeyTrips(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '여행 $count번',
      zero: '아직 여행이 없어요',
    );
    return '$_temp0';
  }

  @override
  String get traitCurious => '호기심쟁이';

  @override
  String get traitCalm => '차분함';

  @override
  String get traitPlayful => '장난꾸러기';

  @override
  String get traitCaring => '다정함';

  @override
  String get traitBrave => '용감함';

  @override
  String get journeyCharacter => '성격';

  @override
  String journeyCharacterEmpty(String name) {
    return '$name의 질문에 답하면 성격이 만들어져요.';
  }

  @override
  String journeyBook(int count, int total) {
    return '발견한 것 · $count/$total';
  }

  @override
  String get journeyUnknown => '아직 못 찾았어요';

  @override
  String journeyEnergy(int count, int max) {
    return '여행 도시락 · $count/$max';
  }

  @override
  String journeyEnergyHint(String name) {
    return '배부른 $name은(는) 더 멀리 가서 더 귀한 걸 찾아요.';
  }

  @override
  String get tale0 => '개미 줄을 따라 개미집까지 갔어. 개미들은 몸보다 열 배 큰 걸 나르면서도 불평을 안 해.';

  @override
  String get tale1 => '연못가에 앉아 있었더니 개구리가 나를 믿고 옆에 앉았어. 둘 다 한마디도 안 했어. 완벽했어.';

  @override
  String get tale2 => '바람에 빙 돌다가 한동안 길을 잃었어. 그러다 우리 언덕이 보이니까 다 괜찮아졌어.';

  @override
  String get tale3 => '같은 길을 가는 달팽이를 만나서 달리기 시합을 했어. 누가 이겼는지는 말 안 할래.';

  @override
  String get tale4 => '비가 와서 커다란 잎 아래에서 기다리며 귀를 기울였어. 빗소리는 잎마다 다르더라.';

  @override
  String get tale5 => '제일 높은 바위에 올라갔어. 거기서 보면 하루가 통째로 작아 보이고 해낼 수 있을 것 같아.';

  @override
  String get tale6 => '새가 자기 노래의 세 음을 가르쳐 줬어. 집에 오는 내내 연습했어.';

  @override
  String get tale7 => '풀이 너무 폭신해서 잠들 뻔한 곳을 찾았어. 언젠가 너한테 보여 주려고 아껴 둘게.';

  @override
  String get tale8 => '뒤집힌 딱정벌레를 일으켜 줬어. 고맙단 말도 없이 가 버렸지만 괜찮아.';

  @override
  String get tale9 => '구름을 봤는데, 하나가 목록을 다 끝낸 너랑 똑같이 생겼더라.';

  @override
  String get tale10 => '징검다리로 개울을 건넜어. 세 번째 돌이 흔들렸지만 그래도 갔어.';

  @override
  String get tale11 => '햇빛이 금빛이 될 때까지 걸었는데, 그러고 나니 집에 와서 너한테 얘기하고 싶기만 했어.';

  @override
  String get find0 => '매끈한 강 조약돌';

  @override
  String get find1 => '깃털';

  @override
  String get find2 => '도토리';

  @override
  String get find3 => '네잎클로버';

  @override
  String get find4 => '조개껍데기';

  @override
  String get find5 => '솔방울';

  @override
  String get find6 => '빨간 단추';

  @override
  String get find7 => '말린 꽃';

  @override
  String get find8 => '아주 작은 등불';

  @override
  String get find9 => '한쪽 귀퉁이가 없는 지도';

  @override
  String get find10 => '별 모양 돌';

  @override
  String get find11 => '아침 안개가 담긴 병';

  @override
  String get find12 => '은방울';

  @override
  String get find13 => '돌이 된 나뭇잎';

  @override
  String get find14 => '집을 가리키는 나침반';

  @override
  String get find15 => '은하가 담긴 구슬';

  @override
  String get ask0 => '모르는 길을 만나면 그냥 따라가? 아니면 먼저 멈춰서 살펴봐?';

  @override
  String get ask0a => '따라가기';

  @override
  String get ask0b => '살펴보기';

  @override
  String get ask1 => '좋은 하루를 더 좋게 만드는 건 뭘까? 웃긴 놀이, 아니면 누군가에게 친절하기?';

  @override
  String get ask1a => '웃긴 놀이';

  @override
  String get ask1b => '친절한 일';

  @override
  String get ask2 => '조금 무서운 일이 있으면 그래도 해? 아니면 괜찮아질 때까지 기다려?';

  @override
  String get ask2a => '그래도 하기';

  @override
  String get ask2b => '조금 기다리기';

  @override
  String get ask3 => '한 시간이 비면 새로운 걸 배울래, 아니면 그냥 놀래?';

  @override
  String get ask3a => '배우기';

  @override
  String get ask3b => '그냥 놀기';

  @override
  String get ask4 => '친구가 힘든 하루를 보내면 곁에 있어 줄래, 아니면 문제를 해결하러 갈래?';

  @override
  String get ask4a => '곁에 있기';

  @override
  String get ask4b => '해결하기';

  @override
  String get ask5 => '저녁은 어떤 게 좋아? 조용하게, 아니면 신나게?';

  @override
  String get ask5a => '조용하게';

  @override
  String get ask5b => '신나게';

  @override
  String get guardOffTitle => '앱 일시 정지가 멈췄어요';

  @override
  String get guardOffBody => '권한이 꺼졌어요. 탭해서 다시 켜 주세요.';

  @override
  String get reminderNoPermission =>
      '저장했지만 이 앱의 알림이 꺼져 있어 알림이 울리지 않아요. 휴대폰 설정에서 켜 주세요.';

  @override
  String get widgetGuardTitle => '오늘의 SNS';

  @override
  String get widgetGuardSaved => '아낌';

  @override
  String get widgetGuardWaited => '기다림';

  @override
  String get widgetGuardWalks => '참음';

  @override
  String get widgetGuardOpens => '열어봄';

  @override
  String get widgetUnitMin => '분';

  @override
  String get widgetUnitHour => '시간';

  @override
  String progressLess(String time) {
    return '어제 이 시간보다 $time 적음';
  }

  @override
  String progressMore(String time) {
    return '어제 이 시간보다 $time 많음';
  }

  @override
  String get progressSame => '어제 이 시간과 같음';

  @override
  String get rewardNewOutfit => '새 꾸미기';

  @override
  String get rewardNewHome => '새 집';

  @override
  String get rewardTreatsEarned => '간식을 받았어요';

  @override
  String rewardGrew(String name) {
    return '$name이(가) 자랐어요';
  }

  @override
  String rewardOutfitUse(String name) {
    return '$name이(가) 지금 바로 착용할 수 있어요. 방에서 언제든 바꿀 수 있어요.';
  }

  @override
  String rewardHomeUse(String name) {
    return '이제 $name의 정원에 있어요. 홈 화면에서도 보여요.';
  }

  @override
  String rewardTreatsUse(String name) {
    return '간식은 $name의 밥이에요. 배가 부르면 여행을 떠나고 자라요.';
  }

  @override
  String rewardGrewUse(String name) {
    return '여행할 때마다 $name이(가) 조금씩 자라요.';
  }

  @override
  String get rewardWear => '지금 입기';

  @override
  String get rewardMoveIn => '이사하기';

  @override
  String rewardFeed(String name) {
    return '$name에게 주기';
  }

  @override
  String get rewardNice => '좋아요!';

  @override
  String get settingsLiveDay => 'Dynamic Island에 오늘 표시';

  @override
  String get settingsLiveDayHint =>
      '오늘 남은 일을 잠금 화면과 Dynamic Island에 계속 보여 주고, 지출을 적거나 할 일을 추가하는 버튼도 함께 표시해요.';

  @override
  String liveFocusBody(String name) {
    return '휴대폰은 내려놓으세요. $name이(가) 지켜보고 있어요.';
  }

  @override
  String get liveFocusDone => '세션 완료';

  @override
  String shieldLimitReached(String count) {
    return '오늘의 열기 횟수 $count회를 모두 썼어요. 내일 다시 열 수 있어요.';
  }

  @override
  String get liveTick => '완료';

  @override
  String journeyWidgetAway(String name) {
    return '$name이(가) 탐험 중이에요';
  }

  @override
  String get alarmKitTitle => '일어날 시간이에요';

  @override
  String get alarmKitOpen => 'Socius에서 끄기';

  @override
  String get alarmKitUsage => '휴대폰이 무음이거나 집중 모드여도 Socius가 알람을 울려요.';

  @override
  String get settingsDataTitle => '내 데이터';

  @override
  String get settingsExport => '내 데이터 내보내기';

  @override
  String get settingsExportHint =>
      '목록, 메모, 지출, 캘린더가 담긴 파일이야. 보관하거나 다른 곳으로 옮길 수 있어.';

  @override
  String get settingsDelete => '내 데이터 모두 삭제';

  @override
  String get settingsDeleteHint => '이 앱이 이 휴대폰에 저장한 모든 것을 지워.';

  @override
  String get settingsDeleteQuestion => '전부 삭제할까?';

  @override
  String get settingsDeleteBody =>
      '목록, 메모, 지출, 캘린더, 정원, 친구가 이 휴대폰에서 삭제돼. 되돌릴 수 없어. 유료 요금제는 해지되지 않아.';

  @override
  String get settingsDeleteConfirm => '모두 삭제';

  @override
  String get settingsDeleteDone => '모두 삭제했어. 앱을 닫았다가 다시 열면 처음부터 시작할 수 있어.';

  @override
  String get settingsSupport => '지원팀에 문의';

  @override
  String settingsVersion(String version) {
    return '버전 $version';
  }

  @override
  String get expenseDeleted => '지출을 삭제했어';

  @override
  String get homeAllNotes => '모든 메모';

  @override
  String get notesSearchHint => '메모 검색';

  @override
  String get notesEmpty => '아직 메모가 없어.';

  @override
  String get notesNoMatch => '일치하는 항목이 없어.';

  @override
  String get noteDeleted => '메모를 삭제했어';

  @override
  String get iconNames =>
      '물|책|걷기|달리기|휴식|잠|휴대폰 줄이기|식사|발바닥|토끼|새|벌|나뭇잎|해|하트|별|공부|글쓰기|일|코딩|음악|그림|자전거|헬스|청소|장보기|전화|약';

  @override
  String get blockWindows => '조용한 시간';

  @override
  String get blockWindowsNeedApps => '먼저 앱을 하나 이상 골라 주세요. 지금은 닫아 둘 앱이 없어요.';

  @override
  String get blockWindowSleep => '잠자는 시간';

  @override
  String get blockWindowWork => '일하는 시간';

  @override
  String get blockWindowStudy => '공부 시간';

  @override
  String blockWindowSleepNow(String name) {
    return '$name은(는) 자는 중';
  }

  @override
  String blockWindowWorkNow(String name) {
    return '$name은(는) 일하는 중';
  }

  @override
  String blockWindowStudyNow(String name) {
    return '$name은(는) 공부하는 중';
  }

  @override
  String blockWindowUntil(String time) {
    return '멈춘 앱은 $time에 다시 열려요.';
  }

  @override
  String blockWindowFrom(String time) {
    return '시작 $time';
  }

  @override
  String blockWindowTo(String time) {
    return '종료 $time';
  }

  @override
  String focusStopKeeps(String name) {
    return '이번 시간은 기록되지 않아요. $name이(가) 만들던 건 반쯤 된 채로 다음을 기다려요.';
  }

  @override
  String focusLeftKeeps(String name) {
    return '다른 앱으로 가서 이번 시간은 기록되지 않아요. $name이(가) 만들던 건 다음을 위해 간직할게요.';
  }

  @override
  String craftDone(String name, String thing) {
    return '$name이(가) 만들었어요: $thing. 살짝 삐뚤지만 아주 뿌듯해요.';
  }

  @override
  String craftHalfDone(String thing) {
    return '만드는 중: $thing';
  }

  @override
  String craftShelfTitle(String name) {
    return '$name의 작품';
  }

  @override
  String craftShelfHint(String name) {
    return '집중 한 번마다 $name이(가) 하나씩 완성해요.';
  }

  @override
  String get craftUnknown => '아직 안 만들었어요';

  @override
  String craftTimes(String thing, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count번 만들었어요',
    );
    return '$thing, $_temp0';
  }

  @override
  String get craftNames =>
      '머그컵|찻잔|벙어리장갑|스웨터|가방|우산|담요|꼬마 소파|램프|배|종|열쇠고리|케이크|장난감 자동차|로켓|손목시계|공책|메달|새집|로봇';

  @override
  String get craftColours => '분홍|노랑|초록|파랑';

  @override
  String get weekReportOpen => '지난주 돌아보기';

  @override
  String get weekReportTitle => '지난주';

  @override
  String weekReportPicture(String name) {
    return '작은 세상 속의 $name';
  }

  @override
  String weekReportWalked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '멈춘 앱을 열려다 그만둔 게 $count번이에요.',
    );
    return '$_temp0';
  }

  @override
  String weekReportMore(int count) {
    return '그 전 주보다 $count 많아요.';
  }

  @override
  String get weekReportSame => '그 전 주와 같아요.';

  @override
  String weekReportLess(int count) {
    return '그 전 주에는 $count이었어요.';
  }

  @override
  String weekReportRegained(String time) {
    return '멈춘 앱에서 보낸 시간이 그 전 주보다 $time 줄었어요. 그 시간은 다시 당신 거예요.';
  }

  @override
  String weekReportTime(String time, String before) {
    return '멈춘 앱에서 보낸 시간은 $time. 그 전 주에는 $before이었어요.';
  }

  @override
  String weekReportHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count시간',
    );
    return '$_temp0';
  }

  @override
  String weekReportMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count분',
    );
    return '$_temp0';
  }

  @override
  String weekReportOpened(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '멈춘 앱을 $count번 열었어요.',
    );
    return '$_temp0';
  }

  @override
  String weekReportOpenedMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '모두 합쳐 최대 $minutes분이에요.',
    );
    return '$_temp0';
  }

  @override
  String weekReportBloomed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count일 동안 꽃이 폈어. 내가 세어 봤어.',
      one: '하루 꽃이 폈어. 피는 걸 내가 봤어.',
    );
    return '$_temp0';
  }

  @override
  String weekReportDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개를 끝냈어요.',
    );
    return '$_temp0';
  }

  @override
  String weekReportFocused(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes분 집중했어요.',
    );
    return '$_temp0';
  }

  @override
  String get weekReportStepTurnBack => '이번 주에는 기다리는 동안 한 번 돌아서 보세요.';

  @override
  String weekReportStepPlant(int count) {
    return '하루에 작은 일 $count가지면 꽃이 펴요. 하나부터 시작해요.';
  }

  @override
  String get weekReportStepKeep => '지난주에 잘 됐던 걸 하나 골라 오늘 다시 해 봐요.';

  @override
  String get weekReportOwn => '목도리를 하나 떴어. 한쪽 끝이 더 길어. 난 아주 마음에 들어.';

  @override
  String get weekReportQuiet => '지난주에는 적어 둔 게 없어.';

  @override
  String get weekReportQuietOwn => '컵을 하나 만들었어. 손잡이는 삐뚤지만 물은 안 새.';

  @override
  String get weekReportQuietStep => '오늘은 작은 일 하나면 충분해요.';

  @override
  String get weekCardOpen => '공유할 이미지 만들기';

  @override
  String get weekCardShare => '공유';

  @override
  String weekCardTitle(String name) {
    return '$name와(과) 함께한 일주일';
  }

  @override
  String get weekCardRegained => '멈춘 앱 시간 감소';

  @override
  String weekCardWalked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '번 참음',
    );
    return '$_temp0';
  }

  @override
  String weekCardBloomed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '일 꽃 핌',
    );
    return '$_temp0';
  }

  @override
  String weekCardDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '개 완료',
    );
    return '$_temp0';
  }

  @override
  String weekCardFocus(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '분 집중',
    );
    return '$_temp0';
  }

  @override
  String obMatchTitle(String name) {
    return '$name이(가) 잘 맞을 것 같아요';
  }

  @override
  String obMatchSleep(String name) {
    return '$name은(는) 잠을 아주 잘 자요. 당신과 함께 일찍 자고 싶대요.';
  }

  @override
  String obMatchMove(String name) {
    return '$name은(는) 산책이라면 언제든 좋아해요. 더 움직이고 싶을 때 딱이에요.';
  }

  @override
  String obMatchLearn(String name) {
    return '$name은(는) 뭐든 궁금해해요. 읽고 배우는 데 딱이에요.';
  }

  @override
  String obMatchFocus(String name) {
    return '$name은(는) 당신이 일하는 동안 곁에 조용히 앉아 있을 줄 알아요.';
  }

  @override
  String obMatchPeople(String name) {
    return '$name은(는) 사랑하는 이들 곁에 있는 걸 좋아해요. 당신처럼요.';
  }

  @override
  String obMatchRest(String name) {
    return '$name은(는) 느긋하고 서두르는 법이 없어서, 쉴 때 함께하기 좋아요.';
  }

  @override
  String obMatchAnyone(String name) {
    return '$name은(는) 성격이 둥글둥글해서 누구와도 잘 지내요.';
  }

  @override
  String get obEggOthers => '또는 다른 알 고르기';

  @override
  String get obWorldLine =>
      '이 앱의 풍경 속에 사는 작은 생명체예요. 당신의 하루는 잘 알지만, 바깥일을 다 알지는 못해요.';

  @override
  String get obNameWhat => '나를 뭐라고 부르고 싶어?';

  @override
  String get obTimeAsk => '하루에 휴대폰을 몇 시간 정도 써요?';

  @override
  String get obTimeBody => '대략이면 돼요.';

  @override
  String obTimeHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours시간',
    );
    return '$_temp0';
  }

  @override
  String obTimeYear(int days) {
    return '모두 합치면 1년에 꼬박 $days일 정도예요. 직접 고른 숫자로 어림한 값이에요.';
  }

  @override
  String get accBeanie => '비니';

  @override
  String get accFlowerCrown => '화관';

  @override
  String get accHeadphones => '헤드폰';

  @override
  String get accBandana => '반다나';

  @override
  String get homeTreehouse => '나무 위의 집';

  @override
  String get homeIgloo => '이글루';

  @override
  String get talesByKind =>
      '바위 옆에서 한 시간 동안 가만히 앉아 있었어. 참새가 바위 말고 나한테 앉더라.|따뜻한 담장을 발견해서 안 누울 수가 없었어. 여행 시간이 거의 다 갔지. 그럴 만했어.|귀를 휘날리며 들판을 끝까지 달렸어. 너무 좋아서 다시 달려서 돌아왔지.|벌집이랑 악수했어. 벌들은 예의 바르더라. 이제는 좀 떨어져 다녀.|계단에서 뛰어내리면서 파닥였어. 짧았지만 분명히 날았어.|나뭇가지를 집까지 내내 들고 왔어. 대문에서 안 들어가더라. 아직 상의 중이야.|발자국을 아주 조용히 한참 따라갔어. 내 거였어.|배를 깔고 언덕을 미끄러져 내려왔어. 다 내려와서는 아주 진지하게 걸어 올라갔지.|물고기한테 인사했더니 뭐라고 대답하더라. 날씨 얘기였던 것 같아.|소풍 자리 위를 둥둥 떠서 그늘을 만들어 줬어. 누가 나무한테 고맙다고 했어.|호박을 놀래 주려고 했어. 꿈쩍도 안 해. 정말 용감한 호박이야.|세상을 거꾸로 보려고 잎사귀에 매달렸어. 똑같더라. 오리들만 놀란 표정이고.';

  @override
  String get talesByStage =>
      '오늘은 혼자서 방앗간 너머까지 갔어. 길이 계속 이어지더라. 늘 궁금했거든.|이제 제일 낮은 가지에 닿아. 위에는 아무것도 없었어. 두 번 확인했어.|갈대밭에 낡은 배가 있길래 올라타서 선장 놀이를 했어. 오리 한 마리가 타더니 네 마리가 더 왔어. 다 같이 방향을 정했는데 아무도 노를 안 저었어. 해가 기울 때 도착했다고 했더니, 다들 아주 만족해서 내렸어.|바다까지 땅을 파는 두더지를 만났어. 엄청 멀다고 했더니, 매일 점심 전까지만 판대. 잠깐 도와줬는데 순무가 나왔어. 두더지가 좋아했어. 순무는 계획에 없었대.|처음 여행 때 갔던 연못에 다시 갔어. 어마어마하게 큰 줄 알았는데 꽤 작더라. 개구리는 이제 할아버지가 됐어. 처음엔 날 못 알아보다가, 예전처럼 살짝 비켜 주길래 옆에 앉았어.|아주 작은 고슴도치가 숲 끝으로 가는 길을 물었어. 아는 길이라 그 애 속도에 맞춰 같이 걸었어. 오후가 다 갔지. 이것저것 많이 설명해 줬어. 절반쯤은 맞는 말이었어.';

  @override
  String get situationTales =>
      '목도리를 떴어. 한쪽 끝이 다른 쪽보다 두 배 넓어. 내가 보기엔 훌륭해.|들판에 있는 누군가에게 한참 손을 흔들었어. 허수아비였어. 우리끼리 비밀로 하자.|농담을 하나 만들었어. 달팽이는 왜 여행 가방을 들었을까? 이사 가느라. 아직 웃은 달팽이는 없어.|점토로 컵을 만들었어. 삐뚤어서 왼쪽이 새길래 오른쪽으로 마셔. 완벽하게 잘 돼.|하루 종일 부엉이한테 인사하는 연습을 했어. 막상 오니까 “맛있게 드세요”라고 해 버렸어. 아무것도 안 먹고 있었는데.|일주일 동안 매일 덤불한테 좋은 아침이라고 하고 물도 줬어. 고슴도치였어. 참 잘 참아 줬지.';

  @override
  String get situationRecalls =>
      '가는 길에 내가 뜬 목도리를 둘렀어. 넓은 쪽은 바람막이야.|허수아비 앞을 또 지나갔어. 이번엔 고개만 끄덕였어.|다른 달팽이한테 여행 가방 농담을 들려줬어. 아직 생각 중이야.|삐뚤어진 컵을 가져갔어. 이제 오른쪽도 새. 빨리 마시면 돼.|부엉이를 만나서 좋은 저녁이라고 제대로 인사했어. 그러고는 문에 부딪혔어.|오늘은 고슴도치가 먼저 좋은 아침이라고 했어. 난 물뿌리개를 들고 있었어. 습관이야.';

  @override
  String get situationOpen => '집에서 작은 일이 있었어요';

  @override
  String get situationClose => '얘기해 줘서 고마워';

  @override
  String get journeyAbilities =>
      '여행 이야기를 들려줘요|가끔 도시락 없이도 먼 곳의 물건을 찾아요|더 긴 이야기를 들려줘요|두 가지를 가져오기도 해요';

  @override
  String journeyNextAbility(String stage, String ability) {
    return '다음 ($stage): $ability';
  }

  @override
  String get tasteNames =>
      '산딸기|따뜻한 빵|국수|꿀|피클|당근|조용한 연못|높은 언덕|오래된 도서관|북적이는 시장|깊은 숲|바닷가|보슬비|첫눈 같은 새 눈|아침 안개|센 바람|따스한 햇볕|천둥';

  @override
  String get tasteTitle => '좋아하는 것, 싫어하는 것';

  @override
  String tasteLikes(String things) {
    return '좋아해요: $things';
  }

  @override
  String tasteDislikes(String things) {
    return '별로예요: $things';
  }

  @override
  String tasteMore(String name) {
    return '여행을 다녀올 때마다 $name에 대해 더 알게 돼요.';
  }

  @override
  String get petSectionRoom => '방';

  @override
  String get restTitle => '며칠 쉬어 가기';

  @override
  String restBody(String name) {
    return '연속 기록은 그대로이고, $name은(는) 집에서 쉬어요.';
  }

  @override
  String restLine(String name) {
    return '$name은(는) 집에서 쉬고 있어요. 천천히 와요.';
  }

  @override
  String get restEnd => '다시 왔어';

  @override
  String get seasonTitle => '계절 장식';

  @override
  String get seasonBody => '풍경에 살짝 더해지는 장식, 매달 달라져요.';

  @override
  String get seasonLocked => 'Pro에 포함돼요.';

  @override
  String voiceSpeaking(String name) {
    return '$name이(가) 말하는 중. 눌러서 끼어들기';
  }

  @override
  String get voiceInterrupt => '끼어들어 말하기';

  @override
  String get alarmStopped => '알람을 껐어요.';

  @override
  String get blockBreak => '차단 잠시 끄기';

  @override
  String get blockBreakPick => '시각 선택…';

  @override
  String blockBreakOn(String time) {
    return '$time까지 차단이 꺼져 있어요';
  }

  @override
  String get blockBreakEnd => '지금 다시 차단';

  @override
  String blockBreakLog(String time) {
    return '차단 끔: $time';
  }

  @override
  String get blockBreakEndLog => '차단 다시 켬';

  @override
  String get creditsTitle => '오늘의 크레딧';

  @override
  String creditsLeft(int count) {
    return '오늘 남은 크레딧: $count';
  }

  @override
  String get creditsUse => '채팅 메시지 하나에 크레딧 1~5개를 써요.';

  @override
  String creditsRefill(String time) {
    return '$time에 다시 채워져요.';
  }

  @override
  String creditsPro(int count) {
    return 'Pro는 하루 $count개예요.';
  }

  @override
  String get quickAddedSpending => '지출에 추가했어요';

  @override
  String get quickAddedTodo => '할 일에 추가했어요';

  @override
  String get quickFailed => '추가하지 못했어요';

  @override
  String quickFailedBody(String text) {
    return '“$text”을(를) 읽지 못했어요. 앱을 열어 확인해 주세요.';
  }

  @override
  String get quickNotYet => '아직 추가되지 않았어요';

  @override
  String get quickNotYetBody => '입력한 내용은 남아 있어요. 앱을 열면 추가돼요.';

  @override
  String get quickResultChannel => '빠른 메모 결과';

  @override
  String get emergencyOutTitle => '오늘 긴급 패스를 다 썼어요';

  @override
  String get emergencyOutBody => '자정에 다시 생겨요. 오늘 앱이 꼭 필요하면 차단을 잠시 끌 수 있어요.';

  @override
  String get emergencyHowTo => '차단을 끄는 방법';

  @override
  String get emergencyLast => '오늘 마지막 패스예요.';

  @override
  String breakGuideChoose(String card) {
    return '“$card”에서 시간을 골라요.';
  }

  @override
  String get breakGuideEnds => '시간이 끝나면 차단이 저절로 다시 켜져요.';

  @override
  String get breakGuideOpen => '그 화면 열기';

  @override
  String levelBreakWait(String time) {
    return '차단을 끄기 전 대기: $time';
  }

  @override
  String get levelForGentle => '가벼운 알림, 처음 시작하기 좋아요';

  @override
  String get levelForBalanced => '평소에 알맞은 정도의 멈춤';

  @override
  String get levelForStrict => '무심코 앱을 열게 될 때';

  @override
  String get levelForLocked => '시험, 마감, 제대로 쉬고 싶을 때';

  @override
  String get breakAskTitle => '차단을 끌까요?';

  @override
  String get breakAskBody => '먼저 숨을 한번 골라요. 시간이 지나면 버튼을 누를 수 있어요. 이 화면을 켜 두세요.';

  @override
  String get breakAskConfirm => '끄기';

  @override
  String get petTabGarden => '정원';

  @override
  String get petTabCloset => '옷장';

  @override
  String petAbout(String name) {
    return '$name 더 알아보기';
  }

  @override
  String get storyNew => '정원에 새로 생겼어요';

  @override
  String storyBlooms(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '꽃 $count송이가 피었어요',
    );
    return '$_temp0';
  }

  @override
  String storyNext(int count, String what) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '꽃 $count송이 더',
    );
    return '$_temp0: $what';
  }

  @override
  String get storyBareTitle => '텅 빈 땅';

  @override
  String storyBareText(String name) {
    return '$name, 이제 막 이사 왔어요. 꽃이 핀 날마다 한 송이씩 심어지고, 계속 남아 있어요.';
  }

  @override
  String get storyFirstTitle => '첫 번째 꽃';

  @override
  String storyFirstText(String name) {
    return '홀로 선 꽃을 $name, 아침마다 보러 가요.';
  }

  @override
  String get storyButterflyTitle => '나비가 찾아왔어요';

  @override
  String storyButterflyText(String name) {
    return '멀리서 꽃을 보고 왔대요. $name, 나비를 세어 보는 중이에요.';
  }

  @override
  String get storyFenceTitle => '작은 울타리';

  @override
  String storyFenceText(String name) {
    return '아무도 꽃을 밟지 않게 세운 $name의 작품이에요.';
  }

  @override
  String get storyLanternTitle => '길가의 등불';

  @override
  String storyLanternText(String name) {
    return '이제 밤에도 정원이 환해요. $name의 집으로 가는 길도 잘 보여요.';
  }

  @override
  String get storyTreeTitle => '꽃나무';

  @override
  String storyTreeText(String name) {
    return '첫날 심은 씨앗이 $name의 정원에서 가장 큰 나무가 되었어요. 이 정원은 당신이 만들었어요.';
  }

  @override
  String get billWeekly => '매주';

  @override
  String get billMonthly => '매월';

  @override
  String get billYearly => '매년';

  @override
  String get billRepeat => '반복';

  @override
  String billPay(String name) {
    return '$name 결제하기';
  }

  @override
  String get billDeleteOne => '이것만';

  @override
  String get billStop => '반복 중지';

  @override
  String get billStopHint => '앞으로의 결제와 할 일도 함께 삭제돼요';

  @override
  String billStopped(String name) {
    return '$name 반복을 중지했어요';
  }

  @override
  String get muteTitle => '이 앱들의 알림 끄기';

  @override
  String get muteBody => 'Socius는 어느 앱의 알림인지만 보고 내용은 읽지 않아요.';

  @override
  String get widgetGuardSpent => '사용 시간';

  @override
  String get noticesReadAll => '모두 읽음으로 표시';

  @override
  String headsUpOne(String title, String time) {
    return '곧 “$title” 할 시간이에요($time). 필요하면 불러 주세요.';
  }

  @override
  String headsUpTwo(String title, String time) {
    return '살짝 알려 줄게요. $time에 “$title” 있어요. 아직 여유 있어요.';
  }

  @override
  String headsUpThree(String title, String time) {
    return '$time에 “$title”. 슬슬 준비할까요?';
  }

  @override
  String get settingsHeadsUp => '시간 전에 메시지 받기';

  @override
  String get settingsHeadsUpHint => '할 일 15분 전, 일정 1시간 전에 친구가 메시지를 보내요.';

  @override
  String aiOnNote(String name) {
    return '$name은(는) Anthropic의 AI인 Claude로 답해요. 계속하면 메시지와 영수증 사진, 그리고 답장에 필요한 할 일, 지출, 캘린더, 기억한 내용이 전송되는 데 동의하게 돼요. 설정에서 끌 수 있어요.';
  }

  @override
  String aiConsentTitle(String name) {
    return '$name에게 메시지를 읽게 할까요?';
  }

  @override
  String aiConsentBody(String name) {
    return '$name의 답장에는 Anthropic의 AI인 Claude가 쓰여요. 메시지와 영수증 사진, 그리고 답장에 필요한 할 일, 지출, 캘린더, $name에게 기억해 달라고 한 내용이 전송돼요. 설정에서 끌 수 있어요.';
  }

  @override
  String get aiConsentAllow => '허용';

  @override
  String get settingsAiUse => 'AI 답장';

  @override
  String get settingsAiUseHint =>
      '스스로 읽지 못한 메시지를 답장에 필요한 내용과 함께 Anthropic의 Claude로 보내요. @가 있는 줄은 보내지 않아요. 꺼도 앱은 그대로 쓸 수 있어요.';

  @override
  String get billOnce => '한 번';

  @override
  String billStarts(String date) {
    return '시작일: $date';
  }

  @override
  String billNext(String date) {
    return '다음 결제: $date';
  }

  @override
  String get howBlooms => '하루에 좋은 선택을 네 번 하면 그날의 식물이 꽃을 피워요. 하루에 꽃은 한 송이까지예요.';

  @override
  String get treatsHowTitle => '간식을 얻는 방법';

  @override
  String get goodItem => '목록의 할 일 하나 끝내기';

  @override
  String get goodWalk => '멈춘 앱에서 돌아 나오기';

  @override
  String get goodFocus => '집중 시간 하나 마치기';

  @override
  String get growToday => '오늘의 식물';

  @override
  String growLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '좋은 선택 $count번이면 꽃이 펴요.',
    );
    return '$_temp0';
  }

  @override
  String get growDone => '꽃이 폈어요. 내일은 새 씨앗으로 또 한 송이를 피워요.';

  @override
  String get growHow => '하나마다 한 단계예요. 하루에 한 송이까지라서, 여러 날 할수록 꽃이 늘어요.';

  @override
  String get flowerUnknownTitle => '아직 만나지 못한 꽃';

  @override
  String get flowerUnknownBody =>
      '매일의 씨앗에는 꽃 한 종류가 숨어 있어요. 꽃을 피우면 무엇인지 알 수 있어요. 더 드문 꽃도 있어요.';

  @override
  String get obPermTitle => '친구에게 필요한 것';

  @override
  String get obPermBody => '나중에 휴대폰 설정에서 언제든 바꿀 수 있어요.';

  @override
  String get permNotifyTitle => '알림과 알람';

  @override
  String get permNotifyBody => '알림이 없으면 목록의 할 일을 알려 줄 수 없어요. 직접 설정한 것만 보내요.';

  @override
  String get permNotifyOff => '알림이 꺼져 있어요. 휴대폰 설정에서 켤 수 있어요.';

  @override
  String get permAllow => '허용';

  @override
  String get permGranted => '허용됨';

  @override
  String get cutbackTitle => '매주 조금씩 줄이기';

  @override
  String get cutbackIntro =>
      '어디까지 줄이고 싶은지 고르세요. 목표는 매주 한 단계씩 내려가고, 도달한 뒤에도 동반자가 계속 지켜봐요. 습관을 위한 계획이며 의학적 치료가 아니에요.';

  @override
  String get cutbackStart => '오늘 시작';

  @override
  String get cutbackNeedApps => '먼저 줄이고 싶은 앱을 고르세요.';

  @override
  String get cutbackRule => '며칠 힘들었나요? 목표가 기다리거나 한 단계 돌아가요. 처음부터 다시 하지 않아요.';

  @override
  String get cutbackStop => '계획 끝내기';

  @override
  String get cutbackStopBody => '이 계획의 진행 상황이 지워져요. 앱 멈춤은 그대로예요.';

  @override
  String get missionToday => '오늘의 미션';

  @override
  String missionWithin(String goal) {
    return '선택한 앱은 최대 $goal';
  }

  @override
  String missionLeft(String left) {
    return '오늘 $left 남음';
  }

  @override
  String get missionOver => '오늘 목표를 넘었어요. 그럴 수 있어요. 내일 새 미션이 있어요.';

  @override
  String get missionDone => '오늘은 완료';

  @override
  String missionDaysDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '미션 $count개 완료',
    );
    return '$_temp0';
  }

  @override
  String get missionHow => '하루에 미션 하나. 몇 주에 걸쳐 조금씩 어려워져요. 연속으로 하지 않아도 돼요.';

  @override
  String get giftNext => '다음 선물';

  @override
  String giftAfter(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '미션 $count개 후에 받아요',
    );
    return '$_temp0';
  }

  @override
  String get rewardMissionDone => '미션 완료';

  @override
  String cutbackUsual(String time) {
    return '지난 7일 동안 이 앱들을 하루 평균 약 $time 사용했어요.';
  }

  @override
  String get cutbackGuess => '평소 하루에 이 앱들을 얼마나 사용하나요?';

  @override
  String get cutbackGuessNote => '대략이면 돼요. 너무 낮게 잡았다면 사흘 뒤에 바로잡아요.';

  @override
  String get cutbackTarget => '도달하고 싶은 시간';

  @override
  String cutbackPerDay(String time) {
    return '하루 $time';
  }

  @override
  String cutbackWeeks(int count, String goal) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '오늘 목표는 $goal. 도달까지 약 $count주.',
    );
    return '$_temp0';
  }

  @override
  String cutbackFromTo(String from, String to) {
    return '하루 $from에서 $to(으)로';
  }

  @override
  String cutbackWeek(int week) {
    return '$week주차';
  }

  @override
  String get cutbackThen =>
      '그다음에는 그대로 유지해요. 다시 늘어나면 목표가 한 단계 물러났다가 함께 다시 내려가요.';

  @override
  String get cutbackDown => '지난주가 좋았으니 목표를 한 단계 낮췄어요.';

  @override
  String get cutbackStay => '지난주는 들쭉날쭉해서 목표를 그대로 두었어요.';

  @override
  String get cutbackUp => '지난주는 힘들었으니 목표를 한 단계 되돌렸어요. 잃은 건 없어요.';

  @override
  String get cutbackThere => '도달했어요. 이제 유지할 차례예요.';

  @override
  String cutbackKept(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count주째 유지 중이에요. 동반자가 계속 함께해요.',
    );
    return '$_temp0';
  }

  @override
  String get cutbackChange => '목표 바꾸기';

  @override
  String get cutbackRough => 'iPhone은 앱 사용 시간을 대략만 알려줘서 여기의 시간은 어림값이에요.';

  @override
  String get commandSpendExample => '5000원 커피';

  @override
  String get commandTodoExample => '내일 9시 엄마께 전화';

  @override
  String get commandHabitExample => '매일 21시 책 읽기';

  @override
  String get commandEventExample => '엄마 생일 5월 12일';

  @override
  String get commandNoteExample => '선물 아이디어: 파란 목도리';

  @override
  String get chatHelpIntro => '기호로 시작하면 AI 없이 바로 적어 둘게요:';

  @override
  String chatHelpOwn(String words) {
    return '$words도 돼요.';
  }

  @override
  String chatNeedAmount(String example) {
    return '얼마였어요? 이렇게요: $example';
  }

  @override
  String chatNeedDay(String example) {
    return '며칠이에요? 이렇게요: $example';
  }

  @override
  String chatNeedWords(String example) {
    return '기호 뒤에 써 주세요: $example';
  }

  @override
  String chatUnread(String text) {
    return '“$text”은(는) 읽지 못했어요.';
  }

  @override
  String get quickAddedNote => '메모에 추가했어요';

  @override
  String get quickEveryDay => '매일';

  @override
  String get chatHintSigns => '커피 5000원, 또는 @ 입력';

  @override
  String get chatSigns => '적을 수 있는 것';
}
