# Plan và tiến độ sửa Companion (Socius)
Cách đọc: `[ ]` chưa làm, `[x]` đã làm và đã kiểm tra (analyze + test), `[~]` làm một phần — ghi rõ phần còn lại ngay trong dòng. Em cập nhật file này sau mỗi giai đoạn. 

Nguồn: 6 lượt review song song đọc hết `lib/`, code native Android/iOS và `server/app` (khoảng 115 phát hiện).
Các mục đánh dấu ✔ em đã tự mở code xác nhận; mục còn lại lấy từ báo cáo, sẽ xác nhận lại ngay trước khi sửa.
Mỗi giai đoạn kết thúc bằng `flutter analyze`, test Flutter và test server; lỗi logic nào sửa thì thêm test tái hiện trước.

## Giai đoạn 1 — Lỗi người dùng thấy ngay, sửa nhanh
- [x] ✔ Chữ lỗi mã hoá ở lịch ("nÄƒm", "Â·"): `calendar_screen.dart:451, 452, 572, 729`; đưa "năm" vào file ngôn ngữ.
- [x] ✔ Mở app làm tắt báo thức đang reo: `syncReminders` bỏ qua mục đang reo (`sqlite_task_repository.dart:158`, `MainActivity.kt:182`).
- [x] ✔ Việc cần làm đặt ngày sau với "Báo thức" bật chỉ ra thông báo thường: đặt báo thức thật cho ngày đó (`sqlite_task_repository.dart:276`).
- [x] Báo thức của việc cần làm: kiểm tra "dậy chưa" bị huỷ ngay sau khi đặt (`alarm_view_model.dart:100`).
- [x] Đổi thói quen có lịch sử thành việc cần làm thì mục biến mất (`sqlite_task_repository.dart:71`).
- [x] ✔ Hết lượt AI (429) và lỗi mã truy cập (401) đang báo là lỗi mạng: thêm câu riêng ở 13 ngôn ngữ kèm lối sang gói Pro (`chat_repository.dart:471`, `expense_sheet.dart:245`).
- [x] ✔ Câu trả lời rỗng của AI bị coi là mất mạng nên tự ghi một khoản chi sai: chỉ chạy bộ đọc offline khi thật sự mất mạng (`chat_repository.dart:451`).

## Giai đoạn 2 — Tiền, dữ liệu và riêng tư
- [x] ✔ Ví giấy tờ trên iOS mở không cần Face ID: viết kênh `companion/auth` cho iOS, thêm `NSFaceIDUsageDescription`, thiếu plugin thì trả về từ chối (`device_auth_service.dart:19`).
- [x] Ví tự khoá lại khi rời app và ẩn khỏi màn hình đa nhiệm (`notes_screen.dart:429`).
- [x] ✔ Ảnh giấy tờ và hoá đơn đang nằm trong sao lưu đám mây: loại thư mục `wallet`, `expenses` khỏi backup trên Android và iOS.
- [x] Số tiền "1,234.56" bị đọc thành 1,23 (`expense.dart:204`); hiển thị tiền có phần lẻ đủ 2 chữ số (`expense.dart:122`).
- [x] Sửa khoản chi rồi lưu làm đổi số tiền ("cáp 2 m 50k" thành 2.000.000): tách ô số tiền và ô ghi chú khi sửa (`expense_sheet.dart:111`).
- [x] Sửa sự kiện làm lệch ngày: 29/2 thành 28/2 vĩnh viễn, sự kiện âm lịch đã qua nhảy sang năm sau, ngày 31 tháng 4 hiện "1/5" (`event_sheet.dart:90, 117`, `event_text.dart:13`).
- [x] Thêm nhanh khoản chi khi đang xem tháng khác bị lưu vào hôm nay (`spending_tab.dart:63`).
- [x] Bộ đọc nhanh hiểu sai: "am" thành nửa đêm, "ran 5k" / "mua 2 hộp sữa" thành khoản chi, "Guten Morgen" / "hasta mañana" thành việc cần làm, khoản chi có ngày cũ thành việc năm sau (`quick_entry.dart:55, 81, 426, 700`).

## Giai đoạn 3 — Dùng thử, paywall và điều kiện phát hành
- [x] ✔ Hết dùng thử thì kẹt: chặn app vẫn chạy nhưng không vào được để gỡ. Hướng sửa: khoá mềm, xem mục quyết định ở cuối file (`router.dart:65`).
- [x] ✔ Giá VND viết cứng hiện cho mọi nước và hiện cả khi store không trả lời: bỏ giá giả, tải giá lúc khởi động, thêm trạng thái đang tải / thử lại, khoá nút mua khi chưa có giá (`plan_view_model.dart:29`).
- [x] Paywall thiếu link Điều khoản, Chính sách riêng tư và mục quản lý gói (thêm `url_launcher`).
- [x] Thanh toán đang chờ bị báo "chưa bị trừ tiền"; lỗi cấu hình RevenueCat một lần là hỏng tới khi tắt app (`subscription_service.dart:99, 155`).
- [x] Dùng thử kéo dài được bằng cài lại hoặc lùi giờ máy: chuyển sang dùng thử của store qua RevenueCat (`access_repository.dart:19`).
- [x] ✔ ID app còn `com.example.companion` ở Android, iOS, 3 extension và app group; bản release ký bằng khoá debug. ID mới xem mục quyết định ở cuối file.
- [x] Ô "Địa chỉ server" lộ ra trong bản release: chỉ hiện ở bản debug (`settings_view_model.dart:131`).
- [x] Android dưới 8 bị crash ở dịch vụ chặn: nâng `minSdk` lên 26 (`BlockerWatchService.kt:188`).
- [x] Chuẩn bị khai báo quyền cho Play (báo thức chính xác, toàn màn hình, usage access, overlay, foreground service) và xin Family Controls của Apple cho 4 bundle ID.

## Giai đoạn 4 — Chặn app và tập trung
- [~] iOS: "Vẫn mở" chỉ chờ cố định 15 giây, bỏ qua mức nghiêm ngặt, giới hạn lượt mở và hệ số phạt: Dart gửi thời gian chờ và số lượt còn lại cho shield (`ShieldActionExtension.swift:74`). → **chưa làm**: phần chính nằm trong Swift (shield extension), cần máy Mac. → **Cập nhật 01/01:** xong code: Dart gửi cho shield bậc thang thời gian chờ (theo mức nghiêm ngặt, hệ số phạt), giới hạn lượt mở, số lượt đã mở và giờ kết thúc phiên tập trung (`ShieldRules`, có test); shield chờ lâu dần theo từng lượt, hết lượt hoặc đang tập trung thì không mở và nói rõ lý do (2 chuỗi mới, 13 ngôn ngữ). **Swift viết trên Windows, chưa build trên Mac** (đã soát lỗi biên dịch độc lập một lượt và sửa 3 lỗi biên dịch + 5 lỗi chạy tìm ra).
- [~] iOS: phiên tập trung không biết người dùng đã rời app (thiếu `setFocusUntil`, `isScreenOn` trong `SurfacesPlugin.swift`). → **chưa làm**: Swift, cần máy Mac. → **Cập nhật 01/01:** `setFocusUntil` xong trên iOS: khoá shield đến hết phiên (pass cấp trước đó cũng mất hiệu lực) và hiện Live Activity phiên tập trung. `isScreenOn` trả về false có chủ đích: iOS không cho biết người dùng rời app hay khoá máy, nên không kết thúc phiên nhầm; việc giữ app bị chặn do shield lo. **Swift viết trên Windows, chưa build trên Mac** (đã soát lỗi biên dịch độc lập một lượt và sửa 3 lỗi biên dịch + 5 lỗi chạy tìm ra).
- [x] Phiên tập trung chỉ nằm trong RAM: lưu lại, khôi phục khi mở app, và thông báo khi hết giờ (`focus_view_model.dart:33`). → xong lưu và khôi phục: đóng app mở lại vẫn chạy tiếp, hết giờ thì được tính một lần. Chưa làm: thông báo khi hết giờ. → **Cập nhật 01/01:** xong thông báo khi hết giờ (đặt lúc bắt đầu, huỷ khi dừng sớm; có test).
- [x] Mất quyền thì việc chặn dừng im lặng: kiểm tra mỗi lần mở app và hiện cảnh báo ở trang chủ. → trang chủ hiện thẻ cảnh báo đỏ, kiểm tra lại mỗi lần quay về app, chạm vào là tới màn hình cấp quyền (`guard_warning.dart`).
- [x] Android cho chặn cả Điện thoại, Tin nhắn, Cài đặt: loại khỏi danh sách chọn (`MainActivity.kt:356`). → loại app gọi điện mặc định, tin nhắn mặc định và Cài đặt khỏi danh sách.
- [x] iOS: bấm "Bỏ qua" 20 lần được 20 phần thưởng; né phạt bằng cách tắt/bật app trong 2 phút (`blocker_repository.dart:133`, `penalty_repository.dart:16`). → các lần bỏ qua lấy về từ màn hình chặn của iOS giờ cũng chỉ tính một lần trong mỗi khoảng vài phút; khoảng "lỡ tay" khi gỡ app rút từ 2 phút xuống 30 giây.

## Giai đoạn 5 — Nhắc việc và chat
- [~] iOS: "Báo thức" chỉ là một thông báo thường. Hướng sửa xem giai đoạn 7. → theo giai đoạn 7 (AlarmKit), cần máy Mac. → **Cập nhật 01/01:** xem giai đoạn 7 (AlarmKit đã viết).
- [x] Từ chối quyền thông báo thì app không báo gì; nhắc việc có ngày nghỉ dừng hẳn sau 15 ngày không mở app (`reminder_service.dart:220, 289`). → lưu lời nhắc mà thông báo đang tắt thì app báo ngay bằng một dòng nhắc. Chưa làm: giới hạn 15 ngày không mở app. → **Xong 01/01 (đợt 2):** nhắc việc đặt trước 28 ngày; ngày trong tuần không có ngày nghỉ sắp tới thì lặp lại mãi, không dừng khi lâu không mở app. Trường hợp duy nhất còn dừng sau 28 ngày: mọi thứ trong tuần đều có ngày nghỉ sắp tới.
- [x] Chat: thêm nút Thử lại và Dừng, một hạn chờ tổng khoảng 60 giây, lưu tin nhắn trước khi gọi server; tin nhắn nói bằng giọng bị mất khi đang chờ trả lời (`voice_screen.dart:164`). → xong nút Dừng, nút Thử lại, hạn chờ 60 giây, lưu tin nhắn trước khi gọi server. Chưa làm: tin nhắn nói bằng giọng bị mất khi đang chờ (`voice_screen.dart`). → **Cập nhật 01/01:** xong nốt: câu nói bằng giọng khi câu trước đang chờ trả lời giờ được giữ lại và gửi ngay khi rảnh, không bị bỏ.
- [x] Ngữ cảnh gửi AI bị cắt cứng ở 6.000 ký tự làm mất ghi nhớ mới nhất; thêm thứ trong tuần vào dòng "Now" (`assistant_service.dart:157`, `chat_repository.dart:523`). → khi quá dài thì bỏ tóm tắt cũ trước, rồi ghi nhớ cũ nhất; ghi nhớ mới luôn được giữ. Dòng "Now" có thứ trong tuần.
- [x] Server: kiểm tra quota trước khi hỏi RevenueCat, thêm `--proxy-headers` vào Dockerfile, giới hạn độ dài các trường của `/v1/receipt` (`access.py:50`, `main.py:158`). → mỗi địa chỉ chỉ được tra tối đa 20 id / ngày ở RevenueCat; Dockerfile có `--proxy-headers` (đặt `FORWARDED_ALLOW_IPS` là địa chỉ proxy); các trường của `/v1/receipt` có giới hạn độ dài.

## Giai đoạn 6 — UI/UX
- [x] Thống nhất mọi thao tác xoá theo kiểu của lịch: xoá ngay kèm nút Hoàn tác (khoản chi, ghi nhớ, xoá hết thông báo, mục hôm nay). → **Cập nhật 01/01:** khoản chi và ghi chú giờ xoá ngay kèm Hoàn tác (ảnh hoá đơn của khoản chi không khôi phục được). Chưa làm: ghi nhớ của AI, xoá hết thông báo, mục hôm nay (vẫn hỏi trước khi xoá). → **Xong 01/01 (đợt 2):** ghi nhớ của AI, xoá hết thông báo, mục hôm nay cũng xoá ngay kèm Hoàn tác.
- [x] Sửa/xoá mục hôm nay chỉ làm được bằng vuốt: thêm nút hoặc menu nhìn thấy được và hành động cho trình đọc màn hình; cho vườn hoa và pet một lối vào có chữ. → nhấn giữ một mục là mở màn sửa (trong đó có nút xoá); trình đọc màn hình có hai hành động Sửa và Xoá. Chưa làm: lối vào có chữ cho vườn hoa và pet. → **Xong 01/01 (đợt 2):** trang chủ có lối vào có chữ cho nhà của nhân vật và khu vườn.
- [x] Bỏ chiều cao cố định ở ô lịch, bánh xe chọn giờ, lưới đáp án báo thức, dải chọn pet để không vỡ khi cỡ chữ lớn; khoá hướng dọc trên điện thoại. → đã khoá hướng dọc trên điện thoại (máy tính bảng vẫn xoay được). Chưa làm: bỏ các chiều cao cố định. → **Xong 01/01 (đợt 2):** ô lịch, bánh xe chọn giờ, dải chọn nhân vật, ô gói cao theo cỡ chữ. Chưa xem với cỡ chữ rất lớn: thẻ sự kiện trong lịch.
- [~] Vùng chạm tối thiểu 48dp, tăng tương phản chữ trên cảnh nền, nhãn cho biểu đồ chi tiêu và bộ chọn biểu tượng. → **Cập nhật 01/01 (đợt 2):** đã làm ở trang chủ, lịch, chi tiêu, tập trung, bộ chọn biểu tượng; biểu đồ có nhãn cho trình đọc màn hình. Còn nhỏ hơn 48dp: công tắc âm/dương lịch (40), nút ngăn sau của ví (42).
- [~] Onboarding 11 màn hình: gộp bước, thêm "Để sau" cho bước không bắt buộc, gắn nhãn cho quả trứng. → **Cập nhật 01/01 (đợt 2):** còn 10 bước, gộp chọn app với cấp quyền và ấp trứng với đặt tên; bước không bắt buộc có "Để sau"; quả trứng có nhãn. Giữ 10 bước vì thêm bước hỏi số giờ dùng điện thoại (giai đoạn 13).
- [x] Trang chủ: mỗi đích đến một lối vào; tách phần vẽ cảnh nền động khỏi chữ để giảm vẽ lại. → **Xong 01/01 (đợt 2):** cảnh nền vẽ tách lớp khỏi chữ.
- [x] Cài đặt: thêm xuất dữ liệu, xoá dữ liệu, liên hệ hỗ trợ, phiên bản; thêm màn hình xem và tìm ghi chú. → **Cập nhật 01/01:** xong mục "Dữ liệu của bạn": xuất tệp JSON (chia sẻ qua `share_plus`), xoá toàn bộ dữ liệu (hỏi lại, xoá DB + ảnh + cài đặt, rồi yêu cầu mở lại app), phiên bản, liên hệ hỗ trợ (chỉ hiện khi build với `--dart-define=SUPPORT_EMAIL=…`), và màn hình xem + tìm ghi chú (`notes_list_screen.dart`). Có test. Chưa làm: xoá dữ liệu chưa gỡ danh sách app đã chọn chặn ở phần native.

## Giai đoạn 7 — Làm lại báo thức cho mọi người dùng
Hiện trạng: chỉ có một cách tắt là giải đúng 3 câu toán/dãy số liên tiếp (`puzzle.dart`), sai là tính lại; không chọn được độ khó.
Tham khảo Wayk ([App Store](https://apps.apple.com/us/app/6758021281)): người dùng tự chọn "nhiệm vụ" để tắt (chống đẩy, chụp ảnh bầu trời, đọc to một câu, dọn giường, toán), có chuỗi ngày dậy đúng giờ và lịch sử; em mới đọc trang giới thiệu, chưa cài app.
- [x] Thêm lựa chọn "Cách tắt" cho từng báo thức, mặc định là cách dễ:
  - [x] Đơn giản: nhấn giữ nút lớn 3 giây (không cần suy nghĩ).
  - [x] Lắc máy N lần.
  - [x] Đi N bước.
  - [x] Ghép hình: chạm vào hình giống mẫu, không có số hay chữ.
  - [x] Toán với 3 mức Dễ (cộng trừ một chữ số) / Vừa / Khó (như hiện tại).
  - [x] Quét mã vạch/QR đã chọn trước (chạy trên máy, không cần mạng).
- [x] Tự hạ độ khó: sai 2 lần liên tiếp thì câu sau dễ hơn một mức, không bắt làm lại từ đầu.
- [x] Hỏi cách tắt ngay ở onboarding và ở lần đầu bật báo thức, kèm nút "Thử ngay". (onboarding hỏi khi người dùng chọn mục Ngủ; ai không chọn thì được hỏi lúc bật báo thức đầu tiên)
- [x] Màn hình báo thức: chữ và nút to, đồng hồ chạy thật, cuộn được trên máy nhỏ, nút khẩn cấp luôn nhìn thấy.
- [x] Thêm chuỗi ngày dậy đúng giờ và lịch sử dậy, nối với phần thưởng cho pet. → đã có chuỗi ngày + lịch sử (Cài đặt → Thức dậy); phần thưởng cho pet nối ở giai đoạn 10. → **Xong 01/01 (đợt 2):** nhiệm vụ "dậy đúng giờ" thưởng cho nhân vật.
- [~] iOS: dùng AlarmKit trên iOS 26+ để reo thật kể cả khi tắt tiếng (em cần đọc tài liệu Apple trước khi chốt); máy cũ hơn dùng chuỗi thông báo lặp lại. → **chưa làm**: đã đọc xong tài liệu AlarmKit (iOS 26+, cần `NSAlarmKitUsageDescription`, không cần widget cho báo thức thường), nhưng code Swift này phải build và thử trên máy Mac + iPhone thật; iOS hiện vẫn reo bằng một thông báo. → **Cập nhật 01/01:** đã viết: kênh `companion/alarms` trên iOS (`AlarmPlugin` trong `AppDelegate.swift`), đặt báo thức theo giờ + thứ trong tuần hoặc một ngày, nút thứ hai mở app vào đúng việc của báo thức; không được phép / iOS < 26 / có ngày nghỉ riêng thì tự quay về thông báo như cũ. Chữ ký AlarmKit đã đối chiếu tài liệu Apple. Lưu ý: nút Stop của hệ thống luôn tắt được báo thức, nên nhiệm vụ (ghép hình…) trên iOS 26 không bắt buộc được như Android. **Swift viết trên Windows, chưa build trên Mac** (đã soát lỗi biên dịch độc lập một lượt và sửa 3 lỗi biên dịch + 5 lỗi chạy tìm ra).
- [x] Gộp các lỗi báo thức ở giai đoạn 1 và 5 vào đây nếu anh muốn làm báo thức một lượt. → **Xong 01/01 (đợt 2):** các lỗi báo thức ở giai đoạn 1 và 5 đã sửa tại chỗ, không còn gì phải gộp.

## Giai đoạn 8 — Widget, Dynamic Island và ghi nhanh
Hiện trạng: iOS có 1 widget (nhỏ, vừa, 2 kiểu màn hình khoá) và 1 Live Activity cho lượt mở app; Android có 1 widget; đã có 2 lệnh Siri/Shortcuts "Log spending" và "Add to-do".
- [x] Sửa nền widget: widget đang tự vẽ nền trời đơn giản, khác cảnh ở trang chủ. Cho Flutter xuất cảnh nền của trang chủ (đúng vùng đất và buổi trong ngày) thành ảnh rồi widget dùng ảnh đó, trên cả iOS và Android (`CompanionWidgets.swift:88`, `widget_bg`, `surface_publisher.dart`). → xong; bản Android đã build, phần Swift của iOS đã viết nhưng chưa build được trên Windows.
- [~] Widget mới: danh sách hôm nay có nút tích trực tiếp; chi tiêu hôm nay / tháng này; widget lớn gồm cả hai; widget "ghi nhanh" có 2 nút Chi tiêu và Việc cần làm. → Android xong: tích việc ngay trên widget, widget Chi tiêu (hôm nay / tháng này), widget Ghi nhanh 3 nút (Chi tiêu, Việc cần làm, Nói). iOS chưa làm (cần máy Mac). → **Cập nhật 01/01:** iOS đã viết: widget lớn (danh sách có nút tích, chi tiêu, 3 nút ghi nhanh), widget Chi tiêu, widget Ghi nhanh (iOS 17+); tích việc ngay trên widget qua `TickItemIntent`, app nhận lại bằng `takeWidgetTicks`. **Swift viết trên Windows, chưa build trên Mac** (đã soát lỗi biên dịch độc lập một lượt và sửa 3 lỗi biên dịch + 5 lỗi chạy tìm ra).
- [~] Dynamic Island / Live Activity mới: phiên tập trung (đếm ngược, nút dừng), báo thức sắp reo, tiến độ hôm nay. → **chưa làm**: toàn bộ là code Swift, cần máy Mac để build và thử. → **Cập nhật 01/01:** đã viết 2 Live Activity mới: **Hôm nay** (vòng tiến độ chạy mượt khi tích, số đổi kiểu lăn, việc kế tiếp trượt lên, nút tích ngay trên đảo, 3 nút Chi tiêu / Việc / Nói; bật trong Cài đặt, mặc định tắt) và **Tập trung** (vòng đếm ngược tự chạy, đồng hồ, nhân vật; hết giờ hiện dấu xong). Chưa làm: nút dừng phiên ngay trên đảo, "báo thức sắp reo" (AlarmKit tự hiện phần này). Video tham khảo chỉ đọc được tiêu đề và mô tả, không có nội dung. **Swift viết trên Windows, chưa build trên Mac** (đã soát lỗi biên dịch độc lập một lượt và sửa 3 lỗi biên dịch + 5 lỗi chạy tìm ra). → **Cập nhật 01/01 (đợt 2):** thêm nút dừng phiên tập trung ngay trên đảo. **Swift viết trên Windows, chưa build trên Mac.**
- [x] Giới hạn của Apple cần biết: Dynamic Island không cho gõ chữ, chỉ có nút; Live Activity tự tắt sau tối đa 8 giờ nên không thể làm nút ghi nhanh thường trực. Nút trên đó sẽ mở thẳng ô ghi nhanh hoặc bật ghi âm trong app.
- [~] Lối ghi nhanh thường trực thay thế: nút trong Control Center và màn hình khoá (iOS 18+), nút Action, chạm lưng máy (Back Tap) qua Shortcuts, và Siri. → **chưa làm**: toàn bộ là code Swift, cần máy Mac để build và thử. → **Cập nhật 01/01:** đã viết 3 nút Control Center / màn hình khoá / nút Action (iOS 18+): Chi tiêu, Việc cần làm, Nói; Back Tap và Siri dùng 2 lệnh Shortcuts sẵn có. **Swift viết trên Windows, chưa build trên Mac** (đã soát lỗi biên dịch độc lập một lượt và sửa 3 lỗi biên dịch + 5 lỗi chạy tìm ra).
- [~] Ghi bằng giọng nói: một lệnh mở app thẳng vào màn hình nghe, nói xong tự lưu ("ăn trưa 50k", "gọi mẹ 9 giờ mai") bằng bộ đọc nhanh sẵn có; phụ thuộc việc sửa bộ đọc ở giai đoạn 2. → Android: nút Nói trên widget mở thẳng màn hình nghe. iOS chưa có lối tắt. → **Cập nhật 01/01:** iOS: nút Nói trên widget, Dynamic Island và Control Center mở thẳng màn hình nghe (`takeLaunchAction` / `onLaunchAction`). **Swift viết trên Windows, chưa build trên Mac** (đã soát lỗi biên dịch độc lập một lượt và sửa 3 lỗi biên dịch + 5 lỗi chạy tìm ra).
- [x] Android: thêm widget tương ứng, ô Quick Settings để ghi nhanh, và giữ thông báo ghim có ô nhập sẵn có.
- [~] Dịch tên và mô tả widget, lệnh Shortcuts sang các ngôn ngữ của app. → Android đủ 13 ngôn ngữ; iOS nằm ở giai đoạn 11. → **Cập nhật 01/01:** iOS: chữ trên widget, Live Activity, nút Control Center và tên/mô tả widget mới lấy từ nhãn app gửi sang (13 ngôn ngữ). Còn lại bằng tiếng Anh: tên widget cũ "Socius", tiêu đề lệnh Shortcuts, lời xin quyền trong Info.plist (cần tệp `.strings` mới, phải thêm vào project bằng Xcode). → **Cập nhật 01/01 (đợt 2):** 39 tệp `.strings` cho 13 ngôn ngữ: tên widget, Shortcuts, lời xin quyền; đã thêm vào project và có script kiểm tra. **Swift viết trên Windows, chưa build trên Mac.**

## Giai đoạn 9 — Bản mạng xã hội "sạch" kiểu SocialLite
- [ ] Làm sau khi app đã lên store, ở một bản cập nhật riêng, để nếu bị từ chối thì không ảnh hưởng app chính. → **chưa làm cả giai đoạn 9**, đúng như dòng này: để sau khi app chính đã lên store.
- [ ] Bước 1: thử riêng Instagram trong WebView (`flutter_inappwebview`), ẩn Reels, Explore, gợi ý, quảng cáo; giữ feed bạn bè, story, tin nhắn; giữ đăng nhập bằng cookie.
- [ ] Bước 2: nối với phần chặn app sẵn có: màn hình tạm dừng của Instagram có thêm lối "Mở bản sạch trong Companion".
- [ ] Bước 3: dùng thử vài ngày, đo tốc độ và độ ổn định đăng nhập rồi mới thêm X, Reddit, YouTube.
- [ ] Bộ lọc tải từ server để sửa nhanh khi trang đổi giao diện, kèm công tắc tắt từ xa.
- [ ] Không dùng tên hay logo Instagram trong tên app, icon, ảnh trên store.
- [ ] Phương án dự phòng nếu Apple từ chối: Safari extension ẩn Reels.
- [ ] Giới hạn không khắc phục được, phải nói rõ với người dùng: không đăng story/nhạc, chậm hơn app gốc, thông báo tin nhắn không đầy đủ.

## Giai đoạn 10 — Nuôi và phát triển nhân vật kiểu Finch
Em hiểu "flich" là Finch: Self-Care Pet. Nguồn em đọc được là bài phân tích và review của bên thứ ba ([Deconstructor of Fun](https://www.deconstructoroffun.com/blog/x0hd2ssr80y5n7gv0w967pg7hwd7tl), [Pratt](https://ixd.prattsi.org/2025/09/design-critique-finch-ios-app-2/), [Appbot](https://appbot.co/blog/finch-app-reviews-emotional-attachment-user-retention-product-loyalty/), [ScreensDesign](https://screensdesign.com/showcase/finch-self-care-pet)); wiki của Finch không truy cập được nên số liệu chi tiết (năng lượng mỗi chuyến, số ngày mỗi giai đoạn lớn) em chưa có, và em chưa cài app.

Finch làm gì khiến người dùng quay lại:
- Vòng lặp ngày: làm đủ việc tự chăm sóc → chim đi "phiêu lưu" khoảng 6 giờ → tối quay lại "trò chuyện" xem nó khám phá được gì. Phần thưởng là câu chuyện, không phải điểm.
- Nhân vật có đời sống riêng: ban ngày đi, đêm ngủ, lớn dần qua các giai đoạn (trứng → bé → lớn → trưởng thành), và tính cách hình thành từ cách người dùng trả lời nó.
- Widget là "cửa sổ" nhìn vào nhân vật: hiện đang đi hay đã về, và một thanh tiến độ ngày; nhắc bằng sự kiện thay vì thông báo dồn dập.
- Sưu tầm: trang phục, màu, đồ trong phòng, thú nhỏ đi kèm, chủ đề theo mùa mỗi tháng.
- Có chế độ tạm nghỉ để không mất chuỗi ngày.
- Bị chê: quá nhiều tính năng và loại tiền gây rối, onboarding 40 bước, paywall chặn nội dung chính, mất chuỗi ngày không khôi phục được.

Companion hiện có: 12 loài chọn tự do, 6 phụ kiện, 3 ngôi nhà, 13 nhiệm vụ làm một lần là hết, kẹo cho ăn nhưng không có tác dụng gì, cấp độ tính từ vườn cây, 4 tâm trạng (`pet.dart`, `level.dart`, `companion_mood.dart`). Thiếu: lớn lên, đời sống riêng, tính cách, và lý do quay lại buổi tối. Lợi thế hơn Finch: đã có chat AI và bộ nhớ, nên nhân vật có thể nhớ và nói chuyện thật.

Việc cần làm:
- [x] Chuyến đi mỗi ngày: xong đủ việc trong ngày (hoặc cây nở hoa) thì nhân vật lên đường vài giờ; khi về kể một mẩu chuyện ngắn, mang về một "khám phá" và hỏi người dùng một câu. Trang chủ và widget hiện "đang đi" / "đã về". → xong phần chính: tích xong việc cuối cùng trong ngày thì nhân vật đi 3 giờ, mỗi ngày một chuyến; về thì kể chuyện, mang về một khám phá và hỏi một câu (`journey.dart`, `journey_repository.dart`, `journey_card.dart`). Trang chủ có dòng "đang đi / đã về". Chưa làm: hiện trên widget, và khởi hành khi cây nở hoa. → **Cập nhật 01/01:** widget giờ nói nhân vật đang đi vắng hay vừa về. Chưa làm: lên đường khi cây nở hoa. → **Xong 01/01 (đợt 2):** cây nở hoa cũng lên đường.
- [x] Lớn lên theo giai đoạn: trứng (đã có ở onboarding) → bé → nhỏ → lớn → trưởng thành, tính theo số chuyến đi chứ không theo ngày liên tục, nên nghỉ vài hôm không bị tụt. Mỗi giai đoạn đổi dáng và mở một khả năng mới (ví dụ kể chuyện dài hơn, đi xa hơn). → xong 4 giai đoạn theo số chuyến đi (0 / 3 / 10 / 25), có thanh tiến độ, nhân vật to dần trong phòng. Chưa làm: dáng vẽ riêng cho từng giai đoạn và khả năng mới theo giai đoạn. → **Xong 01/01 (đợt 2):** mỗi giai đoạn có dáng riêng (đã xem ảnh 5 loài) và khả năng mới: đi xa không cần bữa ăn, mang về hai món.
- [x] Tính cách: 4–5 nét (ví dụ tò mò, điềm tĩnh, vui nhộn, chu đáo) nhích dần theo câu trả lời của người dùng; hiện ở trang hồ sơ và đưa vào lời nhắc của AI để giọng nói chuyện đổi theo (`server/app/prompts.py`). → 5 nét (tò mò, điềm tĩnh, vui nhộn, chu đáo, dũng cảm), hiện trong phòng, gửi kèm cho AI; lời nhắc dặn AI chỉ đổi giọng nhẹ, không đổi độ nghiêm về giới hạn.
- [x] Đời sống riêng: sổ "khám phá" để sưu tầm, những thứ nhân vật thích và không thích, và nhắc lại điều người dùng đã kể bằng bộ nhớ sẵn có. → xong sổ khám phá 16 món (8 gần, 8 xa). Chưa làm: thứ nhân vật thích / không thích. → **Xong 01/01 (đợt 2):** thứ thích / không thích theo loài, lộ dần sau mỗi chuyến đi.
- [x] Cho ăn có ý nghĩa: kẹo thành năng lượng cho chuyến đi; bỏ bớt chứ không thêm loại tiền thứ hai, để tránh điểm bị chê của Finch. → mỗi lần cho ăn là một bữa mang theo (tối đa 3); có ăn mới tới được 8 món xa. Không thêm loại tiền nào.
- [x] Nhiệm vụ lặp lại theo ngày và theo tuần thay cho 13 nhiệm vụ làm một lần; thêm trang phục, đồ trong nhà và chủ đề theo mùa mỗi tháng. → xong 3 mục tiêu tuần (12 việc, 5 lần bỏ qua app, 3 cây nở hoa), làm lại mỗi thứ Hai, thưởng kẹo giữ vĩnh viễn; 13 nhiệm vụ làm một lần vẫn giữ. Chưa làm: nhiệm vụ theo ngày, trang phục / đồ mới, chủ đề theo mùa (cần vẽ thêm hình). → **Xong 01/01 (đợt 2):** 3 mục tiêu nhỏ mỗi ngày, 6 nhiệm vụ mới, 4 trang phục, 2 kiểu nhà, trang trí theo tháng cho Pro.
- [x] Không phạt: giữ nguyên tắc hiện tại (không bao giờ lấy lại thứ đã đạt), thêm chế độ tạm nghỉ và "giữ chuỗi" khi lỡ một ngày. → chuỗi ngày đã tha một ngày lỡ (`forgivingStreak`), lớn lên tính theo chuyến đi nên nghỉ không tụt, thưởng tuần không bị lấy lại. Chưa làm: nút tạm nghỉ dài ngày. → **Xong 01/01 (đợt 2):** nút tạm nghỉ trong phòng nhân vật giữ nguyên chuỗi ngày. Chuỗi riêng của từng thói quen chưa được giữ khi tạm nghỉ.
- [~] Chuyện kể: viết sẵn một kho mẩu chuyện theo loài, giai đoạn và tính cách cho dùng offline; AI chỉ viết thêm khi có mạng và còn lượt, để không tốn quota. → 12 mẩu chuyện + 6 câu hỏi viết sẵn, đủ 13 ngôn ngữ, chạy offline, không lặp hai lần liền. Chưa làm: chuyện riêng theo loài / giai đoạn và phần AI viết thêm. → **Cập nhật 01/01 (đợt 2):** 30 mẩu chuyện, có chuyện theo loài và giai đoạn. Không làm phần AI viết thêm: tốn lượt hỏi của người dùng mà kho viết sẵn đã đủ dùng.
- [x] Giữ trang chủ gọn: mọi thứ mới nằm trong phòng của nhân vật, trang chủ chỉ thêm một dòng trạng thái.
- [x] Bạn bè và tặng quà: không làm, vì cần tài khoản mà app đang không có đăng nhập.


Học thêm từ Tolan (video anh gửi: "I Rebuilt Tolan ($900K/Month AI Companion) With Claude Opus 5.5", kênh Buildercult). Em không lấy được lời thoại hay mô tả của video, chỉ có tiêu đề; phần dưới là từ bài viết về chính app Tolan ([Fast Company](https://www.fastcompany.com/91283982/tolan-adorable-alien-ai-companion), [GeekWire](https://www.geekwire.com/2025/these-colorful-ai-aliens-could-be-your-new-virtual-best-friend-as-startup-lands-10m-to-launch-tolan/), [blog thiết kế của Tolan](https://www.tolans.com/relay/designing-tolan-part-1-characters)). Nếu anh dán lời thoại video vào thì em bổ sung.
- [x] "Ghép đôi" thay cho chọn từ lưới: vài câu hỏi ngắn ở onboarding rồi giới thiệu một nhân vật đã có sẵn dáng, tên gợi ý và tính cách ban đầu hợp với câu trả lời; sau đó vẫn cho đổi. → **Xong 01/01 (đợt 2):** app gợi ý một nhân vật kèm lý do từ câu trả lời ở bước đầu; vẫn chọn con khác được.
- [~] Trò chuyện bằng giọng nói là lối chính với nhân vật: màn hình nói chuyện có nhân vật cử động theo lời, trả lời nhanh, giọng theo ngôn ngữ người dùng nói. → **Cập nhật 01/01 (đợt 2):** màn hình nói chuyện rảnh tay: nghe, nghĩ, nói, rồi nghe tiếp; chạm để ngắt lời; nhân vật cử động theo. Có test, nhưng chưa thử mic và giọng đọc trên máy thật. Lối chính ở trang chủ vẫn là ô nhập chữ.
- [x] "Tình huống" của nhân vật: những mẩu chuyện nhỏ (một kỷ niệm, một chuyện ngượng, một câu đùa) nhân vật tự kể, nhớ lại và nhắc lại sau này, để tính cách lộ dần. → **Xong 01/01 (đợt 2):** 6 tình huống, mỗi cái kể một lần và được nhắc lại trong chuyện sau này.
- [x] Thế giới riêng của nhân vật giải thích cho giới hạn của AI: nhân vật là sinh vật nhỏ sống trong cảnh nền của app, nên không biết hết chuyện bên ngoài là hợp lý. → **Xong 01/01 (đợt 2):** nói ở lúc nhân vật nở và trong lời nhắc của AI.
- [x] Mời đăng ký sau khi đã gắn bó: màn mời đăng ký đặt ngay sau khi nhân vật nở và được đặt tên (khớp với giai đoạn 12). → **Xong 01/01 (đợt 2):** màn dùng thử đứng sau khi nhân vật nở, có tên và người dùng chọn xong app.

Chi phí lớn nhất là hình vẽ: 12 loài × 4–5 giai đoạn, cộng trang phục phải vừa mọi giai đoạn. Nhân vật đang vẽ bằng code (`companion_art.dart`, `companion_species.dart`) nên em đề xuất đổi dáng bằng tỉ lệ thân/đầu và thêm chi tiết theo giai đoạn thay vì vẽ lại từng con.

## Giai đoạn 11 — Phần trước đây ghi "để sau", nay làm luôn
- [~] Dịch chuỗi native của iOS (widget, Shortcuts, lời xin quyền) sang các ngôn ngữ của app. → **Cập nhật 01/01:** xem dòng dịch widget ở giai đoạn 8: phần lấy được từ app đã dịch; tiêu đề Shortcuts và lời xin quyền chưa. → **Cập nhật 01/01 (đợt 2):** xem dòng dịch widget ở giai đoạn 8. **Swift viết trên Windows, chưa build trên Mac.**
- [x] Gom màu, bo góc, thời lượng chuyển động vào bộ token chung; thay các nút tự chế bằng nút có phản hồi chạm. → **Xong 01/01 (đợt 2):** `AppColors`, `AppRadius`, `AppMotion` dùng chung cho các giá trị lặp lại; màu trong hình vẽ giữ riêng có chủ đích.
- [x] Thêm test cho router, cài đặt, lịch, pet, paywall và các cách tắt báo thức. → đã có thêm test cho pet (chuyến đi, mục tiêu tuần), paywall, các cách tắt báo thức, chat (dừng / thử lại), phiên tập trung, cảnh báo mất quyền. Chưa có: router, cài đặt, lịch. → **Xong 01/01 (đợt 2):** thêm test cho router, cài đặt, lịch.

## Giai đoạn 12 — Làm lại màn mời đăng ký ở onboarding và màn chọn gói
Hiện trạng em đọc trong code:
- Bước dùng thử ở onboarding (`onboarding_screen.dart:466`) chỉ có tiêu đề, một dòng chữ, dòng thời gian 3 chấm một màu và một dòng giá nhỏ; không có nhân vật, không nói app giúp được gì.
- Màn chọn gói (`paywall_screen.dart`, `plan_widgets.dart`) có nhân vật nhỏ 96px đứng yên, một thẻ lớn tô một dải màu duy nhất, các lợi ích khác dồn vào một dòng chữ nhỏ, hai thẻ gói màu xám giống nhau.

Màn mời đăng ký ở onboarding:
- [x] Nhân vật làm trung tâm: chính con người dùng vừa ấp nở, đúng tên họ đặt, cỡ lớn, đứng trong cảnh nền của trang chủ.
- [x] Hoạt cảnh mở màn khoảng 2 giây: nhân vật giơ khiên, các biểu tượng app gây xao nhãng bay tới rồi bật ra, cây nhỏ bên cạnh nở hoa.
- [x] Tiêu đề nói lợi ích, cá nhân hoá theo câu trả lời ở các bước trước: ví dụ "{tên} sẽ giúp bạn bớt lướt {các app đã chọn} và làm xong việc mỗi ngày".
- [x] 4 thẻ lợi ích, mỗi thẻ một màu và một hình động nhỏ, hiện lần lượt: chặn app gây nghiện (tím), danh sách việc và báo thức (xanh lá), chi tiêu và lịch (cam), trò chuyện với AI nhớ được bạn (xanh dương). Bốn màu này đã có sẵn ở `FeatureRows`.
- [x] Gói hiện ngay trên màn này, đơn giản: 2 ô chọn Năm / Tháng, ô Năm có nhãn tiết kiệm; một dòng "Hôm nay 0đ → ngày 2 nhắc bạn → ngày 3 mới tính tiền" thay cho dòng thời gian dọc.
- [x] Một nút chính "Bắt đầu {n} ngày miễn phí" và một nút chữ nhỏ "Để sau".

Màn chọn gói:
- [x] Phần đầu là cảnh nền có màu trời, nhân vật lớn và cử động theo trạng thái: đang dùng thử thì vẫy tay, hết hạn thì ngồi buồn ôm tấm biển, đã mua thì đội vương miện kèm pháo giấy. (app chưa có nét mặt buồn nên hết hạn dùng vẻ buồn ngủ + tấm biển tạm dừng)
- [x] Dải thành tích cá nhân: các ô nhiều màu, số chạy tăng dần (lần bỏ qua app, ngày yên tĩnh, việc đã xong, chuỗi ngày, số cây đã nở). Người mới chưa có số thì thay bằng lời hứa lợi ích.
- [x] Lợi ích thành dãy thẻ vuốt ngang, mỗi thẻ một màu và hình minh hoạ riêng, thay cho một thẻ một màu.
- [x] Hai thẻ gói đặt cạnh nhau: gói Năm nổi bật với viền chuyển màu, nhãn "Phổ biến nhất", giá mỗi tháng to, giá 12 tháng lẻ gạch đi; gói Tháng đơn giản. Chọn thẻ nào thì thẻ đó phóng nhẹ và hiện dấu tích.
- [x] Nút mua có nền chuyển màu và ánh sáng lướt nhẹ; bên dưới là ghi chú gia hạn, Khôi phục, Điều khoản, Chính sách riêng tư.
- [x] Trạng thái đang tải giá và lỗi kèm nút thử lại (gộp với mục giá ở giai đoạn 3).

Nguyên tắc chung cho cả hai màn:
- [x] Bảng màu lấy từ 4 màu tính năng cộng một màu ấm làm điểm nhấn, có bản cho giao diện tối, đưa vào bộ token chung của giai đoạn 11. (bảng màu ở `plan_palette.dart`; gộp vào token chung khi làm giai đoạn 11)
- [x] Hoạt cảnh vẽ bằng code như nhân vật hiện tại, không thêm thư viện; tắt khi máy bật giảm chuyển động.
- [x] Không dùng chiêu gây áp lực giả: không đồng hồ đếm ngược giả, không giảm giá giả, giá và ngày tính tiền luôn ghi rõ.
- [x] Cuộn được trên máy nhỏ và cỡ chữ lớn; mọi câu chữ mới dịch đủ 13 ngôn ngữ.

## Giai đoạn 13 — Học từ Opal: chặn theo lịch và nhìn lại tuần
Nguồn em đọc ngày 01/01/2027: [cách Opal hoạt động](https://opalapp.com/how-it-works), [trợ giúp về lịch](https://help.opalapp.com/article/how-to-use-schedules), [trợ giúp về phiên](https://help.opalapp.com/what-are-sessions), [bài mổ xẻ onboarding](https://screensdesign.com/articles/opal-onboarding-paywall-analysis/). Chỉ đọc được chữ, không xem được ảnh màn hình; không tìm thấy trang chính thức nào liệt kê nội dung báo cáo tuần.

- [x] Lịch chặn tự động theo giờ và thứ, có mẫu sẵn (giờ làm, giờ học, giờ ngủ), gắn với nhân vật: "22:30 Momo đi ngủ, Instagram cũng ngủ". Ghi rõ là lịch lặp lại, và không cho bật khi chưa chọn app nào (hai điểm Opal bị chê). **Làm trước khi ra store.** → **Xong 01/01 (đợt 2):** 3 mẫu giờ ngủ / giờ làm / giờ học trong màn chọn app; không bật được khi chưa chọn app nào. Phần iOS: **Swift viết trên Windows, chưa build trên Mac.**
- [x] Onboarding: hỏi số giờ dùng điện thoại mỗi ngày, đổi ra số ngày mỗi năm trước màn đăng ký. Tính từ số người dùng nhập, ghi là ước tính, làm tròn, không doạ và không nói "bao nhiêu năm cuộc đời". → **Xong 01/01 (đợt 2)**
- [x] Báo cáo tuần do nhân vật kể: số lần bỏ qua, thời gian lấy lại, cây nở hoa, so với tuần trước. Không chấm điểm, không trừ điểm. *(bản cập nhật đầu tiên sau khi ra store)* → **Xong 01/01 (đợt 2):** mở từ trang tổng kết; làm luôn, không chờ bản cập nhật.
- [x] Thẻ ảnh để chia sẻ thành tích tuần (nhân vật, cây, con số), không cần tài khoản. *(bản cập nhật đầu tiên sau khi ra store)* → **Xong 01/01 (đợt 2):** ảnh 1080×1350, không có tên việc, tên app hay số tiền.

Không làm: điểm tập trung kiểu chấm thi (chính các trang của Opal giải thích điểm này mỗi nơi một khác), bảng xếp hạng và bạn bè, khoá không lối thoát làm mặc định.

## Giai đoạn 14 — Giao diện và nhân vật: học từ các app khác
Nguồn em đọc ngày 01/01/2027. Dòng có dấu (*) chỉ thấy trong kết quả tìm kiếm, chưa mở được trang.

Nhân vật:
- **Focus Friend**: hạt đậu đan len trong lúc mình tập trung; cầm điện thoại lên thì nó đánh rơi kim; xong phiên thì có tất để đổi đồ trang trí ([NBC](https://www.nbcnews.com/tech/tech-news/hank-green-focus-friend-app-rcna225967)). Nên học: việc riêng và thành phẩm. Nên tránh: câu "they'll be really really sad", và bộ sưu tập xong trong vài ngày, điều một người dùng chê ([App Store](https://apps.apple.com/us/app/id6742278016)).
- **Duolingo**: giọng cố định, chỉ sắc thái đổi theo lúc; Duo tận tuỵ, kiên trì, hơi vụng (*)([quy chuẩn](https://design.duolingo.com/writing/duo)). Widget cho nét mặt mang trạng thái, nhưng càng khuya càng hoảng ([blog](https://blog.duolingo.com/widget-feature)). Nên học: nét cố định có một khuyết điểm vô hại. Nên tránh: hoảng dần, nhắc kiểu hờn dỗi.
- **Forest**: một luật nói được trong một câu; gói Plus cho tạm dừng tới 5 phút ([Forest](https://forestapp.cc/llms-full.txt)). Em không tìm được bằng chứng rằng chuyện cây chết làm người dùng bỏ đi; mình bỏ phần phạt vì nguyên tắc của app, không phải vì số liệu.
- **Neko Atsume, Pokémon Sleep**: quay lại vì tò mò có gì mới ([Wikipedia](https://en.wikipedia.org/wiki/Neko_Atsume), [Pokémon](https://corporate.pokemon.co.jp/en/topics/detail/t-9/)). Pokémon Sleep bỏ cả phần thưởng có thể làm hại giấc ngủ → phần thưởng nào khiến người dùng cầm điện thoại nhiều hơn thì mình cũng bỏ.

Giao diện:
- **one sec**: màn hình chờ chỉ có một chuyển động thở và một câu ([hướng dẫn](https://tutorials.one-sec.app/en/articles/3310978)).
- **Flighty**: mục tiêu "gần như hiển nhiên đến nhàm"; nội dung Live Activity đổi theo giai đoạn, mỗi giai đoạn một dòng, chạy được khi mất mạng ([Apple](https://developer.apple.com/news/?id=970ncww4), [Apple](https://developer.apple.com/news/?id=mis6swzt)).
- **Headspace**: nhân vật cùng một kiểu vẽ, khoảng 85% thiết kế lấy từ bộ dùng chung, giao diện tối làm kỹ vì nhiều người dùng lúc ngủ ([Figma](https://www.figma.com/blog/building-a-design-system-that-breathes-with-headspace/)).
- **Things 3**: nhiều khoảng trống, mở một việc thì phần còn lại mờ đi, có mục riêng cho buổi tối ([MacStories](https://www.macstories.net/reviews/things-3-beauty-and-delight-in-a-task-manager/)). **Structured**: một trục thời gian cho một ngày ([App Store](https://apps.apple.com/us/app/structured-daily-planner/id1499198946)).

Hồ sơ nhân vật (tên mặc định Momo; người dùng đổi tên hay loài thì hồ sơ vẫn giữ):
- **Là ai**: sinh vật nhỏ sống trong cảnh nền của app. Biết rõ ngày của người dùng, không biết hết chuyện bên ngoài.
- **Ba nét cố định**: để ý những điều nhỏ; nói thẳng nhưng hiền; có việc riêng của mình. 5 nét tính cách ở giai đoạn 10 chỉ nhuộm thêm sắc thái, không thay ba nét này.
- **Một khuyết điểm vô hại**: làm đồ thủ công hơi vụng (khăn lệch, cốc méo) và rất tự hào về chúng.
- **Giọng**: câu ngắn, từ thường ngày, nói điều cụ thể trước. Tối đa một câu đùa. Khuya thì nói khẽ và ít hơn.
- **Khi người dùng lỡ**: nói con số một lần, rồi nói bước tiếp theo. Nghiêm với việc lướt, không nghiêm với con người.
- **Không bao giờ nói**: rằng mình buồn, bị bỏ rơi hay thất vọng vì người dùng; "bạn lại thất bại"; "cơ hội cuối"; đe mất chuỗi; khen khi chưa có gì để khen; giả làm người thật.
- **Trên widget và Dynamic Island**: nét mặt nói trạng thái, chữ chỉ một ý.

Việc cần làm:
- [x] Đưa hồ sơ này vào lời nhắc của AI (`server/app/prompts.py`) và rà mọi thông báo, widget, câu thoại theo mục "không bao giờ nói". → **Xong 01/01 (đợt 2):** đã rà câu chữ tiếng Anh và tiếng Việt; sửa 3 chỗ: khen khi tắt báo thức khẩn cấp, khen ngày chưa làm gì, và câu "đang đợi bạn". Server test qua.
- [x] Trong phiên tập trung, nhân vật tự làm một món đồ thủ công; xong phiên thì có thành phẩm và món đó vào bộ sưu tập. Dừng giữa chừng thì món để dở, lần sau làm tiếp, không mất gì. → **Xong 01/01 (đợt 2):** 80 món, có kệ trưng bày.
- [x] Mỗi màn hình một điểm nhấn: bớt thẻ và chữ ở trang chủ; màn hình chờ chỉ một chuyển động và một câu chính. → **Xong 01/01 (đợt 2)**

## Giai đoạn 15 — Mỗi ngày một nhiệm vụ, bớt lướt dần, và khoá phần AI (02/01/2027)
- [x] Giờ của to-do trên màn chờ khi mở mạng xã hội: Android và iOS, việc có giờ xếp trước.
- [x] Gộp nhiệm vụ và lộ trình 21 ngày làm một: mỗi ngày đúng 1 nhiệm vụ (bỏ 19 nhiệm vụ chạy song song, 3 mục tiêu ngày, 3 mục tiêu tuần và việc nhỏ của lộ trình cũ).
  - Chưa bật kế hoạch giảm lướt: xong 1 việc trong danh sách; sau 7 nhiệm vụ là 2 việc, sau 21 là 3 việc.
  - Đã bật: lướt tối đa X phút hôm nay. X giảm một nấc mỗi tuần (1/8 quãng đường, ít nhất 5 phút) tới mức người dùng chọn.
  - Cuối tuần xem lại: đạt hơn nửa số ngày thì giảm, lúc được lúc không thì giữ, không ngày nào đạt thì lùi một nấc. Tới mức rồi vẫn theo dõi tiếp, không có ngày kết thúc.
  - Có mục tiêu ngay ngày đầu, không có ngày "chỉ đo". Android lấy mức dùng 7 ngày trước khi cài; iPhone để người dùng ước chừng, đoán thấp quá thì ngày thứ 4 tự chỉnh.
  - Quà mở theo số nhiệm vụ đã xong (1 đến 90), không cần liên tiếp; đồ đã có giữ nguyên.
- [ ] iOS: đo phút dùng bằng mốc của Screen Time đã viết, chưa build và chưa thử trên máy thật.
- [x] Trần chi phí AI cho từng người: 1 USD mỗi tháng (anh chốt 02/01), `COMPANION_MONTHLY_BUDGET_PER_USER_USD`.
- [x] Server AI: mỗi máy một token 6 giờ; bộ đếm lưu SQLite nên khởi động lại không mất; trần chi phí mỗi ngày (mặc định 5 USD). Chi tiết ở `server/README.md`.
- [ ] Triển khai server mới. Bật `COMPANION_ACCEPT_SHARED_CODE=true` cho tới khi không còn bản app cũ.
- [ ] Đặt `COMPANION_REVENUECAT_SECRET_KEY` trên server để phân biệt người đã trả tiền.
- [ ] Xác thực app thật (Play Integrity, App Attest): cần tài khoản Google, Apple, Firebase của anh.

## Giai đoạn 16 — Chat tự ghi bằng ký hiệu, AI chỉ là phần phụ (02/01/2027)
- [x] Ký hiệu `@spend`, `@todo`, `@habit`, `@event`, `@note` (và tên riêng ở mỗi ngôn ngữ: `@chi`, `@việc`, `@thói quen`, `@lịch`, `@ghi`…): đọc ngay trên máy, không bao giờ gửi cho AI. Thiếu tiền, thiếu ngày thì hỏi lại kèm ví dụ.
- [x] Câu thường đọc được trọn vẹn ("cà phê 45k", "mai họp 9h") cũng ghi ngay trên máy; một tin nhắn nhiều dòng, nhiều khoản đều được.
- [x] Phần đọc câu mở rộng ở 13 ngôn ngữ: số tiền (1tr2, 2 triệu rưỡi, 3万5千, 5 mil…), lặp lại (thứ 2, 4, 6; every weekday; 毎週月曜), khoảng giờ, cuối tháng, ngày âm, gõ không dấu. Câu mẫu ở `test/domain/quick_entry_cases.txt` và `quick_command_cases.txt`.
- [x] Chỉ cho người dùng: chat trống hiện 5 mẫu bấm được, nút @ cạnh ô nhập, gợi ý khi gõ @, gõ `@` hoặc `@help` để xem hướng dẫn.
- [x] AI tắt sẵn với tất cả mọi người, kể cả người từng bấm Đồng ý; bật trong Cài đặt. Tắt thì ẩn credit. Trang Pro không còn quảng cáo AI.

## Các quyết định đã chốt (em quyết theo yêu cầu của anh)
- Phạm vi: làm hết cả 12 giai đoạn, không bỏ mục nào.
- Thứ tự: 1 → 2 → 3 cùng 12 (paywall và màn mời đăng ký làm một lượt), 7 (báo thức), 8 (widget), 10 (nhân vật), 4 → 5 → 6, 11, và 9 cuối cùng.
- ID app: `com.luxofons.socius` cho Android và iOS, extension là `com.luxofons.socius.<tên>`, app group `group.com.luxofons.socius` (tên hiển thị của app đang là Socius). ID không đổi được sau khi upload lên store, nên đây là mục duy nhất anh cần nói lại trước khi em bắt đầu nếu muốn tên khác.
- Điều khoản và Chính sách riêng tư: em viết nội dung thành 2 trang tĩnh trong repo (thư mục `docs/`), anh bật GitHub Pages để có link; link đưa vào app qua cấu hình lúc build nên đổi được mà không sửa code.
- Hết dùng thử: khoá mềm. Chặn app và AI dừng hẳn, không thêm mục mới được, nhưng người dùng vẫn xem và xuất được dữ liệu của mình (danh sách, chi tiêu, ví, ghi chú), và vẫn vào được màn hình app bị chặn. Lý do: không giữ dữ liệu của người dùng làm con tin, và không để việc chặn chạy khi họ không gỡ được.
- Dùng thử: nút chính ở onboarding bắt đầu dùng thử của store qua RevenueCat (không kéo dài được bằng cài lại hay lùi giờ); ai bấm "Để sau" vẫn được dùng thử đếm ngày trên máy như hiện nay, để không ai bị chặn ngay từ đầu.
- Báo thức trên iOS: dùng AlarmKit trên iOS 26+; máy cũ hơn dùng chuỗi thông báo lặp lại và ghi rõ trong app là "nhắc nhiều lần" chứ không gọi là báo thức reo liên tục.
- Cách tắt báo thức mặc định: "Ghép hình" 3 lượt (không có số hay chữ, vẫn buộc phải nhìn và chạm đúng). "Nhấn giữ" là lựa chọn dễ nhất cho ai muốn; toán có 3 mức.
- Nhiệm vụ chụp ảnh: không làm bằng AI vì báo thức phải chạy được khi mất mạng. Thay bằng "quét mã vạch/QR đã chọn trước" (ví dụ tuýp kem đánh răng), chạy hoàn toàn trên máy.
- Quyền Android: giữ `USE_EXACT_ALARM` vì báo thức là tính năng chính; có sẵn đường lùi sang `SCHEDULE_EXACT_ALARM` nếu Play từ chối.
- Nhân vật: được đổi loài bất cứ lúc nào; giai đoạn lớn, tính cách và sổ khám phá thuộc về "người bạn đồng hành" nên giữ nguyên khi đổi dáng.
- Trang phục và đồ trong nhà: bộ cơ bản miễn phí, kiếm bằng nhiệm vụ; chủ đề theo mùa mỗi tháng dành cho Pro (trong thời gian dùng thử được dùng hết). Chỉ một loại tiền trong app.
- Bạn bè và tặng quà: không làm, vì cần tài khoản mà app không có đăng nhập.
- Bản mạng xã hội "sạch" (giai đoạn 9): viết code đầy đủ nhưng mặc định tắt bằng công tắc từ xa; chỉ bật sau khi app đã được duyệt lên store.
- Mức nghiêm khắc (01/01, chỉnh lại sau khi xem nghiên cứu và app khác). Lần mở mỗi ngày / thời gian chờ / lượt khẩn cấp mỗi ngày / chờ trước khi tạm dừng chặn:
  - Nhẹ: không giới hạn / 10 giây → 1 phút / 3 / 0.
  - Vừa (mặc định): 10 / 15 giây → 5 phút / 2 / 10 giây.
  - Nghiêm: 5 / 30 giây → 5 phút / 1 / 1 phút.
  - Khoá chặt: 3 / 1 phút → 5 phút / 0 / 3 phút.
  - Lý do: chờ khoảng 10 giây kèm lối quay lại đã đủ làm nhiều người đổi ý; khoá quá gắt thì người dùng tắt luôn; Opal chỉ cho 1 lượt khẩn cấp mỗi tuần, Brick 5 lượt tất cả, nên 3–5 lượt mỗi ngày là quá nhiều. Con số cụ thể là em chọn, cần xem lại khi có người dùng thật.
