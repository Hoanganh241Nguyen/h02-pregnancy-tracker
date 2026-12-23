# Mamá Journey: kế hoạch đặt quảng cáo và tối ưu doanh thu

Ngày: 22/12/2026

## 1. Hiện trạng (đã rà soát code)

- **App chưa có quảng cáo nào chạy.** `pubspec.yaml` chưa có SDK quảng cáo (google_mobile_ads, AppLovin MAX…). Không có banner nào.
- Đã có sẵn 5 ô **native** (`lib/onboarding_ads.dart`). Mỗi ô cao 208dp, tức cỡ *medium*. Các ô này chưa được nối với mạng quảng cáo, vì `main.dart` không truyền `OnboardingAdSlots` vào:
  - `native_language`: màn chọn ngôn ngữ lần đầu
  - `native_welcome`: màn chào
  - `native_onboarding_2`: trang giới thiệu "theo dõi"
  - `native_onboarding_3`: trang giới thiệu "kỷ niệm"
  - `native_notification_settings`: cài đặt thông báo
- Gói **Mamá Plus** đã hứa "Trải nghiệm không quảng cáo", nên quảng cáo phải tắt hẳn với người dùng Plus.

Vì không có banner nào, yêu cầu "đổi banner thành native nhỏ" được hiểu là: **mọi vị trí hiển thị quảng cáo trong màn hình đều dùng native cỡ nhỏ**, và hạ các ô 208dp hiện có xuống cỡ nhỏ.

## 2. Native nhỏ: thông số

- Dùng mẫu `TemplateType.small` của `google_mobile_ads`. Mẫu này thiết kế cho danh sách và lưới, khác với *medium* gần như chiếm cả trang. Google gợi ý khung tối thiểu 320×90 và cao tối đa khoảng 200 ([Native templates](https://developers.google.com/admob/flutter/native/templates)).
- Đề xuất trong app: **cao 104–120dp**, bo góc và nền giống `SoftCard` để hòa vào giao diện. Bắt buộc có nhãn **"Quảng cáo"** và biểu tượng AdChoices. Với Native Advanced, nhãn này do app tự vẽ ([yêu cầu native](https://support.google.com/admob/answer/6329638)).
- Native nhỏ đẹp hơn banner 320×50 và thường cho eCPM tốt hơn ở vị trí trong nội dung. Tuy nhiên chưa có số liệu chính thức nào của Google so sánh hai loại, nên cần tự đo bằng A/B test (mục 6).

## 3. Vị trí đặt quảng cáo đề xuất

| # | Màn hình | Vị trí | Định dạng | Ghi chú |
|---|---|---|---|---|
| 1 | Chọn ngôn ngữ (lần đầu) | Dưới danh sách ngôn ngữ, cách nút "Tiếp tục" ≥ 24dp | Native nhỏ | Vị trí eCPM cao nhất trong onboarding vì ai cũng đi qua |
| 2 | Onboarding chào + trang 2, 3 | Giữa nội dung và nút "Tiếp" | Native nhỏ | Giữ khoảng cách với nút điều hướng |
| 3 | Trang chủ | Sau thẻ "Kích thước của bé", trước "Một chút cho hôm nay" | Native nhỏ trong nội dung | Màn được xem nhiều nhất |
| 4 | Kiến thức (danh sách bài) | Sau bài thứ 3, rồi cứ mỗi 6 bài một ô | Native nhỏ trong danh sách | |
| 5 | Chi tiết bài viết | Cuối bài, trước phần miễn trừ | Native nhỏ | |
| 6 | Công cụ (lưới) | Dưới thẻ "Dấu hiệu cảnh báo khẩn cấp" | Native nhỏ | Không chèn giữa các ô công cụ; thẻ an toàn luôn đứng trước quảng cáo |
| 7 | Lịch | Dưới danh sách mục trong ngày | Native nhỏ | |
| 8 | Cài đặt thông báo | Giữ ô hiện có, hạ xuống cỡ nhỏ | Native nhỏ | |

**Không đặt quảng cáo ở:**
- Màn khóa PIN, sao lưu/khôi phục, bảo mật.
- Đếm cú đạp và bấm giờ cơn gò. Ở đây người dùng chạm liên tục nên dễ bấm nhầm vào quảng cáo, và có thể đang trong tình huống cần tập trung.
- Album ảnh riêng tư.
- Paywall.

Lý do: Google liệt kê các nút điều hướng ("Tiếp", "Quay lại") và vùng chạm liên tục là nơi dễ gây **bấm nhầm**, có thể bị coi là lưu lượng không hợp lệ ([Confirmed Click](https://support.google.com/admob/answer/10094971), [đặt quảng cáo](https://support.google.com/admob/answer/2936217), [nội dung không được chồng lên native](https://support.google.com/admob/answer/6275345)).

### Định dạng toàn màn hình (tùy chọn, bật/tắt bằng Remote Config)

- **Xen kẽ (interstitial)**: hiện sau khi *lưu xong* một phiên đếm cú đạp hoặc đóng một bài viết. Tối đa 1 lần mỗi 3 phút, không hiện trong 2 phút đầu của phiên. Không bao giờ hiện giữa lúc đang thao tác.
- **App open**: chỉ cân nhắc khi khóa PIN đang tắt, và không hiện ở lần mở đầu tiên. Nếu không, app open sẽ chồng lên màn khóa PIN, gây trải nghiệm xấu.
- **Có thưởng (rewarded)**: mở thử một tính năng Plus trong 24 giờ, ví dụ báo cáo sức khỏe. Người dùng tự chọn xem, nên không gây khó chịu.

## 4. Tối ưu doanh thu

1. **Mediation bằng bidding** trong AdMob: thêm AppLovin, Meta Audience Network, Pangle, Mintegral, Liftoff, Unity. Bật *Optimization* để AdMob tự xếp thứ tự theo eCPM từng quốc gia ([mediation](https://support.google.com/admob/answer/7374110), [tối ưu](https://support.google.com/admob/answer/3379794)).
2. **Không chặn bớt loại quảng cáo** nếu không cần, vì càng ít loại càng ít nhà quảng cáo đấu giá, eCPM giảm ([mẹo tối ưu](https://support.google.com/admob/answer/9686161)).
3. **Tải trước (preload) native** trước khi người dùng vào màn hình. Ví dụ tải ô ở màn chọn ngôn ngữ ngay khi splash bắt đầu, để tăng tỷ lệ hiển thị (show rate).
4. **Liên kết AdMob với Firebase** (đã gắn sẵn): ghi doanh thu từng lần hiển thị (`ad_impression` / paid event) để biết vị trí nào kiếm tiền tốt. Dùng **Remote Config + Firebase A/B Testing** để bật/tắt và thử từng vị trí mà không cần ra bản mới.
5. **Thị trường**: eCPM ở Việt Nam thấp hơn nhiều so với Mỹ/Anh/Đức. App đã có 8 ngôn ngữ, nên bản tiếng Anh/Tây Ban Nha/Bồ Đào Nha/Đức (mục ASO) giúp tăng doanh thu ads đáng kể.
6. **Kết hợp với Mamá Plus**: quảng cáo vừa phải làm tăng động lực mua gói "không quảng cáo". Đo cả doanh thu ads lẫn tỷ lệ chuyển đổi Plus, không chỉ eCPM.

## 5. Tuân thủ (app sức khỏe / thai kỳ)

- Không gửi dữ liệu thai kỳ, sức khỏe, ảnh hay tên người dùng vào request quảng cáo. Dữ liệu sức khỏe là dữ liệu nhạy cảm theo chính sách Google Play ([Health apps](https://support.google.com/googleplay/android-developer/answer/13996823), [Health Content and Services](https://support.google.com/googleplay/android-developer/answer/14738291)), và Google hạn chế cá nhân hóa quảng cáo theo sức khỏe ([Health in personalized advertising](https://support.google.com/adspolicy/answer/16701855)).
- Dùng **Google UMP** để xin đồng ý (consent) ở EEA/UK/Thụy Sĩ trước khi tải quảng cáo.
- **Lưu ý pháp lý Việt Nam (cần chuyên gia xác nhận)**: Việt Nam cấm quảng cáo sản phẩm dinh dưỡng thay thế sữa mẹ cho trẻ dưới 24 tháng (Nghị định 100/2014/NĐ-CP). App mẹ bầu dễ nhận quảng cáo sữa công thức, nên cân nhắc chặn nhóm quảng cáo hoặc nhà quảng cáo liên quan trong AdMob (Blocking controls).
- Cập nhật mục Data safety: SDK quảng cáo thu thập mã định danh quảng cáo và dữ liệu thiết bị.

## 6. A/B test nên chạy (Firebase A/B Testing)

1. Native nhỏ ở trang chủ: bật / tắt. Đo doanh thu/người dùng (ARPDAU), giữ chân ngày 1 và ngày 7, tỷ lệ mua Plus.
2. Native ở chọn ngôn ngữ: nhỏ (110dp) so với vừa (208dp).
3. Interstitial sau khi lưu phiên đếm cú đạp: bật / tắt.

## 7. Cần từ bạn để triển khai

- AdMob App ID và các Ad Unit ID (native, có thể thêm interstitial/rewarded). Trong lúc chờ, có thể dùng **ID thử nghiệm của Google**.
- Quyết định danh sách mạng mediation và chính sách chặn quảng cáo (sữa công thức).

## 8. Trạng thái triển khai (22/12/2026)

Đã tích hợp `google_mobile_ads` 9.3.0 bằng **ID thử nghiệm của Google**. Cả 10 vị trí ở mục 3 đã hiện quảng cáo thử trên emulator, và AdMob native ad validator báo "No implementation issues found".

- Code: `lib/ads.dart` (`AdsService`, `SmallNativeAd`), `lib/onboarding_ads.dart` (`kSmallNativeAdHeight = 116`).
- Consent: Google UMP chạy trước khi khởi động SDK.
- Bật/tắt từ xa: Remote Config `ads_enabled` và `ads_<placement>_enabled` (mặc định bật).
- Doanh thu từng lần hiển thị được ghi vào Firebase Analytics (`ad_impression`, `ad_unit_name` = id vị trí).
- Tab đang ẩn không gửi request quảng cáo. Quảng cáo onboarding chỉ được tải ở lần mở đầu tiên.
- Khi có SDK thanh toán: đặt `AdsService.adsRemoved.value = true` sau khi *xác minh* gói Plus.

**Trước khi phát hành:**
- Thay App ID trong `AndroidManifest.xml` và `ios/Runner/Info.plist`.
- Thay Ad Unit ID trong `AdsService.unitId`, mỗi vị trí một unit riêng.
- Thêm nút "Lựa chọn quyền riêng tư" gọi `AdsService.showPrivacyOptions()` cho người dùng EEA/UK.
- Chưa làm định dạng toàn màn hình (interstitial, app open, rewarded).
