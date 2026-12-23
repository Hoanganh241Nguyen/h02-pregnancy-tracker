# Mamá Journey 2.7.1 — Flutter pregnancy tracker

Flutter pregnancy tracker dành cho Android và iOS (APK Android kiểm thử). Giao diện tiếng Việt mặc định, có tiếng Anh, Material 3, Soft 3D Claymorphism, hồng/lavender cùng hệ thiết kế Period Tracker và bộ minh họa 3D được tạo riêng. Dữ liệu được ghi tại thiết bị, không yêu cầu đăng nhập hay backend.


## Source update sau 2.7.1 — Chuẩn hoá so sánh kích thước bé với kích thước tự nhiên của quả (chưa build APK)

- Chiều dài giữ nguyên theo NHS (đã đối chiếu từng trang tuần 4–40). Loại quả được chọn lại để khớp kích thước thật: tuần 4–19 so chiều dài với cạnh dài nhất của quả; tuần 20–40 so **cân nặng ước tính** (Hadlock 1991, trung vị: 331 g ở tuần 20 → 3,6 kg ở tuần 40) với cân nặng nguyên quả, vì không loại quả thông dụng nào dài 25–51 cm.
- Thay đổi chính: tuần 4 anh túc (~1 mm) → hạt mè; tuần 7/9 ghi rõ "nho nhỏ", "dâu tây nhỏ"; tuần 14 kiwi (≤7,5 cm) → táo; tuần 15 táo → cà chua lớn; tuần 19 cà chua → xoài; tuần 20 chuối (~150 g) → khoai lang; từ tuần 21 dùng xoài, romaine, cần tây, súp lơ, dừa, bí hồ lô, bắp cải, dứa, dưa lưới, dưa mật, dưa hấu nhỏ, bí đỏ theo cân nặng. Bỏ dùng: anh túc, kiwi, chuối, cà rốt, ngô, bí ngòi, dưa chuột, cà tím, tỏi tây, đại hoàng.
- `produceLengthCm` / `produceWeightG` trong `lib/baby_size.dart` ghi khoảng kích thước tự nhiên; test bảo đảm mọi tuần nằm trong khoảng. Card hiện cân nặng làm số chính từ tuần 20, kèm chiều dài đầu–gót.
- Hạn chế: tuần cuối thai kỳ lặp lại dưa/bí đỏ vì bộ hình hiện có ít quả nặng 2–4 kg; muốn đa dạng hơn cần vẽ thêm hình (ví dụ mít nhỏ, bí đao).

## Source update sau 2.7.1 — Chuyển động khi thao tác (chưa build APK)

- `lib/event_motion.dart`: `ClayPop` (pop / hop / tick / shake, chạy một lần mỗi khi `trigger` đổi và `when` đồng ý), `HeartBurst` (tim bay ra rồi mờ), `StaggeredEntrance` (ô hiện lần lượt mỗi lần tab được mở). Tất cả bỏ qua khi bật Giảm chuyển động và luôn về đúng vị trí gốc.
- Đếm cú đạp: bàn chân nhảy + 3 tim mỗi lần bấm "Bé vừa chuyển động" (Hoàn tác thì không), vòng tiến độ chạy dần. Bấm giờ cơn gò: đồng hồ rung tích tắc mỗi giây, vòng ngoài sáng lên/tắt dần khi đang bấm giờ. Túi đi sinh: túi nhảy khi tick, bung 7 tim khi đủ 100%, thanh tiến độ chạy dần.
- Kích thước bé: quả mới rơi xuống và nảy khi đổi tuần (420 ms). Trang chủ: mặt cảm xúc được chạm nảy lên, ly nước nhảy khi +250 ml. Mọi `SoftCard` bấm được lún 3% khi chạm. Màn khóa: chấm PIN lắc ngang khi sai mã hoặc hai lần nhập không khớp.
- `Shell` bọc từng tab của `IndexedStack` trong `TickerMode(enabled: tab đang mở)`: tab ẩn không chạy animation (trước đó ảnh mẹ bầu ở Trang chủ vẫn chuyển động ngầm khi đang ở tab khác).
- Test: `test/event_motion_test.dart` (8 test). Toàn bộ 328 test pass.

## Source update sau 2.7.1 — Chuyển động nhẹ cho ảnh minh họa lớn (chưa build APK)

- `lib/clay_motion.dart` thêm `ClayMotion`: biến dạng lưới 32×32 (cùng kỹ thuật `BabyStageMotion`) cho từng vùng của ảnh clay, cộng nghiêng/nhún toàn ảnh. Công thức: `ClayRig.mother` (thở, nghiêng đầu, tay xoa bụng, tim đập, lá đung đưa), `skinContact` (ru bé, áp má), `heartInHands` (tim đập 2 nhịp), `gentle` (nhún nhẹ), `float` (thẻ nổi trôi).
- Mọi ảnh bắt đầu theo một nhịp chung 6 giây (có độ lệch riêng) và cùng đứng yên ở 0,6 giây cuối mỗi nhịp, nên màn nhiều ảnh vẫn có lúc không vẽ lại. Dừng khi khuất màn hình (< 42%), app ở nền, `TickerMode` tắt hoặc bật Giảm chuyển động; mỗi chu kỳ kết thúc đúng tư thế gốc.
- Áp dụng: Trang chủ (mẹ bầu, qua `ClaySpotlight(animate: true)`), màn chào mừng và 3 trang giới thiệu (ảnh giữa + 2 thẻ nổi lệch nhịp), mamá plus, các màn sau sinh (mẹ ôm bé, cột mốc ngày dự sinh, tâm trạng sau sinh). Ảnh nhỏ, danh sách và công cụ đếm cú đạp giữ nguyên tĩnh.
- Test: `test/clay_motion_test.dart` (5 test). Toàn bộ 320 test pass.

## Source update sau 2.7.1 — Sao lưu, khôi phục và khóa ứng dụng (chưa build APK)

- **Sao lưu dữ liệu** (Cá nhân → Quyền riêng tư): xuất hồ sơ, nhật ký, số đo, lịch hẹn và ảnh kỷ niệm ra một file `.mamabackup` (gzip, mỗi ảnh một dòng để đọc/ghi theo luồng). Người dùng chọn nơi lưu bằng trình chọn tài liệu của hệ thống (Tải xuống, Google Drive…), không cần quyền bộ nhớ.
- **Mật khẩu cho file sao lưu** (mặc định bật): AES-256-CBC + HMAC-SHA256 (encrypt-then-MAC), khóa sinh bằng PBKDF2-HMAC-SHA256 120.000 vòng, cài đặt trong `BackupCrypto.kt` (chạy cả API 24–25). MAC được kiểm tra trước khi giải mã; sai mật khẩu hoặc file bị sửa đều bị từ chối.
- **Khôi phục**: kiểm tra định dạng, phiên bản và dữ liệu trước khi thay thế; nếu lỗi thì dữ liệu hiện tại giữ nguyên. Ảnh được đưa vào thư mục tạm rồi hoán đổi bằng rename. Nhắc lịch hẹn được đặt lại. Có thể khôi phục ngay ở màn thiết lập ban đầu (đổi máy mới).
- **Khóa ứng dụng**: mã PIN 4 số (băm SHA-256 có salt, lưu ở khóa riêng `mama_journey.lock`, không nằm trong file sao lưu), mở bằng vân tay/khuôn mặt qua `BiometricPrompt` (API 29+), tự khóa ngay / sau 1 phút / sau 5 phút, che nội dung khi ở nền. Sai 5 lần thì chờ 30 giây (vẫn giữ sau khi khởi động lại). Quên PIN chỉ có thể xóa dữ liệu rồi khôi phục từ file sao lưu.
- Trình chọn ảnh, file và hộp xin quyền được bọc `AppLock.external` để không tự khóa khi quay lại.
- iOS: chưa có phần native cho sao lưu và vân tay; mục sao lưu tự ẩn. Khóa PIN chạy được trên mọi nền tảng.
- Tương thích Flutter 3.47: `intl ^0.20.3`, Gradle 8.14, AGP 8.11.1, Kotlin 2.2.20, `DialogThemeData`.
- Sửa: trang “Bé theo tuần” hiển thị % tiến trình thai kỳ khớp với trang chủ ở tuần hiện tại.
- Test mới: `test/backup_lock_test.dart` (SHA-256 test vectors, khóa/khóa tạm thời/tự khóa, sao lưu → khôi phục kèm ảnh, file hỏng, màn khóa, bản dịch).
## 2.7.1+19 — Pháo hoa ngày dự sinh

- Khi mở bottom sheet đúng ngày dự sinh, sáu đợt pháo hoa pastel tím, hồng và vàng bay lên, nở và rơi dần trong 3,8 giây, phía sau hình mẹ bầu. Không che text/nút và không phát âm thanh.
- Tự dừng khi kết thúc, khi đóng sheet hoặc nếu bật giảm chuyển động; chế độ tĩnh giữ các đốm sao trang trí. CustomPainter repaint riêng, không thêm dependency.
- Giữ nguyên logic mốc một lần đúng ngày dự sinh và thao tác xác nhận sinh. Không tự xác nhận em bé đã ra đời.
- Giữ applicationId và data v2.7; versionCode 19. Xem qa/fireworks_v271 cho kết quả kiểm thử.

## 2.7.0+18 — Daily retention & quick access

- Home thai kỳ và sau sinh có thẻ Một chút cho hôm nay: gợi ý hành động phù hợp với chế độ hiện tại, ưu tiên check-in nếu chưa có ghi chép; sau ghi chép ưu tiên luân phiên kiến thức, tuần thai/nhật ký, album, lịch chăm sóc, chuẩn bị và câu hỏi khám. Dựa trên ngày lịch địa phương và nội dung có sẵn, không tạo lời khuyên y tế mới.
- Ghi tâm trạng một chạm (5 lựa chọn trước sinh, 4 sau sinh). Lưu bản ghi thật; không thay đổi nội dung nhật ký khác. Thẻ 7 ngày vừa qua dựa trên ghi chép thực tế, không đếm lượt mở, không ép duy trì streak. Các lựa chọn bản địa hóa 8 ngôn ngữ.
- Lời mời bật nhắc hằng ngày chỉ xuất hiện sau khi đã có ghi chép và chưa cấu hình thông báo. Chọn giờ, xác nhận lưu trước khi xin quyền; nút từ chối lưu tại máy và không hiện lại. Không ghi đè tùy chọn đã lưu.
- Deep link Android: 14 thông báo trước sinh và 14 sau sinh gắn với điều hướng nội bộ, đúng nội dung, không phân tích text bản dịch; calendar/appointment và routine cũng có route. Dùng allowlist và kiểm tra chế độ hiện tại; không gửi thông tin sức khỏe ra ngoài. Alarm vẫn inexact và skip nếu mở app trong ngày; không gửi bù.
- Widget Android do user tự thêm ở launcher: hai phím tắt ghi nhanh và hành trình, màu clay tím, icon app; nội dung không hiện dữ liệu cá nhân. Nhãn theo ngôn ngữ hệ thống Android (8 locale); màn bên trong dùng ngôn ngữ app. Không yêu cầu quyền bổ sung. Profile hiển thị version 2.7.0.
- Mô hình dữ liệu cũ tương thích, giữ applicationId và nâng versionCode lên 18. Không tích hợp analytics/FCM/SDK quảng cáo hoặc billing, không kết nối backend. Không thay đổi phiên bản iOS notification: vẫn chưa có native scheduler iOS.
- Xem qa/retention_v27/ cho bằng chứng kiểm thử, preview Flutter và kế hoạch đo retention. Kiểm tra APK trên thiết bị Android thật, widget launcher và nhận/tap notification thật trước khi production. APK thử nghiệm vẫn dùng signing debug, không phải bản ký Play Store.

## APK 2.6.0+17 — Daily engagement and notification brand

- Giữ nội dung daily engagement, UI clay polish và Welcome alignment. Notification daily, chăm sóc và lịch khám chuyển từ icon info Android sang biểu tượng Mamá trắng trong status bar, icon launcher 3D nguyên bản ở nội dung nếu giao diện hệ thống hiển thị large icon, màu nhấn tím.
- Build release thử nghiệm bằng debug keystore đã dùng cho APK 2.5.0, giữ applicationId và tăng version code. Không phải bản ký production Play Store. Android quyết định cách bố trí notification; chưa kiểm tra nhận thông báo trên điện thoại thật.

## Source update sau APK 2.5.0 — Daily engagement notifications

- Daily là opt-in, mặc định 20:00 giờ địa phương cho lịch mới; giữ giờ đã lưu và tùy chọn cũ. Một rule hằng ngày, xoay vòng 14 nội dung cho thai kỳ hoặc 14 cho sau sinh, 8 ngôn ngữ. Không dùng thông tin sức khỏe riêng tư trong nội dung.
- Android: bỏ qua nếu app đang foreground, đã mở trong ngày, đã gửi hôm đó, hoặc alarm trễ quá 60 phút/qua ngày khác. Không gửi bù. Bộ lọc chỉ áp dụng daily engagement, không đổi lịch khám/routine. Native giữ nội dung cục bộ và lịch inexact, không xin exact-alarm. Tap mở lại Mamá (chưa có deep link đến từng công cụ). Kênh daily mới mặc định LOW; kênh cũ giữ lựa chọn hệ thống.
- 289 test Flutter pass; test JVM thuần cho policy (khung giờ, bỏ qua, dedup, ngày địa phương, DST và 14 biến thể) pass; biên dịch Kotlin trực tiếp thành class thành công, không tạo APK. Chưa xác thực gửi thông báo trên điện thoại thật. iOS chưa triển khai local scheduler.
- A/B test/analytics/FCM chưa tích hợp: xem qa/daily_engagement/strategy.md. Không lấy thông tin sức khỏe hoặc giai đoạn thai kỳ để nhắm quảng cáo. 
- Không build APK ở lần sửa này.

## Source update sau APK 2.5.0 — Premium clay UI polish

- Hệ surface: gradient ánh sáng góc trên-trái, viền trắng mỏng, bóng tiếp xúc + bóng mềm; dùng chung cho card, header bottom sheet và ô Welcome. Không sửa chức năng hay dữ liệu.
- Home và dashboard sau sinh: minh họa mẹ và bé trên nền ánh sáng tròn, progress dạng thanh nổi; giữ nguyên thông tin thai kỳ và nhật ký. Calendar: ngày được chọn có chiều sâu. Hành trình bé: ô tuần và progress được đồng bộ với hệ thiết kế, chuyển động em bé đã có vẫn hoạt động.
- Bottom nav: giữ nguyên bộ 78 glyph độc quyền dạng font, ô đang chọn nổi gradient tím, không thay đổi số tab hay điều hướng.
- Công cụ: grid căn theo chiều cao lớn hơn của cùng hàng; không cắt nhãn bằng ellipsis. Tự chuyển một cột khi màn hình hẹp hoặc chữ lớn. Ba chỉ số và các cặp ghi nhanh sau sinh có kích thước đồng đều; ba lợi ích Welcome vẫn bằng nhau.
- 65 asset clay riêng: thêm bình sữa, tã, cân em bé, mỗi hình WebP trong suốt 240×240; áp dụng đúng loại ghi chép ở dashboard, công cụ, nhật ký và editor. Không dùng cân của mẹ cho cân em bé.
- 286 regression tests đều pass. 3 bộ preview thật từ widget Flutter (test/preview_qa.dart, test/preview_postpartum.dart, test/preview_first_run.dart) pass. Kiểm tra riêng grid 8 locale, màn 320dp text scale 1.6, asset decode và điều hướng. Analyzer phạm vi file sửa: 0 error, 0 warning, 39 lint info. Xem qa/clay_polish.
- Không build APK ở lần sửa này. Chưa xác thực trên điện thoại thật; minh họa clay là ảnh kết xuất 3D, không phải mô hình 3D realtime.

## Source update sau APK 2.5.0 — Welcome alignment

- Ba thẻ lợi ích cùng chiều rộng và chiều cao, lấy theo nhãn dài nhất, không giới hạn dòng. Chiều cao tối thiểu 92dp. Biểu tượng căn cùng hàng và chữ căn giữa phần còn lại.
- Header thương hiệu tự thu nhỏ khi không đủ chiều rộng (cỡ chữ trợ năng lớn), không thay đổi thiết kế bình thường.
- Test 72 tổ hợp: 8 locale × 3 chiều rộng (320/390/460dp) × 3 mức chữ (1.0/1.3/2.0); 9 test onboarding/preview đạt. Analyzer không lỗi/cảnh báo ở 2 file sửa/test. Chưa build APK mới.

## Source update sau APK 2.4.0 — Ngày dự sinh, sau sinh và thông báo

- Hiệu ứng mốc dự sinh: bottom sheet minh họa 3D với hạt sao chuyển động, tự mở một lần vào đúng ngày dự sinh theo ngày địa phương. Tôn trọng giảm chuyển động. Mốc ước tính không tự xác nhận sinh; có tùy chọn đang chờ, ẩn mốc, hoặc xác nhận ngày sinh thực tế và tên bé tùy chọn. Không bắt người dùng xem quảng cáo.
- Chế độ sau sinh: bảng Today mẹ & bé, tuổi tính theo ngày sinh, tổng cữ bú/tã/thời lượng ngủ đã ghi trong ngày, 5 loại nhật ký (bú, tã, ngủ, cảm xúc mẹ, cân nặng bé kg/lbs). Thêm/sửa/xóa, lọc loại/ngày, lịch mẹ & bé, album, lịch khám, lịch chăm sóc, bài kiến thức sau sinh. Dữ liệu thai kỳ giữ nguyên; hồ sơ lưu trữ và quay lại chế độ thai kỳ khi xác nhận nhầm. Timer đang dở dừng; cú đạp đã ghi được lưu thành phiên, cơn gò chưa kết thúc không được bịa thời lượng.
- App đồng hành: card gợi ý theo dõi chu kỳ khi sẵn sàng; chưa có ID nên mặc định Sắp có. Khi có ID thật, truyền `--dart-define=PERIOD_TRACKER_ANDROID_PACKAGE=<applicationId>` lúc build. Android sẽ mở Google Play đúng ID, fallback URL https. Không chia sẻ dữ liệu sức khỏe, không tự mở, không tự chuyển người dùng. Không dùng dự đoán chu kỳ làm phương pháp tránh thai sau sinh. Chỉ tích hợp mở cửa hàng Android, iOS chưa hỗ trợ.
- Notification settings: hai công tắc Thông báo (nhắc mở cập nhật/mẹo mỗi ngày; chọn giờ) và Nhắc nhở (lịch khám, lịch chăm sóc đã đặt), lưu tùy chọn riêng, không xóa lịch khi tắt. Xin quyền hệ thống sau khi Save; hiển thị trạng thái quyền; Home bell và Cá nhân; native slot chỉ xuất hiện khi adapter có ad thật, hiện chưa tích hợp SDK. Android local scheduling dùng giờ địa phương, lịch không chính xác tuyệt đối, xử lý thay đổi giờ/khởi động lại; nội dung nhắc chung đổi sang mẹ & bé sau khi xác nhận sinh. Không gửi dữ liệu sức khỏe sang quảng cáo.
- Thêm 103 chuỗi UI mới với bản dịch sáu ngôn ngữ ngoài tiếng Việt/Anh; bài viết gốc VI/EN và một số chuỗi cũ vẫn fallback EN. Các bản dịch chưa được hiệu đính chuyên nghiệp.
- Mục đích ghi chép cá nhân, không đánh giá sức khỏe. Ngày dự sinh chỉ là ước tính: https://www.nhs.uk/best-start-in-life/pregnancy/preparing-for-labour-and-birth/overdue-have-you-gone-past-your-due-date/ . Tham khảo về tránh thai sau sinh: https://www.nhs.uk/baby/support-and-services/sex-and-contraception-after-birth/ .
- Chưa build APK theo yêu cầu, giữ version 2.4.0+15. Xem QA report trong thư mục qa. Không kiểm thử trên thiết bị thật, nhận thông báo thật hoặc store thật.

## Source update sau APK 2.4.0 — kg / lbs

- Nhật ký cân nặng: chọn kg/lbs bằng segmented switch ở màn nhật ký và dialog; nếu nhập số rồi đổi đơn vị, giá trị tự quy đổi; nút dùng số đo gần nhất cũng theo đơn vị đang chọn.
- Lưu giá trị chuẩn kg với độ chính xác số thực và lưu lựa chọn đơn vị riêng. Bản ghi cũ có title kg được đọc tương thích. Không làm tròn lặp khi đổi đơn vị. Lịch sử, thay đổi giai đoạn, biểu đồ, thông tin trong lịch/nhật ký tìm kiếm hiển thị cùng đơn vị. Hủy dialog không đổi preference; lưu hoặc đổi từ màn nhật ký sẽ ghi preference.
- 267/267 regression test pass (8 test mới), 4 ảnh render Flutter; preview + targeted 9/9. Chưa cài trên thiết bị thật. Chưa build APK; version vẫn 2.4.0+15.
- Audit notification hiện tại: Android có nhắc lịch khám một lần với lựa chọn không nhắc/đúng giờ/trước 30 phút/1 giờ/1 ngày. Chưa có màn Notification Settings riêng; chưa có notification lặp nhắc uống nước/vitamin/nhật ký/cân nặng. Nhắc lịch khám là báo thức không chính xác theo thời gian, có thể trễ; chưa QA trên thiết bị thật. Không sửa logic notification trong lần cập nhật này.

## Source update sau APK 2.3.0 — Extra tools & Mamá Plus

- Bốn công cụ mới trong tab Công cụ: Tên cho bé (48 tên gợi ý Việt/quốc tế, tìm không dấu, yêu thích, tên tự thêm); Hỏi bác sĩ (câu hỏi, ghi chú trả lời, đánh dấu đã giải đáp, bộ lọc); Đường huyết (số đo nhập tay, mg/dL hoặc mmol/L, bối cảnh đo, ngày/giờ, ghi chú, lịch sử lọc theo đơn vị); Danh bạ chăm sóc (tên, vai trò, số điện thoại, ghi chú, sao chép số). Thêm/sửa/xóa, xác nhận xóa, dữ liệu lưu local, tương thích hồ sơ cũ và được xóa khi reset.
- Tất cả chuỗi mới và các nhãn công cụ tương ứng có bản dịch trong 8 ngôn ngữ hiện tại; catalog bổ sung 86 khóa. Danh sách tên là gợi ý ngôn ngữ Việt/quốc tế, không phải danh sách tên theo từng quốc gia.
- Mamá Plus: mở từ Cá nhân, hero clay 3D, quyền lợi dự kiến, lựa chọn tháng/năm, đóng/tiếp tục miễn phí, hiển thị giá theo dữ liệu store; xử lý tải, lỗi, khôi phục và kết quả giao dịch qua interface `lib/premium.dart`. **Chưa kết nối SDK IAP, chưa có product ID hoặc entitlement thật, chưa khóa tính năng, chưa loại bỏ quảng cáo.** Mặc định không hiển thị giá, không cho thanh toán, không tự bật Premium; chỉ fixture kiểm thử/render có giá mẫu ghi rõ không thanh toán. Trước khi phát hành thu phí cần cấu hình gói thật, xác minh quyền mua, điều khoản/chính sách, quản lý vòng đời, hủy/khôi phục và quyền lợi Premium.
- 259/259 test regression pass. 12 test chuyên biệt mới, 20 case UI audit mới; test compact 320dp/scale 1.2 ở tám locale; 9 ảnh render Flutter. Analyzer 0 error/warning, 21 info trong lần phân tích cuối. Không kiểm thử điện thoại thật, thanh toán thật hoặc đánh giá lâm sàng; không build APK, giữ version 2.3.0+14.

## Source update sau APK 2.3.0 — Baby animation

- Màn Hành trình của bé: chỉ hero hình bé bật animation, giữ nguyên kích thước 142dp, mask, layout, art gốc và logic chuyển tuần. 4 giai đoạn có rig biến dạng 2D cục bộ riêng (tuần 0–3 chỉ dùng hình tĩnh). Tay, chân, đầu và thân có chuyển động nhẹ tùy giai đoạn; không xoay/zoom nguyên ảnh và không thay hình bằng model 3D mới.
- Chu kỳ 4,8 giây + nghỉ 1,5 giây; loop tự nhiên, dùng `CustomPainter` + mesh texture 32×32, lưu trước các vùng ảnh bị tác động; tránh rebuild widget mỗi frame. Dừng khi ra khỏi viewport, TickerMode tắt, app xuống nền hoặc bật giảm chuyển động. Thumbnail và Baby Size vẫn tĩnh.
- 227/227 unit/widget test pass, 6 test mới; kiểm tra được pixel thay đổi trong vùng bé ở bốn giai đoạn và 0 pixel thay đổi đáng kể ở vùng viền được lấy mẫu; kiểm tra lifecycle, nghỉ, giảm chuyển động, chuyển tuần, kích thước thẻ không nhảy. Preview Flutter thực tế 169 frame, 30fps; chưa đo performance hay chạy trên điện thoại thật.
- Chuyển động minh họa nghệ thuật, không mô phỏng tình trạng/thai máy thật. Chưa build APK: giữ version nguồn 2.3.0+14, nâng version ở lần build tiếp theo.

## Source update sau APK 2.2.0 — Language & Welcome

- 8 ngôn ngữ: VI, EN, ES, PT, FR, DE, ID, HI. Lựa chọn ổn định theo mã ISO, lưu tại thiết bị, tương thích dữ liệu cũ. Cài mới đề xuất locale hệ thống (fallback EN). Đổi ngôn ngữ trong Settings hoặc onboarding.
- Flow mới Splash → Language → Welcome → giới thiệu 3 màn → thiết lập thai kỳ. Hồ sơ cũ vẫn mở thẳng Home. Welcome có hero clay, tính năng chính và CTA riêng; Language có tìm kiếm tên bản địa/tiếng Anh, xác nhận, bỏ qua thay đổi khi thoát.
- 530 key dịch offline sang sáu ngôn ngữ mới, kèm 13 mẫu số động, locale Material, tháng/ngày picker, tên Baby Size, triệu chứng và điều khoản miễn trừ. Nội dung giáo dục gốc VI/EN, một số thông tin và nhãn sâu vẫn fallback EN; màn Language và Insights thông báo rõ. Bản dịch do AI soạn, chưa được hiệu đính bởi biên dịch viên và chuyên gia y tế.
- Thêm adapter slot `native_language` và `native_welcome`; không SDK/ad unit/quảng cáo thật. Slot ẩn nếu chưa cấp creative; footer độc lập.
- 221/221 test pass; 7 test mới gồm 8 locale, 320×568 chữ 1.3×, migration, lưu lựa chọn, date picker, no-fill, dashboard. 6 screenshot render Flutter. Bản này đã build APK v2.3.0+14 ở lần yêu cầu trước.

## 2.2.0+13 — Animation đổi phương pháp tính dự sinh

- Animate chính phần Material vẽ bottom sheet, 280ms với `Curves.easeInOutCubic`. Khi đổi giữa bốn cách tính, mép trên chuyển động theo kích thước nội dung, footer Apply giữ vị trí. Không mở thêm route.
- Bỏ qua nội suy nếu hệ thống bật giảm chuyển động; hỗ trợ màn hình nhỏ, chữ lớn và thao tác đổi nhanh.
- 214/214 widget/unit test pass, 0 lỗi và 0 warning analyzer (119 lint/info). Preview quay trực tiếp từ Flutter ở 30fps. APK versionName 2.2.0 / versionCode 13; chưa cài thử trên thiết bị thật.

## Source update sau APK 2.0.0 — Onboarding và sửa dialog

- 3 màn giới thiệu với minh họa 3D có sẵn, 2 native placement: `native_onboarding_2` và `native_onboarding_3`. Bỏ qua, quay lại, VI/EN, cờ hoàn tất intro lưu tại thiết bị. Không hiện lại với hồ sơ đã tạo.
- `lib/onboarding_ads.dart` là adapter slot, không phải SDK quảng cáo. Đọc qa/Mama_Journey_Onboarding_QA.md để kết nối SDK sau. Không ad unit/creative thật; slot ẩn nếu không có quảng cáo. Footer luôn khả dụng, không quảng cáo trên form hoặc picker.
- Sửa chồng modal trong tính ngày dự sinh: method/date/age là các panel bên trong cùng một route. Back trở về panel trước, không xếp chồng barrier, chống tap nhanh, sửa trong onboarding lẫn chỉnh hồ sơ.
- 211/211 test pass; 0 error/warning; 119 lint/info riêng biệt. 10 trạng thái render Flutter. Giữ version 2.0.0+11, chưa build APK của bản cập nhật này. APK v2.0 trước đó không chứa các thay đổi mới này.

## Source update sau 1.9.0 — Thư viện bài viết & miễn trừ trách nhiệm

- Thư viện tăng từ 10 lên 48 bài Việt–Anh, 8 chủ đề và 28 icon clay mới. Mỗi bài có hình riêng, nội dung, nguồn HTTPS NHS/CDC/MedlinePlus, thời gian đọc ước tính, giai đoạn, bài liên quan. Giữ ID các bài cũ và trạng thái đã lưu/đã đọc.
- Tìm kiếm hỗ trợ tiếng Việt có dấu/không dấu và tiếng Anh; các bộ lọc chủ đề, giai đoạn và trạng thái đọc/lưu có thể kết hợp. Home đề xuất bài theo tuần thai và ưu tiên chưa đọc.
- Miễn trừ trách nhiệm y tế được mở từ onboarding, thư viện, bài viết, Công cụ và Cá nhân. Nêu rõ ứng dụng không phải thiết bị y tế, không chẩn đoán, điều trị, chữa khỏi hay phòng ngừa bệnh, không thay thế chuyên gia y tế và không phải dịch vụ cấp cứu. Các bài có cảnh báo quan trọng có thông báo riêng.
- Nội dung gốc tổng hợp từ nguồn sức khỏe công cộng, chưa được chuyên gia sản khoa thẩm định. Nguồn có thể sao chép để đối chiếu. Mẫu miễn trừ cho mô tả Google Play được đính kèm ở qa/Mama_Journey_Store_Disclaimer.md; cần hoàn tất các nghĩa vụ khai báo/quyền riêng tư và rà soát trước khi phát hành.
- 202/202 kiểm thử tự động pass; phân tích Dart không lỗi/warning, 119 lint/info. 10 ảnh render từ Flutter đã được rà soát. Báo cáo và log trong qa/. Chưa kiểm thử trực tiếp trên thiết bị, không build APK và giữ version 1.9.0+10.

## Source update sau 1.9.0 — Baby Size, Photo Album và báo cáo

- Baby Size: so sánh 37 loại củ/quả/hạt theo tuần 4–40, 4 hình phôi/thai nhi cách điệu theo giai đoạn, danh mục 3 tam cá nguyệt. Tuần 41 chỉ có so sánh, tuần 0–3 và 42 không gán kích thước số. Số tham khảo lấy từ NHS Best Start in Life, không phải số đo cá nhân hoặc công cụ đánh giá sức khỏe.
- Photo Album: nhập ảnh từ bộ chọn ảnh hệ thống, lưu file JPEG riêng của ứng dụng (không upload), lọc theo nhóm/tuần, ghi chú, ngày chụp, sửa/xóa, phóng to, so sánh hai ảnh bụng bầu. Tuần được tính theo hồ sơ thai kỳ tại thời điểm lưu. Giới hạn 300 ảnh, cạnh dài tối đa 1800 px; ảnh gốc trong thư viện không bị sửa hoặc xóa. Native Android/iOS mới cần xác nhận trên thiết bị thật.
- Báo cáo: biểu đồ chạm/kéo xem số đo, không điền số 0 cho ngày bỏ trống, các mốc thời gian và bộ lọc; cân nặng và huyết áp/mạch sử dụng dữ liệu đã ghi, không gắn nhãn chẩn đoán.
- Gói cập nhật chỉ chứa source code, không tạo APK. Các ảnh trong test/fixtures là ảnh AI giả lập phục vụ QA, không đi kèm asset sản phẩm.

## Chạy trong Android Studio / Cursor

Yêu cầu: Flutter stable từ 3.24 (Dart 3.5) trở lên; đã kiểm tra bằng Flutter 3.29.3 / Dart 3.7.2; Android SDK hoặc Xcode (iOS chỉ chạy/build trên macOS). Kiểm tra bằng `flutter doctor -v`.

Gói này chứa mã Dart, assets, pubspec.lock, native scaffold Android/iOS, hai script bootstrap và test. Android dùng compile SDK 35 và NDK 27.0.12077973. Bootstrap giữ nguyên native project rồi cài dependency và tạo launcher icon.

**Windows (PowerShell):**

```powershell
cd mama_journey
powershell -ExecutionPolicy Bypass -File .\bootstrap.ps1
flutter run
```

**macOS / Linux:**

```bash
cd mama_journey
chmod +x bootstrap.sh
./bootstrap.sh
flutter run
```

Mở thư mục mama_journey trong IDE sau bước bootstrap, chọn thiết bị và Run. Script không ghi đè các thư mục Android/iOS đã tồn tại. Có thể tự tạo native project bằng Flutter nếu cần; không dùng file test mặc định của project mới vì ứng dụng này dùng MamaApp thay vì MyApp.

## Kiểm thử và build

```bash
flutter analyze
flutter test
flutter build apk --release
flutter build appbundle --release
```

APK: build/app/outputs/flutter-apk/app-release.apk

AAB: build/app/outputs/bundle/release/app-release.aab

iOS trên macOS: `flutter build ios` (cấu hình signing và Bundle Identifier trên Xcode).

Package name mặc định từ scaffold: com.mitora.mama_journey. Đổi trước khi phát hành nếu cần. Script tạo launcher icon từ assets/images/app_icon.png bằng flutter_launcher_icons.

## Dialog polish & QA (source sau v1.9.0, chưa build APK)

- Đổi stock AlertDialog, popup và dropdown do app quản lý sang `lib/mama_dialogs.dart`: xác nhận an toàn, menu thao tác, picker lựa chọn. Sheet chung hỗ trợ bàn phím, reduced motion, animation đóng/mở 300/215ms, chờ route hoàn thành trước khi mở sheet tiếp theo.
- Nút gradient cố định ở các trang lịch khám, huyết áp, checklist/túi/mua sắm; thẻ túi gọn hơn; thanh tuần tự căn giữa; sửa overflow đồng hồ cơn gò trong trạng thái chạy. Nhắc đổi ngày nhật ký chỉ khi draft có sửa chưa lưu.
- 173/173 test tự động qua trong một lượt chạy (48 regression, 6 dialog, 9 hành trình, 96 UI audit, 14 keyboard-responsive). `flutter analyze --no-pub --no-fatal-infos`: không lỗi/warning, còn 93 lint/info.
- Đã render 39 ảnh Flutter thật từ fixture dữ liệu mẫu, gồm 23 màn và 16 sheet/dialog. `flutter test --no-pub test/preview_qa.dart` tạo ảnh. QA report và logs trong `qa/`. Chưa chạy trên thiết bị Android/iOS thật, chưa đo FPS và chưa kiểm thử OS notification thực. Các mẫu dữ liệu trong test không phải dữ liệu người dùng.
- Không thay package, version hoặc ký APK. APK v1.9 trước đó không chứa các thay đổi trong source này.

## Nâng cấp thiết lập ngày dự sinh (source sau v1.9.0, chưa build APK)

- Onboarding và hồ sơ dùng chung bottom sheet tính ngày dự sinh, giữ nguyên custom date picker của Mamá. Mặc định chọn kỳ kinh cuối; có thêm ngày dự sinh đã biết, ngày thụ thai ước tính, tuổi thai (tuần + ngày) tại ngày đánh giá. Có preview ngày dự sinh và tuổi thai hiện tại, không ghi dữ liệu cho đến khi áp dụng rồi lưu hồ sơ.
- LMP: ngày đầu kỳ kinh cuối + 280 ngày + (độ dài chu kỳ đều − 28), cho chỉnh 20–44 ngày. Ngày thụ thai (không phải ngày quan hệ): +266 ngày. Tuổi thai đã biết: ngày đánh giá + 280 − số ngày tuổi thai. Tính theo ngày lịch và hỗ trợ năm nhuận; ngày tham chiếu không nằm trong tương lai, ngày dự sinh mới phải trong phạm vi ứng dụng theo dõi (hôm nay − 42 đến hôm nay + 280 ngày).
- Ngày dự sinh chỉ là ước tính; ưu tiên ngày bác sĩ cung cấp, nhất là chu kỳ kinh không đều hoặc IVF. Nguồn: [NHS Due date calculator](https://www.nhs.uk/pregnancy/finding-out/due-date-calculator/), [MSD Manual – Gestational Age](https://www.msdmanuals.com/professional/pediatrics/perinatal-problems/gestational-age).
- Lưu phương pháp, ngày tham chiếu và thông số; dữ liệu v1.9/cũ hơn được chuyển sang phương pháp ngày dự sinh đã biết, không đổi ngày dự sinh. Tất cả tab tiếp tục lấy tuổi thai từ cùng ngày dự sinh đã lưu. Giữ phiên bản 1.9.0+10 trong source đến khi người dùng yêu cầu build mới.

## Bản v1.9.0 — nâng cấp picker, lịch chăm sóc và bố cục hệ thống

- Khóa màn hình hướng dọc trong Flutter, Android Manifest và iOS Info.plist; iPad bật chế độ full-screen. Thanh điều hướng **hệ thống Android** ẩn bằng WindowInsetsControllerCompat; status bar và 5 tab của app vẫn hiển thị. Hệ thống có thể hiện lại thanh điều hướng tạm thời khi vuốt cạnh màn hình hoặc mở bàn phím.
- Picker ngày/giờ thiết kế riêng: bottom sheet pastel, lịch 6 hàng, chọn nhanh tháng/năm, vuốt đổi tháng, ngày hôm nay và ngày đã chọn khác nhau, giới hạn hợp lệ theo từng form; wheel giờ/phút 24h. Dùng nhất quán trong hồ sơ, lịch khám, nhật ký, cân nặng, các form bổ sung và báo cáo.
- Lịch chăm sóc cá nhân: tạo/sửa/xóa thói quen, giờ dự kiến, ngày lặp theo thứ trong tuần, ghi chú, đánh dấu hoàn thành từng ngày, tiến độ. Tích hợp Home, Công cụ, Lịch và Báo cáo. Lưu tại thiết bị, giữ lịch sử khi chỉnh sửa; chưa tạo thông báo hệ thống tự động cho thói quen. Nhắc lịch khám hiện có vẫn được giữ.
- Báo cáo sức khỏe theo 7/30/90 ngày: chuyển khoảng thời gian, chọn ngày kết thúc, số ngày có ghi, số lần hoàn thành thói quen, số lần ghi cân nặng và huyết áp/mạch, tâm trạng, nước/giấc ngủ/vận động, triệu chứng và lịch sử chỉnh sửa/xóa nhật ký. Chỉ tính trung bình trên ngày có dữ liệu; không diễn giải hay chẩn đoán y khoa.
- 41 bài kiểm thử Flutter tự động đã qua (bao gồm picker, ghi lịch lặp, báo cáo và màn hình hẹp 320dp); 8 trạng thái UI render ở 390×844dp. Đã build APK release v1.9.0+10, ký debug cùng chứng thư v1.8.0. Chưa xác nhận hành vi thanh hệ thống trên thiết bị thật.

## Brand Splash Animation (v1.8.0)

- Thay toàn bộ animation ảnh nhân vật bằng Lottie vector tự thiết kế, 60fps: đường nét trái tim hình thành, hai hình tròn và nét cong tạo biểu tượng mẹ ôm bé, điểm sáng xuất hiện rồi chuyển mờ sang launcher icon tĩnh. Không chuyển động tay, khung hình ảnh hoặc biến dạng hình người.
- Tổng thời gian animation 3,3 giây (Lottie 2,4 giây). Tôn trọng Reduce Motion, nếu tải asset lỗi thì hiện icon tĩnh và vào app nhanh. File JSON khoảng 9,5KB, không nhúng ảnh hoặc sprite.
- Bỏ các khung WebP và JSON cũ khỏi source/asset bundle mới. Source và pose cũ vẫn còn trong bản ZIP trước để tham khảo. Giữ icon app, hình minh họa 3D trong các tab và toàn bộ 78 line icons.
- Tái tạo vector bằng `python3 tools/generate_brand_splash.py` (Python chuẩn, không cần thư viện bên ngoài); kiểm thử bằng `flutter test`. Preview video 60fps được render trực tiếp từ widget Flutter. 34 kiểm thử qua ở bản v1.8.0; đã tạo APK thử nghiệm, chưa chạy trên thiết bị thật.

## Mamá Signature Line Icons (v1.8.0)

- 78 glyph vector gốc, lưới 24×24, nét bo tròn khoảng 1.85dp, 5 cặp biểu tượng navbar outline/filled. Chi tiết trái tim có chọn lọc, không dùng cho thao tác cần nhận diện quen thuộc.
- Font `assets/fonts/MamaJourneyIcons.ttf` (khoảng 23KB), lớp `lib/mama_icons.dart`: dùng `Icon(MamaIcons.settings, color: purple, size: 24)` như IconData chuẩn Flutter. Hỗ trợ theme, RTL cho mũi tên, và codepoint cố định.
- Áp dụng vào navbar, cài đặt, toolbar, menu, dialog và các thao tác do app khai báo. Một số control nội bộ framework vẫn dùng icon Material mặc định. Minh họa 3D vẫn giữ nguyên.
- Có thể tái tạo bộ SVG, PNG và font bằng `python3 design/line_icons/generate.py` với Inkscape, fonttools, svgpathtools; không chạy lệnh build APK.
- Không đổi versionName/versionCode. Không thay logic lưu dữ liệu. 33 kiểm thử tự động đã qua; preview render bằng widget test. Chưa kiểm thử trực tiếp trên thiết bị.

## Bản v1.7 — icon và bố cục

- 22 hình clay 3D tạo mới và 9 hình gốc tách riêng, tổng cộng 31 file WebP trong suốt trong assets/images/icons/; mỗi chức năng có hình riêng. Dùng lại icon có chủ đích khi mở cùng chức năng. Mười bài viết có hình theo chủ đề riêng.
- Home ưu tiên tuần thai, ngày dự sinh trong cùng thẻ, ghi nhanh, nhật ký sức khỏe, nước, lịch khám, bé theo tuần; các shortcut chuẩn bị sinh và công cụ ít dùng nằm bên dưới.
- Lịch giữ lưới 42 ô, đưa tìm kiếm lên header, chú thích ngày có ghi chép.
- Công cụ dùng lưới hai cột, gom theo Theo dõi sức khỏe / Theo dõi bé / Chuẩn bị sinh. Khi màn hình rất hẹp hoặc chữ lớn dùng một cột.
- Kiến thức ưu tiên tìm kiếm và bộ lọc; mỗi bài có icon theo nội dung; thẻ tuần thai chỉ xuất hiện khi không lọc.
- Cá nhân mở sửa hồ sơ từ thẻ thông tin, gộp ngày dự sinh với hồ sơ.
- Tham khảo nhóm tính năng công khai từ Pregnancy+, BabyCenter, What to Expect và nguyên tắc điều hướng Android Material. Không sao chép giao diện của các ứng dụng này.
- 32 kiểm thử tự động, bao gồm 31 đường dẫn asset, 10 icon bài viết riêng, 9 action ghi nhanh, các tab tại 320dp; render thêm 7 trạng thái UI ở 390x844dp. Chưa kiểm thử trên điện thoại thật.

## Tính năng mới v1.6

- Thiết kế lại các form nhật ký, lịch hẹn, huyết áp/mạch, cân nặng, mục tiêu ghi cú đạp, túi đi sinh, checklist/mua sắm, chọn ngôn ngữ: màn bottom sheet dùng chung, minh họa clay 3D, chips chọn nhanh, trường dữ liệu phân nhóm, nút lưu cố định và vùng nội dung cuộn khi bàn phím mở.
- Ghi nhanh 9 tác vụ trên Home; mở trực tiếp đúng editor/công cụ.
- Hồ sơ siêu âm/xét nghiệm: ghi tên, nơi khám, ngày và ghi chú do người dùng nhập; lọc/tìm, sửa, xóa, sao chép; bản ghi đồng bộ với lịch/nhật ký nội bộ, không diễn giải dữ liệu y khoa.
- Chi phí thai kỳ: nhập, sửa, xóa khoản chi, ngày, nhóm, ghi chú; thống kê theo tháng/tất cả thời gian, biểu đồ nhóm. VND, USD, EUR, GBP, INR, JPY được cộng riêng, không quy đổi. Số tiền được lưu theo đơn vị nhỏ nhất bằng số nguyên.
- Sửa cân nặng bằng editor chuyên biệt (không chuyển loại nhật ký), thêm ghi chú; lịch hẹn có mẫu tên và lựa chọn nhắc dạng chip; todo có tuần dự kiến chọn được; huyết áp/mạch có ngày và giờ.
- Dữ liệu mới tiếp tục được lưu trong SharedPreferences, đọc tương thích dữ liệu v1.5 và cũ hơn. Không có đồng bộ hoặc mã hóa riêng cho dữ liệu nhạy cảm; cần nâng cấp trước phát hành production.

## Tính năng từ v1.5
- Thai kỳ tuần 0–42, nội dung theo giai đoạn và 43 gợi ý theo tuần.
- Nhật ký sức khỏe hàng ngày: tâm trạng, triệu chứng, nước, giấc ngủ, vận động; lịch sử và biểu đồ 7 ngày.
- Ghi huyết áp và mạch, lịch khám có giờ/địa điểm và nhắc Android, kế hoạch sinh, todo, danh sách mua sắm, 10 bài tham khảo có nguồn và bookmark.
- Nhắc hẹn Android cục bộ qua AlarmManager inexact, cần quyền thông báo; có khôi phục sau khởi động lại. Có thể đến muộn do pin/hệ thống. Chưa kiểm tra việc báo chuông trên thiết bị thật, chưa có cầu nối iOS.
- Kiểm thử dữ liệu cũ, CRUD và UI.

## Tính năng cơ bản

- Splash Flutter 3,3 giây: vector Lottie nhận diện thương hiệu, launcher icon tĩnh ở cuối; giảm chuyển động và fallback khi tải asset lỗi. Splash native hệ điều hành vẫn là màn tĩnh.
- Design system sử dụng 31 hình minh họa 3D độc lập có alpha, cùng icon ứng dụng và nhân vật gốc.

- Onboarding nhập tên tùy chọn, ngày dự sinh; chỉnh hồ sơ sau đó.
- Home: tuần/ngày thai, số ngày tới dự sinh, thanh tiến trình, nhật ký hôm nay, công cụ nhanh.
- Lịch 6 hàng / 42 ô, chuyển tháng bằng vuốt hoặc nút, về hôm nay, đánh dấu dự sinh và ngày có dữ liệu.
- Nhật ký: thêm/sửa/xóa mục lịch hẹn, thuốc (chỉ ghi tên/note, không có hướng dẫn liều), nhật ký và ghi chú.
- Đếm chuyển động thai: thêm, hoàn tác, mục tiêu ghi chép tùy chỉnh, lưu lịch sử phiên.
- Bấm giờ cơn gò: bắt đầu/dừng, lưu thời lượng và khoảng cách giữa các thời điểm bắt đầu; phục hồi phiên đang chạy sau khi đóng ứng dụng.
- Danh sách túi đi sinh: danh mục mẹ/bé/khác; tick, thêm, xóa; tiến độ tự tính.
- Nhật ký cân nặng: nhập kg và ngày, lịch sử, xóa.
- Đổi Việt/Anh, xóa dữ liệu có xác nhận.

## Cấu trúc

```
lib/
  main.dart                # App, locale, tab navigation
  state.dart               # ChangeNotifier, models, JSON persistence, date logic
  theme.dart               # tokens, Material 3, reusable components
  screens/
    home.dart              # dashboard
    calendar.dart          # calendar, diary editor
    tools.dart             # kicks, contractions, bag, weight
    profile.dart           # onboarding and settings
    splash.dart            # vector brand animation → static app icon
assets/images/baby.png     # original decorative AI-generated illustration
assets/images/clay_atlas.png # 9 original 3D sprite illustrations
assets/images/app_icon.png # original character-themed launcher icon
assets/animations/mama_brand_intro.json # original all-vector Lottie
tools/generate_brand_splash.py # pure Python composition generator
test/                      # state and basic widget tests
android/                   # native Android project and icon
ios/                       # native iOS project and icon
design/                    # concept board and splash preview
```

## Lưu ý kỹ thuật và an toàn

- Đã chạy 32 kiểm thử state/widget/animation, bao gồm form mới, nhập liệu, tương thích dữ liệu cũ, số tiền theo loại tiền và bố cục khi bàn phím bật; tất cả đã qua. Đã render riêng 9 màn hình/form v1.6 ở kích thước 390×844 dp. APK build release ký debug để cài thử; chưa cài trên điện thoại thật.
- Các HTML trong design/ là concept cũ để tham khảo. Splash hiện tại nằm tại lib/screens/splash.dart và assets/animations/mama_brand_intro.json với source generator tools/generate_brand_splash.py. Không cần kết nối mạng hoặc Rive runtime.
- Tuần thai được ước tính bằng cách tính lùi 280 ngày từ ngày dự sinh do người dùng cung cấp. Tham chiếu: https://my.clevelandclinic.org/health/body/pregnancy và https://www.acog.org/womens-health/faqs/how-your-fetus-grows-during-pregnancy. Hình em bé mang tính trang trí, không thể hiện kích thước hay phát triển của tuần thai.
- Không đưa ra chẩn đoán, ngưỡng an toàn về cơn gò/chuyển động, cảnh báo bất thường, tư vấn thuốc hay dinh dưỡng.
- SharedPreferences là lưu trữ cục bộ, **không mã hóa**. Android bootstrap đặt allowBackup=false; bản build thực tế cần kiểm tra chính sách backup trên từng hệ điều hành, kể cả iOS. Không quảng cáo đây là lưu trữ y tế bảo mật. Trước bản production nên dùng mã hóa dữ liệu và review privacy/data safety.
- Chưa tích hợp Firebase, AdMob/MAX, đồng bộ, mã hóa dữ liệu riêng, tải ảnh/file kết quả khám hoặc luồng sau sinh. Hồ sơ y tế chỉ là ghi chép cá nhân.
