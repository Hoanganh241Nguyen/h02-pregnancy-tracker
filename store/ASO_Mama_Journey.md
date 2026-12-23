# Mamá Journey: ASO cho Google Play (thị trường Việt Nam)

Ngày nghiên cứu: 22/12/2026. Thị trường chính: Việt Nam (vi-VN), phụ: tiếng Anh.

## 1. Bộ tài sản trong thư mục `store/`

| File | Dùng ở đâu | Thông số |
|---|---|---|
| `screenshots_vi/01…08_*.png` | Ảnh chụp màn hình điện thoại | 1080×1920 (9:16), PNG 24-bit, 8 ảnh (mức tối đa) |
| `feature_graphic_1024x500.png` | Ảnh nổi bật (feature graphic) | 1024×500, không alpha |
| `video/mama_promo_1920x1080.mp4` | Video quảng bá: tải lên YouTube rồi dán URL vào Play Console | 23 giây, ngang, H.264 |
| `video/mama_promo_1080x1920.mp4` | Bản dọc cho Shorts, TikTok, Reels và quảng cáo UA | 23 giây, dọc |
| `listing_vi.txt`, `listing_en.txt` | Tiêu đề, mô tả ngắn, mô tả đầy đủ | Đã kiểm tra giới hạn 30, 80 và 4000 ký tự |

Toàn bộ ảnh và video được quay từ app thật với dữ liệu mẫu: mẹ tên Linh, tuần 24, 4 ảnh album. Không dùng ảnh dựng.

### Thứ tự ảnh và lý do

Phần lớn người dùng chỉ xem 2–3 ảnh đầu, nên ba ảnh đầu phải trả lời ngay nhu cầu tìm kiếm số 1, "theo dõi thai kỳ":

1. **Theo dõi thai kỳ từng tuần** (Home: tuần 24, ngày dự sinh): khớp trực tiếp với từ khóa chính.
2. **Bé đang lớn ra sao tuần này?** (trang tuần của bé)
3. **Hôm nay bé to bằng quả gì?**: hook cảm xúc mà các đối thủ lớn đều dùng.
4. **Đếm cử động thai thật dễ**: từ khóa "đếm cử động thai / đếm thai máy".
5. **Bấm giờ cơn gò**
6. **Lịch khám thai & nhắc hẹn**: từ khóa "lịch khám thai".
7. **Album bụng bầu**
8. **Nhật ký riêng tư của mẹ** (PIN, không tài khoản): điểm khác biệt so với đối thủ.

### Video (23 giây)

Cảnh trong video: mở khóa PIN → trang chủ (ảnh mẹ bầu chuyển động) → tuần 24 → danh sách kích thước → đếm cú đạp → album → end card.

Khi đăng YouTube, Google Play yêu cầu:
- để chế độ Công khai hoặc Không công khai;
- tắt quảng cáo;
- không bật giới hạn độ tuổi.

## 2. Nguồn dữ liệu và phương pháp

Dữ liệu trả phí (Sensor Tower, AppTweak, data.ai/Appfigures Pro) cần tài khoản của bạn nên **chưa được dùng**. Thay vào đó, nghiên cứu dựa trên các nguồn công khai mà dân UA/ASO vẫn dùng để kiểm tra chéo:

- **Google Autocomplete (vi-VN)**: tín hiệu nhu cầu tìm kiếm thật, cùng thuật toán gợi ý với ô tìm kiếm trên Play.
- **Trang kết quả tìm kiếm Google Play VN** cho "theo dõi thai kỳ": thứ hạng, lượt cài, điểm đánh giá, số ảnh, có video hay không, mô tả ngắn của top đối thủ.
- **Hướng dẫn chính thức của Google Play**:
  - [Thông số tài sản đồ họa](https://support.google.com/googleplay/android-developer/answer/9866151)
  - [Chính sách metadata](https://support.google.com/googleplay/android-developer/answer/9898842)
  - [Best practice cho store listing](https://support.google.com/googleplay/android-developer/answer/13393723)
  - [Android Developers Blog (04/2021) về preview assets](https://android-developers.googleblog.com/2021/04/updated-guidance-to-improve-your-app.html)
- **Blog chuyên môn ASO**:
  - AppTweak: best practice cho screenshot, nghiên cứu từ khóa trên Play
  - Appfigures: tối ưu creative
  - AppGoblin: dữ liệu từ khóa nhóm pregnancy

## 3. Đối thủ (Play VN, từ khóa "theo dõi thai kỳ")

| App | Lượt cài | Điểm | Số ảnh | Video | Từ khóa trong mô tả ngắn |
|---|---|---|---|---|---|
| Pregnancy+ (hp.pregnancy.lite) | 50Tr+ | 4,9 | 18 | Có | thương hiệu, 100 triệu mẹ |
| BabyCenter | 10Tr+ | 4,9 | 24 | Có | phát triển theo từng tuần |
| easymobs "Theo dõi thai kỳ: Mẹ bầu và bé" | 10Tr+ | 4,9 | 8 | Có | ngày dự sinh, đếm thai máy, cơn gò |
| amma "Theo Dõi Thai Kỳ: Cho Mẹ Bầu" | 10Tr+ | 4,7 | 21 | Có | phát triển của bé, gợi ý mỗi ngày |
| wachanga "Trợ lý mẹ bầu" | 10Tr+ | 4,4 | 4 | Có | lịch tính ngày mang thai, nhật ký |
| babyinside "Theo dõi thai kỳ cho mẹ bầu" | 1Tr+ | 4,7 | 5 | Có | tuổi thai, tính ngày dự sinh |
| Cẩm Nang Bà Bầu | 500N+ | 4,2 | 5 | Không | |
| Akamama | 50N+ | 4,9 | 8 | Không | bé lớn đến đâu, thai giáo, cân nặng |
| Hello Baby (hellobabi) | 10N+ | 4,8 | 20 | Có | lịch khám thai, thai giáo, đếm cử động |
| hd.mebau | 500+ | – | 9 | Không | lịch khám, nhắc nhở, cử động thai |

Nhận xét:
- **Tất cả app top đầu đều có video.** Mamá cần video ngay từ bản đầu.
- Các app nội địa nhỏ thắng nhờ đặt cụm "theo dõi thai kỳ" + "mẹ bầu" vào tiêu đề.
- Không đối thủ VN nào nhấn vào **riêng tư / không tài khoản / khóa PIN**. Đây là khoảng trống định vị cho Mamá.

## 4. Bản đồ từ khóa (Google Play không có ô keyword, nên vị trí từ khóa rất quan trọng)

| Nhóm | Từ khóa (gợi ý autocomplete thật) | Đặt ở |
|---|---|---|
| Chính | theo dõi thai kỳ, mẹ bầu | **Tiêu đề** |
| Chính | tính tuần thai, ngày dự sinh | Mô tả ngắn + đầu mô tả đầy đủ |
| Tính năng | đếm cử động thai, đếm thai máy, đếm cú đạp | Mô tả ngắn + mô tả đầy đủ + ảnh 4 |
| Tính năng | cơn gò, bấm giờ cơn gò | Mô tả ngắn + ảnh 5 |
| Tính năng | lịch khám thai, nhắc hẹn | Mô tả ngắn + ảnh 6 |
| Đuôi dài | bé to bằng quả gì, kích thước thai nhi, album bụng bầu, nhật ký thai kỳ, túi đi sinh | Mô tả đầy đủ + ảnh |
| Đồng nghĩa | bà bầu, mang thai, thai nhi | Mô tả đầy đủ (tự nhiên, không nhồi) |
| **Không dùng** | ivf, chuyển phôi | App chưa tính tuổi thai theo ngày chuyển phôi; ghi vào sẽ là tuyên bố sai |
| **Không dùng** | miễn phí, tốt nhất, #1 | Vi phạm hướng dẫn metadata; app có gói Mamá Plus trả phí |

## 5. Metadata đề xuất

| | Tiếng Việt | English |
|---|---|---|
| Tiêu đề (≤30) | Mamá: Theo dõi thai kỳ mẹ bầu (29) | Mamá: Pregnancy Tracker Diary (29) |
| Mô tả ngắn (≤80) | Tính tuần thai, ngày dự sinh, đếm cử động thai, cơn gò và lịch khám thai (72) | Pregnancy week by week, due date, kick counter, contraction timer & bump photos (79) |
| Mô tả đầy đủ | `listing_vi.txt` (1.865 ký tự) | `listing_en.txt` (1.714 ký tự) |

Lưu ý:
- Tên hiển thị dưới icon vẫn là `Mamá Journey` (android:label).
- Mô tả đầy đủ đã kèm đoạn miễn trừ trách nhiệm theo `qa/Mama_Journey_Store_Disclaimer.md`.
- Mô tả chỉ liệt kê tính năng đã có trong app.

## 6. Kế hoạch A/B test (Play Console → Store listing experiments)

Chạy lần lượt, mỗi test tối thiểu 7 ngày, đo bằng chỉ số *retained first-time installers*:

1. **Ảnh đầu tiên**: A = Home "Theo dõi thai kỳ từng tuần" (hiện tại); B = "Hôm nay bé to bằng quả gì?" đưa lên đầu.
2. **Icon**: icon hiện tại so với icon có hình mẹ bầu trong `assets/images/icons/mother.webp`.
3. **Mô tả ngắn**: A = liệt kê tính năng (hiện tại); B = định vị riêng tư: "Nhật ký thai kỳ riêng tư: tuần thai, ngày dự sinh, đếm cử động thai, cơn gò".

## 7. Checklist trước khi nộp

- [ ] Hoàn tất *Health apps declaration* và mục *Data safety*. Dữ liệu sức khỏe và ảnh lưu trên máy, không gửi đi. Nhưng từ khi gắn Firebase, app **có thu thập**: dữ liệu sử dụng và thông tin thiết bị (Analytics), log crash (Crashlytics), mã định danh thiết bị/FCM token (Messaging). Phải khai các mục này và cập nhật chính sách quyền riêng tư.
- [ ] Chính sách quyền riêng tư (URL) khớp với việc xử lý dữ liệu sức khỏe và ảnh.
- [ ] Đăng video lên YouTube (tắt quảng cáo) rồi dán URL.
- [ ] Icon 512×512 (lấy từ `assets/images/app_icon.png` sau khi resize).
- [ ] Nhờ chuyên gia sản khoa rà soát nội dung theo tuần và bảng kích thước (Hadlock/NHS).

## 8. Cơ hội sản phẩm phát hiện được từ dữ liệu tìm kiếm

- **Tính tuần thai theo ngày chuyển phôi (IVF)**: autocomplete có "tính tuần thai theo chuyển phôi", "app theo dõi thai kỳ ivf". App hiện chỉ hỗ trợ kỳ kinh cuối và ngày dự sinh. Thêm phương pháp này sẽ mở thêm một nhóm từ khóa ít cạnh tranh.
- **Thai giáo**: xuất hiện trong mô tả ngắn của 3/10 đối thủ VN. App chưa có.
- **Ảnh kích thước tuần cuối (32–40)** đang lặp dưa và bí. Thêm ảnh như mít, bí đao sẽ tăng sức hút cho ảnh store số 3.
- **Bản địa hóa ảnh store**: hiện mới có bộ tiếng Việt. Bộ tiếng Anh có thể dựng lại bằng cùng script khi cần.

## 9. Khi có tài khoản công cụ trả phí

Với Sensor Tower, AppTweak hoặc data.ai, nên bổ sung:
- volume và độ khó của từng từ khóa ở mục 4;
- ước tính lượt tải và doanh thu của đối thủ;
- lịch sử thay đổi ảnh store của đối thủ.

Những số liệu này giúp quyết định nên giữ "mẹ bầu" hay đổi sang "bà bầu" trong tiêu đề.
