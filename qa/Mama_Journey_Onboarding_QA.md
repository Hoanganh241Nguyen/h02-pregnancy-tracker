# Mamá Journey – Onboarding, native slots & single-sheet fix

20/12/2026 · Source update sau APK 2.0.0+11. Không build APK/AAB.

## Luồng

Splash → Intro 1 (bé lớn theo tuần) → Intro 2 (sức khỏe/nhật ký) → Intro 3 (album) → Hồ sơ/ngày dự sinh → Home. Có bỏ qua, quay lại, đổi VI/EN và lưu cờ đã giới thiệu khi vào form. Hồ sơ hiện có mở Home như trước, không hiện lại giới thiệu. Khi quay lại từ form trong phiên hiện tại, draft vẫn được giữ. Reset dữ liệu đưa người dùng về onboarding mới.

## Kết nối quảng cáo native (không có SDK thật trong source)

| Màn hình | Placement | Định dạng |
|---|---|---|
| Intro 1 | Không | Hình ảnh thương hiệu |
| Intro 2 | native_onboarding_2 | Native tối đa 208dp trong vùng nội dung |
| Intro 3 | native_onboarding_3 | Native tối đa 208dp trong vùng nội dung |
| Hồ sơ/ngày dự sinh/miễn trừ | Không | Form cá nhân |

`lib/onboarding_ads.dart` cung cấp `OnboardingAdSlots` và 2 placement ổn định. Truyền instance vào `MamaApp(state: state, onboardingAds: slots)`. Adapter SDK bên ngoài chỉ gọi `slots.setReady(placement, (context) => nativeAdWidget)` khi quảng cáo đã tải thành công; `slots.clear(placement)` khi no-fill, hết hạn hoặc không được phép hiển thị. Không truyền WidgetBuilder cho quảng cáo chưa tải xong. Không đưa thông tin thai kỳ, nhật ký, ảnh hoặc dữ liệu sức khỏe vào yêu cầu quảng cáo. Adapter quản lý consent, ad request, kích thước creative, lifecycle, dispose và attribution/AdChoices theo SDK. Không có app ID/ad unit, SDK GMA/MAX, consent flow hoặc doanh thu thực tế ở bản này.

Mỗi trang chỉ hiển thị builder của placement đang hoạt động. Khi ad không sẵn sàng vùng quảng cáo biến mất hoàn toàn; CTA luôn tại footer độc lập, không chặn người dùng tiếp tục/bỏ qua. Không dùng placeholder giả trong production. Card “MÔ PHỎNG” chỉ tồn tại ở test/preview_onboarding.dart.

Nguồn: [AdMob native ads overview](https://support.google.com/admob/answer/6239795) và [Implementation guidance](https://support.google.com/admob/answer/2936217). Cần kiểm tra chính sách và quyền riêng tư/consent tại thời điểm tích hợp SDK; QA layout không bảo đảm được mạng quảng cáo phê duyệt.

## Sửa chồng dialog

- Trước: PregnancyDatingSheet mở thêm MamaDateSheet hoặc age picker làm hai modal route cùng tồn tại; sheet ngắn hơn có thể để lộ editor trước đó.
- Sau: dùng một bottom-sheet route duy nhất, đổi panel method/date/age ngay bên trong, nội dung trước được tháo khỏi cây widget. Không thêm barrier, có AnimatedSize với reduced motion, nút Back nội bộ. Nút back hệ thống ở date/age quay lại phương pháp. Chọn/hủy giữ đúng draft; chỉ lưu hồ sơ khi nhấn “Bắt đầu hành trình”. Không kéo dismiss sheet ngày dự sinh để tránh vô tình bỏ cả luồng; vẫn có nút đóng ở panel chính.
- Chặn tap liên tục ở card ngày dự sinh trong lúc đang mở/đóng sheet. Các picker ngoài luồng dating tiếp tục dùng API standalone cũ.

## QA

- 211/211 test tự động pass (202 cũ + 7 onboarding + 2 kiểm thử single-modal; test app cũ mở rộng hành trình nhập ngày dự sinh đến Home).
- 10 ảnh render trực tiếp Flutter, gồm intro với/không slot, profile, phương pháp, ngày, tuổi thai và kết quả. Đã kiểm tra bố cục; 320×568 chữ 1.3 ở VI/EN cho intro; hai kích thước VI/EN cho dialog.
- Kiểm thử đếm PopupRoute: tối đa 1, kể cả nhấn nhanh, mở date/age, bấm quay lại, back hệ thống, xác nhận/hủy. Không phát hiện lỗi layout các case thử nghiệm.
- Dart analyze: 0 error, 0 warning; 119 lint/info duy nhất (analyzer lặp một số chẩn đoán trong log).
- Chưa kiểm thử Android/iOS thật, chưa kết nối SDK ads, chưa đo fill rate/retention, chưa build APK mới. Version vẫn 2.0.0+11 như APK trước đó.
