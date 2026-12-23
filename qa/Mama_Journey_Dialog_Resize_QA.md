# Mamá Journey 2.2.0 — QA animation dialog tính ngày dự sinh

## Sửa lỗi
- `MamaSheet` có tùy chọn `animateContentSize` (mặc định tắt, không thay đổi dialog khác). Nội suy chiều cao nội dung bên trong chính bề mặt Material vẽ sheet trong 280ms, `easeInOutCubic`, clip khi đang mở rộng, thân form vẫn cuộn được.
- `pregnancy_dating_sheet.dart` bật nội suy cho panel bốn phương pháp. Nút Áp dụng vẫn ở footer; không mở thêm modal. Bỏ qua cả hai AnimatedSize khi hệ thống yêu cầu giảm chuyển động, tránh lỗi RenderAnimatedSize với duration 0 trên Flutter 3.29.
- Không đổi logic tính ngày hoặc cấu trúc dữ liệu.

## Kiểm thử
- 214/214 test tự động pass (bao gồm 3 test mới đo bề mặt thực, thử giảm chuyển động, màn hình nhỏ 320×568 chữ 1.3x và đổi nhanh).
- Kiểm tra riêng 12 test dating và dialog: pass. Tọa độ mép trên khi thu: 102.0 → 116.9 → 191.4 → 230.0 dp; khi mở: 230.0 → 215.1 → 140.6 → 102.0 dp. Footer không đổi tọa độ quá 1dp; chỉ một BottomSheet.
- Analyzer: 0 error, 0 warning, 119 lint/info hiện hữu.
- Preview Flutter 145 frame, 30fps, dài 4.833s; ảnh keyframe đã kiểm tra.
- Chưa cài trên điện thoại thật; hiệu năng theo thiết bị chưa đo. APK release testing sử dụng chữ ký debug đồng nhất với bài build trước; không dùng làm bản phát hành Play Store.
