# Mamá Journey — animation em bé theo tuần
Source update sau APK 2.3.0. Không build APK trong lần cập nhật này.

## Giải pháp
- Chỉ bật `animate: true` trên hero của `WeekScreen`. Hai thẻ Baby Size/ảnh thu nhỏ vẫn tĩnh.
- Tái sử dụng bốn ảnh WebP 336×336 hiện có, không thêm texture lớn/asset 3D. `BabyStageMotion` dùng mesh 32×32 cell, 1089 vertex, bốn kênh motion cục bộ, trọng số mềm được tính trước. Chuyển động nhẹ: giai đoạn sớm trôi và nghiêng, giai đoạn phát triển co chân, tay và nghiêng đầu. Không zoom/rotate nguyên ảnh.
- 4,8 giây chuyển động và 1,5 giây nghỉ tự nhiên. CustomPainter chỉ repaint khi cần, dừng khi không còn đủ hiển thị trong viewport, TickerMode tắt, hệ thống giảm chuyển động hoặc app mất foreground. Khi hiển thị lại tự chạy.
- Giữ nguyên 142dp hero và radial mask, không thay đổi kích thước/thông tin của bé, không đổi vị trí thẻ trái cây hoặc tuần.
- Minh họa stylized 2D từ asset 3D có sẵn, không phải model 3D rig thực; không thể dùng để xác định thai máy/sức khỏe thật. Tuần 0–3 ảnh tĩnh.

## Kết quả
- 227/227 unit/widget test pass, gồm 6 test mới (stage mapping, đo pixel, reduced-motion/static/ticker, chuyển tuần và geometry, offscreen, lifecycle và loop nghỉ).
- 126 test targeted trước đó pass.
- Pixel thay đổi có ngưỡng > 12 tổng RGBA tại t≈1,8s trên hình 336×336: early 1339, first 2151, second 7199, third 6578. Vùng viền mẫu (mép trên, trái, phải và dưới) 0 pixel thay đổi đáng kể ở cả bốn stage. Kiểm tra trở về đúng rest pose.
- Test WeekScreen chuyển 27→28 giữ rect hero và vị trí thẻ Baby Size không đổi.
- Analyzer không có error/warning; còn lint/info có sẵn.
- Preview từ Flutter thật: 169 frame, 30fps, 5,633s (780×1688); close-up lấy chính vùng hero từ những frame này (568×568). Kiểm tra trực quan keyframe không có seam/méo hình rõ rệt.
- Chưa chạy trên thiết bị Android thật hoặc benchmark FPS/battery. Không khẳng định animation là mô phỏng y khoa.
