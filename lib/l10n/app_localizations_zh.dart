// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => 'Socius';

  @override
  String get todaySectionTitle => '今天';

  @override
  String todayProgress(int done, int total) {
    return '完成 $done/$total';
  }

  @override
  String get emptyTodayTitle => '还没有安排';

  @override
  String get emptyTodayBody => '加一件比刷手机更想做的小事吧。';

  @override
  String get addItem => '添加';

  @override
  String get addItemHint => '想做点什么？';

  @override
  String get kindTodo => '待办';

  @override
  String get kindHabit => '习惯';

  @override
  String get habitRepeatsDaily => '每天';

  @override
  String streakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '连续 $count 天',
    );
    return '$_temp0';
  }

  @override
  String get delete => '删除';

  @override
  String get itemDeleted => '已删除';

  @override
  String get loadError => '出了点问题，请再试一次。';

  @override
  String get retry => '重试';

  @override
  String get moodSleepy => '今天安排点小事吧？';

  @override
  String get moodWaiting => '我在呢。先做哪个？';

  @override
  String get moodHappy => '不错，动起来了。';

  @override
  String get moodProud => '全部完成！今天很棒。';

  @override
  String get settingsTitle => '设置';

  @override
  String get language => '语言';

  @override
  String get languageSystem => '跟随系统';

  @override
  String get settingsApps => '想少用的应用';

  @override
  String get settingsCompanionName => '伙伴的名字';

  @override
  String get save => '保存';

  @override
  String get next => '下一步';

  @override
  String get notNow => '以后再说';

  @override
  String get getStarted => '开始吧';

  @override
  String get notesTitle => '笔记';

  @override
  String get notesHint => '随手记一下…';

  @override
  String get notesEmptyTitle => '还没有笔记';

  @override
  String get notesEmptyBody => '把想法记下来，就不用一直挂在心上了。';

  @override
  String get summaryTitle => '你的一天';

  @override
  String get summaryResistedLabel => '忍住没刷的次数';

  @override
  String get summaryContinuedLabel => '还是刷了的次数';

  @override
  String get reminderAdd => '添加提醒';

  @override
  String reminderAt(String time) {
    return '$time 提醒';
  }

  @override
  String get reminderRemove => '移除提醒';

  @override
  String get reminderBody => '现在做吧？';

  @override
  String get reminderChannelName => '提醒';

  @override
  String get onboardingWelcomeTitle => '认识你的伙伴';

  @override
  String get onboardingWelcomeBody => '它陪着你少刷手机，多做对你重要的事。';

  @override
  String get onboardingNameLabel => '给它起个名字';

  @override
  String get appsTitle => '想少用哪些应用？';

  @override
  String get appsBody => '打开它们时，伙伴会出来拦一下。';

  @override
  String get appsNoneInstalled => '手机上没有安装支持的应用。';

  @override
  String get blockerUnsupported => '这台设备暂时还不能拦截应用。';

  @override
  String get permissionTitle => '让伙伴能拦住你';

  @override
  String get permissionBody =>
      '要知道你什么时候打开这些应用，Socius 需要两项权限：使用情况访问权限，用来知道打开了哪个应用；在其他应用上层显示，用来弹出暂停页面。它不会读取屏幕内容，数据也不会离开手机。';

  @override
  String get permissionSteps => '点按钮，找到 Socius 并开启。回来再点一次，开启第二项权限。';

  @override
  String get permissionOpenSettings => '打开设置';

  @override
  String get permissionMissing => '权限未开启，伙伴还不能拦你。';

  @override
  String interceptTitle(String app) {
    return '打开$app之前…';
  }

  @override
  String get interceptSuggest => '不如做做这些？';

  @override
  String get interceptNoSuggestions => '深呼吸。现在真的想刷吗？';

  @override
  String get interceptLeave => '不刷了';

  @override
  String interceptContinue(String app, int minutes) {
    return '打开$app $minutes分钟';
  }

  @override
  String interceptWait(int seconds) {
    return '等 $seconds 秒';
  }

  @override
  String get gardenTitle => '你的花园';

  @override
  String gardenBloomDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 天开了花',
      zero: '还没开花',
    );
    return '$_temp0';
  }

  @override
  String get flowerDaisy => '雏菊';

  @override
  String get flowerCosmos => '波斯菊';

  @override
  String get flowerTulip => '郁金香';

  @override
  String get flowerForgetMeNot => '勿忘我';

  @override
  String get flowerSunflower => '向日葵';

  @override
  String get flowerMoonflower => '月光花';

  @override
  String seedStepsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '再长 $count 步就开花',
    );
    return '$_temp0';
  }

  @override
  String get seedBloomed => '今天开花了';

  @override
  String get collectionTitle => '收藏';

  @override
  String collectionCount(int found, int total) {
    return '$found/$total';
  }

  @override
  String get greetingMorning => '早上好';

  @override
  String get greetingDay => '下午好';

  @override
  String get greetingEvening => '晚上好';

  @override
  String get composerHint => '添加待办或习惯…';

  @override
  String get editItem => '编辑';

  @override
  String get saveItem => '保存';

  @override
  String get iconLabel => '图标';

  @override
  String get ideasLabel => '灵感';

  @override
  String get presetWater => '喝水';

  @override
  String get presetRead => '阅读10分钟';

  @override
  String get presetWalk => '出去走走';

  @override
  String get presetCalm => '深呼吸5分钟';

  @override
  String get presetSleep => '11点前上床';

  @override
  String get presetPhone => '30分钟不碰手机';

  @override
  String get appsChoose => '选择应用';

  @override
  String appsChosenCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已选 $count 个应用或分组',
      zero: '还没选',
    );
    return '$_temp0';
  }

  @override
  String get appsSystemPickerBody =>
      'iPhone 会先请求屏幕使用时间权限，再显示系统列表。Socius 只知道你选了几个，不知道是哪些。';

  @override
  String get screenTimeDenied => '屏幕使用时间权限未开启，伙伴还不能拦你。再点“选择应用”即可允许。';

  @override
  String get interceptTitleGeneric => '开刷之前…';

  @override
  String interceptPassGranted(int minutes) {
    return '已放行 $minutes 分钟。准备好了就切回去吧。';
  }

  @override
  String get shieldSeeList => '看看清单';

  @override
  String get shieldOpenAnyway => '仍要打开';

  @override
  String shieldWaitHint(String seconds, String minutes) {
    return '深呼吸。$seconds 秒后再点一次，可打开 $minutes 分钟。';
  }

  @override
  String get shieldNudgeTitle => '清单在等你';

  @override
  String get shieldNudgeBody => '做得好！点一下，从今天的事里挑一件。';

  @override
  String chatOpen(String name) {
    return '和$name聊天';
  }

  @override
  String get chatBack => '回到今天';

  @override
  String get chatSend => '发送';

  @override
  String get chatClear => '清空聊天';

  @override
  String chatEmptyTitle(String name) {
    return '嗨，我是$name';
  }

  @override
  String get chatEmptyBody => '告诉我要记什么。点一行开始：';

  @override
  String get chatStarterPlan => '帮我安排今天';

  @override
  String get chatStarterUrge => '我想刷手机';

  @override
  String get chatStarterCheer => '我做得怎么样？';

  @override
  String chatThinking(String name) {
    return '$name在想';
  }

  @override
  String get chatErrorNetwork => '刚刚没能回答。检查一下网络再试试。';

  @override
  String get chatErrorKey => 'AI 服务器拒绝了。请检查设置里的服务器地址。';

  @override
  String get chatOfflineReply => '这句我没读懂。输入 @ 看看我能记什么，或者直接加到清单：';

  @override
  String get chatOfferAdd => '加为待办';

  @override
  String chatActionAdded(String title) {
    return '已添加：$title';
  }

  @override
  String chatActionDone(String title) {
    return '已完成：$title';
  }

  @override
  String chatActionNote(String title) {
    return '笔记已存：$title';
  }

  @override
  String get chatPlanEmpty => '清单是空的。告诉我一件比刷手机更想做的小事，我来加上。';

  @override
  String get chatPlanIntro => '今天还剩这些：';

  @override
  String chatPlanFirst(String title) {
    return '先从“$title”开始，就做两分钟。';
  }

  @override
  String get chatUrgeIntro => '这股冲动几分钟就过去了。慢慢呼一口气。';

  @override
  String chatUrgeTask(String title) {
    return '然后给“$title”两分钟吧。';
  }

  @override
  String chatCheerLevel(int level, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '已连续 $days 天',
      zero: '今天可以开始新的连续记录',
    );
    return '你现在 $level 级，$_temp0。';
  }

  @override
  String levelShort(int level) {
    return 'Lv $level';
  }

  @override
  String get levelRankSeed => '种子';

  @override
  String get levelRankSprout => '嫩芽';

  @override
  String get levelRankBud => '花苞';

  @override
  String get levelRankGardener => '园丁';

  @override
  String get levelRankKeeper => '森林守护者';

  @override
  String xpGain(int xp) {
    return '+$xp XP';
  }

  @override
  String levelUp(int level) {
    return '升到 $level 级！';
  }

  @override
  String get settingsAiTitle => 'AI 伙伴';

  @override
  String get settingsAiHelp => '你的数据保存在本机。为了回答你，消息和伙伴需要知道的内容会发到这个服务器。';

  @override
  String petOpen(String name) {
    return '$name的家';
  }

  @override
  String get petFeed => '喂食';

  @override
  String petTreats(int count) {
    return '零食：$count';
  }

  @override
  String get petSectionCharacter => '角色';

  @override
  String get petSectionOutfit => '装扮';

  @override
  String get petSectionHome => '小屋';

  @override
  String get petNone => '无';

  @override
  String get petKindPebble => '小石头';

  @override
  String get petKindCat => '小猫';

  @override
  String get petKindBunny => '小兔';

  @override
  String get petKindBear => '小熊';

  @override
  String get petKindChick => '小鸡';

  @override
  String get accScarf => '围巾';

  @override
  String get accBowTie => '领结';

  @override
  String get accGlasses => '眼镜';

  @override
  String get accRibbon => '蝴蝶结';

  @override
  String get accCrown => '皇冠';

  @override
  String get accPartyHat => '派对帽';

  @override
  String get homeTent => '帐篷';

  @override
  String get homeMushroom => '蘑菇屋';

  @override
  String get homeCabin => '小木屋';

  @override
  String missionItemsDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '完成 $count 件事',
    );
    return '$_temp0';
  }

  @override
  String rewardTreats(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个零食',
    );
    return '$_temp0';
  }

  @override
  String interceptAttempt(int count) {
    return '今天第 $count 次';
  }

  @override
  String interceptLate(String name) {
    return '很晚了。$name要睡了，你也睡吧。';
  }

  @override
  String get breatheIn => '吸气';

  @override
  String get breatheOut => '呼气';

  @override
  String petSleeping(String name) {
    return '$name睡着了，明天见。';
  }

  @override
  String get appsSearch => '搜索应用';

  @override
  String get appsSectionTempting => '容易刷掉时间的';

  @override
  String get appsSectionAll => '其他应用';

  @override
  String appsGuarding(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '看守 $count 个应用',
    );
    return '$_temp0';
  }

  @override
  String get appsNoMatch => '没有这个名字的应用。';

  @override
  String widgetOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '还有 $count 件事',
    );
    return '$_temp0';
  }

  @override
  String get widgetAllDone => '今天全部完成';

  @override
  String get widgetEmpty => '还没有安排';

  @override
  String get widgetAddHint => '点一下，加件小事。';

  @override
  String get widgetRest => '该休息啦，手机可以等等。';

  @override
  String widgetWalked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '今天忍住 $count 次',
    );
    return '$_temp0';
  }

  @override
  String passTitle(String name) {
    return '$name在看着时间';
  }

  @override
  String passBody(String name) {
    return '时间一到，$name就回来。';
  }

  @override
  String get passChannel => '放行后的倒计时';

  @override
  String get petKindPuppy => '小狗';

  @override
  String get petKindFox => '狐狸';

  @override
  String get petKindPenguin => '企鹅';

  @override
  String get petKindAxolotl => '六角恐龙';

  @override
  String get petKindCloud => '云朵';

  @override
  String get petKindGhost => '小幽灵';

  @override
  String get petKindDrop => '小水滴';

  @override
  String get obEggTitle => '选一颗蛋';

  @override
  String get obEggBody => '每颗蛋孵出不同的朋友，随时可以换。';

  @override
  String get obEggCta => '就孵它';

  @override
  String get obHatchTap => '点点这颗蛋';

  @override
  String obHatched(String kind) {
    return '$kind孵出来啦！';
  }

  @override
  String get obFocusAsk => '想把时间多留给什么？';

  @override
  String get obFocusBody => '可以多选。';

  @override
  String get obAreaSleep => '好好睡觉';

  @override
  String get obAreaMove => '活动身体';

  @override
  String get obAreaLearn => '阅读和学习';

  @override
  String get obAreaFocus => '专注工作';

  @override
  String get obAreaPeople => '我爱的人';

  @override
  String get obAreaRest => '休息放松';

  @override
  String get obPlanTitle => '先从小计划开始';

  @override
  String get obPlanBody => '故意定得很小。不想要的取消勾选，以后随时能改。';

  @override
  String get obHabitWater => '喝一杯水';

  @override
  String get obHabitSleep => '睡前放下手机';

  @override
  String get obHabitMove => '走路10分钟';

  @override
  String get obHabitLearn => '读10页书';

  @override
  String get obHabitFocus => '专注工作25分钟';

  @override
  String get obHabitPeople => '给爱的人发条消息';

  @override
  String get obHabitRest => '慢慢呼吸一分钟';

  @override
  String obReadyTitle(String name) {
    return '$name准备好了';
  }

  @override
  String obReadyBody(String name) {
    return '$name绝不会发通知拉你回来，只在你打开选中的应用时出现。';
  }

  @override
  String get settingsTheme => '外观';

  @override
  String get themeSystem => '跟随系统';

  @override
  String get themeLight => '浅色';

  @override
  String get themeDark => '深色';

  @override
  String get settingsCompanion => '伙伴';

  @override
  String get settingsChangeLook => '角色、装扮和小屋';

  @override
  String get settingsAiServer => '服务器地址';

  @override
  String memoriesTitle(String name) {
    return '$name记得的事';
  }

  @override
  String get memoriesEmpty => '还没有。你在聊天里分享的内容会显示在这里，随时可以删除。';

  @override
  String chatActionExpense(String title) {
    return '已记账：$title';
  }

  @override
  String chatActionUpdated(String title) {
    return '已修改：$title';
  }

  @override
  String chatActionDeleted(String title) {
    return '已删除：$title';
  }

  @override
  String chatActionRemembered(String title) {
    return '记住了：$title';
  }

  @override
  String chatActionForgot(String title) {
    return '已忘记：$title';
  }

  @override
  String get spendingTitle => '花销';

  @override
  String get spendingToday => '今天花了';

  @override
  String get spendingHint => '咖啡 4.50';

  @override
  String get spendingAdd => '记一笔';

  @override
  String get spendingNeedAmount => '写下买了什么、花了多少';

  @override
  String get spendingEmptyTitle => '这个月还没记账';

  @override
  String get spendingEmptyBody => '一行写下买了什么、花了多少。';

  @override
  String get catFood => '餐饮';

  @override
  String get catTransport => '交通';

  @override
  String get catShopping => '购物';

  @override
  String get catBills => '账单';

  @override
  String get catFun => '娱乐';

  @override
  String get catHealth => '健康';

  @override
  String get catOther => '其他';

  @override
  String get walletTitle => '钱包';

  @override
  String get walletEmptyTitle => '钱包里还没东西';

  @override
  String get walletEmptyBody => '把证件、票券或纸条的照片存在这里，按名字就能找到。';

  @override
  String get walletCamera => '拍照';

  @override
  String get walletGallery => '选照片';

  @override
  String get walletNameLabel => '给照片起名';

  @override
  String get walletNameHint => '身份证正面';

  @override
  String get walletSearch => '按名字搜索';

  @override
  String get walletDeleteQuestion => '从钱包删除这张照片？删了就找不回来了。';

  @override
  String get walletPrivate => '照片只存在本机的这个应用里，绝不会发给 AI。';

  @override
  String get sectionToday => '今天';

  @override
  String get tagTodo => '待办';

  @override
  String get voiceStart => '说话';

  @override
  String get voiceListening => '在听…';

  @override
  String get voiceTapToSpeak => '点麦克风开始说';

  @override
  String get voiceAutoSend => '说完停下就自动发送';

  @override
  String get voiceStop => '停止聆听';

  @override
  String get voiceUnavailable => '语音输入不可用。请检查麦克风权限。';

  @override
  String get settingsCurrency => '货币';

  @override
  String get settingsCalendar => '日历';

  @override
  String get settingsLunar => '显示农历';

  @override
  String lunarDate(int day, String month) {
    return '农历$month月$day日';
  }

  @override
  String lunarLeapMonth(int month) {
    return '闰$month';
  }

  @override
  String get expensePhotoAdd => '添加照片';

  @override
  String get expensePhotoRemove => '移除照片';

  @override
  String get expenseScan => '扫描账单';

  @override
  String get expenseScanning => '正在识别账单…';

  @override
  String get expenseScanFailed => '没认出总额，请手动输入。';

  @override
  String get expenseScanNoServer => '扫描需要 AI 伙伴，请在设置里连接。';

  @override
  String get expenseScanError => '连不上 AI。照片仍已附上。';

  @override
  String get spendingDayEmpty => '没有花销';

  @override
  String get composerShortcuts => '快捷方式';

  @override
  String get chatNewDay => '今天 · 每天开始新对话';

  @override
  String get voiceNoSpeech => '没听到声音，再试一次。';

  @override
  String get voiceNoPermission => '麦克风未获允许。请在手机设置中开启。';

  @override
  String get voiceLanguage => '这台手机暂不支持该语言的语音识别。';

  @override
  String get voiceNetwork => '语音识别需要联网。';

  @override
  String get walletCardLocal => '仅存于本机';

  @override
  String get settingsScene => '风景';

  @override
  String get sceneAuto => '自动';

  @override
  String get sceneHills => '青山';

  @override
  String get sceneRice => '稻田';

  @override
  String get sceneBeach => '海滩';

  @override
  String get sceneMountains => '高山';

  @override
  String get sceneCity => '城市';

  @override
  String walletCardKeeper(String name) {
    return '$name替你保管';
  }

  @override
  String walletCardCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 张照片',
      zero: '还没有照片',
    );
    return '$_temp0';
  }

  @override
  String get summaryMinutesLabel => '打开分钟数';

  @override
  String get alarmChip => '闹钟';

  @override
  String get alarmBody => '一直响到你完成下面选的任务。';

  @override
  String get alarmChannelName => '闹钟';

  @override
  String get alarmDone => '你醒啦，真棒！';

  @override
  String get alarmContinue => '开始新一天';

  @override
  String get alarmWrong => '不是这个，再试一次。';

  @override
  String get repeatEveryDay => '每天';

  @override
  String get repeatRestDays => '点日期设为休息日';

  @override
  String get focusTitle => '专注';

  @override
  String get focusStart => '开始';

  @override
  String get focusStop => '停止';

  @override
  String get focusStopQuestion => '停止这次专注？';

  @override
  String get focusAgain => '再来一次';

  @override
  String get focusLeftTitle => '专注提前结束了';

  @override
  String get focusPrinciple => '切到其他应用超过15秒，专注就会结束。锁屏没关系。被拦的应用在时间到之前打不开。';

  @override
  String interceptWaitClock(String time) {
    return '等 $time';
  }

  @override
  String interceptMinutes(int minutes) {
    return '$minutes 分钟';
  }

  @override
  String alarmHint(int count) {
    return '答对 $count 题即可停止响铃';
  }

  @override
  String repeatRestCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个休息日',
    );
    return '$_temp0';
  }

  @override
  String focusMinutes(int minutes) {
    return '$minutes 分钟';
  }

  @override
  String focusDoneTitle(int minutes) {
    return '专注 $minutes 分钟，完成';
  }

  @override
  String focusToday(int sessions, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      sessions,
      locale: localeName,
      other: '$sessions 次',
    );
    return '今天：$_temp0 · $minutes 分钟';
  }

  @override
  String get awakeTitle => '起床了吗？';

  @override
  String get awakeBody => '起了就点一下。不然2分钟后闹钟再响一次。';

  @override
  String get awakeAction => '我起了';

  @override
  String get alarmTest => '试一试';

  @override
  String get alarmTestBanner => '仅试用 · 不会响铃';

  @override
  String get alarmEmergency => '紧急情况：长按5秒';

  @override
  String get alarmAskLater => '5分钟后我会问你是不是真的起了。';

  @override
  String get settingsLimits => '限制和闹钟';

  @override
  String get settingsOpenLimit => '每天可打开被拦应用的次数';

  @override
  String get settingsOpenLimitOff => '不限';

  @override
  String get settingsAskAwake => '闹钟后再问一次';

  @override
  String get settingsAskAwakeHint => '5分钟后问：“起床了吗？”没回应就再响一次。';

  @override
  String interceptTimeUp(int minutes) {
    return '$minutes 分钟到了';
  }

  @override
  String interceptLimitReached(int count) {
    return '今天已打开 $count 次，到你设的上限了。明天见。';
  }

  @override
  String get interceptFocusing => '专注中';

  @override
  String get interceptFocusTitle => '专注结束后才能打开这个应用';

  @override
  String get interceptBackToFocus => '回去专注';

  @override
  String get calendarTitle => '日历';

  @override
  String get calendarAdd => '添加重要日子';

  @override
  String get calendarUpcoming => '即将到来';

  @override
  String get calendarNothing => '还没有内容。点 + 添加重要日子。';

  @override
  String get calendarNoJournal => '这天什么也没记。';

  @override
  String calendarSpent(String amount) {
    return '花了 $amount';
  }

  @override
  String calendarFocus(int minutes) {
    return '专注 $minutes 分钟';
  }

  @override
  String get eventTitleHint => '是什么日子？爷爷忌日、生日…';

  @override
  String get eventSolar => '公历';

  @override
  String get eventLunar => '农历';

  @override
  String get eventDay => '日';

  @override
  String get eventMonth => '月';

  @override
  String get eventYearly => '每年';

  @override
  String get eventRemind => '提醒我';

  @override
  String get eventRemindOnDay => '当天';

  @override
  String eventRemindDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '提前 $days 天',
    );
    return '$_temp0';
  }

  @override
  String get eventTime => '时间';

  @override
  String get eventToday => '今天';

  @override
  String get eventTomorrow => '明天';

  @override
  String eventInDays(int days) {
    return '$days 天后';
  }

  @override
  String chatActionEvent(String label) {
    return '已加到日历：$label';
  }

  @override
  String interceptEmergency(int left) {
    String _temp0 = intl.Intl.pluralLogic(
      left,
      locale: localeName,
      other: '紧急放行 · 今天剩 $left 次',
    );
    return '$_temp0';
  }

  @override
  String get interceptEmergencyTitle => '使用紧急放行？';

  @override
  String interceptEmergencyBody(int minutes, int left) {
    return '今天剩余紧急放行：$left 次。立即打开 $minutes 分钟。';
  }

  @override
  String get interceptEmergencyConfirm => '立即打开';

  @override
  String interceptOpenShort(int minutes) {
    return '打开$minutes分钟';
  }

  @override
  String get interceptEmergencyAdvice =>
      '真的很急吗？大多数事等五分钟没关系。|抄一次近路，下次就更容易。别养成习惯。|这个暂停是你自己设的。非必要别跳过。|明天的你会希望你等一等。|这扇门留给真正的急事，不是给无聊的。|试试等一下吧，没你想的那么久。';

  @override
  String get settingsStrictness => '严格程度';

  @override
  String settingsStrictnessHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '每天 $count 次紧急放行，可立即打开被拦应用。',
      zero: '没有紧急放行：每次打开都要等。',
    );
    return '$_temp0';
  }

  @override
  String get strictnessGentle => '宽松';

  @override
  String get strictnessBalanced => '适中';

  @override
  String get strictnessStrict => '严格';

  @override
  String get strictnessLocked => '锁定';

  @override
  String get undo => '撤销';

  @override
  String deleteQuestion(String title) {
    return '删除“$title”？';
  }

  @override
  String eventDeleted(String title) {
    return '已删除“$title”';
  }

  @override
  String get calendarAddToDay => '添加到这天';

  @override
  String get calendarHoldHint => '长按某天即可添加内容';

  @override
  String get eventTitleLabel => '名称';

  @override
  String get eventYear => '年份';

  @override
  String get eventAllDay => '全天';

  @override
  String get eventOtherTime => '其他';

  @override
  String get eventPassed => '这一天已经过去了';

  @override
  String get eventPresetMemorial => '忌日';

  @override
  String get eventPresetBirthday => '生日';

  @override
  String get eventPresetAnniversary => '纪念日';

  @override
  String get eventPresetAppointment => '预约';

  @override
  String get walletScreenTitle => '钱包';

  @override
  String get walletMoneyTab => '钱';

  @override
  String get walletPapersTab => '证件';

  @override
  String get chatMenu => '聊天菜单';

  @override
  String get chatHistory => '以前的聊天';

  @override
  String get chatHistoryEmpty => '还没有以前的聊天。从明天起，每天的聊天都会保存在这里。';

  @override
  String get chatSettings => '设置';

  @override
  String get walletEditPhoto => '裁剪和旋转';

  @override
  String get chatThinkingWords => '思考中|琢磨中|酝酿中|沉思中|冲泡中|搅拌中|捣鼓中|翻找中|慢炖中|串线索中';

  @override
  String get walletLocked => '证件已锁定';

  @override
  String get walletUnlock => '解锁';

  @override
  String get walletUnlockTitle => '解锁你的证件';

  @override
  String get voiceMute => '停止朗读';

  @override
  String get voiceUnmute => '朗读回答';

  @override
  String get tourDay => '你的一天';

  @override
  String get tourDayBody => '待办和小习惯，一张清单搞定。';

  @override
  String get tourScroll => '少刷一点';

  @override
  String get tourScrollBody => '打开耗时间的应用前，先停一下。';

  @override
  String get tourMoney => '花销和日子';

  @override
  String get tourMoneyBody => '记下花销，不错过重要日子。';

  @override
  String get tourChat => '一行就够';

  @override
  String get tourChatBody => '打字或说“咖啡 20元”“9点 给妈妈打电话”，就记到对的地方。';

  @override
  String obTrialTitle(int days) {
    return '$days 天全部功能开放';
  }

  @override
  String get obTrialBody => '不用绑卡，不会自动扣费。';

  @override
  String obTrialCta(int days) {
    return '开始 $days 天免费试用';
  }

  @override
  String obTrialThen(String price) {
    return '之后每月 $price 起。查看方案';
  }

  @override
  String get trialToday => '今天';

  @override
  String get trialTodayBody => '全部功能开放。';

  @override
  String trialDay(int day) {
    return '第 $day 天';
  }

  @override
  String get trialNoteBody => '应用内轻轻提醒一下，不发通知。';

  @override
  String get trialEndBody => '选个方案继续，或就此停下。';

  @override
  String get planTitle => '你的方案';

  @override
  String get planPro => 'Socius Pro';

  @override
  String get planProBody => '谢谢你！全部功能已开放。';

  @override
  String planTrialLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '还剩 $count 天免费',
      one: '免费期最后一天',
      zero: '免费期已结束',
    );
    return '$_temp0';
  }

  @override
  String get planTrialBody => '在那之前全部功能开放，随时可以选方案。';

  @override
  String get planTrialOver => '免费期结束了';

  @override
  String planTrialOverBody(String name) {
    return '你保存的内容仍然可以查看。选择一个方案即可继续添加，并让$name重新守在你的应用前。';
  }

  @override
  String get planYearly => '包年';

  @override
  String get planMonthly => '包月';

  @override
  String planPerYear(String price) {
    return '$price/年';
  }

  @override
  String planPerMonth(String price) {
    return '$price/月';
  }

  @override
  String planSave(int percent) {
    return '省 $percent%';
  }

  @override
  String get planContinueYearly => '继续选包年';

  @override
  String get planContinueMonthly => '继续选包月';

  @override
  String get planRenewNote => '自动续订，直到取消。可随时在应用商店取消。';

  @override
  String get planRestore => '恢复购买';

  @override
  String get planRestoreNone => '这个账号没有找到购买记录。';

  @override
  String get planStoreUnavailable => '应用商店暂时不可用。';

  @override
  String get planFailed => '购买未完成，没有扣费。';

  @override
  String get planSeePlans => '查看方案';

  @override
  String get quickNoticeTitle => '快速记录';

  @override
  String get quickNoticeBody => '输入“咖啡 20元”或“明天9点 给妈妈打电话”';

  @override
  String get quickNoticeAction => '写';

  @override
  String get quickNoticeHint => '支出或待办';

  @override
  String get settingsQuickNotice => '通知栏快速记录';

  @override
  String get settingsQuickNoticeHint => '一条安静的固定通知，不用打开应用就能记下支出或待办。';

  @override
  String get chatQuickNoted => '已记下。';

  @override
  String get settingsGeneral => '通用';

  @override
  String get settingsLook => '外观';

  @override
  String get itemDay => '日期';

  @override
  String get chatQuickKept => '我现在连不上网。这句我先留着，联网后马上看。';

  @override
  String levelOpens(int count) {
    return '每天可打开次数：$count';
  }

  @override
  String get levelOpensNone => '每天可打开次数：不限';

  @override
  String levelFirstWait(String time) {
    return '首次等待：$time';
  }

  @override
  String levelPasses(int count) {
    return '每天紧急打开：$count';
  }

  @override
  String get levelWaitGrows => '每打开一次，下次等待就更长。';

  @override
  String dodgeRemoveWarning(String app) {
    return '已把$app移出列表。一天内再加回来，等待时间会翻倍。';
  }

  @override
  String dodgeCaught(String app, int factor) {
    return '$app被移出后又加回了列表。24 小时内等待时间 ×$factor。';
  }

  @override
  String interceptPenalty(int factor) {
    return '当前等待时间 ×$factor：有暂停的应用被移出列表后又加了回来。';
  }

  @override
  String get noticesTitle => '通知';

  @override
  String get noticesEmpty => '暂时没有新消息。';

  @override
  String get noticesClear => '全部清除';

  @override
  String noticeDodgeTitle(int factor) {
    return '等待时间 ×$factor';
  }

  @override
  String noticeDodgeBody(String app) {
    return '$app被移出列表后又加了回来。24 小时内等待时间更长。';
  }

  @override
  String get noticeQuickImportedTitle => '已从通知保存';

  @override
  String get noticeQuickReviewedTitle => '已检查离线记录';

  @override
  String noticeLines(int count) {
    return '$count 条';
  }

  @override
  String get appsHistory => '列表记录';

  @override
  String appsHistoryAdded(String app) {
    return '已添加$app';
  }

  @override
  String appsHistoryRemoved(String app) {
    return '已移出$app';
  }

  @override
  String appsHistoryCount(int count) {
    return '暂停项目变为 $count 个';
  }

  @override
  String get itemLate => '已过时间';

  @override
  String get todayDone => '已完成';

  @override
  String get appsGuardingNone => '还没有选择应用';

  @override
  String get appsGuardingHint => '打开那些容易让你浪费时间的应用。它们会显示在这里，点一下即可移除。';

  @override
  String get settingsSounds => '音效';

  @override
  String get planHeroTitle => '把时间从社交媒体拿回来';

  @override
  String get planHeroPause => '每次打开前先停一下，由你决定，而不是顺手滑进去';

  @override
  String get planHeroLimit => '每天限制打开次数，等待时间一次比一次长';

  @override
  String get planHeroLevels => '四档严格程度，从温和到锁定';

  @override
  String get planStatWalks => '次忍住没打开';

  @override
  String get planStatQuiet => '天没有刷';

  @override
  String get planAlso => '还包含：待办、习惯、记账、日历和笔记。';

  @override
  String get chatErrorLimit => 'AI 回答暂时用完了。带 @ 的行照常能记。';

  @override
  String get chatErrorLimitPlans => '查看套餐，获得更多次数';

  @override
  String get chatErrorEmpty => '我没能给出回答，请换个说法试试。';

  @override
  String get expenseNote => '内容';

  @override
  String get expenseAmount => '金额';

  @override
  String get planPending => '付款正在等待确认。完成后 Pro 会自动开通。';

  @override
  String get planLoading => '正在从商店获取价格…';

  @override
  String get planPricesFailed => '无法加载价格。请检查网络后重试。';

  @override
  String get planRetry => '重试';

  @override
  String get planTerms => '条款';

  @override
  String get planPrivacy => '隐私';

  @override
  String get planManage => '管理或取消订阅';

  @override
  String planStartFree(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '开始 $n 天免费试用',
    );
    return '$_temp0';
  }

  @override
  String get planPopular => '最受欢迎';

  @override
  String planNoteTrial(int n, String date, String price) {
    return '免费 $n 天。$date 首次扣款：$price。自动续订，直到取消。可随时在应用商店取消。';
  }

  @override
  String planNoteNow(String price) {
    return '今天首次扣款：$price。自动续订，直到取消。可随时在应用商店取消。';
  }

  @override
  String get planSoFar => '你已经做到的';

  @override
  String get planStatDone => '完成的事';

  @override
  String get planStatBlooms => '开花的日子';

  @override
  String obOfferTitleApps(String name, String apps) {
    return '$name会帮你少刷$apps，每天把事情做完';
  }

  @override
  String obOfferTitle(String name) {
    return '$name会帮你少刷手机，每天把事情做完';
  }

  @override
  String obOfferTwo(String first, String second) {
    return '$first和$second';
  }

  @override
  String get obOfferFree => '今天：免费';

  @override
  String obOfferCharge(String date) {
    return '$date：首次扣款';
  }

  @override
  String obOfferNote(int day) {
    return '第 $day 天：应用内提醒';
  }

  @override
  String obOfferChoose(int day) {
    return '第 $day 天：选择方案或停用';
  }

  @override
  String get alarmMissionTitle => '关闭方式';

  @override
  String get alarmMissionBody => '选择让闹钟安静前要做的事。不喜欢动脑的话，就选简单的。';

  @override
  String get missionHold => '长按';

  @override
  String missionHoldBody(int seconds) {
    return '按住大按钮 $seconds 秒，不用动脑。';
  }

  @override
  String get missionShake => '摇动手机';

  @override
  String missionShakeBody(int count) {
    return '摇 $count 次。';
  }

  @override
  String get missionSteps => '走路';

  @override
  String missionStepsBody(int count) {
    return '手拿手机走 $count 步。';
  }

  @override
  String get missionMatch => '配对图片';

  @override
  String missionMatchBody(int count) {
    return '点按相同的图片，共 $count 次。没有数字，没有文字。';
  }

  @override
  String get missionMath => '算术题';

  @override
  String missionMathBody(int count) {
    return '解 $count 道算术题，可选难度。';
  }

  @override
  String get missionMathEasy => '简单';

  @override
  String get missionMathMedium => '中等';

  @override
  String get missionMathHard => '困难';

  @override
  String get missionScan => '扫码';

  @override
  String get missionScanBody => '扫描你选好的条形码或二维码，比如牙膏上的。无需联网。';

  @override
  String get missionScanChoose => '选择码';

  @override
  String get missionScanChange => '更换码';

  @override
  String get missionScanSaved => '已保存';

  @override
  String get missionScanPrompt => '将相机对准要使用的条形码或二维码。';

  @override
  String get missionScanNoCamera => '无法使用相机。请在手机设置中允许，或改用其他方式。';

  @override
  String get missionTry => '立即试试';

  @override
  String get alarmHoldButton => '按住停止';

  @override
  String get alarmHoldHint => '手指按住按钮，直到圆环填满';

  @override
  String get alarmShakeHint => '摇动手机';

  @override
  String get alarmStepsHint => '起身走一走';

  @override
  String get alarmMatchHint => '点按相同的图片';

  @override
  String get alarmScanHint => '扫描你选的码';

  @override
  String get alarmScanWrong => '这不是那个码';

  @override
  String get alarmCantDo => '我现在做不了';

  @override
  String get alarmFallback => '已换成配对图片。';

  @override
  String get alarmEased => '已调得简单一点。';

  @override
  String alarmCount(int done, int total) {
    return '$done / $total';
  }

  @override
  String get alarmRepeatNote => '在这部 iPhone 上，闹钟会连续提醒几次，而不是一直响个不停。';

  @override
  String get settingsAlarmMission => '关闭闹钟方式';

  @override
  String get wakeTitle => '起床';

  @override
  String wakeStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已连续 $count 天按时起床',
      zero: '还没有按时起床的记录',
    );
    return '$_temp0';
  }

  @override
  String get wakeEmpty => '你响应过的闹钟会显示在这里。';

  @override
  String wakeUpIn(String time) {
    return '用时 $time 起床';
  }

  @override
  String get wakeEmergency => '紧急停止';

  @override
  String get obAlarmTitle => '你想怎样关闭闹钟？';

  @override
  String get obAlarmBody => '闹钟会一直响，直到你完成一件小事。选适合你的方式，随时可以更改。';

  @override
  String get widgetSpendToday => '今天';

  @override
  String get widgetSpendMonth => '本月';

  @override
  String get widgetQuickExpense => '支出';

  @override
  String get widgetQuickTodo => '待办';

  @override
  String get widgetQuickVoice => '说话';

  @override
  String journeyTitle(String name) {
    return '$name的旅行';
  }

  @override
  String journeyHomeHint(String name) {
    return '完成今天的清单，或让植物开花，$name就会出发去旅行。';
  }

  @override
  String journeyDoneToday(String name) {
    return '$name今天已经出去过啦。明天再去。';
  }

  @override
  String journeyAway(String name, String time) {
    return '$name出门玩啦，$time回来给你讲故事';
  }

  @override
  String journeyBack(String name) {
    return '$name带着故事回来啦';
  }

  @override
  String get journeyHear => '听故事';

  @override
  String journeyFound(String name, String thing) {
    return '$name带回了：$thing';
  }

  @override
  String get journeyJustListen => '只听听';

  @override
  String get journeyStageBaby => '宝宝';

  @override
  String get journeyStageSmall => '小不点';

  @override
  String get journeyStageBig => '大个子';

  @override
  String get journeyStageGrown => '长大啦';

  @override
  String journeyGrow(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '再旅行$count次，$name就长大啦',
    );
    return '$_temp0';
  }

  @override
  String journeyGrownUp(String name) {
    return '$name完全长大啦';
  }

  @override
  String journeyTrips(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count次旅行',
      zero: '还没有旅行',
    );
    return '$_temp0';
  }

  @override
  String get traitCurious => '好奇';

  @override
  String get traitCalm => '沉稳';

  @override
  String get traitPlayful => '爱玩';

  @override
  String get traitCaring => '贴心';

  @override
  String get traitBrave => '勇敢';

  @override
  String get journeyCharacter => '性格';

  @override
  String journeyCharacterEmpty(String name) {
    return '回答$name的问题，它的性格就会慢慢形成。';
  }

  @override
  String journeyBook(int count, int total) {
    return '收藏 · $count/$total';
  }

  @override
  String get journeyUnknown => '还没找到';

  @override
  String journeyEnergy(int count, int max) {
    return '路上的干粮 · $count/$max';
  }

  @override
  String journeyEnergyHint(String name) {
    return '吃饱的$name能走得更远，找到更稀奇的东西。';
  }

  @override
  String get tale0 => '我跟着一队蚂蚁走到了蚁丘。它们能搬比自己大十倍的东西，还从不抱怨。';

  @override
  String get tale1 => '我坐在池塘边，直到一只青蛙放心地坐到我旁边。我们一句话也没说。真好。';

  @override
  String get tale2 => '风吹得我转了向，迷路了一会儿。后来看见了我们的小山，就什么都好了。';

  @override
  String get tale3 => '我遇到一只同路的蜗牛，我们赛跑了。谁赢了？我才不说。';

  @override
  String get tale4 => '下雨了，我躲在一片大叶子下面听。雨落在每片叶子上的声音都不一样。';

  @override
  String get tale5 => '我爬上了能找到的最高的石头。从上面看，一整天都变得小小的，一点也不难。';

  @override
  String get tale6 => '一只小鸟教了我它歌里的三个音。回家路上我一直在练。';

  @override
  String get tale7 => '我发现一个草软得让我差点睡着的地方。我先留着，哪天带你去看。';

  @override
  String get tale8 => '我帮一只甲虫翻过身来。它没说谢谢就走了，没关系。';

  @override
  String get tale9 => '我看云的时候，有一朵特别像你做完清单时的样子。';

  @override
  String get tale10 => '我踩着石头过小溪。第三块晃了一下。我还是走过去了。';

  @override
  String get tale11 => '我一直走到阳光变成金色，然后就只想回家讲给你听。';

  @override
  String get find0 => '一颗光滑的河石';

  @override
  String get find1 => '一根羽毛';

  @override
  String get find2 => '一颗橡果';

  @override
  String get find3 => '一片四叶草';

  @override
  String get find4 => '一枚贝壳';

  @override
  String get find5 => '一颗松果';

  @override
  String get find6 => '一颗红纽扣';

  @override
  String get find7 => '一朵干花';

  @override
  String get find8 => '一盏小小的灯笼';

  @override
  String get find9 => '一张缺了一角的地图';

  @override
  String get find10 => '一块星星形状的石头';

  @override
  String get find11 => '一罐清晨的薄雾';

  @override
  String get find12 => '一只银铃铛';

  @override
  String get find13 => '一片变成石头的叶子';

  @override
  String get find14 => '一个指向家的指南针';

  @override
  String get find15 => '一颗装着银河的弹珠';

  @override
  String get ask0 => '看到一条没走过的小路，你会直接走，还是先停下来看看？';

  @override
  String get ask0a => '直接走';

  @override
  String get ask0b => '先看看';

  @override
  String get ask1 => '什么会让美好的一天更棒：玩个傻乎乎的游戏，还是为别人做件好事？';

  @override
  String get ask1a => '傻游戏';

  @override
  String get ask1b => '做件好事';

  @override
  String get ask2 => '遇到有点害怕的事，你会照样去做，还是等准备好了再说？';

  @override
  String get ask2a => '照样去';

  @override
  String get ask2b => '等一等';

  @override
  String get ask3 => '如果有一个小时空闲，你会学点新东西，还是只想玩？';

  @override
  String get ask3a => '学点东西';

  @override
  String get ask3b => '只想玩';

  @override
  String get ask4 => '朋友今天过得很糟。你会陪在身边，还是去帮忙解决问题？';

  @override
  String get ask4a => '陪着';

  @override
  String get ask4b => '去解决';

  @override
  String get ask5 => '你喜欢什么样的晚上：安安静静，还是热热闹闹？';

  @override
  String get ask5a => '安静';

  @override
  String get ask5b => '热闹';

  @override
  String get guardOffTitle => '应用暂停已停止';

  @override
  String get guardOffBody => '权限已被关闭。点按即可重新开启。';

  @override
  String get reminderNoPermission => '已保存，但此应用的通知已关闭，提醒无法响起。请在手机设置中开启。';

  @override
  String get widgetGuardTitle => '今日社交媒体';

  @override
  String get widgetGuardSaved => '省下';

  @override
  String get widgetGuardWaited => '等待';

  @override
  String get widgetGuardWalks => '忍住';

  @override
  String get widgetGuardOpens => '打开';

  @override
  String get widgetUnitMin => '分钟';

  @override
  String get widgetUnitHour => '小时';

  @override
  String progressLess(String time) {
    return '比昨天此时少 $time';
  }

  @override
  String progressMore(String time) {
    return '比昨天此时多 $time';
  }

  @override
  String get progressSame => '与昨天此时相同';

  @override
  String get rewardNewOutfit => '新装扮';

  @override
  String get rewardNewHome => '新小屋';

  @override
  String get rewardTreatsEarned => '获得零食';

  @override
  String rewardGrew(String name) {
    return '$name长大了';
  }

  @override
  String rewardOutfitUse(String name) {
    return '$name现在就能穿上。随时可以在它的房间里更换。';
  }

  @override
  String rewardHomeUse(String name) {
    return '它现在立在$name的花园里，在主页也能看到。';
  }

  @override
  String rewardTreatsUse(String name) {
    return '零食是$name的食物。吃饱了，它就会出门旅行并长大。';
  }

  @override
  String rewardGrewUse(String name) {
    return '每次旅行都会让$name长大一点。';
  }

  @override
  String get rewardWear => '现在穿上';

  @override
  String get rewardMoveIn => '搬进去';

  @override
  String rewardFeed(String name) {
    return '喂$name';
  }

  @override
  String get rewardNice => '太棒了！';

  @override
  String get settingsLiveDay => '今天显示在 Dynamic Island';

  @override
  String get settingsLiveDayHint =>
      '在锁定屏幕和 Dynamic Island 上持续显示今天剩下的事项，并带有记一笔支出或添加待办的按钮。';

  @override
  String liveFocusBody(String name) {
    return '放下手机吧，$name在帮你守着。';
  }

  @override
  String get liveFocusDone => '专注结束';

  @override
  String shieldLimitReached(String count) {
    return '今天的 $count 次打开机会已用完，明天才能再打开。';
  }

  @override
  String get liveTick => '完成';

  @override
  String journeyWidgetAway(String name) {
    return '$name出去探险啦';
  }

  @override
  String get alarmKitTitle => '该起床了';

  @override
  String get alarmKitOpen => '在 Socius 中关闭';

  @override
  String get alarmKitUsage => '即使手机静音或处于专注模式，Socius 也会响铃叫你。';

  @override
  String get settingsDataTitle => '你的数据';

  @override
  String get settingsExport => '导出我的数据';

  @override
  String get settingsExportHint => '包含你的清单、笔记、支出和日历的文件，可以保存或转移到别处。';

  @override
  String get settingsDelete => '删除我的所有数据';

  @override
  String get settingsDeleteHint => '删除本应用保存在这部手机上的所有内容。';

  @override
  String get settingsDeleteQuestion => '删除全部内容？';

  @override
  String get settingsDeleteBody =>
      '你的清单、笔记、支出、日历、花园和伙伴都会从这部手机上删除。此操作无法撤销。付费套餐不会因此取消。';

  @override
  String get settingsDeleteConfirm => '全部删除';

  @override
  String get settingsDeleteDone => '已全部删除。关闭应用后重新打开即可重新开始。';

  @override
  String get settingsSupport => '联系客服';

  @override
  String settingsVersion(String version) {
    return '版本 $version';
  }

  @override
  String get expenseDeleted => '已删除支出';

  @override
  String get homeAllNotes => '全部笔记';

  @override
  String get notesSearchHint => '搜索笔记';

  @override
  String get notesEmpty => '还没有笔记。';

  @override
  String get notesNoMatch => '没有匹配的内容。';

  @override
  String get noteDeleted => '已删除笔记';

  @override
  String get iconNames =>
      '喝水|书|走路|跑步|放松|睡眠|少看手机|饮食|爪印|兔子|小鸟|蜜蜂|叶子|太阳|爱心|星星|学习|写作|工作|编程|音乐|画画|骑车|健身|打扫|购物|打电话|吃药';

  @override
  String get blockWindows => '安静时段';

  @override
  String get blockWindowsNeedApps => '先至少选一个应用。现在还没有要关上的应用。';

  @override
  String get blockWindowSleep => '睡觉时间';

  @override
  String get blockWindowWork => '工作时间';

  @override
  String get blockWindowStudy => '学习时间';

  @override
  String blockWindowSleepNow(String name) {
    return '$name在睡觉';
  }

  @override
  String blockWindowWorkNow(String name) {
    return '$name在工作';
  }

  @override
  String blockWindowStudyNow(String name) {
    return '$name在学习';
  }

  @override
  String blockWindowUntil(String time) {
    return '暂停的应用会在 $time 重新打开。';
  }

  @override
  String blockWindowFrom(String time) {
    return '从 $time';
  }

  @override
  String blockWindowTo(String time) {
    return '到 $time';
  }

  @override
  String focusStopKeeps(String name) {
    return '这几分钟不计数。$name正在做的东西先做到一半，下次接着做。';
  }

  @override
  String focusLeftKeeps(String name) {
    return '你切到了别的应用，这几分钟不计数。$name会把做到一半的东西留到下次。';
  }

  @override
  String craftDone(String name, String thing) {
    return '$name做好了：$thing。有点歪，但超级得意。';
  }

  @override
  String craftHalfDone(String thing) {
    return '做到一半：$thing';
  }

  @override
  String craftShelfTitle(String name) {
    return '$name的手工';
  }

  @override
  String craftShelfHint(String name) {
    return '每次专注，$name都能做好一样东西。';
  }

  @override
  String get craftUnknown => '还没做';

  @override
  String craftTimes(String thing, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '做过 $count 次',
    );
    return '$thing，$_temp0';
  }

  @override
  String get craftNames =>
      '马克杯|茶杯|手套|毛衣|包包|雨伞|毯子|迷你沙发|台灯|小船|铃铛|钥匙扣|蛋糕|玩具车|火箭|手表|笔记本|奖牌|鸟屋|机器人';

  @override
  String get craftColours => '粉色|黄色|绿色|蓝色';

  @override
  String get weekReportOpen => '回顾上周';

  @override
  String get weekReportTitle => '上周';

  @override
  String weekReportPicture(String name) {
    return '$name在自己的小世界里';
  }

  @override
  String weekReportWalked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '有 $count 次你差点打开暂停的应用，又放下了。',
    );
    return '$_temp0';
  }

  @override
  String weekReportMore(int count) {
    return '比前一周多 $count。';
  }

  @override
  String get weekReportSame => '和前一周一样。';

  @override
  String weekReportLess(int count) {
    return '前一周是 $count。';
  }

  @override
  String weekReportRegained(String time) {
    return '在暂停应用里的时间比前一周少了$time。这段时间又是你的了。';
  }

  @override
  String weekReportTime(String time, String before) {
    return '在暂停应用里待了$time。前一周是$before。';
  }

  @override
  String weekReportHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 小时',
    );
    return '$_temp0';
  }

  @override
  String weekReportMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 分钟',
    );
    return '$_temp0';
  }

  @override
  String weekReportOpened(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '暂停的应用打开了 $count 次。',
    );
    return '$_temp0';
  }

  @override
  String weekReportOpenedMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '加起来最多 $minutes 分钟。',
    );
    return '$_temp0';
  }

  @override
  String weekReportBloomed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '小苗开花了 $count 天，我数过啦。',
      one: '有一天小苗开花了，我亲眼看着它开的。',
    );
    return '$_temp0';
  }

  @override
  String weekReportDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '你完成了 $count 件事。',
    );
    return '$_temp0';
  }

  @override
  String weekReportFocused(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '专注了 $minutes 分钟。',
    );
    return '$_temp0';
  }

  @override
  String get weekReportStepTurnBack => '这周试试在等待时掉头一次吧。';

  @override
  String weekReportStepPlant(int count) {
    return '一天做 $count 件小事，小苗就会开花。先从一件开始。';
  }

  @override
  String get weekReportStepKeep => '挑一件上周做成的事，今天再做一次吧。';

  @override
  String get weekReportOwn => '我织了条围巾，一头比另一头长。我可喜欢了。';

  @override
  String get weekReportQuiet => '上周我什么都没记下。';

  @override
  String get weekReportQuietOwn => '我做了个杯子。把手有点歪，不过能装水。';

  @override
  String get weekReportQuietStep => '今天做一件小事就够了。';

  @override
  String get weekCardOpen => '生成分享图片';

  @override
  String get weekCardShare => '分享';

  @override
  String weekCardTitle(String name) {
    return '和$name的一周';
  }

  @override
  String get weekCardRegained => '暂停应用时间减少';

  @override
  String weekCardWalked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '次忍住没开',
    );
    return '$_temp0';
  }

  @override
  String weekCardBloomed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '天开了花',
    );
    return '$_temp0';
  }

  @override
  String weekCardDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '件事完成',
    );
    return '$_temp0';
  }

  @override
  String weekCardFocus(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '分钟专注',
    );
    return '$_temp0';
  }

  @override
  String obMatchTitle(String name) {
    return '$name或许很适合你';
  }

  @override
  String obMatchSleep(String name) {
    return '$name特别会睡觉，想和你一起早点睡。';
  }

  @override
  String obMatchMove(String name) {
    return '$name随时都想出去走走，正适合想多活动的你。';
  }

  @override
  String obMatchLearn(String name) {
    return '$name对什么都好奇，正适合读书学习。';
  }

  @override
  String obMatchFocus(String name) {
    return '$name会在你工作时安静地陪在旁边。';
  }

  @override
  String obMatchPeople(String name) {
    return '$name喜欢待在心爱的人身边，和你一样。';
  }

  @override
  String obMatchRest(String name) {
    return '$name慢悠悠的，从不着急，休息时有它陪着正好。';
  }

  @override
  String obMatchAnyone(String name) {
    return '$name性格随和，和谁都合得来。';
  }

  @override
  String get obEggOthers => '或者选另一颗蛋';

  @override
  String get obWorldLine => '一个住在这个应用风景里的小生灵。它很了解你的一天，但外面的事并不全知道。';

  @override
  String get obNameWhat => '你想叫我什么呢？';

  @override
  String get obTimeAsk => '你每天大概看几小时手机？';

  @override
  String get obTimeBody => '大概估一下就行。';

  @override
  String obTimeHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours 小时',
    );
    return '$_temp0';
  }

  @override
  String obTimeYear(int days) {
    return '加起来一年大约有 $days 个整天，这是按你选的数字估算的。';
  }

  @override
  String get accBeanie => '毛线帽';

  @override
  String get accFlowerCrown => '花环';

  @override
  String get accHeadphones => '耳机';

  @override
  String get accBandana => '三角巾';

  @override
  String get homeTreehouse => '树屋';

  @override
  String get homeIgloo => '雪屋';

  @override
  String get talesByKind =>
      '我在一块石头旁边一动不动坐了一个小时。结果麻雀落错了对象。|我发现一堵暖暖的墙，不趴上去不行。这趟旅行大半时间都花在这儿了。值得。|我跑过整片田野，耳朵都飞起来了。太开心了，就又跑了回来。|我跟一个蜂窝握了握手。蜜蜂们还挺客气。现在我离远一点。|我从台阶上跳下来扑腾了几下。飞得很短，但确实飞了。|我一路把一根树枝扛回家。到门口卡住了。我们俩还在商量。|我悄悄地跟着一串脚印走了好久。原来是我自己的。|我肚皮贴地从山坡上滑下去。到了下面，又一本正经地走了上来。|我跟一条鱼打招呼，它回了句什么。大概是在聊天气。|我从一场野餐上空飘过，给他们遮了点阴凉。有人跟那棵树说了谢谢。|我想吓一吓一个南瓜。它一动不动。真是个勇敢的南瓜。|我挂在一片叶子上倒着看世界。其实一样，只是鸭子们看起来很惊讶。';

  @override
  String get talesByStage =>
      '今天我自己走过了磨坊。过了那里路还在往前。我一直很好奇。|现在我够得到最低的树枝了。上面什么也没有。我检查了两遍。|芦苇里停着一条旧船，我爬上去当船长。上来一只鸭子，接着又来了四只。我们商量好了航向，但谁也没划桨。太阳快落山时我宣布到了，大家心满意足地下了船。|我遇到一只要挖地道去海边的鼹鼠。我说那可远了。他说他每天只挖到午饭前。我帮了一会儿忙，挖到了一个萝卜。他很高兴，计划里可没有萝卜。|我回到了最早几次旅行去过的池塘。记得它大得不得了，其实挺小的，青蛙也当爷爷了。起初他没认出我。后来他像从前那样往旁边挪了挪，我就坐下了。|一只很小的刺猬问我去森林边怎么走。我认识路，就照着他的速度一起走过去，走了整整一下午。他给我讲了好多道理，大约一半是真的。';

  @override
  String get situationTales =>
      '我织了一条围巾。一头比另一头宽一倍。我觉得棒极了。|我朝田里的一个人挥了好久的手。结果是个稻草人。这事就我们俩知道。|我编了个笑话。蜗牛为什么拎着行李箱？因为它要搬家。到现在还没有蜗牛笑。|我用泥做了个杯子。歪歪的，左边漏水，所以我从右边喝。非常好用。|我练了一整天怎么跟猫头鹰打招呼。等她来了，我说“请慢用”。她根本没在吃东西。|我整整一周每天跟一丛灌木说早安，还给它浇水。原来是只刺猬。他可真有耐心。';

  @override
  String get situationRecalls =>
      '路上我围着自己织的围巾。宽的那头用来挡风。|我又路过那个稻草人。这次只点了点头。|我把行李箱的笑话讲给另一只蜗牛听。他还在想。|我带上了那个歪杯子。现在右边也漏了。我喝快一点就好。|我遇见了猫头鹰，规规矩矩地说了晚上好。然后撞到了门上。|今天刺猬先跟我说了早安。我正拎着洒水壶。习惯了。';

  @override
  String get situationOpen => '家里发生了件小事';

  @override
  String get situationClose => '谢谢你告诉我';

  @override
  String get journeyAbilities => '给你讲旅行见闻|偶尔不带干粮也能找到远方的东西|讲更长的故事|有时能带回两样东西';

  @override
  String journeyNextAbility(String stage, String ability) {
    return '接下来（$stage）：$ability';
  }

  @override
  String get tasteNames =>
      '浆果|热面包|汤面|蜂蜜|腌菜|胡萝卜|安静的池塘|高高的山丘|老图书馆|热闹的集市|幽深的森林|海边|小雨|新雪|晨雾|大风|暖阳|打雷';

  @override
  String get tasteTitle => '喜欢和不喜欢';

  @override
  String tasteLikes(String things) {
    return '喜欢：$things';
  }

  @override
  String tasteDislikes(String things) {
    return '不太喜欢：$things';
  }

  @override
  String tasteMore(String name) {
    return '每一次旅行，你都会更了解$name。';
  }

  @override
  String get petSectionRoom => '房间';

  @override
  String get restTitle => '休息几天';

  @override
  String restBody(String name) {
    return '连续天数保持不变，$name在家休息。';
  }

  @override
  String restLine(String name) {
    return '$name正在家休息。你慢慢来。';
  }

  @override
  String get restEnd => '我回来了';

  @override
  String get seasonTitle => '季节装饰';

  @override
  String get seasonBody => '场景里的小点缀，每月不同。';

  @override
  String get seasonLocked => 'Pro 专属。';

  @override
  String voiceSpeaking(String name) {
    return '$name正在说话，点按可打断';
  }

  @override
  String get voiceInterrupt => '打断并说话';

  @override
  String get alarmStopped => '闹钟已关闭。';

  @override
  String get blockBreak => '暂时关闭拦截';

  @override
  String get blockBreakPick => '直到…';

  @override
  String blockBreakOn(String time) {
    return '拦截已关闭，直到 $time';
  }

  @override
  String get blockBreakEnd => '立即恢复拦截';

  @override
  String blockBreakLog(String time) {
    return '关闭拦截 $time';
  }

  @override
  String get blockBreakEndLog => '已恢复拦截';

  @override
  String get creditsTitle => '今日积分';

  @override
  String creditsLeft(int count) {
    return '今日剩余积分：$count';
  }

  @override
  String get creditsUse => '每条聊天消息使用 1 到 5 积分。';

  @override
  String creditsRefill(String time) {
    return '$time 重新补满。';
  }

  @override
  String creditsPro(int count) {
    return 'Pro 每天有 $count 积分。';
  }

  @override
  String get quickAddedSpending => '已添加到支出';

  @override
  String get quickAddedTodo => '已添加到待办';

  @override
  String get quickFailed => '未能添加';

  @override
  String quickFailedBody(String text) {
    return '无法识别“$text”。请打开应用查看。';
  }

  @override
  String get quickNotYet => '尚未添加';

  @override
  String get quickNotYetBody => '内容已保留。打开应用即可添加。';

  @override
  String get quickResultChannel => '快速记录结果';

  @override
  String get emergencyOutTitle => '今天的紧急放行已用完';

  @override
  String get emergencyOutBody => '午夜后会恢复。如果今天确实需要使用，可以暂时关闭拦截。';

  @override
  String get emergencyHowTo => '如何关闭拦截';

  @override
  String get emergencyLast => '这是今天的最后一次。';

  @override
  String breakGuideChoose(String card) {
    return '在“$card”中选择时长。';
  }

  @override
  String get breakGuideEnds => '时间到后会自动恢复拦截。';

  @override
  String get breakGuideOpen => '前往该页面';

  @override
  String levelBreakWait(String time) {
    return '关闭拦截前的等待：$time';
  }

  @override
  String get levelForGentle => '轻轻提醒，适合刚开始';

  @override
  String get levelForBalanced => '适合大多数日子的停顿';

  @override
  String get levelForStrict => '适合总是不自觉打开应用的时候';

  @override
  String get levelForLocked => '适合考试、赶工或真正想休息时';

  @override
  String get breakAskTitle => '关闭拦截？';

  @override
  String get breakAskBody => '先深呼吸一下。时间到后即可点击按钮，请保持此页面打开。';

  @override
  String get breakAskConfirm => '关闭';

  @override
  String get petTabGarden => '花园';

  @override
  String get petTabCloset => '衣橱';

  @override
  String petAbout(String name) {
    return '更多关于$name';
  }

  @override
  String get storyNew => '花园添了新东西';

  @override
  String storyBlooms(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已经开了 $count 朵花',
    );
    return '$_temp0';
  }

  @override
  String storyNext(int count, String what) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '再开 $count 朵花',
    );
    return '$_temp0：$what';
  }

  @override
  String get storyBareTitle => '一块空地';

  @override
  String storyBareText(String name) {
    return '$name刚搬来。每个开花的日子都会在这里种下一朵花，一直留着。';
  }

  @override
  String get storyFirstTitle => '第一朵花';

  @override
  String storyFirstText(String name) {
    return '它孤零零地站着，$name每天早上都去看它。';
  }

  @override
  String get storyButterflyTitle => '蝴蝶找来了';

  @override
  String storyButterflyText(String name) {
    return '它们远远就看见了花。$name正在数有几只。';
  }

  @override
  String get storyFenceTitle => '小栅栏';

  @override
  String storyFenceText(String name) {
    return '$name亲手搭的，这样就没人会踩到花了。';
  }

  @override
  String get storyLanternTitle => '路边的灯笼';

  @override
  String storyLanternText(String name) {
    return '花园晚上也有灯了，$name再也不怕找不到回家的路。';
  }

  @override
  String get storyTreeTitle => '开满花的树';

  @override
  String storyTreeText(String name) {
    return '$name第一天种下的种子，如今是这里最高的树。这座花园是你种出来的。';
  }

  @override
  String get billWeekly => '每周';

  @override
  String get billMonthly => '每月';

  @override
  String get billYearly => '每年';

  @override
  String get billRepeat => '重复';

  @override
  String billPay(String name) {
    return '支付$name';
  }

  @override
  String get billDeleteOne => '仅此一笔';

  @override
  String get billStop => '停止重复';

  @override
  String get billStopHint => '之后的付款及其待办也会一并删除';

  @override
  String billStopped(String name) {
    return '$name已停止重复';
  }

  @override
  String get muteTitle => '屏蔽这些应用的通知';

  @override
  String get muteBody => 'Socius 只看通知来自哪个应用，从不读取内容。';

  @override
  String get widgetGuardSpent => '已用';

  @override
  String get noticesReadAll => '全部标为已读';

  @override
  String headsUpOne(String title, String time) {
    return '“$title”就在 $time，快到啦。需要我就叫我。';
  }

  @override
  String headsUpTwo(String title, String time) {
    return '小小提醒：$time 有“$title”。时间还够，别急。';
  }

  @override
  String headsUpThree(String title, String time) {
    return '$time 是“$title”。我们准备一下吧？';
  }

  @override
  String get settingsHeadsUp => '到点前发消息';

  @override
  String get settingsHeadsUpHint => '伙伴会在待办前 15 分钟、日程前 1 小时给你发消息。';

  @override
  String aiOnNote(String name) {
    return '$name 用 Anthropic 的 AI“Claude”来回答。继续即表示你同意将消息和账单照片发送过去，并附上回答所需的待办、支出、日历和记忆。可随时在设置中关闭。';
  }

  @override
  String aiConsentTitle(String name) {
    return '允许 $name 阅读你的消息吗？';
  }

  @override
  String aiConsentBody(String name) {
    return '$name 用 Anthropic 的 AI“Claude”来回答。你的消息和账单照片会发送过去，并附上回答所需的内容：待办、支出、日历，以及你让 $name 记住的事。可随时在设置中关闭。';
  }

  @override
  String get aiConsentAllow => '允许';

  @override
  String get settingsAiUse => 'AI 回答';

  @override
  String get settingsAiUseHint =>
      '我读不懂的消息会连同回答所需的内容发送给 Anthropic 的 Claude。带 @ 的行永远不会发送。关闭后应用仍可正常使用。';

  @override
  String get billOnce => '一次';

  @override
  String billStarts(String date) {
    return '开始日期：$date';
  }

  @override
  String billNext(String date) {
    return '下次付款：$date';
  }

  @override
  String get howBlooms => '一天做出四个好选择，当天的小苗就会开花。每天最多开一朵。';

  @override
  String get treatsHowTitle => '怎样获得零食';

  @override
  String get goodItem => '完成清单上的一件事';

  @override
  String get goodWalk => '从被拦的应用退出来';

  @override
  String get goodFocus => '完成一次专注';

  @override
  String get growToday => '今天的小苗';

  @override
  String growLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '再做 $count 个好选择就会开花。',
    );
    return '$_temp0';
  }

  @override
  String get growDone => '已经开花了。明天会有新的种子，再开一朵。';

  @override
  String get growHow => '每一项算一步。一天最多开一朵，所以坚持的天数越多，花越多。';

  @override
  String get flowerUnknownTitle => '还没遇到的花';

  @override
  String get flowerUnknownBody => '每天的种子里都藏着一种花。让它开花，就知道是哪一种。有些更少见。';

  @override
  String get obPermTitle => '伙伴需要的权限';

  @override
  String get obPermBody => '之后随时可以在手机设置里更改。';

  @override
  String get permNotifyTitle => '提醒和闹钟';

  @override
  String get permNotifyBody => '没有通知权限，手机就无法提醒你清单上的事。只会发送你自己设置的提醒。';

  @override
  String get permNotifyOff => '通知已关闭。可以在手机设置里打开。';

  @override
  String get permAllow => '允许';

  @override
  String get permGranted => '已允许';

  @override
  String get cutbackTitle => '每周少一点';

  @override
  String get cutbackIntro => '选择你想达到的程度。目标每周降一级，达到之后伙伴也会继续陪着你。这是习惯计划，不是医疗。';

  @override
  String get cutbackStart => '今天开始';

  @override
  String get cutbackNeedApps => '请先选择想少用的应用。';

  @override
  String get cutbackRule => '接连几天不顺？目标会等一等，或退回一级，不必从头再来。';

  @override
  String get cutbackStop => '结束计划';

  @override
  String get cutbackStopBody => '此计划的进度会被删除，应用的暂停保持不变。';

  @override
  String get missionToday => '今日任务';

  @override
  String missionWithin(String goal) {
    return '所选应用最多用 $goal';
  }

  @override
  String missionLeft(String left) {
    return '今天还剩 $left';
  }

  @override
  String get missionOver => '今天超过目标了。没关系，明天有新任务。';

  @override
  String get missionDone => '今天已完成';

  @override
  String missionDaysDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已完成 $count 个任务',
    );
    return '$_temp0';
  }

  @override
  String get missionHow => '每天只有一个任务，难度逐周略增。不必连续完成。';

  @override
  String get giftNext => '下一份礼物';

  @override
  String giftAfter(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '完成 $count 个任务后获得',
    );
    return '$_temp0';
  }

  @override
  String get rewardMissionDone => '任务完成';

  @override
  String cutbackUsual(String time) {
    return '过去 7 天，你平均每天使用这些应用约 $time。';
  }

  @override
  String get cutbackGuess => '平常一天你大约用这些应用多久？';

  @override
  String get cutbackGuessNote => '大致估计即可。如果估低了，三天后会自动修正。';

  @override
  String get cutbackTarget => '你想达到的程度';

  @override
  String cutbackPerDay(String time) {
    return '每天 $time';
  }

  @override
  String cutbackWeeks(int count, String goal) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '今天的目标：$goal。大约 $count 周达到。',
    );
    return '$_temp0';
  }

  @override
  String cutbackFromTo(String from, String to) {
    return '每天从 $from 降到 $to';
  }

  @override
  String cutbackWeek(int week) {
    return '第 $week 周';
  }

  @override
  String get cutbackThen => '之后就保持在这里。如果又变多了，目标会退一级，再陪你一起降下来。';

  @override
  String get cutbackDown => '上周做得不错，目标降了一级。';

  @override
  String get cutbackStay => '上周有好有坏，目标保持不变。';

  @override
  String get cutbackUp => '上周比较难，目标退了一级。什么都没有失去。';

  @override
  String get cutbackThere => '你做到了。接下来是保持。';

  @override
  String cutbackKept(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已保持 $count 周。伙伴会继续陪着你。',
    );
    return '$_temp0';
  }

  @override
  String get cutbackChange => '更改目标';

  @override
  String get cutbackRough => 'iPhone 只提供大致的使用时长，这里的分钟数为估算。';

  @override
  String get commandSpendExample => '20元 咖啡';

  @override
  String get commandTodoExample => '明天9点 给妈妈打电话';

  @override
  String get commandHabitExample => '每天21点 看书';

  @override
  String get commandEventExample => '妈妈生日 5月12日';

  @override
  String get commandNoteExample => '礼物想法：蓝色围巾';

  @override
  String get chatHelpIntro => '用符号开头，我马上记下，不用 AI：';

  @override
  String chatHelpOwn(String words) {
    return '也可以写 $words。';
  }

  @override
  String chatNeedAmount(String example) {
    return '花了多少？这样写：$example';
  }

  @override
  String chatNeedDay(String example) {
    return '是哪一天？这样写：$example';
  }

  @override
  String chatNeedWords(String example) {
    return '把内容写在符号后面：$example';
  }

  @override
  String chatUnread(String text) {
    return '“$text”没读懂。';
  }

  @override
  String get quickAddedNote => '已添加到笔记';

  @override
  String get quickEveryDay => '每天';

  @override
  String get chatHintSigns => '咖啡 20元，或输入 @';

  @override
  String get chatSigns => '我能记的东西';
}
