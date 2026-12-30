// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppLocalizationsVi extends AppLocalizations {
  AppLocalizationsVi([String locale = 'vi']) : super(locale);

  @override
  String get appTitle => 'Companion';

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
  String get summaryDoneLabel => 'Việc đã xong hôm nay';

  @override
  String get summaryResistedLabel => 'Số lần bạn bỏ qua việc lướt';

  @override
  String get summaryContinuedLabel => 'Số lần bạn vẫn lướt';

  @override
  String get summaryClosing => 'Hôm nay bạn đã có mặt. Thế là đáng kể rồi.';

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
      'Để nhận biết khi bạn mở các ứng dụng đó, Companion cần quyền Trợ năng. Ứng dụng chỉ biết ứng dụng nào đang mở, không bao giờ đọc nội dung trên màn hình, và không có gì rời khỏi điện thoại của bạn.';

  @override
  String get permissionSteps =>
      'Trong phần cài đặt vừa mở, tìm Companion trong mục ứng dụng đã cài và bật lên.';

  @override
  String get permissionOpenSettings => 'Mở cài đặt';

  @override
  String get permissionGranted => 'Đã cấp quyền';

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
  String get gardenRule =>
      'Mỗi việc làm xong, và mỗi lần bỏ qua việc lướt, giúp cây hôm nay lớn thêm một nấc. Đủ bốn nấc thì cây nở hoa.';

  @override
  String get interceptPlantHint =>
      'Bỏ qua lần này, cây hôm nay sẽ lớn thêm một nấc.';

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
  String get seedMystery => 'Hạt giống bí ẩn';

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
  String get seedNew => 'Hoa mới trong bộ sưu tập';

  @override
  String get summaryStreakLabel => 'Số ngày liên tiếp cây lớn';

  @override
  String get collectionTitle => 'Bộ sưu tập';

  @override
  String collectionCount(int found, int total) {
    return '$found/$total';
  }

  @override
  String get collectionHint =>
      'Mỗi ngày giấu một hạt giống. Cho cây nở hoa để biết đó là hoa gì.';

  @override
  String get greetingMorning => 'Chào buổi sáng';

  @override
  String get greetingDay => 'Chào buổi chiều';

  @override
  String get greetingEvening => 'Chào buổi tối';

  @override
  String get sectionHabits => 'Thói quen hằng ngày';

  @override
  String get sectionTodos => 'Việc cần làm';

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
  String get listHint => 'Chạm để đánh dấu xong. Giữ và kéo để đổi chỗ.';
}
