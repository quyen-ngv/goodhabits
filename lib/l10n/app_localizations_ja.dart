// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appTitle => 'Socius';

  @override
  String get todaySectionTitle => '今日';

  @override
  String todayProgress(int done, int total) {
    return '$total件中$done件完了';
  }

  @override
  String get emptyTodayTitle => 'まだ予定なし';

  @override
  String get emptyTodayBody => 'スクロールよりやりたい小さなことを、ひとつ追加しよう。';

  @override
  String get addItem => '追加';

  @override
  String get addItemHint => '何をしたい？';

  @override
  String get kindTodo => 'ToDo';

  @override
  String get kindHabit => '習慣';

  @override
  String get habitRepeatsDaily => '毎日';

  @override
  String streakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count日連続',
      one: '1日連続',
    );
    return '$_temp0';
  }

  @override
  String get delete => '削除';

  @override
  String get itemDeleted => '削除したよ';

  @override
  String get loadError => 'うまくいかなかった。もう一度試してね。';

  @override
  String get retry => '再試行';

  @override
  String get moodSleepy => '今日は何かちょっと計画する？';

  @override
  String get moodWaiting => 'ここにいるよ。どれから始める？';

  @override
  String get moodHappy => 'いいね、進んでる。';

  @override
  String get moodProud => '全部完了。今日もよくがんばったね。';

  @override
  String get settingsTitle => '設定';

  @override
  String get language => '言語';

  @override
  String get languageSystem => '端末の設定';

  @override
  String get settingsApps => '控えたいアプリ';

  @override
  String get settingsCompanionName => '相棒の名前';

  @override
  String get save => '保存';

  @override
  String get next => '次へ';

  @override
  String get notNow => 'あとで';

  @override
  String get getStarted => 'はじめる';

  @override
  String get notesTitle => 'メモ';

  @override
  String get notesHint => 'ちょっとメモ…';

  @override
  String get notesEmptyTitle => 'まだメモはないよ';

  @override
  String get notesEmptyBody => '頭の中でぐるぐるする考えは、書き出しちゃおう。';

  @override
  String get summaryTitle => '今日のまとめ';

  @override
  String get summaryResistedLabel => 'スクロールをやめた回数';

  @override
  String get summaryContinuedLabel => 'それでも見た回数';

  @override
  String get reminderAdd => 'リマインダーを追加';

  @override
  String reminderAt(String time) {
    return '$timeに通知';
  }

  @override
  String get reminderRemove => '通知を消す';

  @override
  String get reminderBody => 'そろそろ、やる？';

  @override
  String get reminderChannelName => 'リマインダー';

  @override
  String get onboardingWelcomeTitle => '相棒を紹介するね';

  @override
  String get onboardingWelcomeBody => 'スクロールを減らして大事なことを増やす、その毎日に寄り添うよ。';

  @override
  String get onboardingNameLabel => '名前をつけてね';

  @override
  String get appsTitle => '使う時間を減らしたいアプリは？';

  @override
  String get appsBody => '開こうとしたら、相棒が声をかけるよ。';

  @override
  String get appsNoneInstalled => 'このスマホには対応アプリが入っていないよ。';

  @override
  String get blockerUnsupported => 'この端末では、アプリの前に割り込む機能はまだ使えないよ。';

  @override
  String get permissionTitle => '相棒に声をかけさせてね';

  @override
  String get permissionBody =>
      '対象アプリを開いたことに気づくには、2つの権限が必要です。どのアプリが開かれたかを知る「使用状況へのアクセス」と、ひと休み画面を出す「他のアプリの上に重ねて表示」です。画面の内容を読むことはなく、データがスマホの外に出ることもありません。';

  @override
  String get permissionSteps =>
      'ボタンをタップしてSociusを探してオンに。戻ったら、もう一度タップして2つ目の権限もオンにしてね。';

  @override
  String get permissionOpenSettings => '設定を開く';

  @override
  String get permissionMissing => '権限がオフなので、まだ相棒は声をかけられないよ。';

  @override
  String interceptTitle(String app) {
    return '$appを開く前に…';
  }

  @override
  String get interceptSuggest => '代わりにこれはどう？';

  @override
  String get interceptNoSuggestions => 'ひと呼吸。今、本当にスクロールしたい？';

  @override
  String get interceptLeave => 'やめておく';

  @override
  String interceptContinue(String app, int minutes) {
    return '$appを$minutes分開く';
  }

  @override
  String interceptWait(int seconds) {
    return 'あと$seconds秒';
  }

  @override
  String get gardenTitle => 'きみの庭';

  @override
  String gardenBloomDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '花が咲いた日：$count日',
      one: '花が咲いた日：1日',
      zero: 'まだ花はないよ',
    );
    return '$_temp0';
  }

  @override
  String get flowerDaisy => 'デイジー';

  @override
  String get flowerCosmos => 'コスモス';

  @override
  String get flowerTulip => 'チューリップ';

  @override
  String get flowerForgetMeNot => '勿忘草';

  @override
  String get flowerSunflower => 'ひまわり';

  @override
  String get flowerMoonflower => '夜顔';

  @override
  String seedStepsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'あと$count段で咲くよ',
      one: 'あと1段で咲くよ',
    );
    return '$_temp0';
  }

  @override
  String get seedBloomed => '今日咲いたよ';

  @override
  String get collectionTitle => 'コレクション';

  @override
  String collectionCount(int found, int total) {
    return '$found/$total';
  }

  @override
  String get greetingMorning => 'おはよう';

  @override
  String get greetingDay => 'こんにちは';

  @override
  String get greetingEvening => 'こんばんは';

  @override
  String get composerHint => 'ToDoや習慣を追加…';

  @override
  String get editItem => '編集';

  @override
  String get saveItem => '保存';

  @override
  String get iconLabel => 'アイコン';

  @override
  String get ideasLabel => 'アイデア';

  @override
  String get presetWater => '水を飲む';

  @override
  String get presetRead => '10分読書';

  @override
  String get presetWalk => '散歩する';

  @override
  String get presetCalm => '5分深呼吸';

  @override
  String get presetSleep => '11時には寝る';

  @override
  String get presetPhone => '30分スマホなし';

  @override
  String get appsChoose => 'アプリを選ぶ';

  @override
  String appsChosenCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'アプリ・グループ$count件を選択中',
      one: 'アプリ・グループ1件を選択中',
      zero: 'まだ未選択',
    );
    return '$_temp0';
  }

  @override
  String get appsSystemPickerBody =>
      'iPhoneがスクリーンタイムへのアクセスを確認したあと、一覧を表示します。Sociusにわかるのは選んだ数だけで、どれを選んだかはわかりません。';

  @override
  String get screenTimeDenied =>
      'スクリーンタイムへのアクセスがオフなので、まだ相棒は声をかけられないよ。「アプリを選ぶ」をもう一度タップして許可してね。';

  @override
  String get interceptTitleGeneric => 'スクロールする前に…';

  @override
  String interceptPassGranted(int minutes) {
    return '$minutes分間開けるよ。準備ができたらアプリに戻ってね。';
  }

  @override
  String get shieldSeeList => 'リストを見る';

  @override
  String get shieldOpenAnyway => 'それでも開く';

  @override
  String shieldWaitHint(String seconds, String minutes) {
    return 'ひと呼吸。$seconds秒後にもう一度タップすると$minutes分開けるよ。';
  }

  @override
  String get shieldNudgeTitle => 'リストが待ってるよ';

  @override
  String get shieldNudgeBody => 'えらい！タップして今日のことをひとつ選ぼう。';

  @override
  String chatOpen(String name) {
    return '$nameと話す';
  }

  @override
  String get chatBack => '今日に戻る';

  @override
  String get chatSend => '送信';

  @override
  String get chatClear => '会話を消す';

  @override
  String chatEmptyTitle(String name) {
    return 'やあ、$nameだよ';
  }

  @override
  String get chatEmptyBody => '何をメモする？タップして始めてね：';

  @override
  String get chatStarterPlan => '今日の計画を立てて';

  @override
  String get chatStarterUrge => 'スクロールしたい気分';

  @override
  String get chatStarterCheer => '調子はどう見える？';

  @override
  String chatThinking(String name) {
    return '$nameが考え中';
  }

  @override
  String get chatErrorNetwork => '今は返事できなかった。接続を確認してもう一度試してね。';

  @override
  String get chatErrorKey => 'AIサーバーに拒否されたよ。設定でサーバーアドレスを確認してね。';

  @override
  String get chatOfflineReply =>
      'うまく読み取れなかったよ。@ と入力するとメモできることが見られるよ。リストに入れることもできるよ：';

  @override
  String get chatOfferAdd => 'ToDoに追加';

  @override
  String chatActionAdded(String title) {
    return '追加：$title';
  }

  @override
  String chatActionDone(String title) {
    return '完了：$title';
  }

  @override
  String chatActionNote(String title) {
    return 'メモ保存：$title';
  }

  @override
  String get chatPlanEmpty => 'リストは空っぽ。スクロールよりやりたい小さなことを教えて。追加するね。';

  @override
  String get chatPlanIntro => '今日まだ残ってるのはこれ：';

  @override
  String chatPlanFirst(String title) {
    return 'まず「$title」から。最初の2分だけでいいよ。';
  }

  @override
  String get chatUrgeIntro => 'その気持ちは数分で落ち着くよ。一度ゆっくり息を吐いて。';

  @override
  String chatUrgeTask(String title) {
    return 'それから「$title」を2分やってみよう。';
  }

  @override
  String chatCheerLevel(int level, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '連続$days日だよ',
      one: '連続1日だよ',
      zero: '今日から新しい連続記録を始められるよ',
    );
    return '今はレベル$level、$_temp0。';
  }

  @override
  String levelShort(int level) {
    return 'Lv $level';
  }

  @override
  String get levelRankSeed => 'たね';

  @override
  String get levelRankSprout => 'ふたば';

  @override
  String get levelRankBud => 'つぼみ';

  @override
  String get levelRankGardener => '庭師';

  @override
  String get levelRankKeeper => '森の番人';

  @override
  String xpGain(int xp) {
    return '+$xp XP';
  }

  @override
  String levelUp(int level) {
    return 'レベル$level！';
  }

  @override
  String get settingsAiTitle => 'AI相棒';

  @override
  String get settingsAiHelp =>
      'データはこの端末に保存されます。返事をするために、メッセージと相棒に必要な情報はこのサーバーに送られます。';

  @override
  String petOpen(String name) {
    return '$nameのおうち';
  }

  @override
  String get petFeed => 'おやつ';

  @override
  String petTreats(int count) {
    return 'おやつ：$count';
  }

  @override
  String get petSectionCharacter => 'キャラ';

  @override
  String get petSectionOutfit => 'きせかえ';

  @override
  String get petSectionHome => 'おうち';

  @override
  String get petNone => 'なし';

  @override
  String get petKindPebble => 'こいし';

  @override
  String get petKindCat => 'ねこ';

  @override
  String get petKindBunny => 'うさぎ';

  @override
  String get petKindBear => 'くま';

  @override
  String get petKindChick => 'ひよこ';

  @override
  String get accScarf => 'マフラー';

  @override
  String get accBowTie => '蝶ネクタイ';

  @override
  String get accGlasses => 'めがね';

  @override
  String get accRibbon => 'リボン';

  @override
  String get accCrown => '王冠';

  @override
  String get accPartyHat => 'パーティー帽';

  @override
  String get homeTent => 'テント';

  @override
  String get homeMushroom => 'きのこの家';

  @override
  String get homeCabin => '山小屋';

  @override
  String missionItemsDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件終わらせる',
      one: 'ひとつ終わらせる',
    );
    return '$_temp0';
  }

  @override
  String rewardTreats(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'おやつ$count個',
      one: 'おやつ1個',
    );
    return '$_temp0';
  }

  @override
  String interceptAttempt(int count) {
    return '今日$count回目';
  }

  @override
  String interceptLate(String name) {
    return 'もう遅いよ。$nameは寝るところ。きみもどう？';
  }

  @override
  String get breatheIn => '吸って';

  @override
  String get breatheOut => '吐いて';

  @override
  String petSleeping(String name) {
    return '$nameはおやすみ中。また明日ね。';
  }

  @override
  String get appsSearch => 'アプリを検索';

  @override
  String get appsSectionTempting => '時間を忘れがちなアプリ';

  @override
  String get appsSectionAll => 'その他のアプリ';

  @override
  String appsGuarding(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count個のアプリを見張り中',
      one: '1個のアプリを見張り中',
    );
    return '$_temp0';
  }

  @override
  String get appsNoMatch => 'その名前のアプリはないよ。';

  @override
  String widgetOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'あと$count件',
      one: 'あと1件',
    );
    return '$_temp0';
  }

  @override
  String get widgetAllDone => '今日は全部完了';

  @override
  String get widgetEmpty => 'まだ予定なし';

  @override
  String get widgetAddHint => 'タップして小さなことをひとつ追加。';

  @override
  String get widgetRest => '休む時間。スマホはあとで。';

  @override
  String widgetWalked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '今日のがまん$count回',
      one: '今日のがまん1回',
    );
    return '$_temp0';
  }

  @override
  String passTitle(String name) {
    return '$nameが時間を見ているよ';
  }

  @override
  String passBody(String name) {
    return '時間になったら$nameが戻ってくるよ。';
  }

  @override
  String get passChannel => '「それでも開く」後のカウントダウン';

  @override
  String get petKindPuppy => 'こいぬ';

  @override
  String get petKindFox => 'きつね';

  @override
  String get petKindPenguin => 'ペンギン';

  @override
  String get petKindAxolotl => 'ウーパールーパー';

  @override
  String get petKindCloud => 'くも';

  @override
  String get petKindGhost => 'おばけ';

  @override
  String get petKindDrop => 'しずく';

  @override
  String get obEggTitle => '卵を選んでね';

  @override
  String get obEggBody => '卵ごとに違う友だちが生まれるよ。いつでも変えられる。';

  @override
  String get obEggCta => 'この卵にする';

  @override
  String get obHatchTap => '卵をタップ';

  @override
  String obHatched(String kind) {
    return '$kindがうまれた！';
  }

  @override
  String get obFocusAsk => '何にもっと時間を使いたい？';

  @override
  String get obFocusBody => 'いくつでも選んでね。';

  @override
  String get obAreaSleep => 'ぐっすり眠る';

  @override
  String get obAreaMove => '体を動かす';

  @override
  String get obAreaLearn => '読書と学び';

  @override
  String get obAreaFocus => '集中して作業';

  @override
  String get obAreaPeople => '大切な人';

  @override
  String get obAreaRest => '休息と安らぎ';

  @override
  String get obPlanTitle => 'はじめの小さなプラン';

  @override
  String get obPlanBody => 'わざと小さめ。いらないものは外してね。あとで変えられるよ。';

  @override
  String get obHabitWater => '水を1杯飲む';

  @override
  String get obHabitSleep => '寝る前はスマホを置く';

  @override
  String get obHabitMove => '10分歩く';

  @override
  String get obHabitLearn => '本を10ページ読む';

  @override
  String get obHabitFocus => '25分集中する';

  @override
  String get obHabitPeople => '大切な人にメッセージ';

  @override
  String get obHabitRest => '1分ゆっくり呼吸';

  @override
  String obReadyTitle(String name) {
    return '$nameの準備OK';
  }

  @override
  String obReadyBody(String name) {
    return '$nameは、呼び戻すための通知は送らないよ。選んだアプリを開いたときだけ現れるんだ。';
  }

  @override
  String get settingsTheme => '外観';

  @override
  String get themeSystem => '自動';

  @override
  String get themeLight => 'ライト';

  @override
  String get themeDark => 'ダーク';

  @override
  String get settingsCompanion => '相棒';

  @override
  String get settingsChangeLook => 'キャラ・きせかえ・おうち';

  @override
  String get settingsAiServer => 'サーバーアドレス';

  @override
  String memoriesTitle(String name) {
    return '$nameが覚えていること';
  }

  @override
  String get memoriesEmpty => 'まだ何もないよ。チャットで話したことがここに表示されて、いつでも消せるよ。';

  @override
  String chatActionExpense(String title) {
    return '出費をメモ：$title';
  }

  @override
  String chatActionUpdated(String title) {
    return '変更：$title';
  }

  @override
  String chatActionDeleted(String title) {
    return '削除：$title';
  }

  @override
  String chatActionRemembered(String title) {
    return '覚えたよ：$title';
  }

  @override
  String chatActionForgot(String title) {
    return '忘れたよ：$title';
  }

  @override
  String get spendingTitle => '支出';

  @override
  String get spendingToday => '今日の支出';

  @override
  String get spendingHint => 'コーヒー 450';

  @override
  String get spendingAdd => '支出をメモ';

  @override
  String get spendingNeedAmount => '品名と金額を書いてね';

  @override
  String get spendingEmptyTitle => '今月の記録はまだないよ';

  @override
  String get spendingEmptyBody => '買ったものと金額を1行で入力してね。';

  @override
  String get catFood => '食費';

  @override
  String get catTransport => '交通';

  @override
  String get catShopping => '買い物';

  @override
  String get catBills => '固定費';

  @override
  String get catFun => '娯楽';

  @override
  String get catHealth => '健康';

  @override
  String get catOther => 'その他';

  @override
  String get walletTitle => 'ウォレット';

  @override
  String get walletEmptyTitle => 'ウォレットはまだ空っぽ';

  @override
  String get walletEmptyBody => '身分証、チケット、紙のメモの写真を保存して、名前で探せるよ。';

  @override
  String get walletCamera => '写真を撮る';

  @override
  String get walletGallery => '写真を選ぶ';

  @override
  String get walletNameLabel => '写真の名前';

  @override
  String get walletNameHint => '身分証（表）';

  @override
  String get walletSearch => '名前で検索';

  @override
  String get walletDeleteQuestion => 'この写真をウォレットから削除する？元に戻せないよ。';

  @override
  String get walletPrivate => '写真はこのスマホのアプリ内だけに保存。AIには送られないよ。';

  @override
  String get sectionToday => '今日';

  @override
  String get tagTodo => 'ToDo';

  @override
  String get voiceStart => '話す';

  @override
  String get voiceListening => '聞いてるよ…';

  @override
  String get voiceTapToSpeak => 'マイクをタップして話してね';

  @override
  String get voiceAutoSend => '話し終えると自動で送信';

  @override
  String get voiceStop => '聞き取りを停止';

  @override
  String get voiceUnavailable => '音声入力が使えないよ。マイクの権限を確認してね。';

  @override
  String get settingsCurrency => '通貨';

  @override
  String get settingsCalendar => 'カレンダー';

  @override
  String get settingsLunar => '旧暦の日付を表示';

  @override
  String lunarDate(int day, String month) {
    return '旧暦$month/$day';
  }

  @override
  String lunarLeapMonth(int month) {
    return '閏$month';
  }

  @override
  String get expensePhotoAdd => '写真を追加';

  @override
  String get expensePhotoRemove => '写真を削除';

  @override
  String get expenseScan => 'レシートを読取';

  @override
  String get expenseScanning => 'レシートを読み取り中…';

  @override
  String get expenseScanFailed => '合計を読み取れなかった。手で入力してね。';

  @override
  String get expenseScanNoServer => '読取にはAI相棒が必要。設定で接続してね。';

  @override
  String get expenseScanError => 'AIに接続できなかった。写真は添付されたままだよ。';

  @override
  String get spendingDayEmpty => '支出なし';

  @override
  String get composerShortcuts => 'ショートカット';

  @override
  String get chatNewDay => '今日 · 会話は毎日新しくなるよ';

  @override
  String get voiceNoSpeech => '何も聞こえなかった。もう一度どうぞ。';

  @override
  String get voiceNoPermission => 'マイクが許可されていないよ。スマホの設定でオンにしてね。';

  @override
  String get voiceLanguage => 'このスマホは、この言語の音声認識にまだ対応していないよ。';

  @override
  String get voiceNetwork => '音声認識にはネット接続が必要だよ。';

  @override
  String get walletCardLocal => 'このスマホ内のみ';

  @override
  String get settingsScene => '景色';

  @override
  String get sceneAuto => '自動';

  @override
  String get sceneHills => '緑の丘';

  @override
  String get sceneRice => '田んぼ';

  @override
  String get sceneBeach => 'ビーチ';

  @override
  String get sceneMountains => '山';

  @override
  String get sceneCity => '街';

  @override
  String walletCardKeeper(String name) {
    return '$nameが保管中';
  }

  @override
  String walletCardCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '写真$count枚',
      one: '写真1枚',
      zero: '写真はまだないよ',
    );
    return '$_temp0';
  }

  @override
  String get summaryMinutesLabel => '開いた時間（分）';

  @override
  String get alarmChip => 'アラーム';

  @override
  String get alarmBody => '下で選んだことをするまで鳴り続けます。';

  @override
  String get alarmChannelName => 'アラーム';

  @override
  String get alarmDone => '目が覚めたね。えらい！';

  @override
  String get alarmContinue => '一日を始める';

  @override
  String get alarmWrong => 'それではありません。もう一度どうぞ。';

  @override
  String get repeatEveryDay => '毎日';

  @override
  String get repeatRestDays => '日付をタップして休みに';

  @override
  String get focusTitle => '集中';

  @override
  String get focusStart => '開始';

  @override
  String get focusStop => '停止';

  @override
  String get focusStopQuestion => 'このセッションをやめる？';

  @override
  String get focusAgain => 'もう1回';

  @override
  String get focusLeftTitle => 'セッションが途中で終了';

  @override
  String get focusPrinciple =>
      '他のアプリに15秒以上移るとセッションは終了。画面ロックはOK。制限アプリは時間が終わるまで開けないよ。';

  @override
  String interceptWaitClock(String time) {
    return 'あと$time';
  }

  @override
  String interceptMinutes(int minutes) {
    return '$minutes分';
  }

  @override
  String alarmHint(int count) {
    return '$count問正解すると止まります';
  }

  @override
  String repeatRestCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '休み$count日',
      one: '休み1日',
    );
    return '$_temp0';
  }

  @override
  String focusMinutes(int minutes) {
    return '$minutes分';
  }

  @override
  String focusDoneTitle(int minutes) {
    return '$minutes分の集中、完了';
  }

  @override
  String focusToday(int sessions, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      sessions,
      locale: localeName,
      other: '$sessions回',
      one: '1回',
    );
    return '今日：$_temp0 · $minutes分';
  }

  @override
  String get awakeTitle => '起きてる？';

  @override
  String get awakeBody => 'タップして返事してね。なければ2分後にもう一度鳴るよ。';

  @override
  String get awakeAction => '起きたよ';

  @override
  String get alarmTest => '試す';

  @override
  String get alarmTestBanner => 'お試し中 · 音は鳴りません';

  @override
  String get alarmEmergency => '緊急：5秒長押し';

  @override
  String get alarmAskLater => '5分後に、本当に起きたか聞くね。';

  @override
  String get settingsLimits => '制限とアラーム';

  @override
  String get settingsOpenLimit => '制限アプリを開ける1日の回数';

  @override
  String get settingsOpenLimitOff => '制限なし';

  @override
  String get settingsAskAwake => 'アラーム後にもう一度確認';

  @override
  String get settingsAskAwakeHint => '5分後に「起きてる？」と聞くよ。返事がなければもう一度鳴る。';

  @override
  String interceptTimeUp(int minutes) {
    return '$minutes分たったよ';
  }

  @override
  String interceptLimitReached(int count) {
    return '今日は$count回開いて、決めた上限になったよ。また明日ね。';
  }

  @override
  String get interceptFocusing => '集中セッション中';

  @override
  String get interceptFocusTitle => 'このアプリはセッションが終わったら開けるよ';

  @override
  String get interceptBackToFocus => '集中に戻る';

  @override
  String get calendarTitle => 'カレンダー';

  @override
  String get calendarAdd => '大事な日を追加';

  @override
  String get calendarUpcoming => '今後の予定';

  @override
  String get calendarNothing => 'まだ何もないよ。＋をタップして大事な日を追加してね。';

  @override
  String get calendarNoJournal => 'この日の記録はないよ。';

  @override
  String calendarSpent(String amount) {
    return '支出 $amount';
  }

  @override
  String calendarFocus(int minutes) {
    return '集中$minutes分';
  }

  @override
  String get eventTitleHint => '何の日？おじいちゃんの命日、誕生日…';

  @override
  String get eventSolar => '新暦';

  @override
  String get eventLunar => '旧暦';

  @override
  String get eventDay => '日';

  @override
  String get eventMonth => '月';

  @override
  String get eventYearly => '毎年';

  @override
  String get eventRemind => '通知';

  @override
  String get eventRemindOnDay => '当日';

  @override
  String eventRemindDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days日前',
      one: '1日前',
    );
    return '$_temp0';
  }

  @override
  String get eventTime => '時刻';

  @override
  String get eventToday => '今日';

  @override
  String get eventTomorrow => '明日';

  @override
  String eventInDays(int days) {
    return 'あと$days日';
  }

  @override
  String chatActionEvent(String label) {
    return 'カレンダーに登録：$label';
  }

  @override
  String interceptEmergency(int left) {
    String _temp0 = intl.Intl.pluralLogic(
      left,
      locale: localeName,
      other: '緊急 · 今日あと$left回',
      one: '緊急 · 今日あと1回',
    );
    return '$_temp0';
  }

  @override
  String get interceptEmergencyTitle => '緊急パスを使う？';

  @override
  String interceptEmergencyBody(int minutes, int left) {
    return '今日の緊急パス残り：$left回。すぐに$minutes分開けるよ。';
  }

  @override
  String get interceptEmergencyConfirm => '今すぐ開く';

  @override
  String interceptOpenShort(int minutes) {
    return '$minutes分開く';
  }

  @override
  String get interceptEmergencyAdvice =>
      '本当に急ぎ？たいていのことは5分待てるよ。|近道を使うと次も使いやすくなる。クセにしないようにね。|この休憩は理由があって決めたはず。どうしても必要なとき以外は飛ばさないで。|明日のきみは、待ってよかったと思うはず。|この扉は本当の緊急用。ひまつぶし用じゃないよ。|待ってみよう。思うより短いよ。';

  @override
  String get settingsStrictness => 'きびしさ';

  @override
  String settingsStrictnessHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '緊急パスで1日$count回、すぐ開けるよ。',
      one: '緊急パスで1日1回、すぐ開けるよ。',
      zero: '緊急パスなし：毎回待つよ。',
    );
    return '$_temp0';
  }

  @override
  String get strictnessGentle => 'やさしい';

  @override
  String get strictnessBalanced => 'ふつう';

  @override
  String get strictnessStrict => 'きびしい';

  @override
  String get strictnessLocked => 'ロック';

  @override
  String get undo => '元に戻す';

  @override
  String deleteQuestion(String title) {
    return '「$title」を削除する？';
  }

  @override
  String eventDeleted(String title) {
    return '「$title」を削除したよ';
  }

  @override
  String get calendarAddToDay => 'この日に追加';

  @override
  String get calendarHoldHint => '日付を長押しで追加';

  @override
  String get eventTitleLabel => '名前';

  @override
  String get eventYear => '年';

  @override
  String get eventAllDay => '終日';

  @override
  String get eventOtherTime => 'その他';

  @override
  String get eventPassed => 'その日はもう過ぎているよ';

  @override
  String get eventPresetMemorial => '命日';

  @override
  String get eventPresetBirthday => '誕生日';

  @override
  String get eventPresetAnniversary => '記念日';

  @override
  String get eventPresetAppointment => '予約・約束';

  @override
  String get walletScreenTitle => 'ウォレット';

  @override
  String get walletMoneyTab => 'お金';

  @override
  String get walletPapersTab => '書類';

  @override
  String get chatMenu => 'チャットメニュー';

  @override
  String get chatHistory => '過去の会話';

  @override
  String get chatHistoryEmpty => '過去の会話はまだないよ。明日からは毎日の会話がここに残るよ。';

  @override
  String get chatSettings => '設定';

  @override
  String get walletEditPhoto => '切り抜きと回転';

  @override
  String get chatThinkingWords =>
      '考え中|思案中|調理中|熟考中|抽出中|かき混ぜ中|こねこね中|掘り下げ中|煮込み中|点をつなぎ中';

  @override
  String get walletLocked => '書類はロック中';

  @override
  String get walletUnlock => 'ロック解除';

  @override
  String get walletUnlockTitle => '書類のロックを解除';

  @override
  String get voiceMute => '読み上げをやめる';

  @override
  String get voiceUnmute => '返事を読み上げる';

  @override
  String get tourDay => '今日の予定';

  @override
  String get tourDayBody => 'ToDoと小さな習慣をひとつのリストに。';

  @override
  String get tourScroll => 'スクロール減';

  @override
  String get tourScrollBody => '時間を奪うアプリの前に、ひと休み。';

  @override
  String get tourMoney => 'お金と日付';

  @override
  String get tourMoneyBody => '出費をメモ。大事な日も逃さない。';

  @override
  String get tourChat => '一行でOK';

  @override
  String get tourChatBody => '「コーヒー 500円」「9時 母に電話」と書くか話すだけ。';

  @override
  String obTrialTitle(int days) {
    return '$days日間、全機能を開放';
  }

  @override
  String get obTrialBody => 'カード不要。勝手に課金されることはないよ。';

  @override
  String obTrialCta(int days) {
    return '$days日間の無料体験を開始';
  }

  @override
  String obTrialThen(String price) {
    return 'その後は月$priceから。プランを見る';
  }

  @override
  String get trialToday => '今日';

  @override
  String get trialTodayBody => '全部使えるよ。';

  @override
  String trialDay(int day) {
    return '$day日目';
  }

  @override
  String get trialNoteBody => 'アプリ内でそっとお知らせ。通知はなし。';

  @override
  String get trialEndBody => 'プランを選んで続けるか、ここでやめるか。';

  @override
  String get planTitle => 'あなたのプラン';

  @override
  String get planPro => 'Socius Pro';

  @override
  String get planProBody => 'ありがとう。全機能が使えるよ。';

  @override
  String planTrialLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '無料期間あと$count日',
      one: '無料期間は今日まで',
      zero: '無料期間は終了',
    );
    return '$_temp0';
  }

  @override
  String get planTrialBody => 'それまで全機能が使えるよ。プランはいつでも選べる。';

  @override
  String get planTrialOver => '無料期間が終わったよ';

  @override
  String planTrialOverBody(String name) {
    return '保存したものはこれまでどおり見られます。新しく追加したり、$name にもう一度アプリの前に立ってもらうには、プランを選んでください。';
  }

  @override
  String get planYearly => '年額';

  @override
  String get planMonthly => '月額';

  @override
  String planPerYear(String price) {
    return '年$price';
  }

  @override
  String planPerMonth(String price) {
    return '月$price';
  }

  @override
  String planSave(int percent) {
    return '$percent%お得';
  }

  @override
  String get planContinueYearly => '年額で続ける';

  @override
  String get planContinueMonthly => '月額で続ける';

  @override
  String get planRenewNote => '解約するまで自動更新。ストアでいつでも解約できます。';

  @override
  String get planRestore => '購入を復元';

  @override
  String get planRestoreNone => 'このアカウントに購入履歴はありません。';

  @override
  String get planStoreUnavailable => '現在ストアを利用できません。';

  @override
  String get planFailed => '購入できませんでした。料金はかかっていません。';

  @override
  String get planSeePlans => 'プランを見る';

  @override
  String get quickNoticeTitle => 'クイックメモ';

  @override
  String get quickNoticeBody => '「コーヒー 500円」や「明日9時 母に電話」と入力';

  @override
  String get quickNoticeAction => '書く';

  @override
  String get quickNoticeHint => '支出またはやること';

  @override
  String get settingsQuickNotice => '通知でクイックメモ';

  @override
  String get settingsQuickNoticeHint => 'アプリを開かずに支出ややることを書ける、静かな固定の一行です。';

  @override
  String get chatQuickNoted => 'メモしました。';

  @override
  String get settingsGeneral => '一般';

  @override
  String get settingsLook => '見た目';

  @override
  String get itemDay => '日付';

  @override
  String get chatQuickKept => '今はオンラインになれません。これは預かっておいて、つながったら見ますね。';

  @override
  String levelOpens(int count) {
    return '1日に開ける回数：$count';
  }

  @override
  String get levelOpensNone => '1日に開ける回数：制限なし';

  @override
  String levelFirstWait(String time) {
    return '最初の待ち時間：$time';
  }

  @override
  String levelPasses(int count) {
    return '1日の緊急オープン：$count';
  }

  @override
  String get levelWaitGrows => '開くたびに次の待ち時間が長くなるよ。';

  @override
  String dodgeRemoveWarning(String app) {
    return '$appをリストから外したよ。1日以内に戻すと待ち時間が2倍になるよ。';
  }

  @override
  String dodgeCaught(String app, int factor) {
    return '$appが外されたあとリストに戻ったよ。24時間、待ち時間が×$factorになるよ。';
  }

  @override
  String interceptPenalty(int factor) {
    return 'いまの待ち時間は×$factor。一時停止中のアプリをリストから外して戻したからだよ。';
  }

  @override
  String get noticesTitle => 'お知らせ';

  @override
  String get noticesEmpty => '新しいお知らせはないよ。';

  @override
  String get noticesClear => 'すべて消す';

  @override
  String noticeDodgeTitle(int factor) {
    return '待ち時間 ×$factor';
  }

  @override
  String noticeDodgeBody(String app) {
    return '$appがリストから外されて戻されたよ。24時間、待ち時間が長くなるよ。';
  }

  @override
  String get noticeQuickImportedTitle => '通知から保存したよ';

  @override
  String get noticeQuickReviewedTitle => 'オフラインのメモを確認したよ';

  @override
  String noticeLines(int count) {
    return '$count件';
  }

  @override
  String get appsHistory => 'リストの履歴';

  @override
  String appsHistoryAdded(String app) {
    return '$appを追加';
  }

  @override
  String appsHistoryRemoved(String app) {
    return '$appを外した';
  }

  @override
  String appsHistoryCount(int count) {
    return '一時停止の数が$countに変わった';
  }

  @override
  String get itemLate => '時間切れ';

  @override
  String get todayDone => '完了';

  @override
  String get appsGuardingNone => 'まだアプリが選ばれていません';

  @override
  String get appsGuardingHint => 'つい時間を使ってしまうアプリをオンにしましょう。ここに表示され、タップすると外せます。';

  @override
  String get settingsSounds => 'サウンド';

  @override
  String get planHeroTitle => 'SNSから自分の時間を取り戻す';

  @override
  String get planHeroPause => '開く前にひと呼吸。なんとなくではなく、自分で選べます';

  @override
  String get planHeroLimit => '1日に開ける回数に上限。待ち時間は毎回長くなります';

  @override
  String get planHeroLevels => 'やさしいからロックまで、4段階の厳しさ';

  @override
  String get planStatWalks => '回がまんできました';

  @override
  String get planStatQuiet => '日スクロールなし';

  @override
  String get planAlso => 'ほかにも：やること、習慣、支出、カレンダー、メモ。';

  @override
  String get chatErrorLimit => 'AIの返事は今のところ使い切ったよ。@ の行はいつでも使えるよ。';

  @override
  String get chatErrorLimitPlans => 'プランを見る';

  @override
  String get chatErrorEmpty => 'うまく返事ができませんでした。別の言い方で試してください。';

  @override
  String get expenseNote => '内容';

  @override
  String get expenseAmount => '金額';

  @override
  String get planPending => 'お支払いは確認待ちです。完了すると Pro が自動で開きます。';

  @override
  String get planLoading => 'ストアから価格を取得しています…';

  @override
  String get planPricesFailed => '価格を読み込めませんでした。接続を確認して、もう一度お試しください。';

  @override
  String get planRetry => 'もう一度試す';

  @override
  String get planTerms => '利用規約';

  @override
  String get planPrivacy => 'プライバシー';

  @override
  String get planManage => 'プランの管理・解約';

  @override
  String planStartFree(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n日間無料ではじめる',
    );
    return '$_temp0';
  }

  @override
  String get planPopular => 'いちばん人気';

  @override
  String planNoteTrial(int n, String date, String price) {
    return '$n日間は無料。最初のお支払いは$date、$priceです。解約するまで自動更新。ストアでいつでも解約できます。';
  }

  @override
  String planNoteNow(String price) {
    return '最初のお支払いは今日、$priceです。解約するまで自動更新。ストアでいつでも解約できます。';
  }

  @override
  String get planSoFar => 'これまでにできたこと';

  @override
  String get planStatDone => 'やり遂げたこと';

  @override
  String get planStatBlooms => '花が咲いた日';

  @override
  String obOfferTitleApps(String name, String apps) {
    return '$nameが、$appsの見すぎを減らして、毎日やりたいことを進めるお手伝いをします';
  }

  @override
  String obOfferTitle(String name) {
    return '$nameが、スマホの見すぎを減らして、毎日やりたいことを進めるお手伝いをします';
  }

  @override
  String obOfferTwo(String first, String second) {
    return '$firstや$second';
  }

  @override
  String get obOfferFree => '今日：無料';

  @override
  String obOfferCharge(String date) {
    return '$date：最初のお支払い';
  }

  @override
  String obOfferNote(int day) {
    return '$day日目：アプリ内でお知らせ';
  }

  @override
  String obOfferChoose(int day) {
    return '$day日目：プランを選ぶか、ここでやめるか';
  }

  @override
  String get alarmMissionTitle => '止め方';

  @override
  String get alarmMissionBody => 'アラームが止まる前にすることを選びましょう。パズルが苦手なら簡単なものを。';

  @override
  String get missionHold => '長押し';

  @override
  String missionHoldBody(int seconds) {
    return '大きなボタンを$seconds秒押し続けるだけ。何も考えなくてOK。';
  }

  @override
  String get missionShake => 'スマホを振る';

  @override
  String missionShakeBody(int count) {
    return '$count回振ります。';
  }

  @override
  String get missionSteps => '歩く';

  @override
  String missionStepsBody(int count) {
    return 'スマホを手に持って$count歩歩きます。';
  }

  @override
  String get missionMatch => '絵合わせ';

  @override
  String missionMatchBody(int count) {
    return '同じ絵をタップ、$count回。数字も文字もありません。';
  }

  @override
  String get missionMath => '計算';

  @override
  String missionMathBody(int count) {
    return '計算を$count問解きます。難しさを選べます。';
  }

  @override
  String get missionMathEasy => 'かんたん';

  @override
  String get missionMathMedium => 'ふつう';

  @override
  String get missionMathHard => 'むずかしい';

  @override
  String get missionScan => 'コードを読み取る';

  @override
  String get missionScanBody => '歯みがき粉など、自分で選んだバーコードやQRコードを読み取ります。ネットなしで使えます。';

  @override
  String get missionScanChoose => 'コードを選ぶ';

  @override
  String get missionScanChange => 'コードを変更';

  @override
  String get missionScanSaved => 'コードを保存しました';

  @override
  String get missionScanPrompt => '使いたいバーコードやQRコードにカメラを向けてください。';

  @override
  String get missionScanNoCamera => 'カメラを使えません。端末の設定で許可するか、別の方法を選んでください。';

  @override
  String get missionTry => '今すぐ試す';

  @override
  String get alarmHoldButton => '長押しで停止';

  @override
  String get alarmHoldHint => '輪がいっぱいになるまで指を離さないでください';

  @override
  String get alarmShakeHint => 'スマホを振ってください';

  @override
  String get alarmStepsHint => '起きて歩きましょう';

  @override
  String get alarmMatchHint => '同じ絵をタップしてください';

  @override
  String get alarmScanHint => '選んだコードを読み取ってください';

  @override
  String get alarmScanWrong => '別のコードです';

  @override
  String get alarmCantDo => '今はできない';

  @override
  String get alarmFallback => '絵合わせに切り替えました。';

  @override
  String get alarmEased => '少しかんたんにしました。';

  @override
  String alarmCount(int done, int total) {
    return '$done / $total';
  }

  @override
  String get alarmRepeatNote => 'このiPhoneでは、アラームは鳴り続けるのではなく、何度か続けてお知らせします。';

  @override
  String get settingsAlarmMission => 'アラームの止め方';

  @override
  String get wakeTitle => '起床';

  @override
  String wakeStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count日連続で時間どおりに起床',
      zero: '時間どおりに起きた日はまだありません',
    );
    return '$_temp0';
  }

  @override
  String get wakeEmpty => '止めたアラームがここに表示されます。';

  @override
  String wakeUpIn(String time) {
    return '$timeで起床';
  }

  @override
  String get wakeEmergency => '緊急停止しました';

  @override
  String get obAlarmTitle => 'アラームはどうやって止めますか？';

  @override
  String get obAlarmBody =>
      'ちょっとしたことをするまでアラームは鳴り続けます。自分に合うものを選んでください。いつでも変更できます。';

  @override
  String get widgetSpendToday => '今日';

  @override
  String get widgetSpendMonth => '今月';

  @override
  String get widgetQuickExpense => '支出';

  @override
  String get widgetQuickTodo => 'やること';

  @override
  String get widgetQuickVoice => '話す';

  @override
  String journeyTitle(String name) {
    return '$nameのおでかけ';
  }

  @override
  String journeyHomeHint(String name) {
    return '今日のリストを終えるか、植物に花を咲かせると、$nameがおでかけするよ。';
  }

  @override
  String journeyDoneToday(String name) {
    return '$nameは今日もうおでかけしたよ。また明日ね。';
  }

  @override
  String journeyAway(String name, String time) {
    return '$nameはおでかけ中。$timeにお話を持って帰るよ';
  }

  @override
  String journeyBack(String name) {
    return '$nameがお話を持って帰ってきたよ';
  }

  @override
  String get journeyHear => 'お話を聞く';

  @override
  String journeyFound(String name, String thing) {
    return '$nameのおみやげ: $thing';
  }

  @override
  String get journeyJustListen => '聞くだけ';

  @override
  String get journeyStageBaby => '赤ちゃん';

  @override
  String get journeyStageSmall => 'ちびっこ';

  @override
  String get journeyStageBig => 'おにいさん';

  @override
  String get journeyStageGrown => 'おとな';

  @override
  String journeyGrow(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'あと$count回おでかけすると$nameが大きくなるよ',
    );
    return '$_temp0';
  }

  @override
  String journeyGrownUp(String name) {
    return '$nameはすっかりおとなになったよ';
  }

  @override
  String journeyTrips(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'おでかけ$count回',
      zero: 'まだおでかけしていないよ',
    );
    return '$_temp0';
  }

  @override
  String get traitCurious => '知りたがり';

  @override
  String get traitCalm => 'おだやか';

  @override
  String get traitPlayful => 'あそび好き';

  @override
  String get traitCaring => 'やさしい';

  @override
  String get traitBrave => 'ゆうかん';

  @override
  String get journeyCharacter => 'せいかく';

  @override
  String journeyCharacterEmpty(String name) {
    return '$nameの質問に答えると、せいかくが育っていくよ。';
  }

  @override
  String journeyBook(int count, int total) {
    return '見つけたもの · $count/$total';
  }

  @override
  String get journeyUnknown => 'まだ見つけていないよ';

  @override
  String journeyEnergy(int count, int max) {
    return 'おべんとう · $count/$max';
  }

  @override
  String journeyEnergyHint(String name) {
    return 'おなかいっぱいの$nameは、もっと遠くまで行って、めずらしいものを見つけるよ。';
  }

  @override
  String get tale0 => 'アリの行列を巣までついて行ったよ。自分の10倍もある荷物を運んでるのに、文句ひとつ言わないんだ。';

  @override
  String get tale1 => '池のそばに座ってたら、カエルが安心して隣に来たよ。どっちもひと言もしゃべらなかった。最高だった。';

  @override
  String get tale2 => '風にくるっと回されて、ちょっと迷子になったんだ。でも、ぼくらの丘が見えたら、もう大丈夫だった。';

  @override
  String get tale3 => '同じ方へ行くカタツムリに会って、かけっこしたよ。どっちが勝ったかは、ないしょ。';

  @override
  String get tale4 => '雨だから、大きな葉っぱの下で耳をすませて待ったよ。雨の音は、葉っぱごとに違うんだ。';

  @override
  String get tale5 => 'いちばん高い岩に登ったよ。上から見ると、一日ぜんぶが小さくて、なんとかなりそうに見えるんだ。';

  @override
  String get tale6 => '鳥さんが歌を3音だけ教えてくれたよ。帰り道ずっと練習したんだ。';

  @override
  String get tale7 => 'ふかふかの草の場所を見つけて、寝ちゃいそうになった。いつかきみに見せるために、とっておくね。';

  @override
  String get tale8 => 'ひっくり返ったコガネムシを起こしてあげたよ。お礼もなしに行っちゃったけど、いいんだ。';

  @override
  String get tale9 => '雲を見てたら、リストを終えたときのきみにそっくりなのがあったよ。';

  @override
  String get tale10 => '飛び石で小川を渡ったよ。3つ目はぐらぐらした。それでも進んだんだ。';

  @override
  String get tale11 => '光が金色になるまで歩いたら、おうちに帰ってきみに話したくてたまらなくなった。';

  @override
  String get find0 => 'すべすべの川の石';

  @override
  String get find1 => '羽根';

  @override
  String get find2 => 'どんぐり';

  @override
  String get find3 => '四つ葉のクローバー';

  @override
  String get find4 => '貝がら';

  @override
  String get find5 => 'まつぼっくり';

  @override
  String get find6 => '赤いボタン';

  @override
  String get find7 => 'おし花';

  @override
  String get find8 => 'ちいさなランタン';

  @override
  String get find9 => '角がひとつ欠けた地図';

  @override
  String get find10 => '星の形の石';

  @override
  String get find11 => '朝もやのびん詰め';

  @override
  String get find12 => '銀のすず';

  @override
  String get find13 => '石になった葉っぱ';

  @override
  String get find14 => 'おうちを指すコンパス';

  @override
  String get find15 => '銀河が入ったビー玉';

  @override
  String get ask0 => '知らない道を見つけたら、進んでみる？ それとも、まず立ち止まって見る？';

  @override
  String get ask0a => '進んでみる';

  @override
  String get ask0b => 'まず見る';

  @override
  String get ask1 => 'いい日がもっと良くなるのは、どっち？ おかしな遊び？ それとも誰かに親切にすること？';

  @override
  String get ask1a => 'おかしな遊び';

  @override
  String get ask1b => '親切なこと';

  @override
  String get ask2 => 'ちょっとこわいときは、それでもやる？ それとも、大丈夫と思えるまで待つ？';

  @override
  String get ask2a => 'それでもやる';

  @override
  String get ask2b => '少し待つ';

  @override
  String get ask3 => '1時間ひまだったら、新しいことを学ぶ？ それとも遊ぶだけ？';

  @override
  String get ask3a => '学ぶ';

  @override
  String get ask3b => '遊ぶだけ';

  @override
  String get ask4 => '友だちが落ち込んでいたら、そばにいる？ それとも原因をなんとかしに行く？';

  @override
  String get ask4a => 'そばにいる';

  @override
  String get ask4b => 'なんとかする';

  @override
  String get ask5 => '夜はどんなふうに過ごしたい？ 静かに？ それとも、わいわい？';

  @override
  String get ask5a => '静かに';

  @override
  String get ask5b => 'わいわい';

  @override
  String get guardOffTitle => 'アプリの一時停止が止まっています';

  @override
  String get guardOffBody => '許可がオフになりました。タップしてもう一度オンにしてください。';

  @override
  String get reminderNoPermission =>
      '保存しましたが、このアプリの通知がオフなのでリマインダーは鳴りません。スマホの設定でオンにしてください。';

  @override
  String get widgetGuardTitle => '今日のSNS';

  @override
  String get widgetGuardSaved => '節約';

  @override
  String get widgetGuardWaited => '待った';

  @override
  String get widgetGuardWalks => 'がまん';

  @override
  String get widgetGuardOpens => '開いた';

  @override
  String get widgetUnitMin => '分';

  @override
  String get widgetUnitHour => '時間';

  @override
  String progressLess(String time) {
    return '昨日の同じ時刻より$time少ない';
  }

  @override
  String progressMore(String time) {
    return '昨日の同じ時刻より$time多い';
  }

  @override
  String get progressSame => '昨日の同じ時刻と同じ';

  @override
  String get rewardNewOutfit => '新しいきせかえ';

  @override
  String get rewardNewHome => '新しいおうち';

  @override
  String get rewardTreatsEarned => 'おやつをもらった';

  @override
  String rewardGrew(String name) {
    return '$nameが大きくなった';
  }

  @override
  String rewardOutfitUse(String name) {
    return '$nameは今すぐ身につけられます。部屋でいつでも変えられます。';
  }

  @override
  String rewardHomeUse(String name) {
    return '$nameの庭に建ちました。ホーム画面でも見られます。';
  }

  @override
  String rewardTreatsUse(String name) {
    return 'おやつは$nameのごはんです。おなかがいっぱいになると旅に出て、大きくなります。';
  }

  @override
  String rewardGrewUse(String name) {
    return '旅をするたびに$nameは少しずつ大きくなります。';
  }

  @override
  String get rewardWear => '今すぐ着る';

  @override
  String get rewardMoveIn => '引っ越す';

  @override
  String rewardFeed(String name) {
    return '$nameにあげる';
  }

  @override
  String get rewardNice => 'やったね！';

  @override
  String get settingsLiveDay => '今日をDynamic Islandに表示';

  @override
  String get settingsLiveDayHint =>
      '今日の残りをロック画面とDynamic Islandに表示し、ボタンで支出のメモやToDoの追加ができます。';

  @override
  String liveFocusBody(String name) {
    return 'スマホを置こう。$nameが見守っているよ。';
  }

  @override
  String get liveFocusDone => 'セッション終了';

  @override
  String shieldLimitReached(String count) {
    return '今日の起動回数（$count回）を使い切りました。明日また開けます。';
  }

  @override
  String get liveTick => '完了';

  @override
  String journeyWidgetAway(String name) {
    return '$nameは探検中';
  }

  @override
  String get alarmKitTitle => '起きる時間です';

  @override
  String get alarmKitOpen => 'Sociusで止める';

  @override
  String get alarmKitUsage => 'Sociusは、スマホが消音中や集中モードでもアラームを鳴らします。';

  @override
  String get settingsDataTitle => 'データ';

  @override
  String get settingsExport => 'データを書き出す';

  @override
  String get settingsExportHint => 'リスト、メモ、支出、カレンダーをまとめたファイル。保存や移行に使えるよ。';

  @override
  String get settingsDelete => 'すべてのデータを削除';

  @override
  String get settingsDeleteHint => 'このアプリがこのスマホに保存しているものをすべて削除するよ。';

  @override
  String get settingsDeleteQuestion => 'すべて削除する？';

  @override
  String get settingsDeleteBody =>
      'リスト、メモ、支出、カレンダー、庭、相棒がこのスマホから削除されるよ。元に戻せません。有料プランは解約されません。';

  @override
  String get settingsDeleteConfirm => 'すべて削除';

  @override
  String get settingsDeleteDone => 'すべて削除したよ。アプリを閉じてもう一度開くと、最初から始められるよ。';

  @override
  String get settingsSupport => 'サポートに連絡';

  @override
  String settingsVersion(String version) {
    return 'バージョン $version';
  }

  @override
  String get expenseDeleted => '支出を削除したよ';

  @override
  String get homeAllNotes => 'すべてのメモ';

  @override
  String get notesSearchHint => 'メモを検索';

  @override
  String get notesEmpty => 'まだメモはないよ。';

  @override
  String get notesNoMatch => '一致するものはないよ。';

  @override
  String get noteDeleted => 'メモを削除したよ';

  @override
  String get iconNames =>
      '水|本|散歩|ランニング|リラックス|睡眠|スマホを控える|食事|肉球|うさぎ|鳥|ハチ|葉っぱ|太陽|ハート|星|勉強|書く|仕事|コーディング|音楽|アート|自転車|ジム|掃除|買い物|電話|薬';

  @override
  String get blockWindows => '静かな時間帯';

  @override
  String get blockWindowsNeedApps => '先にアプリを1つ以上選んでね。いまは閉じておくアプリがないよ。';

  @override
  String get blockWindowSleep => 'おやすみ時間';

  @override
  String get blockWindowWork => '仕事の時間';

  @override
  String get blockWindowStudy => '勉強の時間';

  @override
  String blockWindowSleepNow(String name) {
    return '$nameはおやすみ中';
  }

  @override
  String blockWindowWorkNow(String name) {
    return '$nameはお仕事中';
  }

  @override
  String blockWindowStudyNow(String name) {
    return '$nameは勉強中';
  }

  @override
  String blockWindowUntil(String time) {
    return '一時停止中のアプリは$timeにまた開けるよ。';
  }

  @override
  String blockWindowFrom(String time) {
    return '開始 $time';
  }

  @override
  String blockWindowTo(String time) {
    return '終了 $time';
  }

  @override
  String focusStopKeeps(String name) {
    return 'この時間はカウントされないよ。$nameの作りかけは、そのまま次を待っているよ。';
  }

  @override
  String focusLeftKeeps(String name) {
    return '他のアプリに移ったから、この時間はカウントされないよ。作りかけは$nameが次のためにとっておくよ。';
  }

  @override
  String craftDone(String name, String thing) {
    return '$nameが作ったよ：$thing。ちょっと曲がってるけど、とっても得意げ。';
  }

  @override
  String craftHalfDone(String thing) {
    return '作りかけ：$thing';
  }

  @override
  String craftShelfTitle(String name) {
    return '$nameの手作り';
  }

  @override
  String craftShelfHint(String name) {
    return '集中セッションのたびに、$nameがひとつ作るよ。';
  }

  @override
  String get craftUnknown => 'まだ作ってないよ';

  @override
  String craftTimes(String thing, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count回作ったよ',
    );
    return '$thing、$_temp0';
  }

  @override
  String get craftNames =>
      'マグカップ|ティーカップ|ミトン|セーター|かばん|かさ|ブランケット|ちびソファ|ランプ|ボート|ベル|キーホルダー|ケーキ|おもちゃの車|ロケット|腕時計|ノート|メダル|鳥の巣箱|ロボット';

  @override
  String get craftColours => 'ピンク|黄色|緑|青';

  @override
  String get weekReportOpen => '先週をふり返る';

  @override
  String get weekReportTitle => '先週';

  @override
  String weekReportPicture(String name) {
    return '小さな世界にいる$name';
  }

  @override
  String weekReportWalked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '一時停止中のアプリを開きかけて、やめたのが$count回。',
    );
    return '$_temp0';
  }

  @override
  String weekReportMore(int count) {
    return 'その前の週より$count多いよ。';
  }

  @override
  String get weekReportSame => 'その前の週と同じだよ。';

  @override
  String weekReportLess(int count) {
    return 'その前の週は$countだったよ。';
  }

  @override
  String weekReportRegained(String time) {
    return '一時停止中のアプリにいた時間が、その前の週より$time減ったよ。その時間はまたきみのもの。';
  }

  @override
  String weekReportTime(String time, String before) {
    return '一時停止中のアプリにいた時間は$time。その前の週は$beforeだったよ。';
  }

  @override
  String weekReportHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count時間',
    );
    return '$_temp0';
  }

  @override
  String weekReportMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count分',
    );
    return '$_temp0';
  }

  @override
  String weekReportOpened(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '一時停止中のアプリを開いたのは$count回。',
    );
    return '$_temp0';
  }

  @override
  String weekReportOpenedMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '合わせて最大$minutes分。',
    );
    return '$_temp0';
  }

  @override
  String weekReportBloomed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '花が咲いた日は$count日。ちゃんと数えたよ。',
      one: '花が咲いた日が1日あったよ。咲くところを見たんだ。',
    );
    return '$_temp0';
  }

  @override
  String weekReportDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count個やりとげたね。',
    );
    return '$_temp0';
  }

  @override
  String weekReportFocused(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '集中した時間は$minutes分。',
    );
    return '$_temp0';
  }

  @override
  String get weekReportStepTurnBack => '今週は、待っている間に一度引き返してみてね。';

  @override
  String weekReportStepPlant(int count) {
    return '1日に小さなことを$countつすると花が咲くよ。まずはひとつから。';
  }

  @override
  String get weekReportStepKeep => '先週うまくいったことをひとつ選んで、今日もやってみよう。';

  @override
  String get weekReportOwn => 'マフラーを編んだよ。片方の端がもう片方より長いんだ。すごく気に入ってる。';

  @override
  String get weekReportQuiet => '先週のことは何も記録がないよ。';

  @override
  String get weekReportQuietOwn => 'カップを作ったよ。持ち手は曲がってるけど、水はちゃんと入るんだ。';

  @override
  String get weekReportQuietStep => '今日は小さなことひとつで十分。';

  @override
  String get weekCardOpen => 'シェアする画像を作る';

  @override
  String get weekCardShare => 'シェア';

  @override
  String weekCardTitle(String name) {
    return '$nameとの1週間';
  }

  @override
  String get weekCardRegained => '一時停止アプリの時間が減少';

  @override
  String weekCardWalked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '回がまん',
    );
    return '$_temp0';
  }

  @override
  String weekCardBloomed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '日、花が咲いた',
    );
    return '$_temp0';
  }

  @override
  String weekCardDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '個やりとげた',
    );
    return '$_temp0';
  }

  @override
  String weekCardFocus(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '分の集中',
    );
    return '$_temp0';
  }

  @override
  String obMatchTitle(String name) {
    return '$nameはきみに合いそう';
  }

  @override
  String obMatchSleep(String name) {
    return '$nameは寝るのが大得意。きみと一緒に早寝したいんだって。';
  }

  @override
  String obMatchMove(String name) {
    return '$nameはいつでも散歩に行きたがるから、もっと体を動かしたい人にぴったり。';
  }

  @override
  String obMatchLearn(String name) {
    return '$nameは何にでも興味しんしん。読んだり学んだりしたい人にぴったり。';
  }

  @override
  String obMatchFocus(String name) {
    return '$nameは、きみが作業している間、となりで静かに座っていられるよ。';
  }

  @override
  String obMatchPeople(String name) {
    return '$nameは大好きな相手のそばにいたいんだ。きみと同じだね。';
  }

  @override
  String obMatchRest(String name) {
    return '$nameはのんびり屋で急がないから、ひと休みのお供にぴったり。';
  }

  @override
  String obMatchAnyone(String name) {
    return '$nameはおおらかで、誰とでも仲良くできるよ。';
  }

  @override
  String get obEggOthers => 'ほかの卵を選んでもいいよ';

  @override
  String get obWorldLine =>
      'このアプリの風景に住んでいる小さな生きもの。きみの一日はよく知ってるけど、外のことは全部は知らないよ。';

  @override
  String get obNameWhat => 'なんて呼んでくれる？';

  @override
  String get obTimeAsk => 'スマホは1日に何時間くらい使ってる？';

  @override
  String get obTimeBody => 'ざっくりでいいよ。';

  @override
  String obTimeHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours時間',
    );
    return '$_temp0';
  }

  @override
  String obTimeYear(int days) {
    return '合わせると1年でまる$days日くらい。きみが選んだ数字からの目安だよ。';
  }

  @override
  String get accBeanie => 'ニット帽';

  @override
  String get accFlowerCrown => '花かんむり';

  @override
  String get accHeadphones => 'ヘッドホン';

  @override
  String get accBandana => 'バンダナ';

  @override
  String get homeTreehouse => 'ツリーハウス';

  @override
  String get homeIgloo => 'かまくら';

  @override
  String get talesByKind =>
      '岩のとなりで一時間じっとしてたんだ。すずめは、岩じゃないほうにとまったよ。|あったかい塀を見つけて、寝そべらずにはいられなかった。おでかけのほとんどがそれ。でも大満足。|耳をぱたぱたさせて野原を走りぬけたよ。楽しすぎて、また走って戻ったんだ。|ハチの巣と握手したよ。みんな礼儀正しかった。今は少し離れて歩いてる。|段の上からジャンプして羽ばたいたよ。短かったけど、ちゃんと飛んだんだ。|棒を一本、ずっと持って帰ってきたの。門で引っかかって通らない。まだ棒と相談中。|足あとをそーっと長いあいだ追いかけたよ。自分のだった。|おなかで丘をすべりおりたんだ。下に着いたら、すごくまじめな顔で歩いて登った。|お魚にこんにちはって言ったら、何か返事してくれた。たぶん天気の話。|ピクニックの上をふわふわ浮いて、日かげを作ったよ。だれかが木にお礼を言ってた。|かぼちゃをおどかそうとしたんだ。ぴくりとも動かない。勇気のあるかぼちゃだよ。|葉っぱにぶら下がって、さかさまの世界を見たよ。いつもと同じ。アヒルがびっくり顔なだけ。';

  @override
  String get talesByStage =>
      '今日、ひとりで水車小屋の先まで行ったよ。道はまだ続いてた。ずっと気になってたんだ。|いちばん下の枝に手が届くようになったよ。何ものってなかった。二回たしかめた。|アシの中に古い舟があったから、乗りこんで船長ごっこ。アヒルが一羽乗って、あと四羽も来た。行き先はみんなで決めて、だれもこがなかった。日がかたむいたころ「到着」って言ったら、みんな満足そうに降りていったよ。|海まで穴を掘ってるモグラに会ったんだ。すごく遠いよって言ったら、毎日お昼までしか掘らないんだって。しばらく手伝ったら、カブに行き当たった。モグラさんは大喜び。カブは予定になかったんだって。|はじめのころのおでかけで行った池に、また行ったよ。とっても大きかった気がしたのに、けっこう小さかった。カエルはもうおじいちゃん。最初は気づかなかったけど、昔みたいに少し寄ってくれたから、となりに座ったんだ。|ちっちゃなハリネズミに、森のはしへの道を聞かれたよ。知ってたから、その子の速さで一緒に歩いた。午後いっぱいかかった。いろいろ教えてくれたよ。半分くらいは本当だった。';

  @override
  String get situationTales =>
      'マフラーを編んだよ。片方のはしが、もう片方の倍の幅なの。りっぱだと思う。|野原にいるだれかに、ずっと手をふってたんだ。かかしだった。ここだけの話にしてね。|ジョークを考えたよ。カタツムリがスーツケースを持ってたのはなぜ？お引っ越しだから。まだどのカタツムリも笑ってない。|ねんどでコップを作ったよ。ゆがんでて左からもれるから、右から飲むの。完ぺきに使えるよ。|一日じゅうフクロウさんへのあいさつを練習したんだ。いざ来たら「めしあがれ」って言っちゃった。何も食べてないのに。|一週間まいにち、茂みにおはようって言って、お水もあげてた。ハリネズミだったよ。がまん強い子だ。';

  @override
  String get situationRecalls =>
      'おでかけに手編みのマフラーをしていったよ。太いほうは風よけ。|またかかしの前を通ったよ。今度は会釈だけ。|ほかのカタツムリにスーツケースのジョークを話したよ。まだ考え中みたい。|ゆがんだコップを持っていったよ。今は右からももれる。急いで飲むね。|フクロウさんに会って、ちゃんと「こんばんは」って言えたよ。そのあとドアにぶつかった。|今日はハリネズミが先におはようって言ってくれた。じょうろを持ってたんだ。くせでね。';

  @override
  String get situationOpen => 'おうちでちょっとしたことがあったよ';

  @override
  String get situationClose => '話してくれてありがとう';

  @override
  String get journeyAbilities =>
      'おでかけの話をしてくれる|ときどき、おべんとうなしでも遠くのものを見つける|もっと長いお話をしてくれる|二つ持って帰ることもある';

  @override
  String journeyNextAbility(String stage, String ability) {
    return '次は（$stage）：$ability';
  }

  @override
  String get tasteNames =>
      '木の実|焼きたてのパン|あったかい麺|はちみつ|おつけもの|にんじん|静かな池|高い丘|古い図書館|にぎやかな市場|深い森|海辺|小雨|新雪|朝もや|強い風|ぽかぽかお日さま|かみなり';

  @override
  String get tasteTitle => 'すき・にがて';

  @override
  String tasteLikes(String things) {
    return 'すき：$things';
  }

  @override
  String tasteDislikes(String things) {
    return 'ちょっとにがて：$things';
  }

  @override
  String tasteMore(String name) {
    return 'おでかけのたびに、$nameのことがわかってくるよ。';
  }

  @override
  String get petSectionRoom => 'おへや';

  @override
  String get restTitle => '数日おやすみする';

  @override
  String restBody(String name) {
    return '連続記録はそのまま。$nameはおうちでのんびりするよ。';
  }

  @override
  String restLine(String name) {
    return '$nameはおうちで休んでいるよ。ゆっくりしてね。';
  }

  @override
  String get restEnd => 'ただいま';

  @override
  String get seasonTitle => '季節のかざり';

  @override
  String get seasonBody => '景色にちょっとした飾り。毎月変わるよ。';

  @override
  String get seasonLocked => 'Proに含まれます。';

  @override
  String voiceSpeaking(String name) {
    return '$nameが話しているよ。タップで割り込み';
  }

  @override
  String get voiceInterrupt => '割り込んで話す';

  @override
  String get alarmStopped => 'アラームを止めたよ。';

  @override
  String get blockBreak => 'ブロックをしばらくオフにする';

  @override
  String get blockBreakPick => '時刻を選ぶ…';

  @override
  String blockBreakOn(String time) {
    return '$timeまでブロックはオフ';
  }

  @override
  String get blockBreakEnd => '今すぐブロックを再開';

  @override
  String blockBreakLog(String time) {
    return 'ブロックを$timeオフ';
  }

  @override
  String get blockBreakEndLog => 'ブロックを再開';

  @override
  String get creditsTitle => '今日のクレジット';

  @override
  String creditsLeft(int count) {
    return '今日の残りクレジット：$count';
  }

  @override
  String get creditsUse => 'チャット1通で1〜5クレジットを使います。';

  @override
  String creditsRefill(String time) {
    return '$timeにまた満タンになります。';
  }

  @override
  String creditsPro(int count) {
    return 'Proなら1日$countクレジットです。';
  }

  @override
  String get quickAddedSpending => '支出に追加しました';

  @override
  String get quickAddedTodo => 'やることに追加しました';

  @override
  String get quickFailed => '追加できませんでした';

  @override
  String quickFailedBody(String text) {
    return '「$text」を読み取れませんでした。アプリを開いて確認してください。';
  }

  @override
  String get quickNotYet => 'まだ追加されていません';

  @override
  String get quickNotYetBody => '入力は残っています。アプリを開くと追加されます。';

  @override
  String get quickResultChannel => 'クイックメモの結果';

  @override
  String get emergencyOutTitle => '今日の緊急パスはもうないよ';

  @override
  String get emergencyOutBody => '0時にまた使えるようになるよ。今日どうしても必要なら、ブロックをしばらくオフにできるよ。';

  @override
  String get emergencyHowTo => 'ブロックをオフにする方法';

  @override
  String get emergencyLast => 'これが今日最後の1回だよ。';

  @override
  String breakGuideChoose(String card) {
    return '「$card」で時間を選ぶ。';
  }

  @override
  String get breakGuideEnds => '時間になると、ブロックは自動で再開するよ。';

  @override
  String get breakGuideOpen => 'そのページを開く';

  @override
  String levelBreakWait(String time) {
    return 'ブロックをオフにする前の待ち時間：$time';
  }

  @override
  String get levelForGentle => '軽い声かけ。はじめての人に';

  @override
  String get levelForBalanced => 'ふだんの日にちょうどいい間';

  @override
  String get levelForStrict => 'つい無意識に開いてしまうときに';

  @override
  String get levelForLocked => '試験や締め切り、しっかり離れたいときに';

  @override
  String get breakAskTitle => 'ブロックをオフにする？';

  @override
  String get breakAskBody => 'まずはひと呼吸。時間になるとボタンを押せるよ。この画面は開いたままにしてね。';

  @override
  String get breakAskConfirm => 'オフにする';

  @override
  String get petTabGarden => '庭';

  @override
  String get petTabCloset => 'きせかえ';

  @override
  String petAbout(String name) {
    return '$nameについてもっと見る';
  }

  @override
  String get storyNew => '庭に新しい仲間';

  @override
  String storyBlooms(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count本の花が咲きました',
    );
    return '$_temp0';
  }

  @override
  String storyNext(int count, String what) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'あと$count本',
    );
    return '$_temp0：$what';
  }

  @override
  String get storyBareTitle => 'なにもない土地';

  @override
  String storyBareText(String name) {
    return '$nameは引っ越してきたばかり。花が咲いた日ごとに一本植えられ、ずっと残ります。';
  }

  @override
  String get storyFirstTitle => 'はじめての花';

  @override
  String storyFirstText(String name) {
    return 'ひとりぼっちで立つ花を、$nameは毎朝見に行きます。';
  }

  @override
  String get storyButterflyTitle => 'ちょうがやってきた';

  @override
  String storyButterflyText(String name) {
    return '遠くから花を見つけたみたい。$nameは数えようとしています。';
  }

  @override
  String get storyFenceTitle => '小さな柵';

  @override
  String storyFenceText(String name) {
    return '花が踏まれないように、$nameが作りました。';
  }

  @override
  String get storyLanternTitle => '小道のランタン';

  @override
  String storyLanternText(String name) {
    return '夜の庭にも明かりがつきました。$nameはもう帰り道に迷いません。';
  }

  @override
  String get storyTreeTitle => '花ざかりの木';

  @override
  String storyTreeText(String name) {
    return '$nameが最初の日に植えた種が、ここでいちばん高い木になりました。この庭を作ったのはあなたです。';
  }

  @override
  String get billWeekly => '毎週';

  @override
  String get billMonthly => '毎月';

  @override
  String get billYearly => '毎年';

  @override
  String get billRepeat => '繰り返し';

  @override
  String billPay(String name) {
    return '$nameを支払う';
  }

  @override
  String get billDeleteOne => 'この1件だけ';

  @override
  String get billStop => '繰り返しをやめる';

  @override
  String get billStopHint => '今後の支払いとそのToDoもすべて消えます';

  @override
  String billStopped(String name) {
    return '$nameの繰り返しを終了しました';
  }

  @override
  String get muteTitle => 'これらのアプリの通知を止める';

  @override
  String get muteBody => 'Sociusはどのアプリからの通知かだけを見て、内容は読みません。';

  @override
  String get widgetGuardSpent => '使った時間';

  @override
  String get noticesReadAll => 'すべて既読にする';

  @override
  String headsUpOne(String title, String time) {
    return 'もうすぐ「$title」だよ（$time）。何かあったら呼んでね。';
  }

  @override
  String headsUpTwo(String title, String time) {
    return 'ちょっとお知らせ。$timeに「$title」だよ。まだ時間はあるよ。';
  }

  @override
  String headsUpThree(String title, String time) {
    return '$timeに「$title」。そろそろ準備しようか？';
  }

  @override
  String get settingsHeadsUp => '予定の前にメッセージ';

  @override
  String get settingsHeadsUpHint => 'やることの15分前と、予定の1時間前に相棒がメッセージを送ります。';

  @override
  String aiOnNote(String name) {
    return '$nameはAnthropicのAI「Claude」を使って返事をします。続けると、メッセージとレシートの写真、返事に必要なやること・支出・カレンダー・覚えたことが送られることに同意したことになります。設定でオフにできます。';
  }

  @override
  String aiConsentTitle(String name) {
    return '$nameにメッセージを読ませてもいい？';
  }

  @override
  String aiConsentBody(String name) {
    return '$nameは返事にAnthropicのAI「Claude」を使います。メッセージとレシートの写真に加え、返事に必要な情報（やること、支出、カレンダー、$nameに覚えてもらったこと）が送られます。設定でいつでもオフにできます。';
  }

  @override
  String get aiConsentAllow => '許可する';

  @override
  String get settingsAiUse => 'AIの返事';

  @override
  String get settingsAiUseHint =>
      '自分で読み取れないメッセージと返事に必要な情報をAnthropicのClaudeに送ります。@ の行は送りません。オフでもアプリは使えます。';

  @override
  String get billOnce => '1回だけ';

  @override
  String billStarts(String date) {
    return '開始日：$date';
  }

  @override
  String billNext(String date) {
    return '次の支払い：$date';
  }

  @override
  String get howBlooms => '一日に4つ良い選択をすると、その日の芽が花になるよ。咲くのは一日に一輪まで。';

  @override
  String get treatsHowTitle => 'おやつのもらい方';

  @override
  String get goodItem => 'リストのことをひとつ終える';

  @override
  String get goodWalk => '制限したアプリを開かずに戻る';

  @override
  String get goodFocus => '集中タイムを最後までやる';

  @override
  String get growToday => '今日の芽';

  @override
  String growLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'あと$countつ良い選択をすると咲くよ。',
    );
    return '$_temp0';
  }

  @override
  String get growDone => '咲いたよ。明日は新しい種で、もう一輪。';

  @override
  String get growHow => 'どれも1段ぶん。咲くのは一日一輪までだから、続けた日が多いほど花が増えるよ。';

  @override
  String get flowerUnknownTitle => 'まだ出会っていない花';

  @override
  String get flowerUnknownBody => '毎日の種には花が1種類かくれているよ。咲かせると何の花か分かる。めずらしい花もあるよ。';

  @override
  String get obPermTitle => '相棒に必要なこと';

  @override
  String get obPermBody => 'あとからスマホの設定でいつでも変えられるよ。';

  @override
  String get permNotifyTitle => 'リマインダーとアラーム';

  @override
  String get permNotifyBody => '通知がないと、リストのことを知らせられないよ。届くのは自分で設定したものだけ。';

  @override
  String get permNotifyOff => '通知はオフになっているよ。スマホの設定でオンにできるよ。';

  @override
  String get permAllow => '許可する';

  @override
  String get permGranted => '許可済み';

  @override
  String get cutbackTitle => '毎週少しずつ減らす';

  @override
  String get cutbackIntro =>
      'どこまで減らしたいか選んでください。目標は週に1段ずつ下がり、着いたあとも相棒が見守ります。習慣のための計画で、医療行為ではありません。';

  @override
  String get cutbackStart => '今日から始める';

  @override
  String get cutbackNeedApps => 'まず、減らしたいアプリを選んでください。';

  @override
  String get cutbackRule => 'つらい日が続いたら、目標は待つか一段戻ります。最初からやり直しにはなりません。';

  @override
  String get cutbackStop => 'プランを終える';

  @override
  String get cutbackStopBody => 'このプランの進み具合は消えます。アプリの一時停止はそのままです。';

  @override
  String get missionToday => '今日のミッション';

  @override
  String missionWithin(String goal) {
    return '選んだアプリは$goalまで';
  }

  @override
  String missionLeft(String left) {
    return '今日はあと$left';
  }

  @override
  String get missionOver => '今日の目標を超えました。そんな日もあります。明日は新しいミッションです。';

  @override
  String get missionDone => '今日は達成';

  @override
  String missionDaysDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ミッション達成 $count回',
    );
    return '$_temp0';
  }

  @override
  String get missionHow => 'ミッションは1日1つ。週ごとに少しずつ難しくなります。連続でなくても大丈夫です。';

  @override
  String get giftNext => '次のプレゼント';

  @override
  String giftAfter(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ミッション$count回でもらえます',
    );
    return '$_temp0';
  }

  @override
  String get rewardMissionDone => 'ミッション達成';

  @override
  String cutbackUsual(String time) {
    return 'この7日間、これらのアプリを1日平均約$time使いました。';
  }

  @override
  String get cutbackGuess => '普段の日、これらのアプリをどのくらい使いますか？';

  @override
  String get cutbackGuessNote => 'だいたいで大丈夫です。少なすぎた場合は3日後に直します。';

  @override
  String get cutbackTarget => 'めざす時間';

  @override
  String cutbackPerDay(String time) {
    return '1日$time';
  }

  @override
  String cutbackWeeks(int count, String goal) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '今日の目標は$goal。約$count週間で着きます。',
    );
    return '$_temp0';
  }

  @override
  String cutbackFromTo(String from, String to) {
    return '1日$fromから$toへ';
  }

  @override
  String cutbackWeek(int week) {
    return '$week週目';
  }

  @override
  String get cutbackThen => 'そのあとはそれを保ちます。また増えてきたら、目標は1段戻って、もう一度一緒に下がります。';

  @override
  String get cutbackDown => '先週はうまくいったので、目標を1段下げました。';

  @override
  String get cutbackStay => '先週はまちまちだったので、目標はそのままです。';

  @override
  String get cutbackUp => '先週は大変だったので、目標を1段戻しました。失ったものはありません。';

  @override
  String get cutbackThere => '着きました。ここからは保つことです。';

  @override
  String cutbackKept(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count週間保っています。相棒はこれからも一緒です。',
    );
    return '$_temp0';
  }

  @override
  String get cutbackChange => '目標を変える';

  @override
  String get cutbackRough => 'iPhoneはアプリの使用時間をおおまかにしか教えないため、ここの分数は目安です。';

  @override
  String get commandSpendExample => '500円 コーヒー';

  @override
  String get commandTodoExample => '明日9時 母に電話';

  @override
  String get commandHabitExample => '毎日21時 読書';

  @override
  String get commandEventExample => '母の誕生日 5月12日';

  @override
  String get commandNoteExample => 'プレゼント案：青いマフラー';

  @override
  String get chatHelpIntro => '記号で始めると、AIなしですぐにメモするよ：';

  @override
  String chatHelpOwn(String words) {
    return '$words でもOK。';
  }

  @override
  String chatNeedAmount(String example) {
    return 'いくらだった？こんなふうに：$example';
  }

  @override
  String chatNeedDay(String example) {
    return '何日？こんなふうに：$example';
  }

  @override
  String chatNeedWords(String example) {
    return '記号のあとに書いてね：$example';
  }

  @override
  String chatUnread(String text) {
    return '「$text」は読み取れなかったよ。';
  }

  @override
  String get quickAddedNote => 'メモに追加しました';

  @override
  String get quickEveryDay => '毎日';

  @override
  String get chatHintSigns => 'コーヒー 500円、または @';

  @override
  String get chatSigns => 'メモできること';
}
