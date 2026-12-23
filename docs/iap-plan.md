# Kế hoạch mua trong ứng dụng: Mamá Plus

> Trạng thái: **kế hoạch**. Ứng dụng chưa có mã thanh toán. Paywall (`lib/screens/paywall.dart`) hiện hiển thị "Sắp ra mắt" và không thu tiền.
> Cập nhật: 23/12/2026.

## 1. Tóm tắt đề xuất

- **Mô hình:** freemium, paywall mềm. Mọi tính năng theo dõi và an toàn đều miễn phí. Plus bán **sự thoải mái** (không quảng cáo, giao diện), **kỷ niệm** (album lớn) và **chiều sâu** (báo cáo dài hạn, PDF, quyền riêng tư nâng cao).
- **Một quyền lợi duy nhất** (`plus`), có thể mua theo 3 cách:
  - gói tháng;
  - gói năm, có 7 ngày dùng thử, là gói được làm nổi bật;
  - trọn đời (mua một lần).
- **Giá Việt Nam (gợi ý):**

  | Gói | Giá |
  |---|---|
  | Tháng | 59.000 ₫ |
  | Năm | 349.000 ₫ (≈ 29.000 ₫/tháng, tiết kiệm ~50%) |
  | Trọn đời | 799.000 ₫ |

- **Không bao giờ thu phí** các tính năng an toàn:
  - đếm cú đạp, bấm giờ cơn gò;
  - huyết áp, dấu hiệu cảnh báo;
  - tuyên bố y tế và bài viết có hướng dẫn đi cấp cứu.

  Lý do: đạo đức, và đối thủ từng bị chỉ trích khi khoá những tính năng này (xem mục 2).

## 2. Thị trường: đối thủ khoá gì sau paywall

Dữ liệu tra cứu tháng 12/2026. Giá trên store thay đổi theo vùng và khuyến mãi. Mục ghi "chưa xác minh" là chưa có nguồn chính thức.

| Ứng dụng | Miễn phí | Trả phí | Giá (USD) | Dùng thử | Ghi chú |
|---|---|---|---|---|---|
| **Flo** | Dự đoán chu kỳ, ghi triệu chứng, lịch | Chế độ mang thai chi tiết, trợ lý AI, thư viện chuyên gia, báo cáo cho bác sĩ | Năm ≈ $39.99–59.99; tháng ≈ $11.49. VN: 49.000–899.000 ₫ | Có (một lần) | Khoá cả *chế độ mang thai*, bị người dùng phàn nàn |
| **Huckleberry** | Toàn bộ ghi chép ngủ/ăn | Plus: dự đoán giấc ngủ, phân tích, báo cáo nâng cao, widget. Premium: chat AI, kế hoạch ngủ cá nhân | Plus $11.99/tháng hoặc $5.74/tháng tính theo năm. Premium $14.99/tháng hoặc $9.99/tháng tính theo năm | 14 ngày | Paywall mềm, nhắc trước khi gia hạn |
| **BabyCenter / What to Expect / The Bump** | Tất cả | Không có | — | — | Sống bằng quảng cáo và đăng ký quà. Đếm cú đạp và bấm cơn gò miễn phí |
| **Pregnancy+ (Philips)** | Nội dung cơ bản | Nội dung 3D, một số công cụ | Năm $34.99; tháng $5.99 | Không | Bị chê vì khoá đếm cú đạp và bấm cơn gò |
| **Glow Nurture** | Theo dõi cơ bản | Phân tích so sánh, bài viết premium | Năm $59.99; **trọn đời $79.99** | 7 ngày | Bị chê vì bản miễn phí quá ít và hiện paywall liên tục |
| **Sprout** | Hạn chế | Truy cập đầy đủ | Tháng $12.99; năm $49.99–59.99 | ~1 tuần (chưa xác minh) | |
| **Hello Belly** | Mọi công cụ theo dõi, giới hạn chat AI | Chat không giới hạn, xem mọi tuần | Tháng $4.99; năm $44.99; **trọn đời $59.99** | 3 ngày | Không quảng cáo |
| **Baby Tracker (Nighp)** | Đầy đủ, có quảng cáo | Bỏ quảng cáo, Apple Watch | **Mua một lần $4.99** | — | Bán "bỏ quảng cáo" là chính |
| **Ovia** | Miễn phí. Premium do công ty hoặc bảo hiểm trả | — | — | — | Năm 2025 đổi thương hiệu thành Labcorp; trạng thái hiện tại chưa xác minh |

Nguồn:
- https://flo.health/flo-premium
- https://apps.apple.com/vn/app/id1038369065
- https://huckleberrycare.com/pricing
- https://apps.apple.com/us/app/505864483
- https://apps.apple.com/us/app/-/id882398397
- https://apps.apple.com/us/app/-/id1179876447
- https://nighp.com/babytracker/babytracker_faq.html

**Rút ra cho Mamá Journey:**

1. **Bỏ quảng cáo và giao diện** là quyền lợi dễ bán, không gây phản cảm.
2. **Gói trọn đời** phổ biến trong mảng thai kỳ, vì hành trình chỉ kéo dài khoảng 9 tháng cộng 1–2 năm nuôi con, nên người dùng ngại đăng ký dài hạn.
3. **Khoá công cụ an toàn hoặc khoá gần hết bản miễn phí** dẫn tới đánh giá xấu.

**Số liệu chuẩn ngành** (RevenueCat, *State of Subscription Apps 2025*, nhóm Health & Fitness; https://www.revenuecat.com/state-of-subscription-apps-2025/):

- **Dùng thử:**
  - Tỉ lệ từ dùng thử sang trả phí: trung vị 39,9%; nhóm 10% tốt nhất đạt 68,3%.
  - Hơn 80% bản dùng thử dài 5–9 ngày trở lên.
  - 82% lượt dùng thử bắt đầu ngay ngày cài đặt.
- **Gói năm và giữ chân:**
  - 67% doanh thu đăng ký đến từ gói năm.
  - Tỉ lệ còn giữ sau 1 năm: gói năm 28,4%, gói tháng 8,6%.
- **Loại paywall** (tỉ lệ tải về → trả phí sau 35 ngày): paywall cứng 12,1%, freemium 2,2%. Tuy vậy paywall cứng có tỉ lệ hoàn tiền cao hơn (5,8% so với 3,4%).
  - Với ứng dụng sức khoẻ thai kỳ, **chọn freemium** để giữ niềm tin.
- **Theo vùng:** doanh thu mỗi lượt cài sau 14 ngày ở Ấn Độ/Đông Nam Á chỉ $0,06–0,09, so với $0,39 ở Bắc Mỹ. Vì vậy **phải định giá theo vùng**.

## 3. Danh sách tính năng: miễn phí và Plus

Danh sách lấy từ mã nguồn trong `lib/screens/*.dart`.

| Nhóm | Tính năng (màn hình) | Miễn phí | Plus | Ghi chú |
|---|---|---|---|---|
| **An toàn** | Đếm cú đạp (`KickScreen`), bấm giờ cơn gò (`ContractionsScreen`) | ✅ Toàn bộ | — | **Không bao giờ khoá** |
| | Huyết áp & mạch (`VitalsScreen`), cảnh báo khi chỉ số bất thường | ✅ Toàn bộ | — | **Không bao giờ khoá** |
| | Dấu hiệu cảnh báo, tuyên bố y tế (`MedicalDisclaimerScreen`), bài viết (`ArticleScreen`) | ✅ Toàn bộ | — | **Không bao giờ khoá** |
| | Đường huyết (`GlucoseScreen`) | ✅ Ghi, xem | Biểu đồ dài hạn, xuất | Giá trị đo và cảnh báo luôn miễn phí |
| **Theo dõi** | Trang hôm nay, tuần thai, kích thước bé, lịch, nhật ký | ✅ | — | Phần lõi |
| | Nhật ký sức khoẻ, tâm trạng (`DailyHealthScreen`) | ✅ | — | |
| | Báo cáo sức khoẻ (`HealthHistoryScreen`) | ✅ 7 và 30 ngày | 90 ngày, cả thai kỳ, xuất PDF *(PDF cần xây mới)* | |
| | Cân nặng (`WeightScreen`) | ✅ Ghi, biểu đồ | Xuất CSV/PDF *(xây mới)* | |
| | Lịch khám, hồ sơ thai kỳ, hỏi bác sĩ, danh bạ chăm sóc | ✅ | — | Dữ liệu y tế, không khoá |
| | Lịch chăm sóc (`RoutinesScreen`), nhắc nhở | ✅ | — | Nhắc uống thuốc là an toàn |
| | Sau sinh: nhật ký bé, tăng trưởng, lưu trữ thai kỳ | ✅ | Báo cáo tăng trưởng PDF *(xây mới)* | |
| **Chuẩn bị** | Túi đi sinh, việc cần làm, mua sắm, kế hoạch sinh, chi phí, tên cho bé | ✅ | — | Giữ miễn phí để giữ chân người dùng |
| **Kỷ niệm** | Album thai kỳ, so sánh ảnh (`PhotoAlbumScreen`, `PhotoCompareScreen`) | ✅ Tới **300 ảnh** (giới hạn hiện tại `PhotoStore.maxPhotoCount`) | Không giới hạn trong ứng dụng (chỉ giới hạn bởi dung lượng máy) | Không làm người dùng hiện tại bị thiệt |
| **Cá nhân hoá** | Giao diện (`AppearanceScreen`) | ✅ Oải Hương | 4 giao diện: Rừng An Yên, Nắng Đất Nung, Biển Êm Đềm, Nắng Màu Kem | Được xem trước miễn phí |
| | Quảng cáo native (`lib/ads.dart`) | Có quảng cáo | **Không quảng cáo** (`AdsService.adsRemoved = true`) | Quyền lợi chính |
| **Riêng tư** | Khoá ứng dụng bằng PIN / sinh trắc học (`SecuritySettingsScreen`) | Người đã bật trước khi ra mắt Plus được giữ nguyên | Bật mới | Hết Plus thì khoá **vẫn chạy**, chỉ không bật mới được |
| | Sao lưu và khôi phục (`lib/backup.dart`) | ✅ Sao lưu thường, **khôi phục mọi bản sao lưu** | Sao lưu có mật khẩu (AES-256) | Không bao giờ giữ dữ liệu làm "con tin" |

> **Cần cân nhắc:** khoá ứng dụng bảo vệ dữ liệu sức khoẻ nhạy cảm. Nếu muốn an toàn hơn về hình ảnh thương hiệu, có thể **để PIN miễn phí** và chỉ đưa "khoá tự động sau 1/5 phút + sinh trắc học" vào Plus.
>
> Paywall hiện ghi "Khóa ứng dụng và sao lưu có mật khẩu". Nếu đổi phương án, nhớ sửa dòng này.

## 4. Sản phẩm và giá

### 4.1 Sản phẩm trên Google Play Console

| Loại | Product ID | Base plan / offer | Ghi chú |
|---|---|---|---|
| Subscription | `mama_plus` | Base plan `monthly` (P1M, tự gia hạn) | |
| | | Base plan `yearly` (P1Y, tự gia hạn) + offer `trial-7d` (7 ngày miễn phí, chỉ khách mới) | Gói được làm nổi bật |
| One-time (non-consumable) | `mama_plus_lifetime` | — | Không hoàn lại sau khi đã xác nhận (acknowledge) |

Tuỳ chọn sau khi ra mắt:
- offer `winback` giảm 40% gói năm cho người đã huỷ;
- offer `intro-year` giảm giá năm đầu.

### 4.2 Giá theo vùng (gợi ý, làm tròn theo thói quen địa phương)

| Vùng | Tháng | Năm | Trọn đời | Lý do |
|---|---|---|---|---|
| 🇻🇳 Việt Nam | 59.000 ₫ | 349.000 ₫ | 799.000 ₫ | Flo VN từ 49.000 ₫. Thị trường chính, nhạy cảm về giá |
| 🇺🇸 Mỹ, 🇬🇧 Anh, 🇦🇺 Úc, 🇨🇦 Canada | $4.99 | $29.99 | $59.99 | Ngang Hello Belly / Pregnancy+, thấp hơn Flo, Glow |
| 🇪🇺 Khu vực EUR (FR, DE, ES…) | 4,99 € | 29,99 € | 59,99 € | Giá đã gồm VAT |
| 🇧🇷 Brazil, 🇲🇽 Mexico, Mỹ Latinh | R$ 14,90 / MX$ 69 | R$ 79,90 / MX$ 349 | R$ 159,90 / MX$ 699 | Tỉ lệ chuyển đổi dùng thử ở Mỹ Latinh thấp (25%) |
| 🇮🇩 Indonesia | Rp 39.000 | Rp 249.000 | Rp 499.000 | |
| 🇮🇳 Ấn Độ, 🇧🇩 Bangladesh, 🇵🇰 Pakistan | ₹149 | ₹799 | ₹1.599 | Doanh thu mỗi lượt cài thấp |
| Các nước Ả Rập | Theo bảng quy đổi của Play, làm tròn | | | |

- Đặt giá thủ công ở trên cho các nước ưu tiên. Các nước còn lại dùng "quy đổi tự động" của Play Console, rồi làm tròn.
- Thử nghiệm A/B giá sau khi có đủ dữ liệu (≥ 1.000 lượt xem paywall mỗi nhánh).

## 5. Quy tắc cấp quyền (entitlement)

1. **Một nguồn sự thật:** tạo `PremiumEntitlement` (một `ValueNotifier<bool> isPlus`), tính từ giao dịch **đã xác minh**. Theo ghi chú trong `lib/premium.dart`: **không bao giờ suy ra quyền từ SharedPreferences**.
2. **Có Plus khi** thoả một trong các điều kiện:
   - (a) subscription `mama_plus` ở trạng thái `ACTIVE`, đang dùng thử, `IN_GRACE_PERIOD` hoặc `CANCELED` nhưng chưa hết hạn;
   - (b) đã mua `mama_plus_lifetime` (`PURCHASED`, đã acknowledge).
3. **Không có Plus khi:** `ON_HOLD`, `PAUSED`, `EXPIRED`, giao dịch `PENDING`, hoặc đã hoàn tiền / bị thu hồi.
4. **Cache ngoại tuyến:** lưu trạng thái đã xác minh kèm `validUntil`, tối đa bằng ngày hết hạn của gói. Gói trọn đời: cache 30 ngày, sau đó kiểm lại khi có mạng. Không có mạng thì dùng cache đến `validUntil`, rồi **im lặng** quay về miễn phí, không khoá dữ liệu.
5. **Khi mất Plus** (hết hạn, hoàn tiền): **không xoá, không giấu dữ liệu**.
   - Quảng cáo bật lại.
   - Giao diện quay về Oải Hương, nhưng lưu lựa chọn cũ để tự khôi phục khi gia hạn.
   - Album giữ nguyên mọi ảnh, chỉ chặn thêm ảnh mới khi đã vượt 300.
   - Khoá ứng dụng **vẫn hoạt động**. Không bao giờ tự tắt một lớp bảo mật.
   - Bản sao lưu có mật khẩu **vẫn khôi phục được**.
6. **Nối vào mã hiện có:**
   - `AdsService.adsRemoved.value = isPlus` (`main.dart` đã lắng nghe sẵn).
   - Kiểm tra `isPlus` tại:
     - `AppearanceScreen` → `s.setPalette`;
     - `PhotoAlbumScreen` khi thêm ảnh;
     - `SecuritySettingsScreen` khi bật khoá;
     - hộp thoại sao lưu có mật khẩu;
     - dải 90 ngày của `HealthHistoryScreen`.
7. **Không bao giờ** gọi `isPlus` trong các màn hình: `KickScreen`, `ContractionsScreen`, `VitalsScreen`, cảnh báo, bài viết, `MedicalDisclaimerScreen`. Nên thêm một test để khoá điều này.

## 6. Điểm kích hoạt paywall

| Điểm | Kiểu | Ghi chú |
|---|---|---|
| Thẻ **mamá. plus** trong Cài đặt (`PremiumEntry`) | Chủ động | Đã có |
| Chạm giao diện có khoá trong **Giao diện** | Theo ngữ cảnh | Cho xem trước 1 phút / một màn hình, rồi mới mời nâng cấp |
| Thêm ảnh thứ 301 | Theo ngữ cảnh | Thông điệp: "Lưu trọn hành trình" |
| Chọn 90 ngày / cả thai kỳ / PDF trong Báo cáo | Theo ngữ cảnh | |
| Bật khoá ứng dụng, sao lưu có mật khẩu | Theo ngữ cảnh | |
| Nút nhỏ "Bỏ quảng cáo" cạnh quảng cáo native | Theo ngữ cảnh | Không đặt đè lên quảng cáo (chính sách AdMob) |
| Mốc vui: tuần 20, sang 3 tháng giữa/cuối, sau khi bé chào đời | Chủ động mềm | Tối đa 1 lần mỗi mốc |

**Quy tắc tần suất và đạo đức:**

- Không hiện paywall trong phiên đầu tiên hoặc trong onboarding. Bản miễn phí phải tạo được giá trị trước.
- Tối đa **1 lần hiện chủ động mỗi 7 ngày**. Hiện theo ngữ cảnh thì không giới hạn, vì người dùng tự chạm.
- **Không bao giờ** hiện paywall:
  - trong lúc đếm cú đạp hay bấm cơn gò;
  - ở màn hình cảnh báo hoặc huyết áp bất thường;
  - khi người dùng vừa ghi triệu chứng nặng hoặc tâm trạng rất tệ.
- Nút đóng luôn hiện rõ, không đếm ngược, kèm "Tiếp tục dùng miễn phí". Paywall mới đã có cả hai.
- Đo bằng Firebase Analytics:
  - các sự kiện `paywall_view{trigger}`, `paywall_plan_select`, `purchase_start`, `purchase_success`, `trial_start`, `restore`;
  - user property `is_plus`.

## 7. Thiết kế paywall (đã làm)

`lib/screens/paywall.dart` gồm:

1. **Hero:**
   - nền `heroGradient` và `claySurface`;
   - `ClaySpotlight(Clay.mother, animate: true)` cùng 3 token clay (siêu âm, báo cáo, giày bé);
   - logo `mamá.` + nhãn **PLUS** dùng `buttonGradient`;
   - huy hiệu "Sắp ra mắt" khi chưa kết nối cửa hàng.
2. **5 quyền lợi** khớp mục 3: không quảng cáo, 4 giao diện (chấm màu lấy từ chính token của từng palette), album không giới hạn, báo cáo nâng cao, riêng tư.
3. **Dòng trấn an:** các công cụ an toàn luôn miễn phí.
4. **3 thẻ gói:**
   - Năm: viền `primary`, nhãn "Tiết kiệm X%", tính từ `priceAmountMicros` mà cửa hàng trả về; nếu không có thì ghi "Phổ biến nhất". Có giá quy ra mỗi tháng, chỉ hiển thị phụ dưới giá thật, đúng chính sách Play.
   - Tháng.
   - Trọn đời.
5. **Ghi chú dùng thử, chân trang và liên kết:**
   - ghi chú dùng thử;
   - chân trang có câu "Gia hạn tự động, hủy trong Google Play";
   - nút **Khôi phục**;
   - liên kết **Điều khoản / Quyền riêng tư** (`kLegalBaseUrl` trong `lib/legal_links.dart` = `https://hoanganh241nguyen.github.io/h02-pregnancy-tracker`, GitHub Pages từ nhánh `gh-pages`);
   - "Tiếp tục dùng miễn phí".
6. **Hiệu ứng:**
   - các phần lần lượt hiện lên (fade + rise, 950 ms);
   - thẻ gói đổi trạng thái mượt;
   - tắt hết khi hệ thống bật "giảm chuyển động".
7. **Chưa có cửa hàng (`store == null`):**
   - nút chính ghi "Sắp ra mắt" và bị vô hiệu;
   - chạm vào thì báo "chưa thể mua, không có khoản phí nào";
   - nút Khôi phục báo "chưa có giao dịch để khôi phục".
8. **Theme:** chỉ dùng token và getter của `theme.dart` / `app_palette.dart`, icon `MamaIcons`. Đã kiểm tra cả 5 palette bằng test.

`PremiumOffer` có thêm `priceAmountMicros`, `currencyCode`, `freeTrialDays`. `PremiumPeriod` có thêm `lifetime`.

## 8. Tích hợp Google Play Billing (từng bước)

> `pubspec.yaml`, `android/` và `main.dart` đang do phiên khác sở hữu, nên các bước dưới đây **chưa thực hiện**.

1. **Play Console**
   1. Tạo 2 sản phẩm theo mục 4.1. Đặt giá theo mục 4.2.
   2. Bật **Real-time developer notifications** (RTDN) tới một topic Pub/Sub.
   3. Thêm license testers.
   4. Phát hành bản có billing lên kênh **Internal testing** trước. Sản phẩm chỉ hiện khi bản build đã được tải lên.
2. **Phụ thuộc:** thêm `in_app_purchase` (kèm `in_app_purchase_android`) vào `pubspec.yaml`.
   - Plugin kéo vào Play Billing Library. Kiểm tra lại phiên bản tối thiểu Google yêu cầu tại thời điểm phát hành (hiện là PBL 7+; từ 8/2026 có thể yêu cầu PBL 8).
   - Quyền `com.android.vending.BILLING` do thư viện tự thêm.
3. **`lib/billing/play_store.dart`:** `PlayPremiumStore implements PremiumStore`.
   - `loadOffers()`:
     - gọi `queryProductDetails({'mama_plus', 'mama_plus_lifetime'})`;
     - với subscription, đọc `subscriptionOfferDetails` để tách base plan `monthly` / `yearly`;
     - pricing phase có giá 0 → `freeTrialDays`;
     - pricing phase cuối → `formattedPrice`, `priceAmountMicros`, `priceCurrencyCode`;
     - đổi mỗi kết quả thành `PremiumOffer` với `billingSummary` ghi rõ:
       - gói năm: "Dùng thử 7 ngày, sau đó 349.000 ₫/năm, tự gia hạn";
       - gói trọn đời: "Thanh toán một lần".
   - `purchase()`:
     - subscription → `buyNonConsumable(GooglePlayPurchaseParam(... offerToken))`;
     - trọn đời → `buyNonConsumable`;
     - kết quả trả về qua `purchaseStream`.
   - `restore()`: gọi `restorePurchases()`, rồi xác minh lại từng giao dịch.
4. **Xác minh và acknowledge** (bắt buộc trong 3 ngày, nếu không Google tự hoàn tiền).
   - Khuyến nghị dùng Cloud Function (dự án đã dùng Firebase):
     - nhận `purchaseToken`;
     - gọi Play Developer API `purchases.subscriptionsv2.get` / `purchases.products.get` bằng service account;
     - acknowledge phía server;
     - trả về `{entitled, expiryTime}`.
   - RTDN cập nhật các trường hợp gia hạn, huỷ, hoàn tiền, `ON_HOLD`.
   - Phương án tối thiểu khi chưa có backend: xác minh chữ ký trên máy và gọi `completePurchase`. Cách này kém an toàn hơn, chỉ dùng tạm.
5. **Quyền lợi:**
   - `PremiumEntitlement` theo mục 5, khởi tạo trong `main.dart` sau Firebase;
   - nối `AdsService.adsRemoved`;
   - truyền `PlayPremiumStore()` vào `PremiumEntry(store: …)` trong `profile.dart`.
6. **Chính sách Play** (Subscriptions policy, Payments policy):
   - Hiển thị đúng giá sẽ thu, chu kỳ và việc tự gia hạn trước khi mua.
   - Không dùng giá quy ra mỗi tháng làm giá chính của gói năm.
   - Không đặt tên gói tự gia hạn là "Free trial".
   - Ghi rõ độ dài dùng thử và cách huỷ, có link tới Play Subscription Center: `https://play.google.com/store/account/subscriptions?sku=mama_plus&package=com.mitora.pregnancyTracker`.
   - Nội dung số (kể cả bỏ quảng cáo) **bắt buộc** dùng Play Billing.
   - Cập nhật **Health apps declaration** và Data safety: có dữ liệu mua hàng.
   - Có chính sách riêng tư; giữ câu "không phải thiết bị y tế".
7. **Kiểm thử:**
   - unit test cho bước chuyển đổi `ProductDetails → PremiumOffer` và các trạng thái quyền lợi;
   - widget test với `PremiumStore` giả (đã có mẫu trong `test/paywall_test.dart`);
   - trên Internal testing kiểm tra các luồng:
     - thẻ test (thành công, bị từ chối, chậm hay `PENDING`);
     - dùng thử → gia hạn nhanh (gói test gia hạn sau 5 phút);
     - huỷ, grace period, hoàn tiền;
     - khôi phục trên máy thứ hai;
     - mất mạng.
8. **Phát hành dần:** 10% → 50% → 100%, theo dõi crash, tỉ lệ hoàn tiền và đánh giá có chữ "paywall" hoặc "quảng cáo".

## 9. Việc tiếp theo (chưa làm)

- [ ] Gắn khoá Plus vào các tính năng theo mục 5.6, kèm xem trước giao diện.
- [ ] Xây PDF báo cáo sức khoẻ và xuất CSV cân nặng (đang được quảng bá là quyền lợi Plus).
- [ ] Nạp đầy đủ font icon của từng theme trong `test/qa_fixture.dart`. Hiện fixture chung chỉ nạp bộ mặc định, nên `preview_paywall.dart` tự nạp thêm.
- [ ] Bật GitHub Pages (nhánh `gh-pages`) và điền thông tin liên hệ còn trống trong 2 trang pháp lý.

## Strings to translate

Các chuỗi tiếng Anh mới trong `lib/screens/paywall.dart` chưa có trong `lib/translation_catalog.dart`. Các chuỗi đã có sẵn: *Restore purchases, Continue for free, Close, Choose your plan, Privacy…*

Chuỗi có biến (`$…`) được nội suy trước khi tra bảng. Với các ngôn ngữ không phải vi/en, chúng sẽ hiện tiếng Anh cho tới khi có cơ chế mẫu (template).

```
No ads · 5 themes · Unlimited album
Mamá Plus is coming soon. Nothing can be bought yet and you will not be charged.
Nothing to restore yet: the store is not connected.
Could not open the link.
Coming soon
Renews automatically. Cancel any time in Google Play › Payments & subscriptions.
Terms
Mother
No ads, more themes, unlimited memories and polished reports to bring to your check-ups.
No ads, ever
Nothing in the way while you log
4 premium themes
Unlimited album
Keep every photo, beyond the 300-photo limit
Advanced reports
Whole-pregnancy trends and a PDF for check-ups
Extra privacy
App lock and password-protected backups
Kick counter, contraction timer, blood pressure, warning signs and health articles are always free.
Yearly
Monthly
Lifetime
12 months, billed yearly
Flexible, cancel any time
Pay once, keep it forever
Soon
Unavailable
Most popular
The yearly plan is planned to include a 7-day free trial. Google Play reminds you before any charge.
One-time payment, no renewal.
No free trial for this plan.
```

Chuỗi có biến:

```
{n}-day free trial
{price}/month
Save {n}%
Free for {n} days. Cancel before the trial ends and you will not be charged.
```
