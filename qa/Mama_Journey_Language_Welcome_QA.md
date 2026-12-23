# Mamá Journey — Language & Welcome
Source update sau APK 2.2.0. Không build APK trong lần cập nhật này.

## Phạm vi
- 8 locale VI, EN, ES, PT, FR, DE, ID, HI; chọn bằng tên bản địa, tìm bằng tên tiếng Anh hoặc mã. Chỉ lưu khi nhấn xác nhận.
- LaunchGate chỉ mở hai màn mới khi chưa hoàn tất; hồ sơ trước đây không bị buộc onboarding lại. Chọn locale hệ thống khi cài mới nếu được hỗ trợ, nếu không EN.
- 530 key dịch cho sáu locale mới (3.180 bản dịch tĩnh), 13 mẫu động số. Bao gồm main navigation, onboarding/Welcome/setup, dating method, custom date/time picker, tool labels, baby size, mood/symptoms và disclaimer.
- Một số màn sâu, nội dung hướng dẫn tuần thai, toàn bộ 48 bài viết và thông báo native vẫn chỉ có VI/EN. Fallback EN có thông báo trong Language và Insights. Chưa thẩm định chuyên môn/bản dịch bởi người bản ngữ.
- Slot adapter `native_language`, `native_welcome`; không tích hợp SDK thật, không gọi ad network. Chỉ render khi adapter trả về creative; 208dp trong nội dung cuộn, CTA không đổi. Giữ placement intro 2, 3 trước đó.

## Kết quả kiểm thử
- 221/221 unit/widget test pass, 7 test mới.
- Language/Welcome cả 8 locale ở 320×568, text scale 1.3: CTA hit-testable, không overflow.
- 8 locale đều mở được dashboard và chuyển 4 tab còn lại ở 390×844.
- Migration boolean English cũ; lưu locale và trạng thái Welcome; tìm kiếm tiếng Anh; chỉ đổi locale khi xác nhận; quay lại Language từ Welcome; resume intro.
- Spanish: dialog dự sinh và picker ngày xác nhận bằng Spanish.
- Ad slot xuất hiện/ẩn đúng placement, footer không dịch khi fill/no-fill.
- 6 ảnh render thật Flutter (VI/ES) kiểm tra trực quan; không thấy chồng lớp, cắt nội dung chính.
- Flutter 3.29.3, Dart 3.7.2; chỉ kiểm thử tự động/screenshot, chưa cài trên máy thật.
