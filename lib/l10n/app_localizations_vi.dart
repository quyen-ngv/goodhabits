// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppLocalizationsVi extends AppLocalizations {
  AppLocalizationsVi([String locale = 'vi']) : super(locale);

  @override
  String get appTitle => 'Socius';

  @override
  String get todaySectionTitle => 'Hôm nay';

  @override
  String todayProgress(int done, int total) {
    return 'Xong $done trên $total';
  }

  @override
  String get emptyTodayTitle => 'Chưa có kế hoạch nào';

  @override
  String get emptyTodayBody =>
      'Thêm một việc nhỏ mà bạn muốn làm hơn là lướt mạng.';

  @override
  String get addItem => 'Thêm';

  @override
  String get addItemHint => 'Bạn muốn làm gì?';

  @override
  String get kindTodo => 'Việc cần làm';

  @override
  String get kindHabit => 'Thói quen';

  @override
  String get habitRepeatsDaily => 'Mỗi ngày';

  @override
  String streakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ngày liên tiếp',
    );
    return '$_temp0';
  }

  @override
  String get delete => 'Xoá';

  @override
  String get itemDeleted => 'Đã xoá';

  @override
  String get loadError => 'Đã có lỗi xảy ra. Vui lòng thử lại.';

  @override
  String get retry => 'Thử lại';

  @override
  String get moodSleepy => 'Mình lên một kế hoạch nho nhỏ cho hôm nay nhé?';

  @override
  String get moodWaiting => 'Mình ở đây. Làm việc nào trước?';

  @override
  String get moodHappy => 'Tốt lắm. Bạn đang tiến lên.';

  @override
  String get moodProud => 'Xong hết rồi. Hôm nay bạn đã có mặt.';

  @override
  String get settingsTitle => 'Cài đặt';

  @override
  String get language => 'Ngôn ngữ';

  @override
  String get languageSystem => 'Theo hệ thống';

  @override
  String get settingsApps => 'Ứng dụng muốn giảm dùng';

  @override
  String get settingsCompanionName => 'Tên bạn đồng hành';

  @override
  String get save => 'Lưu';

  @override
  String get next => 'Tiếp';

  @override
  String get notNow => 'Để sau';

  @override
  String get getStarted => 'Bắt đầu';

  @override
  String get notesTitle => 'Ghi chú';

  @override
  String get notesHint => 'Ghi nhanh một điều…';

  @override
  String get notesEmptyTitle => 'Chưa có ghi chú';

  @override
  String get notesEmptyBody =>
      'Ghi lại một ý nghĩ để nó thôi quẩn quanh trong đầu.';

  @override
  String get summaryTitle => 'Ngày của bạn';

  @override
  String get summaryResistedLabel => 'Số lần bạn bỏ qua việc lướt';

  @override
  String get summaryContinuedLabel => 'Số lần bạn vẫn lướt';

  @override
  String get reminderAdd => 'Thêm lời nhắc';

  @override
  String reminderAt(String time) {
    return 'Nhắc lúc $time';
  }

  @override
  String get reminderRemove => 'Bỏ lời nhắc';

  @override
  String get reminderBody => 'Mình làm việc này bây giờ nhé?';

  @override
  String get reminderChannelName => 'Lời nhắc';

  @override
  String get onboardingWelcomeTitle => 'Gặp bạn đồng hành của bạn';

  @override
  String get onboardingWelcomeBody =>
      'Bạn ấy ở bên bạn khi bạn lướt ít đi và làm nhiều hơn những điều quan trọng với mình.';

  @override
  String get onboardingNameLabel => 'Đặt tên cho bạn ấy';

  @override
  String get appsTitle => 'Bạn muốn dùng ít đi những ứng dụng nào?';

  @override
  String get appsBody => 'Bạn đồng hành sẽ xuất hiện khi bạn mở chúng.';

  @override
  String get appsNoneInstalled =>
      'Điện thoại này chưa cài ứng dụng nào trong danh sách hỗ trợ.';

  @override
  String get blockerUnsupported =>
      'Tính năng chặn cửa ứng dụng chưa có trên thiết bị này.';

  @override
  String get permissionTitle => 'Cho phép bạn đồng hành xuất hiện';

  @override
  String get permissionBody =>
      'Để nhận biết khi bạn mở các ứng dụng đó, Socius cần hai quyền: truy cập dữ liệu sử dụng, để biết ứng dụng nào vừa mở, và hiển thị trên ứng dụng khác, để hiện màn tạm dừng. Ứng dụng không bao giờ đọc nội dung trên màn hình, và không có gì rời khỏi điện thoại của bạn.';

  @override
  String get permissionSteps =>
      'Bấm nút, tìm Socius rồi bật lên. Quay lại và bấm thêm một lần nữa cho quyền thứ hai.';

  @override
  String get permissionOpenSettings => 'Mở cài đặt';

  @override
  String get permissionMissing =>
      'Chưa cấp quyền nên bạn đồng hành chưa thể xuất hiện.';

  @override
  String interceptTitle(String app) {
    return 'Trước khi mở $app…';
  }

  @override
  String get interceptSuggest => 'Hay là làm một trong những việc này?';

  @override
  String get interceptNoSuggestions =>
      'Hít thở một chút. Bạn có thật sự muốn lướt lúc này không?';

  @override
  String get interceptLeave => 'Thôi, bỏ qua';

  @override
  String interceptContinue(String app, int minutes) {
    return 'Mở $app trong $minutes phút';
  }

  @override
  String interceptWait(int seconds) {
    return 'Chờ $seconds giây';
  }

  @override
  String get gardenTitle => 'Khu vườn của bạn';

  @override
  String gardenBloomDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ngày nở hoa',
      zero: 'Chưa có ngày nào nở hoa',
    );
    return '$_temp0';
  }

  @override
  String get flowerDaisy => 'Hoa cúc';

  @override
  String get flowerCosmos => 'Hoa cánh bướm';

  @override
  String get flowerTulip => 'Tulip';

  @override
  String get flowerForgetMeNot => 'Hoa lưu ly';

  @override
  String get flowerSunflower => 'Hướng dương';

  @override
  String get flowerMoonflower => 'Hoa trăng';

  @override
  String seedStepsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Còn $count nấc nữa là nở',
    );
    return '$_temp0';
  }

  @override
  String get seedBloomed => 'Hôm nay đã nở';

  @override
  String get collectionTitle => 'Bộ sưu tập';

  @override
  String collectionCount(int found, int total) {
    return '$found/$total';
  }

  @override
  String get greetingMorning => 'Chào buổi sáng';

  @override
  String get greetingDay => 'Chào buổi chiều';

  @override
  String get greetingEvening => 'Chào buổi tối';

  @override
  String get composerHint => 'Thêm việc hoặc thói quen…';

  @override
  String get editItem => 'Sửa';

  @override
  String get saveItem => 'Lưu';

  @override
  String get iconLabel => 'Biểu tượng';

  @override
  String get ideasLabel => 'Gợi ý nhanh';

  @override
  String get presetWater => 'Uống nước';

  @override
  String get presetRead => 'Đọc 10 phút';

  @override
  String get presetWalk => 'Đi bộ';

  @override
  String get presetCalm => 'Hít thở 5 phút';

  @override
  String get presetSleep => 'Lên giường trước 23 giờ';

  @override
  String get presetPhone => '30 phút không điện thoại';

  @override
  String get appsChoose => 'Chọn ứng dụng';

  @override
  String appsChosenCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Đã chọn $count ứng dụng hoặc nhóm',
      zero: 'Chưa chọn gì',
    );
    return '$_temp0';
  }

  @override
  String get appsSystemPickerBody =>
      'iPhone sẽ hỏi quyền Thời gian sử dụng, rồi hiện danh sách của riêng nó. Socius chỉ biết bạn chọn bao nhiêu mục, không bao giờ biết đó là ứng dụng nào.';

  @override
  String get screenTimeDenied =>
      'Quyền Thời gian sử dụng đang tắt nên bạn đồng hành chưa thể xuất hiện. Chạm Chọn ứng dụng lần nữa để cấp quyền.';

  @override
  String get interceptTitleGeneric => 'Trước khi lướt…';

  @override
  String interceptPassGranted(int minutes) {
    return 'Đã mở trong $minutes phút. Quay lại ứng dụng đó khi bạn sẵn sàng.';
  }

  @override
  String get shieldSeeList => 'Xem danh sách của mình';

  @override
  String get shieldOpenAnyway => 'Vẫn mở';

  @override
  String shieldWaitHint(String seconds, String minutes) {
    return 'Hít thở một chút. Chạm lần nữa sau $seconds giây để mở trong $minutes phút.';
  }

  @override
  String get shieldNudgeTitle => 'Danh sách đang chờ bạn';

  @override
  String get shieldNudgeBody => 'Tuyệt lắm. Chạm để chọn một việc của hôm nay.';

  @override
  String chatOpen(String name) {
    return 'Trò chuyện với $name';
  }

  @override
  String get chatBack => 'Về hôm nay';

  @override
  String get chatSend => 'Gửi';

  @override
  String get chatClear => 'Xoá cuộc trò chuyện';

  @override
  String chatEmptyTitle(String name) {
    return 'Chào, mình là $name';
  }

  @override
  String get chatEmptyBody =>
      'Nói mình biết cần ghi gì nhé. Chạm một dòng để bắt đầu:';

  @override
  String get chatStarterPlan => 'Lên kế hoạch hôm nay';

  @override
  String get chatStarterUrge => 'Mình đang muốn lướt mạng';

  @override
  String get chatStarterCheer => 'Mình đang làm tốt chứ?';

  @override
  String chatThinking(String name) {
    return '$name đang nghĩ';
  }

  @override
  String get chatErrorNetwork =>
      'Mình chưa trả lời được. Bạn kiểm tra mạng rồi thử lại nhé.';

  @override
  String get chatErrorKey =>
      'Máy chủ AI từ chối. Bạn kiểm tra địa chỉ máy chủ trong Cài đặt nhé.';

  @override
  String get chatOfflineReply =>
      'Mình chưa hiểu câu này. Gõ @ để xem mình ghi được gì, hoặc thêm luôn vào danh sách:';

  @override
  String get chatOfferAdd => 'Thêm thành việc cần làm';

  @override
  String chatActionAdded(String title) {
    return 'Đã thêm: $title';
  }

  @override
  String chatActionDone(String title) {
    return 'Đã xong: $title';
  }

  @override
  String chatActionNote(String title) {
    return 'Đã lưu ghi chú: $title';
  }

  @override
  String get chatPlanEmpty =>
      'Danh sách đang trống. Nói mình nghe một việc nhỏ bạn muốn làm thay vì lướt mạng, mình sẽ thêm vào.';

  @override
  String get chatPlanIntro => 'Hôm nay còn những việc này:';

  @override
  String chatPlanFirst(String title) {
    return 'Bắt đầu với “$title” nhé. Chỉ cần hai phút đầu thôi.';
  }

  @override
  String get chatUrgeIntro =>
      'Cơn thèm đó sẽ qua sau vài phút. Thở ra thật chậm một lần nào.';

  @override
  String chatUrgeTask(String title) {
    return 'Rồi dành hai phút cho “$title” thay vào đó.';
  }

  @override
  String chatCheerLevel(int level, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'chuỗi $days ngày',
      zero: 'và hôm nay có thể bắt đầu một chuỗi mới',
    );
    return 'Bạn đang ở cấp $level, $_temp0.';
  }

  @override
  String levelShort(int level) {
    return 'Cấp $level';
  }

  @override
  String get levelRankSeed => 'Hạt mầm';

  @override
  String get levelRankSprout => 'Chồi non';

  @override
  String get levelRankBud => 'Nụ hoa';

  @override
  String get levelRankGardener => 'Người làm vườn';

  @override
  String get levelRankKeeper => 'Người giữ rừng';

  @override
  String xpGain(int xp) {
    return '+$xp XP';
  }

  @override
  String levelUp(int level) {
    return 'Lên cấp $level!';
  }

  @override
  String get settingsAiTitle => 'Bạn đồng hành AI';

  @override
  String get settingsAiHelp =>
      'Dữ liệu của bạn vẫn lưu trên máy này. Để trả lời, tin nhắn và những gì bạn đồng hành cần biết được gửi tới máy chủ này.';

  @override
  String petOpen(String name) {
    return 'Nhà của $name';
  }

  @override
  String get petFeed => 'Cho ăn';

  @override
  String petTreats(int count) {
    return 'Bánh: $count';
  }

  @override
  String get petSectionCharacter => 'Nhân vật';

  @override
  String get petSectionOutfit => 'Trang phục';

  @override
  String get petSectionHome => 'Nhà';

  @override
  String get petNone => 'Không';

  @override
  String get petKindPebble => 'Sỏi';

  @override
  String get petKindCat => 'Mèo';

  @override
  String get petKindBunny => 'Thỏ';

  @override
  String get petKindBear => 'Gấu';

  @override
  String get petKindChick => 'Gà con';

  @override
  String get accScarf => 'Khăn quàng';

  @override
  String get accBowTie => 'Nơ cổ';

  @override
  String get accGlasses => 'Kính';

  @override
  String get accRibbon => 'Nơ cài';

  @override
  String get accCrown => 'Vương miện';

  @override
  String get accPartyHat => 'Mũ tiệc';

  @override
  String get homeTent => 'Lều';

  @override
  String get homeMushroom => 'Nhà nấm';

  @override
  String get homeCabin => 'Nhà gỗ';

  @override
  String missionItemsDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Làm xong $count việc',
    );
    return '$_temp0';
  }

  @override
  String rewardTreats(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bánh',
    );
    return '$_temp0';
  }

  @override
  String interceptAttempt(int count) {
    return 'Lần thứ $count hôm nay';
  }

  @override
  String interceptLate(String name) {
    return 'Muộn rồi. $name đi ngủ đây, bạn cũng ngủ nhé.';
  }

  @override
  String get breatheIn => 'Hít vào';

  @override
  String get breatheOut => 'Thở ra';

  @override
  String petSleeping(String name) {
    return '$name đang ngủ. Mai gặp lại nhé.';
  }

  @override
  String get appsSearch => 'Tìm app';

  @override
  String get appsSectionTempting => 'Dễ lướt quên giờ';

  @override
  String get appsSectionAll => 'Các app khác';

  @override
  String appsGuarding(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Đang canh $count app',
    );
    return '$_temp0';
  }

  @override
  String get appsNoMatch => 'Không thấy app nào tên vậy.';

  @override
  String widgetOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count việc còn mở',
    );
    return '$_temp0';
  }

  @override
  String get widgetAllDone => 'Hôm nay xong hết rồi';

  @override
  String get widgetEmpty => 'Hôm nay chưa có việc nào';

  @override
  String get widgetAddHint => 'Chạm để thêm một việc nhỏ.';

  @override
  String get widgetRest => 'Nghỉ thôi. Điện thoại để đó cũng được.';

  @override
  String widgetWalked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hôm nay quay đi $count lần',
    );
    return '$_temp0';
  }

  @override
  String passTitle(String name) {
    return '$name đang canh giờ';
  }

  @override
  String passBody(String name) {
    return 'Hết giờ, $name sẽ quay lại.';
  }

  @override
  String get passChannel => 'Đếm ngược khi mở tiếp';

  @override
  String get petKindPuppy => 'Cún';

  @override
  String get petKindFox => 'Cáo';

  @override
  String get petKindPenguin => 'Cánh cụt';

  @override
  String get petKindAxolotl => 'Kỳ giông';

  @override
  String get petKindCloud => 'Mây';

  @override
  String get petKindGhost => 'Ma nhỏ';

  @override
  String get petKindDrop => 'Giọt nước';

  @override
  String get obEggTitle => 'Chọn một quả trứng';

  @override
  String get obEggBody =>
      'Mỗi quả nở ra một bạn khác nhau. Sau này muốn đổi lúc nào cũng được.';

  @override
  String get obEggCta => 'Ấp trứng';

  @override
  String get obHatchTap => 'Chạm vào quả trứng';

  @override
  String obHatched(String kind) {
    return '$kind vừa nở rồi!';
  }

  @override
  String get obFocusAsk => 'Bạn muốn có thêm thời gian cho điều gì?';

  @override
  String get obFocusBody => 'Chọn bao nhiêu cũng được.';

  @override
  String get obAreaSleep => 'Ngủ đủ giấc';

  @override
  String get obAreaMove => 'Vận động';

  @override
  String get obAreaLearn => 'Đọc và học';

  @override
  String get obAreaFocus => 'Làm việc tập trung';

  @override
  String get obAreaPeople => 'Người mình thương';

  @override
  String get obAreaRest => 'Nghỉ ngơi, thư giãn';

  @override
  String get obPlanTitle => 'Một kế hoạch nhỏ để bắt đầu';

  @override
  String get obPlanBody =>
      'Cố ý để thật nhỏ. Bỏ chọn việc bạn không muốn; sau này sửa lúc nào cũng được.';

  @override
  String get obHabitWater => 'Uống một cốc nước';

  @override
  String get obHabitSleep => 'Cất điện thoại trước khi ngủ';

  @override
  String get obHabitMove => 'Đi bộ 10 phút';

  @override
  String get obHabitLearn => 'Đọc 10 trang sách';

  @override
  String get obHabitFocus => '25 phút làm việc tập trung';

  @override
  String get obHabitPeople => 'Nhắn cho một người mình thương';

  @override
  String get obHabitRest => 'Hít thở chậm một phút';

  @override
  String obReadyTitle(String name) {
    return '$name sẵn sàng rồi';
  }

  @override
  String obReadyBody(String name) {
    return '$name sẽ không bao giờ gửi thông báo để kéo bạn quay lại. Bạn ấy chỉ xuất hiện khi bạn mở những app đã chọn.';
  }

  @override
  String get settingsTheme => 'Giao diện';

  @override
  String get themeSystem => 'Hệ thống';

  @override
  String get themeLight => 'Sáng';

  @override
  String get themeDark => 'Tối';

  @override
  String get settingsCompanion => 'Bạn đồng hành';

  @override
  String get settingsChangeLook => 'Nhân vật, trang phục và nhà';

  @override
  String get settingsAiServer => 'Địa chỉ máy chủ';

  @override
  String memoriesTitle(String name) {
    return '$name nhớ gì về bạn';
  }

  @override
  String get memoriesEmpty =>
      'Chưa có gì. Những điều bạn kể khi trò chuyện sẽ hiện ở đây, và bạn xoá được từng điều.';

  @override
  String chatActionExpense(String title) {
    return 'Đã ghi chi tiêu: $title';
  }

  @override
  String chatActionUpdated(String title) {
    return 'Đã sửa: $title';
  }

  @override
  String chatActionDeleted(String title) {
    return 'Đã xoá: $title';
  }

  @override
  String chatActionRemembered(String title) {
    return 'Đã ghi nhớ: $title';
  }

  @override
  String chatActionForgot(String title) {
    return 'Đã quên: $title';
  }

  @override
  String get spendingTitle => 'Chi tiêu';

  @override
  String get spendingToday => 'Chi hôm nay';

  @override
  String get spendingHint => 'cà phê 45k';

  @override
  String get spendingAdd => 'Ghi chi tiêu';

  @override
  String get spendingNeedAmount => 'Gõ món và số tiền, ví dụ “cà phê 45k”';

  @override
  String get spendingEmptyTitle => 'Tháng này chưa ghi khoản nào';

  @override
  String get spendingEmptyBody =>
      'Gõ món đã mua và số tiền trên một dòng là xong.';

  @override
  String get catFood => 'Ăn uống';

  @override
  String get catTransport => 'Đi lại';

  @override
  String get catShopping => 'Mua sắm';

  @override
  String get catBills => 'Hoá đơn';

  @override
  String get catFun => 'Giải trí';

  @override
  String get catHealth => 'Sức khoẻ';

  @override
  String get catOther => 'Khác';

  @override
  String get walletTitle => 'Ví';

  @override
  String get walletEmptyTitle => 'Ví còn trống';

  @override
  String get walletEmptyBody =>
      'Cất ảnh CCCD, vé, giấy tờ hay ghi chú giấy ở đây, gõ tên là tìm ra.';

  @override
  String get walletCamera => 'Chụp ảnh';

  @override
  String get walletGallery => 'Chọn ảnh';

  @override
  String get walletNameLabel => 'Đặt tên cho ảnh';

  @override
  String get walletNameHint => 'CCCD mặt trước';

  @override
  String get walletSearch => 'Tìm theo tên';

  @override
  String get walletDeleteQuestion =>
      'Xoá ảnh này khỏi ví? Xoá rồi không lấy lại được.';

  @override
  String get walletPrivate =>
      'Ảnh chỉ nằm trong app trên máy này, không bao giờ gửi cho AI.';

  @override
  String get sectionToday => 'Hôm nay';

  @override
  String get tagTodo => 'Việc';

  @override
  String get voiceStart => 'Nói';

  @override
  String get voiceListening => 'Đang nghe…';

  @override
  String get voiceTapToSpeak => 'Chạm micro để nói';

  @override
  String get voiceAutoSend => 'Nói xong là tự gửi';

  @override
  String get voiceStop => 'Dừng nghe';

  @override
  String get voiceUnavailable =>
      'Chưa dùng được giọng nói. Hãy kiểm tra quyền micro.';

  @override
  String get settingsCurrency => 'Đơn vị tiền tệ';

  @override
  String get settingsCalendar => 'Lịch';

  @override
  String get settingsLunar => 'Hiện ngày âm lịch';

  @override
  String lunarDate(int day, String month) {
    return '$day/$month âm lịch';
  }

  @override
  String lunarLeapMonth(int month) {
    return '$month nhuận';
  }

  @override
  String get expensePhotoAdd => 'Thêm ảnh';

  @override
  String get expensePhotoRemove => 'Bỏ ảnh';

  @override
  String get expenseScan => 'Quét hoá đơn';

  @override
  String get expenseScanning => 'Đang đọc hoá đơn…';

  @override
  String get expenseScanFailed => 'Chưa đọc được số tiền. Bạn nhập tay nhé.';

  @override
  String get expenseScanNoServer =>
      'Quét hoá đơn cần AI. Kết nối trong Cài đặt nhé.';

  @override
  String get expenseScanError =>
      'Không kết nối được AI. Ảnh vẫn được đính kèm.';

  @override
  String get spendingDayEmpty => 'chưa tiêu gì';

  @override
  String get composerShortcuts => 'Lối tắt';

  @override
  String get chatNewDay => 'Hôm nay · mỗi ngày là một cuộc trò chuyện mới';

  @override
  String get voiceNoSpeech => 'Chưa nghe thấy gì. Thử nói lại nhé.';

  @override
  String get voiceNoPermission =>
      'Chưa có quyền dùng micro. Bật trong Cài đặt của máy nhé.';

  @override
  String get voiceLanguage => 'Máy chưa có nhận giọng nói cho ngôn ngữ này.';

  @override
  String get voiceNetwork => 'Nhận giọng nói cần có mạng.';

  @override
  String get walletCardLocal => 'Chỉ lưu trên máy này';

  @override
  String get settingsScene => 'Khung cảnh';

  @override
  String get sceneAuto => 'Tự động';

  @override
  String get sceneHills => 'Đồi cỏ';

  @override
  String get sceneRice => 'Ruộng lúa';

  @override
  String get sceneBeach => 'Biển';

  @override
  String get sceneMountains => 'Núi tuyết';

  @override
  String get sceneCity => 'Thành phố';

  @override
  String walletCardKeeper(String name) {
    return '$name giữ hộ';
  }

  @override
  String walletCardCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ảnh',
      zero: 'Chưa có ảnh',
    );
    return '$_temp0';
  }

  @override
  String get summaryMinutesLabel => 'phút đã mở';

  @override
  String get alarmChip => 'Báo thức';

  @override
  String get alarmBody => 'Reo cho tới khi bạn làm xong việc đã chọn bên dưới.';

  @override
  String get alarmChannelName => 'Báo thức';

  @override
  String get alarmDone => 'Tỉnh rồi. Giỏi lắm!';

  @override
  String get alarmContinue => 'Bắt đầu ngày mới';

  @override
  String get alarmWrong => 'Chưa đúng. Thử lại nhé.';

  @override
  String get repeatEveryDay => 'Mỗi ngày';

  @override
  String get repeatRestDays => 'Chạm vào ngày muốn nghỉ';

  @override
  String get focusTitle => 'Tập trung';

  @override
  String get focusStart => 'Bắt đầu';

  @override
  String get focusStop => 'Dừng';

  @override
  String get focusStopQuestion => 'Dừng buổi này?';

  @override
  String get focusAgain => 'Thêm buổi nữa';

  @override
  String get focusLeftTitle => 'Buổi này kết thúc sớm';

  @override
  String get focusPrinciple =>
      'Sang app khác quá 15 giây thì buổi này dừng. Khoá máy thì không sao. Các app bị chặn sẽ khoá tới khi hết giờ.';

  @override
  String interceptWaitClock(String time) {
    return 'Chờ $time';
  }

  @override
  String interceptMinutes(int minutes) {
    return '$minutes phút';
  }

  @override
  String alarmHint(int count) {
    return 'Trả lời đúng $count câu là hết reo';
  }

  @override
  String repeatRestCount(int count) {
    return 'nghỉ $count ngày';
  }

  @override
  String focusMinutes(int minutes) {
    return '$minutes phút';
  }

  @override
  String focusDoneTitle(int minutes) {
    return 'Xong $minutes phút tập trung';
  }

  @override
  String focusToday(int sessions, int minutes) {
    return 'Hôm nay: $sessions buổi · $minutes phút';
  }

  @override
  String get awakeTitle => 'Dậy thật chưa?';

  @override
  String get awakeBody =>
      'Chạm để báo đã dậy. Không thì 2 phút nữa chuông reo lại một lần.';

  @override
  String get awakeAction => 'Mình dậy rồi';

  @override
  String get alarmTest => 'Thử';

  @override
  String get alarmTestBanner => 'Chỉ là thử · không có gì reo';

  @override
  String get alarmEmergency => 'Khẩn cấp: giữ 5 giây để tắt';

  @override
  String get alarmAskLater =>
      '5 phút nữa mình hỏi lại xem bạn dậy thật chưa nhé.';

  @override
  String get settingsLimits => 'Giới hạn và báo thức';

  @override
  String get settingsOpenLimit => 'Số lần được mở app bị chặn mỗi ngày';

  @override
  String get settingsOpenLimitOff => 'Không giới hạn';

  @override
  String get settingsAskAwake => 'Hỏi lại sau khi tắt báo thức';

  @override
  String get settingsAskAwakeHint =>
      'Sau 5 phút hỏi \"Dậy thật chưa?\". Không trả lời thì chuông reo lại một lần.';

  @override
  String interceptTimeUp(int minutes) {
    return 'Hết $minutes phút rồi';
  }

  @override
  String interceptLimitReached(int count) {
    return 'Hôm nay đã mở đủ $count lần như bạn đặt. Hẹn mai nhé.';
  }

  @override
  String get interceptFocusing => 'Đang tập trung';

  @override
  String get interceptFocusTitle => 'App này mở lại khi hết giờ tập trung';

  @override
  String get interceptBackToFocus => 'Quay lại tập trung';

  @override
  String get calendarTitle => 'Lịch';

  @override
  String get calendarAdd => 'Thêm ngày cần nhớ';

  @override
  String get calendarUpcoming => 'Sắp tới';

  @override
  String get calendarNothing => 'Chưa có gì. Bấm + để thêm ngày cần nhớ.';

  @override
  String get calendarNoJournal => 'Ngày này chưa ghi lại gì.';

  @override
  String calendarSpent(String amount) {
    return 'Đã chi $amount';
  }

  @override
  String calendarFocus(int minutes) {
    return 'Tập trung $minutes phút';
  }

  @override
  String get eventTitleHint => 'Việc gì? Giỗ ông nội, sinh nhật mẹ…';

  @override
  String get eventSolar => 'Dương lịch';

  @override
  String get eventLunar => 'Âm lịch';

  @override
  String get eventDay => 'Ngày';

  @override
  String get eventMonth => 'Tháng';

  @override
  String get eventYearly => 'Lặp lại hằng năm';

  @override
  String get eventRemind => 'Nhắc trước';

  @override
  String get eventRemindOnDay => 'Đúng ngày';

  @override
  String eventRemindDays(int days) {
    return 'Trước $days ngày';
  }

  @override
  String get eventTime => 'Giờ';

  @override
  String get eventToday => 'Hôm nay';

  @override
  String get eventTomorrow => 'Ngày mai';

  @override
  String eventInDays(int days) {
    return 'còn $days ngày';
  }

  @override
  String chatActionEvent(String label) {
    return 'Đã ghi vào lịch: $label';
  }

  @override
  String interceptEmergency(int left) {
    return 'Khẩn cấp · còn $left lượt hôm nay';
  }

  @override
  String get interceptEmergencyTitle => 'Dùng một lượt khẩn cấp?';

  @override
  String interceptEmergencyBody(int minutes, int left) {
    return 'Hôm nay còn $left lượt khẩn cấp. Mở ngay trong $minutes phút.';
  }

  @override
  String get interceptEmergencyConfirm => 'Mở ngay';

  @override
  String interceptOpenShort(int minutes) {
    return 'Mở $minutes phút';
  }

  @override
  String get interceptEmergencyAdvice =>
      'Có thật sự gấp không? Hầu hết mọi việc đều chờ được năm phút.|Mỗi lần đi tắt lại khiến lần sau dễ hơn. Đừng để thành thói quen nhé.|Bạn đặt khoảng dừng này là có lý do. Đừng bỏ qua trừ khi thật cần.|Bạn của ngày mai sẽ mong hôm nay bạn đã chờ.|Lối này dành cho việc khẩn cấp thật, không phải lúc buồn chán.|Thử chờ xem: nó ngắn hơn bạn nghĩ đấy.';

  @override
  String get settingsStrictness => 'Mức nghiêm khắc';

  @override
  String settingsStrictnessHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lượt khẩn cấp mỗi ngày, mở ngay không cần chờ.',
      zero: 'Không có lượt khẩn cấp: lần mở nào cũng phải chờ.',
    );
    return '$_temp0';
  }

  @override
  String get strictnessGentle => 'Nhẹ';

  @override
  String get strictnessBalanced => 'Vừa';

  @override
  String get strictnessStrict => 'Nghiêm';

  @override
  String get strictnessLocked => 'Khoá chặt';

  @override
  String get undo => 'Hoàn tác';

  @override
  String deleteQuestion(String title) {
    return 'Xoá “$title”?';
  }

  @override
  String eventDeleted(String title) {
    return 'Đã xoá “$title”';
  }

  @override
  String get calendarAddToDay => 'Thêm vào ngày này';

  @override
  String get calendarHoldHint => 'Bấm giữ một ngày để thêm vào ngày đó';

  @override
  String get eventTitleLabel => 'Tên';

  @override
  String get eventYear => 'Năm';

  @override
  String get eventAllDay => 'Cả ngày';

  @override
  String get eventOtherTime => 'Giờ khác';

  @override
  String get eventPassed => 'Ngày này đã qua rồi';

  @override
  String get eventPresetMemorial => 'Giỗ';

  @override
  String get eventPresetBirthday => 'Sinh nhật';

  @override
  String get eventPresetAnniversary => 'Kỷ niệm';

  @override
  String get eventPresetAppointment => 'Lịch hẹn';

  @override
  String get walletScreenTitle => 'Ví';

  @override
  String get walletMoneyTab => 'Ví tiền';

  @override
  String get walletPapersTab => 'Giấy tờ';

  @override
  String get chatMenu => 'Menu chat';

  @override
  String get chatHistory => 'Lịch sử chat';

  @override
  String get chatHistoryEmpty =>
      'Chưa có chat ngày cũ. Từ ngày mai, chat của mỗi ngày sẽ được lưu ở đây.';

  @override
  String get chatSettings => 'Cài đặt';

  @override
  String get walletEditPhoto => 'Cắt và xoay';

  @override
  String get chatThinkingWords =>
      'Đang nghĩ|Đang ngẫm|Đang nấu|Đang nhào nặn|Đang xào ý|Đang hầm|Đang lục trí nhớ|Đang gọt giũa|Đang nối các ý|Đang mơ màng';

  @override
  String get walletLocked => 'Giấy tờ đang khoá';

  @override
  String get walletUnlock => 'Mở khoá';

  @override
  String get walletUnlockTitle => 'Mở khoá giấy tờ';

  @override
  String get voiceMute => 'Tắt đọc thành tiếng';

  @override
  String get voiceUnmute => 'Đọc câu trả lời thành tiếng';

  @override
  String get tourDay => 'Ngày của bạn';

  @override
  String get tourDayBody =>
      'Việc cần làm và thói quen nhỏ, gọn trong một danh sách.';

  @override
  String get tourScroll => 'Lướt ít lại';

  @override
  String get tourScrollBody =>
      'Một khoảng dừng trước những app ngốn thời gian.';

  @override
  String get tourMoney => 'Tiền và ngày quan trọng';

  @override
  String get tourMoneyBody => 'Ghi lại khoản chi. Không lỡ ngày quan trọng.';

  @override
  String get tourChat => 'Gõ một dòng là xong';

  @override
  String get tourChatBody =>
      'Gõ hoặc nói “cà phê 45k”, “gọi mẹ 9h” là vào đúng chỗ.';

  @override
  String obTrialTitle(int days) {
    return '$days ngày, mở mọi thứ';
  }

  @override
  String get obTrialBody => 'Không cần thẻ. Không tự động trừ tiền.';

  @override
  String obTrialCta(int days) {
    return 'Bắt đầu $days ngày miễn phí';
  }

  @override
  String obTrialThen(String price) {
    return 'Sau đó từ $price mỗi tháng. Xem các gói';
  }

  @override
  String get trialToday => 'Hôm nay';

  @override
  String get trialTodayBody => 'Mọi thứ đều mở.';

  @override
  String trialDay(int day) {
    return 'Ngày $day';
  }

  @override
  String get trialNoteBody =>
      'Một dòng nhắc nhẹ trong app. Không gửi thông báo.';

  @override
  String get trialEndBody => 'Chọn gói để dùng tiếp, hoặc dừng ở đây.';

  @override
  String get planTitle => 'Gói của bạn';

  @override
  String get planPro => 'Socius Pro';

  @override
  String get planProBody => 'Cảm ơn bạn. Mọi thứ đều mở.';

  @override
  String planTrialLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Còn $count ngày miễn phí',
      one: 'Ngày miễn phí cuối',
      zero: 'Đã hết ngày miễn phí',
    );
    return '$_temp0';
  }

  @override
  String get planTrialBody =>
      'Mọi thứ vẫn mở đến lúc đó. Chọn gói lúc nào cũng được.';

  @override
  String get planTrialOver => 'Đã hết ngày miễn phí';

  @override
  String planTrialOverBody(String name) {
    return 'Mọi thứ bạn đã lưu vẫn còn đây để xem. Chọn một gói để thêm mới và để $name lại đứng canh các app của bạn.';
  }

  @override
  String get planYearly => 'Theo năm';

  @override
  String get planMonthly => 'Theo tháng';

  @override
  String planPerYear(String price) {
    return '$price mỗi năm';
  }

  @override
  String planPerMonth(String price) {
    return '$price mỗi tháng';
  }

  @override
  String planSave(int percent) {
    return 'Tiết kiệm $percent%';
  }

  @override
  String get planContinueYearly => 'Tiếp tục với gói năm';

  @override
  String get planContinueMonthly => 'Tiếp tục với gói tháng';

  @override
  String get planRenewNote =>
      'Tự gia hạn đến khi bạn huỷ. Huỷ bất cứ lúc nào trong cửa hàng.';

  @override
  String get planRestore => 'Khôi phục giao dịch';

  @override
  String get planRestoreNone => 'Không tìm thấy giao dịch nào ở tài khoản này.';

  @override
  String get planStoreUnavailable => 'Hiện chưa kết nối được cửa hàng.';

  @override
  String get planFailed => 'Giao dịch chưa thành công. Bạn chưa bị trừ tiền.';

  @override
  String get planSeePlans => 'Xem các gói';

  @override
  String get quickNoticeTitle => 'Ghi nhanh';

  @override
  String get quickNoticeBody => 'Gõ “cà phê 45k” hoặc “gọi mẹ mai 9h”';

  @override
  String get quickNoticeAction => 'Ghi';

  @override
  String get quickNoticeHint => 'Chi tiêu hoặc việc cần làm';

  @override
  String get settingsQuickNotice => 'Ghi nhanh trên thanh thông báo';

  @override
  String get settingsQuickNoticeHint =>
      'Một dòng ghim lặng lẽ để ghi chi tiêu hay việc cần làm mà không cần mở app.';

  @override
  String get chatQuickNoted => 'Đã ghi.';

  @override
  String get settingsGeneral => 'Chung';

  @override
  String get settingsLook => 'Giao diện';

  @override
  String get itemDay => 'Ngày';

  @override
  String get chatQuickKept =>
      'Mình chưa lên mạng được. Mình giữ câu này lại, có mạng mình sẽ xem ngay.';

  @override
  String levelOpens(int count) {
    return 'Số lần mở mỗi ngày: $count';
  }

  @override
  String get levelOpensNone => 'Số lần mở mỗi ngày: không giới hạn';

  @override
  String levelFirstWait(String time) {
    return 'Lần chờ đầu: $time';
  }

  @override
  String levelPasses(int count) {
    return 'Lượt mở gấp mỗi ngày: $count';
  }

  @override
  String get levelWaitGrows => 'Mỗi lần mở, lần chờ sau sẽ dài hơn.';

  @override
  String dodgeRemoveWarning(String app) {
    return 'Đã bỏ $app khỏi danh sách. Thêm lại trong vòng một ngày thì thời gian chờ sẽ gấp đôi.';
  }

  @override
  String dodgeCaught(String app, int factor) {
    return '$app vừa được thêm lại sau khi bị bỏ ra. Thời gian chờ ×$factor trong 24 giờ.';
  }

  @override
  String interceptPenalty(int factor) {
    return 'Thời gian chờ đang ×$factor: một ứng dụng đã bị bỏ khỏi danh sách rồi thêm lại.';
  }

  @override
  String get noticesTitle => 'Thông báo';

  @override
  String get noticesEmpty => 'Chưa có gì mới.';

  @override
  String get noticesClear => 'Xoá tất cả';

  @override
  String noticeDodgeTitle(int factor) {
    return 'Thời gian chờ ×$factor';
  }

  @override
  String noticeDodgeBody(String app) {
    return '$app bị bỏ khỏi danh sách rồi thêm lại. Thời gian chờ dài hơn trong 24 giờ.';
  }

  @override
  String get noticeQuickImportedTitle => 'Đã lưu từ thông báo';

  @override
  String get noticeQuickReviewedTitle => 'Đã xem lại các dòng ghi lúc mất mạng';

  @override
  String noticeLines(int count) {
    return 'Số dòng: $count';
  }

  @override
  String get appsHistory => 'Lịch sử danh sách';

  @override
  String appsHistoryAdded(String app) {
    return 'Đã thêm $app';
  }

  @override
  String appsHistoryRemoved(String app) {
    return 'Đã bỏ $app';
  }

  @override
  String appsHistoryCount(int count) {
    return 'Số mục bị chặn đổi thành $count';
  }

  @override
  String get itemLate => 'Trễ giờ';

  @override
  String get todayDone => 'Đã xong';

  @override
  String get appsGuardingNone => 'Chưa chọn app nào';

  @override
  String get appsGuardingHint =>
      'Bật những app hay làm bạn mất thời gian. Chúng sẽ hiện ở đây; chạm vào để bỏ chọn.';

  @override
  String get settingsSounds => 'Âm thanh';

  @override
  String get planHeroTitle => 'Lấy lại thời gian từ mạng xã hội';

  @override
  String get planHeroPause =>
      'Chặn một nhịp trước mỗi lần mở, để bạn chọn chứ không lướt theo thói quen';

  @override
  String get planHeroLimit =>
      'Giới hạn số lần mở mỗi ngày, mỗi lần chờ lâu hơn';

  @override
  String get planHeroLevels =>
      'Bốn mức nghiêm khắc, từ nhẹ nhàng đến khoá chặt';

  @override
  String get planStatWalks => 'lần bạn đã nhịn';

  @override
  String get planStatQuiet => 'ngày không lướt';

  @override
  String get planAlso =>
      'Kèm theo: việc cần làm, thói quen, chi tiêu, lịch và ghi chú.';

  @override
  String get chatErrorLimit =>
      'Mình dùng hết lượt trả lời bằng AI rồi. Dòng có @ vẫn ghi bình thường nhé.';

  @override
  String get chatErrorLimitPlans => 'Xem gói để có thêm lượt';

  @override
  String get chatErrorEmpty =>
      'Mình chưa nghĩ ra câu trả lời. Bạn thử nói cách khác nhé.';

  @override
  String get expenseNote => 'Mua gì';

  @override
  String get expenseAmount => 'Số tiền';

  @override
  String get planPending =>
      'Thanh toán đang chờ xác nhận. Pro sẽ tự mở khi thanh toán xong.';

  @override
  String get planLoading => 'Đang lấy giá từ cửa hàng…';

  @override
  String get planPricesFailed =>
      'Chưa tải được giá. Hãy kiểm tra kết nối rồi thử lại.';

  @override
  String get planRetry => 'Thử lại';

  @override
  String get planTerms => 'Điều khoản';

  @override
  String get planPrivacy => 'Quyền riêng tư';

  @override
  String get planManage => 'Quản lý hoặc huỷ gói';

  @override
  String planStartFree(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Bắt đầu $n ngày miễn phí',
    );
    return '$_temp0';
  }

  @override
  String get planPopular => 'Phổ biến nhất';

  @override
  String planNoteTrial(int n, String date, String price) {
    return 'Miễn phí $n ngày. Lần trừ tiền đầu tiên vào $date: $price. Tự gia hạn đến khi bạn huỷ. Huỷ bất cứ lúc nào trong cửa hàng.';
  }

  @override
  String planNoteNow(String price) {
    return 'Lần trừ tiền đầu tiên là hôm nay: $price. Tự gia hạn đến khi bạn huỷ. Huỷ bất cứ lúc nào trong cửa hàng.';
  }

  @override
  String get planSoFar => 'Những gì bạn đã làm được';

  @override
  String get planStatDone => 'việc đã xong';

  @override
  String get planStatBlooms => 'ngày nở hoa';

  @override
  String obOfferTitleApps(String name, String apps) {
    return '$name sẽ giúp bạn lướt $apps ít hơn và làm xong việc mỗi ngày';
  }

  @override
  String obOfferTitle(String name) {
    return '$name sẽ giúp bạn lướt mạng ít hơn và làm xong việc mỗi ngày';
  }

  @override
  String obOfferTwo(String first, String second) {
    return '$first và $second';
  }

  @override
  String get obOfferFree => 'Hôm nay: miễn phí';

  @override
  String obOfferCharge(String date) {
    return '$date: lần trừ tiền đầu tiên';
  }

  @override
  String obOfferNote(int day) {
    return 'Ngày $day: một lời nhắc trong app';
  }

  @override
  String obOfferChoose(int day) {
    return 'Ngày $day: chọn gói hoặc dừng lại';
  }

  @override
  String get alarmMissionTitle => 'Cách tắt báo thức';

  @override
  String get alarmMissionBody =>
      'Chọn việc bạn phải làm thì báo thức mới im. Nếu không thích giải đố, cứ chọn cách dễ.';

  @override
  String get missionHold => 'Nhấn giữ';

  @override
  String missionHoldBody(int seconds) {
    return 'Giữ một nút lớn trong $seconds giây. Không cần suy nghĩ.';
  }

  @override
  String get missionShake => 'Lắc điện thoại';

  @override
  String missionShakeBody(int count) {
    return 'Lắc $count lần.';
  }

  @override
  String get missionSteps => 'Đi bộ';

  @override
  String missionStepsBody(int count) {
    return 'Cầm điện thoại đi $count bước.';
  }

  @override
  String get missionMatch => 'Ghép hình';

  @override
  String missionMatchBody(int count) {
    return 'Chạm vào hình giống mẫu, $count lượt. Không có số, không có chữ.';
  }

  @override
  String get missionMath => 'Làm toán';

  @override
  String missionMathBody(int count) {
    return 'Giải $count phép tính. Chọn mức khó.';
  }

  @override
  String get missionMathEasy => 'Dễ';

  @override
  String get missionMathMedium => 'Vừa';

  @override
  String get missionMathHard => 'Khó';

  @override
  String get missionScan => 'Quét mã';

  @override
  String get missionScanBody =>
      'Quét mã vạch hoặc mã QR bạn đã chọn trước, ví dụ trên tuýp kem đánh răng. Không cần mạng.';

  @override
  String get missionScanChoose => 'Chọn mã';

  @override
  String get missionScanChange => 'Đổi mã';

  @override
  String get missionScanSaved => 'Đã lưu mã';

  @override
  String get missionScanPrompt =>
      'Hướng camera vào mã vạch hoặc mã QR bạn muốn dùng.';

  @override
  String get missionScanNoCamera =>
      'Không dùng được camera. Hãy cho phép trong cài đặt máy, hoặc chọn cách khác.';

  @override
  String get missionTry => 'Thử ngay';

  @override
  String get alarmHoldButton => 'Giữ để tắt';

  @override
  String get alarmHoldHint => 'Giữ ngón tay trên nút cho tới khi vòng tròn đầy';

  @override
  String get alarmShakeHint => 'Lắc điện thoại';

  @override
  String get alarmStepsHint => 'Đứng dậy và đi vài bước';

  @override
  String get alarmMatchHint => 'Chạm vào hình giống mẫu';

  @override
  String get alarmScanHint => 'Quét mã bạn đã chọn';

  @override
  String get alarmScanWrong => 'Đây là mã khác';

  @override
  String get alarmCantDo => 'Tôi không làm được lúc này';

  @override
  String get alarmFallback => 'Đã đổi sang ghép hình.';

  @override
  String get alarmEased => 'Đã cho dễ hơn một chút.';

  @override
  String alarmCount(int done, int total) {
    return '$done / $total';
  }

  @override
  String get alarmRepeatNote =>
      'Trên iPhone này, báo thức sẽ nhắc nhiều lần liên tiếp chứ không reo liên tục.';

  @override
  String get settingsAlarmMission => 'Cách tắt báo thức';

  @override
  String get wakeTitle => 'Thức dậy';

  @override
  String wakeStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ngày liên tiếp dậy đúng giờ',
      zero: 'Chưa có ngày nào dậy đúng giờ',
    );
    return '$_temp0';
  }

  @override
  String get wakeEmpty => 'Các lần bạn tắt báo thức sẽ hiện ở đây.';

  @override
  String wakeUpIn(String time) {
    return 'Dậy sau $time';
  }

  @override
  String get wakeEmergency => 'Tắt bằng nút khẩn cấp';

  @override
  String get obAlarmTitle => 'Bạn muốn tắt báo thức bằng cách nào?';

  @override
  String get obAlarmBody =>
      'Báo thức sẽ reo tới khi bạn làm một việc nhỏ. Chọn cách hợp với bạn; đổi lúc nào cũng được.';

  @override
  String get widgetSpendToday => 'Hôm nay';

  @override
  String get widgetSpendMonth => 'Tháng này';

  @override
  String get widgetQuickExpense => 'Chi tiêu';

  @override
  String get widgetQuickTodo => 'Việc cần làm';

  @override
  String get widgetQuickVoice => 'Nói';

  @override
  String journeyTitle(String name) {
    return 'Những chuyến đi của $name';
  }

  @override
  String journeyHomeHint(String name) {
    return 'Làm xong danh sách hôm nay hoặc để cây nở hoa là $name lên đường.';
  }

  @override
  String journeyDoneToday(String name) {
    return 'Hôm nay $name đã đi rồi. Mai đi tiếp nhé.';
  }

  @override
  String journeyAway(String name, String time) {
    return '$name đi chơi rồi, $time về kể chuyện cho bạn';
  }

  @override
  String journeyBack(String name) {
    return '$name đã về và có chuyện muốn kể';
  }

  @override
  String get journeyHear => 'Nghe kể chuyện';

  @override
  String journeyFound(String name, String thing) {
    return '$name mang về: $thing';
  }

  @override
  String get journeyJustListen => 'Chỉ nghe thôi';

  @override
  String get journeyStageBaby => 'Bé xíu';

  @override
  String get journeyStageSmall => 'Nhỏ';

  @override
  String get journeyStageBig => 'Lớn';

  @override
  String get journeyStageGrown => 'Trưởng thành';

  @override
  String journeyGrow(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Còn $count chuyến nữa là $name lớn thêm',
    );
    return '$_temp0';
  }

  @override
  String journeyGrownUp(String name) {
    return '$name đã trưởng thành';
  }

  @override
  String journeyTrips(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chuyến đi',
      zero: 'Chưa có chuyến nào',
    );
    return '$_temp0';
  }

  @override
  String get traitCurious => 'Tò mò';

  @override
  String get traitCalm => 'Điềm tĩnh';

  @override
  String get traitPlayful => 'Vui nhộn';

  @override
  String get traitCaring => 'Chu đáo';

  @override
  String get traitBrave => 'Dũng cảm';

  @override
  String get journeyCharacter => 'Tính cách';

  @override
  String journeyCharacterEmpty(String name) {
    return 'Trả lời các câu hỏi của $name, tính cách sẽ dần hình thành.';
  }

  @override
  String journeyBook(int count, int total) {
    return 'Khám phá · $count/$total';
  }

  @override
  String get journeyUnknown => 'Chưa tìm thấy';

  @override
  String journeyEnergy(int count, int max) {
    return 'Bữa ăn mang theo · $count/$max';
  }

  @override
  String journeyEnergyHint(String name) {
    return '$name ăn no sẽ đi xa hơn và tìm được thứ hiếm hơn.';
  }

  @override
  String get tale0 =>
      'Mình đi theo một hàng kiến về tận tổ. Chúng khiêng những thứ to gấp mười lần mình mà chẳng than một câu.';

  @override
  String get tale1 =>
      'Mình ngồi bên ao cho tới khi một chú ếch chịu ngồi cạnh. Hai đứa chẳng nói gì. Vậy mà thật tuyệt.';

  @override
  String get tale2 =>
      'Gió làm mình lạc hướng một lúc. Rồi mình thấy ngọn đồi của chúng ta, và mọi thứ lại ổn.';

  @override
  String get tale3 =>
      'Mình gặp một bạn ốc sên đi cùng đường. Hai đứa đua nhau. Mình không nói ai thắng đâu.';

  @override
  String get tale4 =>
      'Trời mưa nên mình trú dưới một chiếc lá to và lắng nghe. Mưa rơi trên mỗi chiếc lá nghe một kiểu.';

  @override
  String get tale5 =>
      'Mình leo lên tảng đá cao nhất. Từ trên đó, cả một ngày trông nhỏ xíu và làm được hết.';

  @override
  String get tale6 =>
      'Một chú chim dạy mình ba nốt nhạc. Mình tập suốt đường về.';

  @override
  String get tale7 =>
      'Mình tìm được một chỗ cỏ mềm tới mức suýt ngủ quên. Mình để dành, hôm nào chỉ cho bạn.';

  @override
  String get tale8 =>
      'Mình giúp một bạn bọ cánh cứng lật lại. Bạn ấy đi luôn không cảm ơn, nhưng không sao.';

  @override
  String get tale9 =>
      'Mình ngắm mây, có một đám trông y như bạn lúc làm xong hết việc.';

  @override
  String get tale10 =>
      'Mình băng qua suối trên mấy hòn đá. Hòn thứ ba lung lay. Mình vẫn bước.';

  @override
  String get tale11 =>
      'Mình đi tới khi nắng chuyển màu vàng, rồi chỉ muốn về nhà kể cho bạn nghe.';

  @override
  String get find0 => 'Một viên sỏi suối nhẵn';

  @override
  String get find1 => 'Một chiếc lông vũ';

  @override
  String get find2 => 'Một hạt sồi';

  @override
  String get find3 => 'Một cây cỏ bốn lá';

  @override
  String get find4 => 'Một vỏ sò';

  @override
  String get find5 => 'Một quả thông';

  @override
  String get find6 => 'Một chiếc cúc áo đỏ';

  @override
  String get find7 => 'Một bông hoa khô';

  @override
  String get find8 => 'Một chiếc đèn lồng tí hon';

  @override
  String get find9 => 'Một tấm bản đồ rách một góc';

  @override
  String get find10 => 'Một hòn đá hình ngôi sao';

  @override
  String get find11 => 'Một lọ sương sớm';

  @override
  String get find12 => 'Một chiếc chuông bạc';

  @override
  String get find13 => 'Một chiếc lá hoá đá';

  @override
  String get find14 => 'Một chiếc la bàn chỉ về nhà';

  @override
  String get find15 => 'Một viên bi có cả dải ngân hà bên trong';

  @override
  String get ask0 =>
      'Gặp một con đường lạ, bạn đi luôn hay dừng lại ngắm trước?';

  @override
  String get ask0a => 'Đi luôn';

  @override
  String get ask0b => 'Dừng lại ngắm';

  @override
  String get ask1 =>
      'Điều gì làm một ngày vui hơn: một trò chơi ngớ ngẩn, hay làm điều tốt cho ai đó?';

  @override
  String get ask1a => 'Một trò chơi';

  @override
  String get ask1b => 'Một điều tốt';

  @override
  String get ask2 => 'Khi thấy hơi sợ, bạn cứ làm hay đợi tới khi thấy ổn?';

  @override
  String get ask2a => 'Cứ làm';

  @override
  String get ask2b => 'Đợi một chút';

  @override
  String get ask3 => 'Có một giờ rảnh, bạn sẽ học điều mới hay chỉ chơi thôi?';

  @override
  String get ask3a => 'Học điều mới';

  @override
  String get ask3b => 'Chỉ chơi thôi';

  @override
  String get ask4 =>
      'Bạn của bạn có một ngày tệ. Bạn ở bên cạnh, hay đi giải quyết vấn đề?';

  @override
  String get ask4a => 'Ở bên cạnh';

  @override
  String get ask4b => 'Đi giải quyết';

  @override
  String get ask5 => 'Bạn thích buổi tối thế nào: yên tĩnh hay thật vui?';

  @override
  String get ask5a => 'Yên tĩnh';

  @override
  String get ask5b => 'Thật vui';

  @override
  String get guardOffTitle => 'Việc tạm dừng ứng dụng đã ngừng';

  @override
  String get guardOffBody => 'Quyền đã bị tắt. Chạm để bật lại.';

  @override
  String get reminderNoPermission =>
      'Đã lưu, nhưng thông báo của ứng dụng đang tắt nên lời nhắc không thể kêu. Hãy bật trong cài đặt của điện thoại.';

  @override
  String get widgetGuardTitle => 'Mạng xã hội hôm nay';

  @override
  String get widgetGuardSaved => 'tiết kiệm';

  @override
  String get widgetGuardWaited => 'đã chờ';

  @override
  String get widgetGuardWalks => 'lần nhịn';

  @override
  String get widgetGuardOpens => 'lần mở';

  @override
  String get widgetUnitMin => ' ph';

  @override
  String get widgetUnitHour => ' g';

  @override
  String progressLess(String time) {
    return 'Ít hơn hôm qua $time tính đến giờ này';
  }

  @override
  String progressMore(String time) {
    return 'Nhiều hơn hôm qua $time tính đến giờ này';
  }

  @override
  String get progressSame => 'Bằng hôm qua tính đến giờ này';

  @override
  String get rewardNewOutfit => 'Trang phục mới';

  @override
  String get rewardNewHome => 'Nhà mới';

  @override
  String get rewardTreatsEarned => 'Nhận được bánh';

  @override
  String rewardGrew(String name) {
    return '$name đã lớn hơn';
  }

  @override
  String rewardOutfitUse(String name) {
    return '$name mặc được ngay bây giờ. Muốn đổi lúc nào cũng được trong phòng của bạn ấy.';
  }

  @override
  String rewardHomeUse(String name) {
    return 'Ngôi nhà đã đứng trong vườn của $name, ở cả màn hình chính.';
  }

  @override
  String rewardTreatsUse(String name) {
    return 'Bánh là đồ ăn của $name. Ăn no, bạn ấy lên đường đi chơi và lớn dần.';
  }

  @override
  String rewardGrewUse(String name) {
    return 'Mỗi chuyến đi giúp $name lớn thêm một chút.';
  }

  @override
  String get rewardWear => 'Mặc ngay';

  @override
  String get rewardMoveIn => 'Dọn vào ở';

  @override
  String rewardFeed(String name) {
    return 'Cho $name ăn';
  }

  @override
  String get rewardNice => 'Tuyệt!';

  @override
  String get settingsLiveDay => 'Hôm nay trên Dynamic Island';

  @override
  String get settingsLiveDayHint =>
      'Giữ những việc còn lại hôm nay trên màn hình khoá và Dynamic Island, kèm nút ghi khoản chi hoặc thêm việc.';

  @override
  String liveFocusBody(String name) {
    return 'Đặt điện thoại xuống. $name đang canh giúp bạn.';
  }

  @override
  String get liveFocusDone => 'Đã xong phiên tập trung';

  @override
  String shieldLimitReached(String count) {
    return 'Bạn đã dùng hết $count lượt mở hôm nay. Mai mới mở lại được.';
  }

  @override
  String get liveTick => 'Xong';

  @override
  String journeyWidgetAway(String name) {
    return '$name đi chơi rồi';
  }

  @override
  String get alarmKitTitle => 'Đến giờ dậy rồi';

  @override
  String get alarmKitOpen => 'Tắt trong Socius';

  @override
  String get alarmKitUsage =>
      'Socius đổ chuông báo thức kể cả khi điện thoại đang im lặng hoặc bật chế độ Tập trung.';

  @override
  String get settingsDataTitle => 'Dữ liệu của bạn';

  @override
  String get settingsExport => 'Xuất dữ liệu của tôi';

  @override
  String get settingsExportHint =>
      'Một tệp gồm danh sách, ghi chú, chi tiêu và lịch của bạn, để giữ lại hoặc chuyển đi nơi khác.';

  @override
  String get settingsDelete => 'Xoá toàn bộ dữ liệu của tôi';

  @override
  String get settingsDeleteHint => 'Xoá mọi thứ app này lưu trên điện thoại.';

  @override
  String get settingsDeleteQuestion => 'Xoá hết mọi thứ?';

  @override
  String get settingsDeleteBody =>
      'Danh sách, ghi chú, chi tiêu, lịch, khu vườn và bạn đồng hành sẽ bị xoá khỏi điện thoại này. Không thể hoàn tác. Gói trả phí không bị huỷ theo.';

  @override
  String get settingsDeleteConfirm => 'Xoá hết';

  @override
  String get settingsDeleteDone =>
      'Đã xoá hết. Hãy đóng app rồi mở lại để bắt đầu từ đầu.';

  @override
  String get settingsSupport => 'Liên hệ hỗ trợ';

  @override
  String settingsVersion(String version) {
    return 'Phiên bản $version';
  }

  @override
  String get expenseDeleted => 'Đã xoá khoản chi';

  @override
  String get homeAllNotes => 'Tất cả ghi chú';

  @override
  String get notesSearchHint => 'Tìm ghi chú';

  @override
  String get notesEmpty => 'Chưa có ghi chú nào.';

  @override
  String get notesNoMatch => 'Không có ghi chú nào khớp.';

  @override
  String get noteDeleted => 'Đã xoá ghi chú';

  @override
  String get iconNames =>
      'Nước|Sách|Đi bộ|Chạy|Thư giãn|Giấc ngủ|Bớt điện thoại|Ăn uống|Dấu chân thú|Thỏ|Chim|Ong|Lá|Mặt trời|Trái tim|Ngôi sao|Học tập|Viết|Công việc|Lập trình|Âm nhạc|Vẽ|Xe đạp|Tập gym|Dọn dẹp|Mua sắm|Gọi điện|Thuốc';

  @override
  String get blockWindows => 'Khung giờ tự chặn';

  @override
  String get blockWindowsNeedApps =>
      'Hãy chọn ít nhất một app trước. Hiện chưa có app nào để chặn.';

  @override
  String get blockWindowSleep => 'Giờ ngủ';

  @override
  String get blockWindowWork => 'Giờ làm';

  @override
  String get blockWindowStudy => 'Giờ học';

  @override
  String blockWindowSleepNow(String name) {
    return '$name đang ngủ';
  }

  @override
  String blockWindowWorkNow(String name) {
    return '$name đang làm việc';
  }

  @override
  String blockWindowStudyNow(String name) {
    return '$name đang học';
  }

  @override
  String blockWindowUntil(String time) {
    return 'Các app đang chặn sẽ mở lại lúc $time.';
  }

  @override
  String blockWindowFrom(String time) {
    return 'Từ $time';
  }

  @override
  String blockWindowTo(String time) {
    return 'Đến $time';
  }

  @override
  String focusStopKeeps(String name) {
    return 'Số phút này không được tính. Món $name đang làm để dở đó, lần sau làm tiếp.';
  }

  @override
  String focusLeftKeeps(String name) {
    return 'Bạn đã sang app khác nên số phút này không được tính. $name giữ món đang làm dở, lần sau làm tiếp.';
  }

  @override
  String craftDone(String name, String thing) {
    return '$name vừa làm xong $thing. Hơi lệch một chút, nhưng tự hào lắm.';
  }

  @override
  String craftHalfDone(String thing) {
    return 'Đang làm dở: $thing';
  }

  @override
  String craftShelfTitle(String name) {
    return 'Đồ $name tự làm';
  }

  @override
  String craftShelfHint(String name) {
    return 'Xong mỗi buổi tập trung, $name làm được một món.';
  }

  @override
  String get craftUnknown => 'Chưa làm';

  @override
  String craftTimes(String thing, int count) {
    return '$thing, đã làm $count lần';
  }

  @override
  String get craftNames =>
      'cái cốc|tách trà|găng tay|áo len|cái túi|chiếc ô|tấm chăn|ghế sofa tí hon|cái đèn|con thuyền|cái chuông|móc khoá|bánh kem|ô tô đồ chơi|tên lửa|đồng hồ|cuốn sổ|huy chương|nhà cho chim|rô bốt';

  @override
  String get craftColours => 'hồng|vàng|xanh lá|xanh dương';

  @override
  String get weekReportOpen => 'Nhìn lại tuần vừa rồi';

  @override
  String get weekReportTitle => 'Tuần vừa rồi';

  @override
  String weekReportPicture(String name) {
    return '$name trong thế giới nhỏ của mình';
  }

  @override
  String weekReportWalked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lần bạn định mở app bị chặn rồi lại thôi.',
    );
    return '$_temp0';
  }

  @override
  String weekReportMore(int count) {
    return 'Hơn tuần trước đó $count.';
  }

  @override
  String get weekReportSame => 'Bằng tuần trước đó.';

  @override
  String weekReportLess(int count) {
    return 'Tuần trước đó là $count.';
  }

  @override
  String weekReportRegained(String time) {
    return 'Bạn ở trong các app bị chặn ít hơn tuần trước đó $time. Chừng ấy thời gian lại là của bạn.';
  }

  @override
  String weekReportTime(String time, String before) {
    return '$time ở trong các app bị chặn. Tuần trước đó là $before.';
  }

  @override
  String weekReportHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count giờ',
    );
    return '$_temp0';
  }

  @override
  String weekReportMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count phút',
    );
    return '$_temp0';
  }

  @override
  String weekReportOpened(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Bạn mở các app bị chặn $count lần.',
    );
    return '$_temp0';
  }

  @override
  String weekReportOpenedMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Tổng cộng nhiều nhất $minutes phút.',
    );
    return '$_temp0';
  }

  @override
  String weekReportBloomed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cây nở hoa $count ngày. Mình có đếm.',
      one: 'Cây nở hoa một ngày. Mình thấy lúc nó nở.',
    );
    return '$_temp0';
  }

  @override
  String weekReportDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Bạn làm xong $count việc.',
    );
    return '$_temp0';
  }

  @override
  String weekReportFocused(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes phút tập trung.',
    );
    return '$_temp0';
  }

  @override
  String get weekReportStepTurnBack =>
      'Tuần này, trong lúc chờ mở app, bạn thử quay ra một lần nhé.';

  @override
  String weekReportStepPlant(int count) {
    return 'Mỗi ngày $count việc nhỏ là cây nở hoa. Bắt đầu từ một việc nhé.';
  }

  @override
  String get weekReportStepKeep =>
      'Chọn một việc tuần rồi bạn làm được, hôm nay làm lại nhé.';

  @override
  String get weekReportOwn =>
      'Mình đan xong một cái khăn. Một đầu dài hơn đầu kia. Mình ưng lắm.';

  @override
  String get weekReportQuiet => 'Tuần rồi mình không ghi lại gì cả.';

  @override
  String get weekReportQuietOwn =>
      'Mình nặn một cái cốc. Quai hơi méo, nhưng vẫn đựng được nước.';

  @override
  String get weekReportQuietStep => 'Hôm nay một việc nhỏ là đủ rồi.';

  @override
  String get weekCardOpen => 'Tạo ảnh để chia sẻ';

  @override
  String get weekCardShare => 'Chia sẻ';

  @override
  String weekCardTitle(String name) {
    return 'Một tuần cùng $name';
  }

  @override
  String get weekCardRegained => 'bớt ở trong app bị chặn';

  @override
  String weekCardWalked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'lần bỏ qua việc lướt',
    );
    return '$_temp0';
  }

  @override
  String weekCardBloomed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ngày cây nở hoa',
    );
    return '$_temp0';
  }

  @override
  String weekCardDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'việc đã xong',
    );
    return '$_temp0';
  }

  @override
  String weekCardFocus(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'phút tập trung',
    );
    return '$_temp0';
  }

  @override
  String obMatchTitle(String name) {
    return '$name có vẻ hợp với bạn';
  }

  @override
  String obMatchSleep(String name) {
    return '$name ngủ rất giỏi và muốn rủ bạn đi ngủ sớm.';
  }

  @override
  String obMatchMove(String name) {
    return '$name lúc nào cũng thích đi dạo, hợp với người muốn vận động nhiều hơn.';
  }

  @override
  String obMatchLearn(String name) {
    return '$name tò mò đủ thứ, hợp với người thích đọc và học.';
  }

  @override
  String obMatchFocus(String name) {
    return '$name biết ngồi yên bên cạnh khi bạn làm việc.';
  }

  @override
  String obMatchPeople(String name) {
    return '$name thích ở gần những người mình thương, giống như bạn.';
  }

  @override
  String obMatchRest(String name) {
    return '$name thong thả, chẳng bao giờ vội, hợp với lúc bạn muốn nghỉ ngơi.';
  }

  @override
  String obMatchAnyone(String name) {
    return '$name dễ tính, hợp với mọi người.';
  }

  @override
  String get obEggOthers => 'Hoặc chọn quả khác';

  @override
  String get obWorldLine =>
      'Một sinh vật nhỏ sống trong khung cảnh của app này. Bạn ấy biết rõ ngày của bạn, nhưng không biết hết chuyện bên ngoài.';

  @override
  String get obNameWhat => 'Bạn muốn gọi mình là gì?';

  @override
  String get obTimeAsk => 'Mỗi ngày bạn dùng điện thoại khoảng mấy giờ?';

  @override
  String get obTimeBody => 'Đoán khoảng chừng là được.';

  @override
  String obTimeHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours giờ',
    );
    return '$_temp0';
  }

  @override
  String obTimeYear(int days) {
    return 'Cộng lại khoảng $days ngày mỗi năm, ước tính từ con số bạn chọn.';
  }

  @override
  String get accBeanie => 'Mũ len';

  @override
  String get accFlowerCrown => 'Vòng hoa';

  @override
  String get accHeadphones => 'Tai nghe';

  @override
  String get accBandana => 'Khăn tam giác';

  @override
  String get homeTreehouse => 'Nhà trên cây';

  @override
  String get homeIgloo => 'Nhà tuyết';

  @override
  String get talesByKind =>
      'Mình ngồi yên cạnh một tảng đá cả tiếng. Một chú chim sẻ đậu nhầm lên mình.|Mình gặp một bức tường ấm nên phải nằm lên. Mất gần hết chuyến đi. Rất đáng.|Mình chạy hết cánh đồng, tai bay phấp phới. Rồi mình chạy ngược lại, vì thích quá.|Mình bắt tay với một tổ ong. Các bạn ấy khá lịch sự. Giờ mình đứng xa một chút.|Mình nhảy từ bậc thềm xuống và vỗ cánh. Bay ngắn thôi, nhưng vẫn là bay.|Mình tha một cành cây về suốt quãng đường. Tới cổng thì nó không lọt. Mình và cành cây vẫn đang bàn bạc.|Mình lần theo một dãy dấu chân, rất khẽ, rất lâu. Hoá ra là chân mình.|Mình trượt bụng xuống đồi. Tới chân đồi, mình đi bộ lên lại, rất nghiêm túc.|Mình chào một bạn cá, và bạn ấy trả lời. Hình như là chuyện thời tiết.|Mình trôi qua một buổi dã ngoại và che cho họ chút bóng mát. Có người cảm ơn cái cây.|Mình thử doạ một quả bí ngô. Nó không nhúc nhích. Một quả bí rất can đảm.|Mình treo mình trên chiếc lá để nhìn thế giới lộn ngược. Vẫn vậy thôi, chỉ có đàn vịt trông ngạc nhiên.';

  @override
  String get talesByStage =>
      'Hôm nay mình tự đi qua khỏi cối xay. Sau đó vẫn còn đường. Mình thắc mắc chuyện này lâu rồi.|Giờ mình với tới cành thấp nhất rồi. Trên đó chẳng có gì. Mình kiểm tra hai lần.|Có chiếc thuyền cũ nằm trong đám sậy, mình trèo lên làm thuyền trưởng. Một bạn vịt lên theo, rồi thêm bốn bạn nữa. Cả nhóm thống nhất hướng đi, nhưng chẳng ai chèo. Lúc nắng xế, mình bảo tới nơi rồi, thế là ai cũng hài lòng bước xuống.|Mình gặp một bác chuột chũi đang đào đường ra biển. Mình bảo xa lắm đấy. Bác nói mỗi ngày bác chỉ đào tới bữa trưa. Mình đào giúp một lúc thì gặp củ cải. Bác vui lắm, vì bác đâu có tính tới củ cải.|Mình trở lại cái ao của những chuyến đi đầu. Mình nhớ nó mênh mông lắm. Thật ra ao khá nhỏ, và chú ếch giờ đã làm ông. Lúc đầu ông không nhận ra mình. Rồi ông nhích sang một bên như hồi trước, và mình ngồi xuống.|Một bạn nhím bé xíu hỏi mình đường ra bìa rừng. Mình biết đường nên hai đứa cùng đi, theo tốc độ của bạn ấy. Mất cả buổi chiều. Bạn ấy giảng cho mình nhiều điều. Khoảng một nửa là đúng.';

  @override
  String get situationTales =>
      'Mình tự đan một chiếc khăn. Một đầu rộng gấp đôi đầu kia. Mình thấy nó tuyệt đẹp.|Mình vẫy chào một người ngoài đồng, vẫy lâu lắm. Hoá ra là bù nhìn. Chuyện này chỉ hai đứa mình biết thôi nhé.|Mình nghĩ ra một câu đùa. Vì sao ốc sên xách vali? Vì bạn ấy chuyển nhà. Chưa bạn ốc nào cười.|Mình nặn một cái cốc đất sét. Nó méo và rỉ nước bên trái, nên mình uống bên phải. Dùng rất tốt.|Mình tập chào cô cú cả ngày. Lúc gặp, mình lại nói “chúc ngon miệng”. Cô ấy có đang ăn đâu.|Suốt một tuần, sáng nào mình cũng chào một bụi cây, còn tưới nước nữa. Hoá ra là bạn nhím. Bạn ấy kiên nhẫn thật.';

  @override
  String get situationRecalls =>
      'Mình có quàng chiếc khăn tự đan. Đầu rộng là để chắn gió.|Mình lại đi ngang chỗ bù nhìn. Lần này mình chỉ gật đầu.|Mình kể câu đùa xách vali cho một bạn ốc khác. Bạn ấy vẫn đang suy nghĩ.|Mình mang theo cái cốc méo. Giờ nó rỉ cả bên phải. Mình uống nhanh lên là được.|Mình gặp cô cú và chào buổi tối rất chuẩn. Rồi mình đâm vào cánh cửa.|Hôm nay bạn nhím chào mình trước. Mình lại đang cầm bình tưới. Quen tay.';

  @override
  String get situationOpen => 'Ở nhà vừa có chuyện nho nhỏ';

  @override
  String get situationClose => 'Cảm ơn đã kể mình nghe';

  @override
  String get journeyAbilities =>
      'Kể bạn nghe về các chuyến đi|Thỉnh thoảng tìm được đồ ở xa dù chưa ăn|Kể những câu chuyện dài hơn|Có thể mang về hai món';

  @override
  String journeyNextAbility(String stage, String ability) {
    return 'Sắp tới ($stage): $ability';
  }

  @override
  String get tasteNames =>
      'quả mọng|bánh mì nóng|mì nước|mật ong|dưa muối|cà rốt|ao vắng|đồi cao|thư viện cũ|chợ đông|rừng sâu|bờ biển|mưa nhỏ|tuyết mới|sương sớm|gió lớn|nắng ấm|sấm';

  @override
  String get tasteTitle => 'Sở thích';

  @override
  String tasteLikes(String things) {
    return 'Thích: $things';
  }

  @override
  String tasteDislikes(String things) {
    return 'Không mê lắm: $things';
  }

  @override
  String tasteMore(String name) {
    return 'Qua từng chuyến đi, bạn sẽ hiểu $name hơn.';
  }

  @override
  String get petSectionRoom => 'Căn phòng';

  @override
  String get restTitle => 'Nghỉ vài ngày';

  @override
  String restBody(String name) {
    return 'Chuỗi ngày được giữ nguyên, còn $name nghỉ ở nhà.';
  }

  @override
  String restLine(String name) {
    return '$name đang nghỉ ở nhà. Bạn cứ thong thả nhé.';
  }

  @override
  String get restEnd => 'Mình quay lại rồi';

  @override
  String get seasonTitle => 'Trang trí theo mùa';

  @override
  String get seasonBody =>
      'Khung cảnh có thêm chút điểm nhấn, mỗi tháng một khác.';

  @override
  String get seasonLocked => 'Có trong gói Pro.';

  @override
  String voiceSpeaking(String name) {
    return '$name đang nói. Chạm để ngắt lời';
  }

  @override
  String get voiceInterrupt => 'Ngắt lời và nói';

  @override
  String get alarmStopped => 'Đã tắt báo thức.';

  @override
  String get blockBreak => 'Tạm dừng chặn';

  @override
  String get blockBreakPick => 'Đến giờ…';

  @override
  String blockBreakOn(String time) {
    return 'Đang tạm dừng chặn đến $time';
  }

  @override
  String get blockBreakEnd => 'Chặn lại ngay';

  @override
  String blockBreakLog(String time) {
    return 'Tạm dừng chặn $time';
  }

  @override
  String get blockBreakEndLog => 'Đã chặn lại';

  @override
  String get creditsTitle => 'Credit hôm nay';

  @override
  String creditsLeft(int count) {
    return 'Credit còn lại hôm nay: $count';
  }

  @override
  String get creditsUse => 'Mỗi tin nhắn chat dùng 1 đến 5 credit.';

  @override
  String creditsRefill(String time) {
    return 'Đầy lại lúc $time.';
  }

  @override
  String creditsPro(int count) {
    return 'Gói Pro có $count mỗi ngày.';
  }

  @override
  String get quickAddedSpending => 'Đã thêm vào chi tiêu';

  @override
  String get quickAddedTodo => 'Đã thêm vào việc cần làm';

  @override
  String get quickFailed => 'Chưa thêm được';

  @override
  String quickFailedBody(String text) {
    return 'Không đọc được “$text”. Mở app để kiểm tra lại.';
  }

  @override
  String get quickNotYet => 'Chưa thêm xong';

  @override
  String get quickNotYetBody => 'Dòng bạn ghi vẫn còn. Mở app để thêm vào.';

  @override
  String get quickResultChannel => 'Kết quả ghi nhanh';

  @override
  String get emergencyOutTitle => 'Hết lượt khẩn cấp hôm nay';

  @override
  String get emergencyOutBody =>
      'Qua nửa đêm sẽ có lại. Nếu hôm nay thật sự cần dùng, bạn có thể tạm dừng chặn một lúc.';

  @override
  String get emergencyHowTo => 'Cách tạm dừng chặn';

  @override
  String get emergencyLast => 'Đây là lượt cuối của hôm nay.';

  @override
  String breakGuideChoose(String card) {
    return 'Ở thẻ “$card”, chọn khoảng thời gian.';
  }

  @override
  String get breakGuideEnds => 'Hết giờ, chặn tự bật lại.';

  @override
  String get breakGuideOpen => 'Mở trang đó';

  @override
  String levelBreakWait(String time) {
    return 'Chờ trước khi tạm dừng chặn: $time';
  }

  @override
  String get levelForGentle => 'Nhắc nhẹ, hợp để bắt đầu';

  @override
  String get levelForBalanced => 'Đủ để dừng lại, hợp với ngày thường';

  @override
  String get levelForStrict => 'Khi bạn hay mở app theo thói quen';

  @override
  String get levelForLocked => 'Cho mùa thi, deadline hay lúc muốn nghỉ hẳn';

  @override
  String get breakAskTitle => 'Tạm dừng chặn?';

  @override
  String get breakAskBody =>
      'Thở một nhịp đã nhé. Hết giờ chờ thì bấm được nút; đừng đóng màn hình này.';

  @override
  String get breakAskConfirm => 'Tạm dừng';

  @override
  String get petTabGarden => 'Khu vườn';

  @override
  String get petTabCloset => 'Tủ đồ';

  @override
  String petAbout(String name) {
    return 'Xem thêm về $name';
  }

  @override
  String get storyNew => 'Khu vườn có thêm';

  @override
  String storyBlooms(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bông hoa đã nở',
    );
    return '$_temp0';
  }

  @override
  String storyNext(int count, String what) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Còn $count bông hoa nữa',
    );
    return '$_temp0: $what';
  }

  @override
  String get storyBareTitle => 'Mảnh đất trống';

  @override
  String storyBareText(String name) {
    return '$name vừa dọn tới đây. Mỗi ngày nở hoa sẽ trồng thêm một bông, và bông đó ở lại mãi.';
  }

  @override
  String get storyFirstTitle => 'Bông hoa đầu tiên';

  @override
  String storyFirstText(String name) {
    return 'Nó đứng có một mình, sáng nào $name cũng ra ngắm.';
  }

  @override
  String get storyButterflyTitle => 'Bướm tìm về';

  @override
  String storyButterflyText(String name) {
    return 'Từ xa bướm đã thấy hoa. $name đang tập đếm chúng.';
  }

  @override
  String get storyFenceTitle => 'Hàng rào nhỏ';

  @override
  String storyFenceText(String name) {
    return '$name tự tay dựng, để không ai giẫm lên hoa.';
  }

  @override
  String get storyLanternTitle => 'Đèn lồng bên lối đi';

  @override
  String storyLanternText(String name) {
    return 'Ban đêm khu vườn đã có đèn. $name đi chơi về không sợ lạc.';
  }

  @override
  String get storyTreeTitle => 'Cây hoa đào';

  @override
  String storyTreeText(String name) {
    return 'Hạt $name gieo ngày đầu tiên giờ là cây cao nhất ở đây. Cả khu vườn này là do bạn làm nên.';
  }

  @override
  String get billWeekly => 'Hằng tuần';

  @override
  String get billMonthly => 'Hằng tháng';

  @override
  String get billYearly => 'Hằng năm';

  @override
  String get billRepeat => 'Lặp lại';

  @override
  String billPay(String name) {
    return 'Thanh toán $name';
  }

  @override
  String get billDeleteOne => 'Chỉ khoản này';

  @override
  String get billStop => 'Dừng lặp lại';

  @override
  String get billStopHint => 'Xóa luôn các kỳ sau và việc cần làm của chúng';

  @override
  String billStopped(String name) {
    return '$name đã dừng lặp lại';
  }

  @override
  String get muteTitle => 'Chặn thông báo của các app này';

  @override
  String get muteBody =>
      'Socius chỉ xem thông báo đến từ app nào, không đọc nội dung.';

  @override
  String get widgetGuardSpent => 'Đã dùng';

  @override
  String get noticesReadAll => 'Đánh dấu đã xem hết';

  @override
  String headsUpOne(String title, String time) {
    return '“$title” lúc $time nha, sắp tới rồi đó. Cần gì cứ gọi mình.';
  }

  @override
  String headsUpTwo(String title, String time) {
    return 'Nhắc nhẹ nè: “$title” lúc $time. Vẫn còn kịp, cứ thong thả.';
  }

  @override
  String headsUpThree(String title, String time) {
    return '“$title” lúc $time. Mình chuẩn bị dần nha?';
  }

  @override
  String get settingsHeadsUp => 'Nhắn trước khi tới giờ';

  @override
  String get settingsHeadsUpHint =>
      'Bạn nhỏ nhắn trước việc cần làm 15 phút, trước sự kiện 1 tiếng.';

  @override
  String aiOnNote(String name) {
    return '$name trả lời bằng Claude, AI của Anthropic. Bấm tiếp tục là bạn đồng ý gửi tin nhắn và ảnh hoá đơn tới đó, kèm việc cần làm, chi tiêu, lịch và điều đã nhớ cần để trả lời. Tắt được trong Cài đặt.';
  }

  @override
  String aiConsentTitle(String name) {
    return 'Cho $name đọc tin nhắn của bạn nhé?';
  }

  @override
  String aiConsentBody(String name) {
    return 'Để trả lời, $name dùng Claude, AI của Anthropic. Tin nhắn và ảnh hoá đơn được gửi tới đó, kèm những gì cần để trả lời: việc cần làm, chi tiêu, lịch và những điều bạn nhờ $name nhớ. Bạn có thể tắt trong Cài đặt.';
  }

  @override
  String get aiConsentAllow => 'Đồng ý';

  @override
  String get settingsAiUse => 'Trả lời bằng AI';

  @override
  String get settingsAiUseHint =>
      'Câu nào máy không tự đọc được sẽ gửi cho Claude của Anthropic, kèm những gì cần để trả lời. Dòng có @ thì không bao giờ gửi. Tắt đi app vẫn dùng đủ.';

  @override
  String get billOnce => 'Một lần';

  @override
  String billStarts(String date) {
    return 'Bắt đầu $date';
  }

  @override
  String billNext(String date) {
    return 'Lần trả tới: $date';
  }

  @override
  String get howBlooms =>
      'Một ngày có đủ bốn lựa chọn tốt thì cây của ngày đó nở hoa. Mỗi ngày nở nhiều nhất một bông.';

  @override
  String get treatsHowTitle => 'Cách có thêm bánh';

  @override
  String get goodItem => 'Làm xong một việc trong danh sách';

  @override
  String get goodWalk => 'Quay ra khỏi một ứng dụng bị chặn';

  @override
  String get goodFocus => 'Hoàn thành một phiên tập trung';

  @override
  String get growToday => 'Cây hôm nay';

  @override
  String growLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Thêm $count lựa chọn tốt nữa là nở hoa.',
    );
    return '$_temp0';
  }

  @override
  String get growDone =>
      'Cây đã nở hoa. Ngày mai có hạt mới, và thêm một bông mới.';

  @override
  String get growHow =>
      'Mỗi việc dưới đây là một nấc. Mỗi ngày nở nhiều nhất một bông, nên muốn nhiều hoa thì làm đều mỗi ngày.';

  @override
  String get flowerUnknownTitle => 'Bông hoa bạn chưa gặp';

  @override
  String get flowerUnknownBody =>
      'Hạt của mỗi ngày giấu một loại hoa. Cho cây ngày đó nở là biết loại nào. Có loại hiếm hơn loại khác.';

  @override
  String get obPermTitle => 'Bạn đồng hành cần bạn cho phép';

  @override
  String get obPermBody =>
      'Bạn có thể đổi lại bất cứ lúc nào trong cài đặt điện thoại.';

  @override
  String get permNotifyTitle => 'Lời nhắc và báo thức';

  @override
  String get permNotifyBody =>
      'Không có quyền thông báo thì điện thoại không nhắc được việc nào trong danh sách. Chỉ báo những gì bạn tự đặt.';

  @override
  String get permNotifyOff =>
      'Thông báo đang tắt. Bạn có thể bật lại trong cài đặt điện thoại.';

  @override
  String get permAllow => 'Cho phép';

  @override
  String get permGranted => 'Đã cho phép';

  @override
  String get cutbackTitle => 'Bớt lướt dần mỗi tuần';

  @override
  String get cutbackIntro =>
      'Chọn mức bạn muốn đạt tới. Mỗi tuần mục tiêu giảm một nấc, và tới nơi rồi bạn đồng hành vẫn tiếp tục theo dõi cùng bạn. Đây là kế hoạch đổi thói quen, không phải điều trị y tế.';

  @override
  String get cutbackStart => 'Bắt đầu hôm nay';

  @override
  String get cutbackNeedApps =>
      'Trước tiên hãy chọn những ứng dụng bạn muốn giảm dùng.';

  @override
  String get cutbackRule =>
      'Mấy ngày liền khó quá? Mục tiêu sẽ chờ, hoặc lùi lại một nấc. Bạn không bao giờ phải làm lại từ đầu.';

  @override
  String get cutbackStop => 'Dừng lộ trình';

  @override
  String get cutbackStopBody =>
      'Tiến độ của lộ trình này sẽ bị xoá. Các ứng dụng vẫn được chặn như cũ.';

  @override
  String get missionToday => 'Nhiệm vụ hôm nay';

  @override
  String missionWithin(String goal) {
    return 'Lướt tối đa $goal trên các app đã chọn';
  }

  @override
  String missionLeft(String left) {
    return 'Hôm nay còn $left';
  }

  @override
  String get missionOver =>
      'Đã quá mục tiêu hôm nay. Không sao, mai có nhiệm vụ mới.';

  @override
  String get missionDone => 'Hôm nay xong rồi';

  @override
  String missionDaysDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Đã xong $count nhiệm vụ',
    );
    return '$_temp0';
  }

  @override
  String get missionHow =>
      'Mỗi ngày chỉ một nhiệm vụ, khó dần theo từng tuần. Không cần làm liên tiếp.';

  @override
  String get giftNext => 'Quà tiếp theo';

  @override
  String giftAfter(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nhận được sau $count nhiệm vụ',
    );
    return '$_temp0';
  }

  @override
  String get rewardMissionDone => 'Xong nhiệm vụ';

  @override
  String cutbackUsual(String time) {
    return '7 ngày qua bạn dùng các app này trung bình $time mỗi ngày.';
  }

  @override
  String get cutbackGuess => 'Ngày thường bạn dùng các app này khoảng bao lâu?';

  @override
  String get cutbackGuessNote =>
      'Ước chừng là được. Nếu đoán thấp quá, sau ba ngày số này sẽ được chỉnh lại.';

  @override
  String get cutbackTarget => 'Mức bạn muốn đạt tới';

  @override
  String cutbackPerDay(String time) {
    return '$time mỗi ngày';
  }

  @override
  String cutbackWeeks(int count, String goal) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mục tiêu hôm nay: $goal. Khoảng $count tuần là tới nơi.',
    );
    return '$_temp0';
  }

  @override
  String cutbackFromTo(String from, String to) {
    return 'Từ $from xuống $to mỗi ngày';
  }

  @override
  String cutbackWeek(int week) {
    return 'Tuần $week';
  }

  @override
  String get cutbackThen =>
      'Sau đó là giữ nguyên mức này. Lỡ dùng nhiều trở lại, mục tiêu lùi một nấc rồi cùng bạn giảm xuống lần nữa.';

  @override
  String get cutbackDown => 'Tuần trước làm tốt, nên mục tiêu giảm một nấc.';

  @override
  String get cutbackStay =>
      'Tuần trước lúc được lúc không, nên mục tiêu giữ nguyên.';

  @override
  String get cutbackUp =>
      'Tuần trước khó quá, nên mục tiêu lùi một nấc. Không mất gì cả.';

  @override
  String get cutbackThere => 'Bạn tới nơi rồi. Giờ là lúc giữ lấy mức này.';

  @override
  String cutbackKept(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Đã giữ được $count tuần. Bạn đồng hành vẫn theo dõi cùng bạn.',
    );
    return '$_temp0';
  }

  @override
  String get cutbackChange => 'Đổi mức muốn đạt';

  @override
  String get cutbackRough =>
      'iPhone chỉ cho biết gần đúng thời gian dùng app, nên số phút ở đây là ước chừng.';

  @override
  String get commandSpendExample => '45k cà phê';

  @override
  String get commandTodoExample => 'gọi mẹ mai 9h';

  @override
  String get commandHabitExample => 'đọc sách mỗi ngày 21h';

  @override
  String get commandEventExample => 'sinh nhật mẹ 12/5';

  @override
  String get commandNoteExample => 'ý tưởng quà: khăn màu xanh';

  @override
  String get chatHelpIntro =>
      'Bắt đầu bằng một ký hiệu, mình ghi lại ngay, không cần AI:';

  @override
  String chatHelpOwn(String words) {
    return 'Viết $words cũng được.';
  }

  @override
  String chatNeedAmount(String example) {
    return 'Hết bao nhiêu tiền vậy? Viết như này nhé: $example';
  }

  @override
  String chatNeedDay(String example) {
    return 'Vào ngày nào vậy? Viết như này nhé: $example';
  }

  @override
  String chatNeedWords(String example) {
    return 'Viết nội dung ngay sau ký hiệu nhé: $example';
  }

  @override
  String chatUnread(String text) {
    return 'Mình chưa đọc được “$text”.';
  }

  @override
  String get quickAddedNote => 'Đã thêm vào ghi chú';

  @override
  String get quickEveryDay => 'mỗi ngày';

  @override
  String get chatHintSigns => 'Cà phê 45k, hoặc gõ @';

  @override
  String get chatSigns => 'Những gì mình ghi được';
}
