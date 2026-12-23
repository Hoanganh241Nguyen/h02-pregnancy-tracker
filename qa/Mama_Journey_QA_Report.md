# Mamá Journey — Báo cáo QA & UI audit
**Ngày kiểm thử:** 20/12/2026 • **Source sau v1.9.0 (chưa build APK)**  
**Môi trường:** Flutter 3.29.3 / Dart 3.7.2, widget test engine, SharedPreferences giả lập, dữ liệu tổng hợp, MethodChannel nhắc lịch giả lập. Không có thiết bị ADB kết nối. Không dùng dữ liệu người dùng thật.

## 1. Kết quả phát hành nội bộ

| Nhóm | Đạt | Tổng |
|---|---:|---:|
| Bộ regression đã có: tính ngày thai kỳ, persistence, CRUD, date/time, tài nguyên, splash, bài viết | 48 | 48 |
| Dialog mới: hủy, xác nhận, menu, picker, ngôn ngữ, đổi ngày | 6 | 6 |
| Hành trình thao tác UI từ đầu đến cuối | 9 | 9 |
| Kiểm tra layout: 23 màn × 4 cấu hình + onboarding bàn phím + 2 đồng hồ hoạt động + căn giữa tuần | 96 | 96 |
| Form trên màn 320×568, chữ ×1.2, VI/EN, bàn phím 240dp (7 × 2) | 14 | 14 |
| **Tổng (một lần chạy đầy đủ)** | **173** | **173** |

- 39 ảnh render trực tiếp từ Flutter: 23 màn + 16 dialog/sheet, kích thước 390×844dp, dữ liệu mẫu. Kiểm tra riêng bằng test manual preview; không cộng vào 173.
- `flutter analyze --no-pub --no-fatal-infos`: không có severity error/warning; còn 93 đề xuất lint/info, ví dụ cú pháp, API deprecated, best practice. Không đồng nghĩa source không còn bug.
- Không build và không thay APK 1.9 đang có. Không đo thời gian khung hình thực trên điện thoại. Kết luận ở mức **đủ điều kiện chuyển sang QA Android/iOS thực**, chưa ký xác nhận phát hành production.

## 2. Quy trình tái hiện

```bash
flutter pub get
flutter test --no-pub --reporter expanded
flutter analyze --no-pub --no-fatal-infos
flutter test --no-pub test/preview_qa.dart
```

Fixture `test/qa_fixture.dart`: hồ sơ Linh, tuần 20, lịch khám sắp tới, nhật ký, hồ sơ siêu âm, cân nặng, huyết áp/mạch, chi tiêu VNĐ/USD, thói quen, phiên thai máy/cơn gò, checklist và bài viết. Các test tự dựng dữ liệu riêng. Test tạo mới dùng SharedPreferences mock trống hoặc có dữ liệu mẫu; đọc lại MamaState mới từ cùng preferences để kiểm tra khả năng khôi phục. Font preview Roboto/line icon của app; fallback font chuẩn Flutter phụ thuộc host. File screenshot sinh vào ../../qa_previews/. Không cần chạy script build.

## 3. Ma trận test case chức năng

Trạng thái PASS = assertion tự động đạt trong môi trường trên; mỗi hàng có thể nhóm nhiều assertion. Bước test là mô tả thao tác thực tế của widget test hoặc phép kiểm tra model, không phải tuyên bố đã thao tác trên Android thật.

| ID | Ưu tiên | Điều kiện / thao tác | Kết quả mong đợi đã kiểm tra | Trạng thái | File test |
|---|---|---|---|---|---|
| F01 | P0 | Preferences trống; khởi động app và hết splash | Vào onboarding | PASS | app_test |
| F02 | P0 | Hồ sơ đã lưu; hết splash | Trang chính, 5 tab hiển thị | PASS | app_test |
| F03 | P1 | Mở tuần thai bằng hồ sơ hợp lệ; ngày qua năm nhuận và ngày đổi giờ | Số tuần/ngày và tam cá nguyệt đúng theo logic, tính theo ngày lịch | PASS | state_test, pregnancy_dating_test |
| F04 | P0 | Chọn kỳ kinh cuối, điều chỉnh chu kỳ | Preview dự sinh và tuổi thai được tính lại | PASS | pregnancy_dating_test |
| F05 | P0 | Tính theo ngày dự sinh đã biết/ngày thụ thai/tuổi thai tại ngày đánh giá | Công thức 4 phương pháp và giới hạn dữ liệu đúng theo model | PASS | pregnancy_dating_test |
| F06 | P0 | Kiểm tra chu kỳ không hợp lệ, ngày tham chiếu tương lai, khoảng theo dõi không hợp lệ | Không chấp nhận trạng thái tính sai | PASS | pregnancy_dating_test |
| F07 | P1 | Mở picker tuổi thai màn nhỏ; đổi phương pháp, thoát không lưu | Hồ sơ cũ vẫn nguyên | PASS | pregnancy_dating_test |
| F08 | P0 | Chọn tuần/ngày đã biết, áp dụng và lưu | Ngày dự sinh lưu chính xác; đọc lại phương pháp cũ | PASS | pregnancy_dating_test |
| F09 | P0 | Nạp schema cũ chỉ có dueDate; tạo lại MamaState | Hồ sơ, ghi chép và túi cũ được giữ; migration không phá dueDate | PASS | pregnancy_dating_test, expanded_features_test |
| F10 | P1 | Chạm từng destination theo thứ tự rồi về Home | Tab index đúng, đúng nội dung đích | PASS | functional_journey_test QA-01 |
| F11 | P1 | Mở lịch, tháng trước/sau, Hôm nay, tìm nhật ký | Label tháng đúng; route tìm kiếm mở | PASS | functional_journey_test QA-08 |
| F12 | P1 | Tìm chuỗi nằm trong ghi chú, rồi chuỗi không tồn tại | Đúng 1 kết quả; empty state hiển thị | PASS | functional_journey_test QA-08 |
| F13 | P0 | Tạo nhật ký hợp lệ, lưu rồi đọc lại; sửa/xóa model | CRUD ghi đúng; không mất dữ liệu | PASS | dialog_features_test, state_test |
| F14 | P0 | Mở menu ghi chép, sửa, thoát, xóa, hủy, xóa lần nữa xác nhận | Editor mở sau menu đóng; chỉ xóa khi đồng ý | PASS | mama_dialogs_test |
| F15 | P0 | Chạm ngoài xác nhận; hủy; xác nhận chủ động | Barrier và Hủy không ghi/xóa; chỉ nút xác nhận trả true | PASS | mama_dialogs_test |
| F16 | P1 | Mở date picker, chọn ngày giới hạn, tháng/năm nhanh, hủy | Ngày ngoài min/max không được chọn; hợp lệ trả ngày; hủy không ghi | PASS | date_pickers_test |
| F17 | P1 | Mở time picker, cuộn giờ/phút, xác nhận/hủy | Kết quả 24h chính xác; hủy trả null | PASS | date_pickers_test |
| F18 | P1 | Ghi mood, triệu chứng, ngày; lưu, chỉnh, xóa | Nhật ký được khóa đúng ngày, sửa đúng bản ghi | PASS | expanded_features_test |
| F19 | P0 | Đổi ngày khi form sạch rồi chỉnh data và đổi ngày | Chỉ cảnh báo khi có chỉnh sửa chưa lưu | PASS | mama_dialogs_test |
| F20 | P1 | Báo cáo có ngày không có dữ liệu; chọn giai đoạn | Không xem ngày thiếu dữ liệu là số 0; thống kê đúng theo nhật ký | PASS | routine_reports_test |
| F21 | P0 | Nhập tâm thu -1, các chỉ số còn lại hợp lệ, nhấn lưu; nhập lại 115 | Không tạo bản ghi sai; giá trị hợp lệ lưu và restore | PASS | functional_journey_test QA-09 |
| F22 | P0 | Sửa số đo đã tồn tại, mở app state lần nữa | Thay đúng ID, không tạo trùng | PASS | expanded_features_test |
| F23 | P1 | Mở form chỉ số khi bàn phím hiện | Footer lưu không bị bàn phím che | PASS | dialog_features_test, dialog_responsive_test |
| F24 | P0 | Chọn nhanh loại khám, nhập lịch hẹn | Ghi lịch hẹn thật trong state; hiển thị lịch | PASS | dialog_features_test |
| F25 | P0 | Tạo lịch nhắc, sửa, xóa; mock bridge | Lập lịch/hủy lịch cũ qua đúng API | PASS (mock) | expanded_features_test |
| F26 | P0 | Nhập cân nặng hợp lệ, chỉnh dữ liệu | Giữ ID khi chỉnh, ngày/đơn vị lưu đúng | PASS | dialog_features_test |
| F27 | P0 | Đặt mục tiêu cá nhân 15; ghi 2 chuyển động; đọc lại state, undo, lưu, xóa có xác nhận | Goal 15; phiên dang dở restore; chỉ 1 chuyển động trong phiên lưu; xóa đúng | PASS | functional_journey_test QA-02 |
| F28 | P0 | Start cơn gò, restore đang chạy, Stop, lưu và xóa | Start được giữ; dừng thành phiên lịch sử; xóa xác nhận | PASS | functional_journey_test QA-03 |
| F29 | P0 | Mở thêm túi, không nhập tên; nhập tên, chọn Cho bé, tick, xóa | Không cho thêm trống; group đúng; checkbox restore; xóa đúng | PASS | functional_journey_test QA-04 |
| F30 | P1 | Thêm việc cần làm, giữ tuần mặc định; hoàn tất, lọc Đã xong, xóa | Tuần đúng, trạng thái/ID chính xác; lọc tìm đúng mục | PASS | functional_journey_test QA-05 |
| F31 | P1 | Thêm mua sắm, chọn Cho mẹ, hoàn tất, lọc và xóa | Danh sách mua sắm độc lập; category và checkbox chính xác | PASS | functional_journey_test QA-06 |
| F32 | P1 | Tạo lịch lặp, check ngày, sửa kế hoạch | Lịch và hoàn thành theo từng ngày độc lập; restore đúng | PASS | routine_reports_test |
| F33 | P1 | Nhập nơi sinh và người đồng hành; lưu, tạo MamaState mới, mở lại | Giá trị chính xác, form nạp dữ liệu đã lưu | PASS | functional_journey_test QA-07 |
| F34 | P0 | Tạo hồ sơ siêu âm/xét nghiệm hợp lệ | Hồ sơ lưu vào nhật ký, dùng cùng ID | PASS | dialog_features_test |
| F35 | P0 | Parse tiền VNĐ/JPY nguyên; số thập phân hợp lệ cho USD; input ngoài định dạng | Tính số nguyên minor units chính xác; loại dữ liệu không hợp lệ | PASS | dialog_features_test |
| F36 | P0 | Thêm chi phí có nhóm và số tiền; sửa model và reset | Lưu đúng tiền, nhóm, currency; ID không trùng | PASS | dialog_features_test |
| F37 | P0 | Mở currency trong form, chọn rồi hủy; mở lại, áp dụng, lưu | Chỉ đổi khi Áp dụng; lưu đúng currency, không tự quy đổi | PASS | mama_dialogs_test |
| F38 | P1 | Tìm bài theo từ khóa; bookmark; đọc lại state | Bài phù hợp, bookmark/đã đọc restore | PASS | expanded_features_test |
| F39 | P1 | Mở tuần 20, chọn tuần 21; vị trí chip | Nội dung đổi và chip được căn giữa | PASS | expanded_features_test, ui_audit_test |
| F40 | P1 | Kiểm kê guide 0–42 tuần & 10 bài; kiểm biểu tượng riêng | Tập nội dung đủ, tài nguyên 3D đã bundle, 78 glyph khác nhau | PASS | expanded_features_test, icon_layout_test |
| F41 | P1 | Mở ghi nhanh/công cụ trên màn hẹp và tìm từ Lịch | 9 hành động và hình khác nhau; công cụ có thể mở | PASS | icon_layout_test |
| F42 | P0 | Chọn English, áp dụng, hủy xác nhận xóa hết; model reset xác nhận | Ngôn ngữ lưu; hủy bảo toàn dữ liệu; reset xóa nội dung người dùng | PASS | mama_dialogs_test, state_test, expanded_features_test |
| F43 | P1 | Splash Lottie bình thường và giảm chuyển động | Vector đúng duration/fps asset; reduce motion hiển thị icon tĩnh | PASS (logic/render) | splash_lottie_test |
| F44 | P0 | Cơn gò đang chạy 13 giờ, thai máy 30 lượt, màn compact chữ lớn | Không RenderFlex overflow khi đang chạy | PASS | ui_audit_test |

## 4. Test case responsive theo màn hình

Mỗi hàng gồm **4 test độc lập**. Tiền điều kiện: màn hình mở đúng route với fixture dữ liệu mẫu (A/B/C) hoặc không có dữ liệu người dùng (D); cuộn đến cuối ListView, kiểm tra ngoại lệ top, giữa và cuối. Kỳ vọng không RenderFlex overflow, exception build/layout hoặc widget bị lỗi khi cuộn. Dữ liệu trống giữ danh sách gợi ý mặc định.

| ID | Màn hình | A: VI 320×568 ×1 | B: VI 390×844 ×1 | C: EN 430×932 ×1.3 | D: EN 390×844 trống |
|---|---|---|---|---|---|
| U01 | Hồ sơ | PASS | PASS | PASS | PASS |
| U02 | Hôm nay | PASS | PASS | PASS | PASS |
| U03 | Lịch | PASS | PASS | PASS | PASS |
| U04 | Công cụ | PASS | PASS | PASS | PASS |
| U05 | Kiến thức | PASS | PASS | PASS | PASS |
| U06 | Cá nhân | PASS | PASS | PASS | PASS |
| U07 | Bé theo tuần | PASS | PASS | PASS | PASS |
| U08 | Chi tiết bài | PASS | PASS | PASS | PASS |
| U09 | Tìm nhật ký | PASS | PASS | PASS | PASS |
| U10 | Nhật ký sức khỏe | PASS | PASS | PASS | PASS |
| U11 | Báo cáo sức khỏe | PASS | PASS | PASS | PASS |
| U12 | Huyết áp/mạch | PASS | PASS | PASS | PASS |
| U13 | Lịch khám | PASS | PASS | PASS | PASS |
| U14 | Đếm cú đạp | PASS | PASS | PASS | PASS |
| U15 | Cơn gò | PASS | PASS | PASS | PASS |
| U16 | Túi đi sinh | PASS | PASS | PASS | PASS |
| U17 | Cân nặng | PASS | PASS | PASS | PASS |
| U18 | Lịch chăm sóc | PASS | PASS | PASS | PASS |
| U19 | Việc cần làm | PASS | PASS | PASS | PASS |
| U20 | Mua sắm | PASS | PASS | PASS | PASS |
| U21 | Kế hoạch sinh | PASS | PASS | PASS | PASS |
| U22 | Hồ sơ khám | PASS | PASS | PASS | PASS |
| U23 | Chi phí | PASS | PASS | PASS | PASS |

U24: onboarding 320×568 + bàn phím 260dp, nhập tên, không exception: PASS.  
U25–26: 2 đồng hồ đang hoạt động, EN 320×568 ×1.3, thời lượng dài, kiểm top và tick lại: PASS.  
U27: tuần 20 được căn giữa; chọn 21 chip tự căn giữa: PASS.

### Form keyboard / dialog
Với từng form, mở sheet, focus ô nhập đầu tiên, bật keyboard giả lập 240dp, xác nhận footer nằm trong 328dp màn hình còn lại, không lỗi layout, đóng sheet không xảy ra lỗi controller. Dùng màn 320×568dp với text ×1.2. 

| ID | Form | VI | EN |
|---|---|---|---|
| D01–02 | Ghi chép | PASS | PASS |
| D03–04 | Lịch khám | PASS | PASS |
| D05–06 | Cân nặng | PASS | PASS |
| D07–08 | Huyết áp/mạch | PASS | PASS |
| D09–10 | Hồ sơ thai kỳ | PASS | PASS |
| D11–12 | Chi phí | PASS | PASS |
| D13–14 | Lịch chăm sóc | PASS | PASS |

Xác nhận xóa được thử riêng ở màn compact với chữ lớn (xem mama_dialogs_test).

## 5. UI review trực quan: phát hiện và sửa

| ID | Mức độ | Phát hiện trước sửa | Điều chỉnh / xác nhận sau sửa |
|---|---|---|---|
| UI01 | P1 | Stock alert/popup/dropdown khác phong cách app | Dialog clay, action sheet, options sheet; nút xóa riêng, nội dung nằm đúng ngữ cảnh |
| UI02 | P1 | Form dài khó thao tác khi keyboard xuất hiện | Header cuộn khi thiếu chiều cao; footer cố định, nút bận và disable khi lưu; 14/14 responsive pass |
| UI03 | P1 | FAB lịch khám, số đo, việc cần làm và mua sắm không đồng bộ; có thể phủ item cuối | Nút gradient toàn chiều rộng, cố định ở đáy, nội dung cuộn riêng |
| UI04 | P1 | Túi đi sinh dành nhiều khoảng trống cho hình | Hình và tiến độ thành một hàng, nút Thêm cố định, nhìn thấy nhiều checklist hơn |
| UI05 | P1 | Tuần đang xem 20 nhưng thanh số khởi đầu ở 0 | Thanh tuần tự căn giữa theo trạng thái, active tím, cuộn 240ms; regression PASS |
| UI06 | P1 | Trạng thái timer đang chạy phát sinh overflow nhỏ ở vòng tròn | Scale down nội dung khi thiếu không gian; test thời gian dài compact text lớn PASS |
| UI07 | P1 | Đổi ngày nhật ký hỏi xác nhận cả khi không thay đổi | Chỉ hỏi khi draft thực sự khác hoặc đổi ngày; regression PASS |
| UI08 | P2 | Đóng sheet và mở editor mới quá nhanh có thể chồng chuyển tiếp / dispose controller | Chờ route.completed; xác nhận mở editor, hủy, xóa, dialog lồng nhau |
| UI09 | P2 | Tương phản hành động tiêu cực không rõ | Nút hủy outlined; xóa gradient đỏ hồng; mô tả đối tượng, thao tác không chỉ dựa màu |
| UI10 | P2 | Menu/currency/language thiếu dấu chọn và thao tác áp dụng | Hàng chọn có dấu check; áp dụng tường minh, không tự quy đổi tiền |

### Đánh giá thẩm mỹ hiện tại
- **Home:** rõ thứ tự tuần thai → ngày dự sinh → ghi nhanh → chăm sóc hôm nay. Hình 3D là điểm nhấn, không phủ lên dữ liệu.
- **Lịch:** 42 ô, màu ngày chọn và dấu bản ghi có chú thích; lọc nhật ký ở tiêu đề. Trên màn nhỏ cần cuộn mới xem phần nhật ký, ưu tiên giữ lịch đầy đủ.
- **Công cụ:** nhóm theo mục đích, 2 cột; vùng bấm rõ, hình khác nhau theo chức năng. 
- **Kiến thức:** có tìm và lọc nhanh, hình theo chủ đề; danh sách bài đồng nhất. 
- **Cá nhân:** thông tin thai kỳ và cài đặt phân cụm; tiết chế icon.
- **Dialog:** nhất quán pastel, góc bo lớn, icon nhận diện, xác nhận rõ; date/time/age wheel dễ nhận diện; no keyboard overlap trong cấu hình đã thử.
- **Còn có thể nâng cấp:** hình bé theo từng tuần hiện vẫn là hình trang trí dùng chung, không phải 43 minh họa phát triển riêng. Hồ sơ và lịch khám với ít dữ liệu sẽ có khoảng trống, có chủ đích để giữ CTA dễ bấm. Cỡ chữ nhỏ ở metadata/caption cần xác nhận trực tiếp trên điện thoại. Không chấm điểm thẩm mỹ tuyệt đối hoặc khẳng định 60/120fps bằng widget test.

## 6. Manual test checklist — pending trên điện thoại thật

| ID | Ưu tiên | Bước test | Kỳ vọng | Trạng thái |
|---|---|---|---|---|
| M01 | P0 | Cài mới APK kế tiếp, cập nhật từ v1.9 có dữ liệu cũ | Không lỗi cài đặt/signing; giữ nguyên hồ sơ, diary, danh sách | Chưa chạy |
| M02 | P0 | Force stop/relaunch, kill tiến trình khi ghi nhật ký, mở lại | Phiên đã lưu giữ nguyên; draft chưa lưu xử lý rõ | Chưa chạy |
| M03 | P0 | Đếm cú đạp và timer đang chạy; background, lock screen, resume sau vài phút | Thời gian tính đúng theo thời gian thực, không nhân bản phiên | Chưa chạy |
| M04 | P0 | Android 13+ bật/từ chối quyền thông báo; lịch nhắc đến hạn | Permission handling đúng, lịch nhắc thực xuất hiện/hủy theo lịch | Chưa chạy |
| M05 | P0 | Sửa giờ/ ngày lịch khám, reboot thiết bị, thay timezone, battery saver | Không nhắc lịch cũ; kiểm tra hành vi OS theo quyền, Doze | Chưa chạy |
| M06 | P1 | Samsung S21 Ultra, mức refresh 60/120Hz; mở/đóng menu, animation splash 10 lần, cuộn wheel nhanh | Không giật đáng kể, không chồng route, đo bằng Flutter DevTools profile | Chưa chạy |
| M07 | P1 | Bàn phím Gboard/Samsung VI/EN, gõ dấu, hide keyboard, back gesture | Footer không che, focus đúng, không mất chữ đã nhập | Chưa chạy |
| M08 | P1 | Xoay ngang, back/home gesture, chế độ 3 nút và gesture, mở keyboard rồi về app | App giữ hướng dọc và ẩn thanh điều hướng theo yêu cầu, thao tác system hợp lệ | Chưa chạy |
| M09 | P1 | Font hệ thống 130%/200%, TalkBack/VoiceOver, dark system, màn hình nhỏ | Đọc được thông tin và hành động; điều hướng label đúng; không mất chức năng | Chưa chạy |
| M10 | P1 | Lưu liên tục, double tap cực nhanh, Storage gần đầy, tái mở | Không duplicate / mất dữ liệu; lỗi lưu được xử lý | Chưa chạy |
| M11 | P1 | Tạo 500–1000 log + nhiều tháng; tìm kiếm, filter, cuộn | Đo memory/FPS/thời gian phản hồi | Chưa chạy |
| M12 | P0 | Review riêng privacy, encryption, backup, data safety trước store release | Dữ liệu nhạy cảm có biện pháp thích hợp; quyền và khai báo đúng | Chưa chạy |
| M13 | P1 | iPhone thật: splash, orientation, safe areas, local notifications | Hành vi iOS tương ứng chức năng được hỗ trợ | Chưa chạy |
| M14 | P1 | Copy nội dung kế hoạch sinh/liên kết; paste ngoài app | Clipboard thực hoạt động và không vô tình chia sẻ riêng tư | Chưa chạy |
| M15 | P0 | Xem từng bài viết và thông điệp sức khỏe với reviewer chuyên môn | Nội dung tham khảo phù hợp, không gây hiểu nhầm chẩn đoán/thay tư vấn chuyên gia | Chưa chạy |

## 7. Bằng chứng và artefact
- `Mama_Journey_Flutter_Dialog_Polish_QA.zip`: mã Flutter cập nhật, test cases thực thi, QA report và logs.
- `Mama_Journey_QA_Core_Preview.png`: 5 tab + hồ sơ/tuần/bài.
- `Mama_Journey_QA_Health_Preview.png`: các công cụ sức khỏe.
- `Mama_Journey_QA_Planning_Preview.png`: các công cụ chuẩn bị.
- `Mama_Journey_QA_Dialogs_Preview.png`: ghi nhanh và các editor.
- `Mama_Journey_QA_Pickers_Preview.png`: dating, picker ngày/giờ/tuổi thai/tiền tệ/ngôn ngữ, menu, xác nhận xóa.

**Kết luận:** tất cả test tự động trong scope đã đạt; còn manual QA, hiệu năng và privacy review. Không phải xác nhận app không có bug hoặc bảo đảm độ chính xác y khoa. 
