# Mamá Journey — Báo cáo cập nhật và kiểm thử
Ngày 20/12/2026 · Source update sau 1.9.0 · Flutter 3.29.3 / Dart 3.7.2

## Phạm vi
- Baby Size ở Home, Tools, Insights/Hành trình; catalog 3 tam cá nguyệt, 37 ảnh 3D thật sự riêng biệt cho 37 tuần có số đo tham khảo, 4 minh họa thai nhi/phôi cách điệu. Tuần 41 so sánh định tính, không gán số; tuần 0–3 và 42 không gán số. Nguồn: https://www.nhs.uk/best-start-in-life/pregnancy/week-by-week-guide-to-pregnancy/ . Từ tuần 20 chuyển sang chiều dài đầu đến gót chân. Các minh họa không phải hình giải phẫu hoặc cá thể hóa.
- Album: chọn ảnh thiết bị, nhập file JPEG riêng, gắn ngày/tuần, 3 nhóm, ghi chú, lọc, chỉnh sửa, ảnh chi tiết zoom, so sánh 2 ảnh bụng bầu khác nhau. Dữ liệu dạng metadata + file JPEG. 300 ảnh tối đa, cạnh dài 1800px, Android và PHPicker iOS hiện đại kiểm tra input tối đa 25MB. Không upload, không sửa ảnh gốc. Ảnh demo chỉ trong test/fixtures, không được đóng gói trong assets app.
- Báo cáo: trục số, marker, chọn/drag mốc, chuỗi null có khoảng trống, không bịa 0, vòng tỷ lệ ghi dữ liệu, bộ lọc, cân nặng dùng trục không nhất thiết bắt đầu từ 0, lịch sử huyết áp/mạch riêng.
- Giữ giao diện màu hồng/lavender, 3D clay, bộ icon line đã có. Không đổi splash; không build APK.

## Kết quả chạy
| Bài kiểm thử | Kết quả |
| --- | --- |
| Toàn bộ flutter test | 189/189 pass (173 cũ + 8 responsive + 8 chức năng mới) |
| Baby Size & photo upgrade tests | 8/8 pass |
| Render thực tế Flutter, 13 màn hình/trạng thái | 1/1 preview test pass |
| Dart static analysis | 0 error, 0 warning, 118 info lint |
| APK / cài máy thật | Chưa build theo yêu cầu |
| Native Android / iOS | Chưa chạy native picker trên thiết bị, iOS không có Xcode |

## Test case riêng
| ID | Kịch bản | Kỳ vọng / kết quả |
| --- | --- | --- |
| BB-01 | 37 asset tuần + 4 giai đoạn | File tồn tại, tên riêng, pass |
| BB-02 | Kiểm tra tuần 4, 12, 20, 40, 41, 42 | Đúng dữ liệu đã đối chiếu; không tạo số khi thiếu |
| BB-03 | Đổi tam cá nguyệt, mở tuần từ catalog | Điều hướng đúng, pass |
| PH-01 | Import mô phỏng qua photo store, lưu JPEG thực, mở lại state | Metadata và file còn, pass |
| PH-02 | Sửa ngày/ghi chú, thay file cũ, xóa ảnh, reset | Tính lại tuần, xóa file cũ/orphan, reset xóa thư mục, pass |
| PH-03 | Tên file nguy hiểm, tuần không hợp lệ, file không tồn tại, file trùng | Bị từ chối, pass |
| PH-04 | Dialog mở/nhập ảnh/chọn nhóm/ghi chú/lưu/lọc nhóm | Pass |
| PH-05 | Đóng dialog sau khi đã chọn ảnh nhưng chưa lưu | File nháp bị xóa, không lưu metadata, pass |
| PH-06 | So sánh 2 ảnh khác nhau, không đưa ảnh siêu âm vào lựa chọn | Pass |
| CH-01 | Chạm mốc có giá trị, null và 0 | Giá trị hiển thị đúng, null là “—”, pass |
| UI-01 | Catalog và album trống, 320×568, 390×844, 430×932 chữ lớn EN, EN empty | Không overflow khi render/cuộn, pass |
| UI-02 | Render populated album, detail, editor, comparison | Native picker mock; file ảnh mẫu được decode thực tế, pass |
| UI-03 | Render Home, tuần 8/20/32, Baby Size, Health Report, chart, Weight, Vitals | Kiểm tra bằng mắt: sửa nền vuông của stage art, font trục và layout các chip; render lại pass |

## Chưa xác minh
- Android picker với quyền URI, ảnh HEIC/EXIF thiết bị thật; Android mất process khi đang chọn ảnh, iOS permission, import trên iPhone.
- Không có bản APK mới, APK 1.9 cũ không chứa cập nhật.
- Không có đồng bộ cloud, xuất ảnh vào gallery, chụp ảnh trực tiếp hoặc khóa album riêng; dữ liệu chỉ trong app và có thể mất khi gỡ app. Không phải kho mã hóa end-to-end.
- Hình ảnh phôi/thai nhi theo 4 giai đoạn, chưa có hình giải phẫu chính xác riêng từng tuần; số liệu giáo dục không thay thế siêu âm/bác sĩ.
- 118 lint mức info chưa dọn; không phải lỗi biên dịch Dart.

Các ảnh screenshot là kết quả render Flutter với dữ liệu giả lập, không phải screenshot từ máy thật.
