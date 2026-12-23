# Luồng quyền (runtime permission) trong Mamá Journey

Cập nhật: 23/12/2026 · Áp dụng cho Android (package `com.mitora.pregnancyTracker`).

## 1. Ứng dụng khai báo những quyền nào

Trong `android/app/src/main/AndroidManifest.xml`:

| Quyền | Loại | Có hỏi người dùng không? | Dùng cho |
|---|---|---|---|
| `POST_NOTIFICATIONS` | **runtime** (Android 13 / API 33+) | **Có** – hộp thoại hệ thống | Nhắc lịch khám, nhắc hằng ngày, nhắc thói quen/thuốc |
| `RECEIVE_BOOT_COMPLETED` | normal (cấp lúc cài) | Không | Khôi phục báo thức sau khi khởi động lại máy (`AppReminders.restore`, `JourneyNotifications.restore`) |
| `USE_BIOMETRIC` | normal (cấp lúc cài) | Không | Mở khoá bằng vân tay/khuôn mặt (`BiometricPrompt`, API 29+) |

**Chỉ có một quyền runtime thật sự: `POST_NOTIFICATIONS`.**

Những tính năng *không* cần quyền:

- **Ảnh** (ảnh bụng bầu, ảnh bé): kênh `com.mitora.mama_journey/photos` → `pick` mở `Intent.ACTION_OPEN_DOCUMENT` (`image/*`). Đây là bộ chọn tài liệu của hệ thống, ứng dụng chỉ nhận quyền đọc URI tạm thời cho đúng file được chọn, rồi sao chép vào `filesDir/mama_photos`. Không cần `READ_MEDIA_IMAGES` / `READ_EXTERNAL_STORAGE`.
- **Sao lưu / khôi phục**: kênh `.../backup` dùng `ACTION_CREATE_DOCUMENT` / `ACTION_OPEN_DOCUMENT` → không cần quyền bộ nhớ.
- **Sinh trắc học**: `USE_BIOMETRIC` là quyền normal. Ứng dụng chỉ kiểm tra `BiometricManager.canAuthenticate(BIOMETRIC_WEAK)` (`biometricAvailable`). Nếu máy chưa đăng ký vân tay/khuôn mặt thì công tắc trong màn hình Bảo mật (`lib/screens/security.dart`) bị vô hiệu, không có hộp thoại xin quyền.
- **Báo thức**: dùng `setAndAllowWhileIdle` (không chính xác tuyệt đối) nên **không** cần `SCHEDULE_EXACT_ALARM` / `USE_EXACT_ALARM`.

## 2. Thông báo: các nơi kích hoạt trong UI

| Nơi | File | Khi nào |
|---|---|---|
| Lưu lịch khám có nhắc | `lib/screens/care.dart` → `showAppointmentEditor` (nút "Lưu lịch hẹn") | Có chọn nhắc, bật "Nhắc lịch khám" trong cài đặt thông báo và giờ nhắc còn ở tương lai |
| Cài đặt thông báo → Lưu | `lib/screens/notification_settings.dart` → `_save` | Bật "Nhắc hằng ngày" hoặc "Nhắc lịch khám" khi hệ thống đang chưa cho phép |
| Lời mời bật nhắc hằng ngày | `lib/screens/engagement_card.dart` (`daily-reminder-invite`) | Mở sheet cài đặt thông báo → đi qua `_save` ở trên |
| Nút "Mở cài đặt thiết bị" | `lib/screens/notification_settings.dart` | Hiện khi `status` = false; gọi `openSettings` |

Ứng dụng **không** xin quyền lúc khởi động hay lúc onboarding — chỉ xin khi người dùng vừa chủ động muốn một tính năng cần thông báo.

Kênh native `com.mitora.mama_journey/reminders` (`MainActivity.kt`, `lib/reminders.dart`):

| Method | Hiện hộp thoại? | Trả về |
|---|---|---|
| `status` | Không | `true` nếu có quyền **và** `areNotificationsEnabled()` |
| `permission` | Có (nếu API 33+ và chưa có quyền) | kết quả `status` sau khi người dùng trả lời |
| `permissionState` **(mới)** | Không | `{state: granted\|canAsk\|blocked, rationale: bool}` |
| `openSettings` | Mở màn hình Cài đặt → Thông báo của ứng dụng (`ACTION_APP_NOTIFICATION_SETTINGS`, API 26+; cũ hơn: chi tiết ứng dụng) | `true` nếu mở được |

## 3. Khi nào Android còn hiện hộp thoại, khi nào không

Android không có API "đã bị từ chối vĩnh viễn". Chỉ có `shouldShowRequestPermissionRationale(POST_NOTIFICATIONS)`:

| Tình huống | Có quyền | `shouldShowRationale` | Hệ thống còn hiện hộp thoại? |
|---|---|---|---|
| Chưa hỏi lần nào | không | **false** | Có |
| Đã "Không cho phép" **1 lần** | không | **true** | Có (lần cuối) |
| Đã "Không cho phép" **2 lần** (Android 11+) | không | **false** | **Không** – `requestPermissions` trả về DENIED ngay, không có UI |
| Người dùng tắt trong Cài đặt sau khi đã cho phép | không | true | Có |
| Bấm Back / chạm ra ngoài hộp thoại lần đầu | không | false | Có – không tính là từ chối |
| Có quyền nhưng tắt "Hiện thông báo" của ứng dụng | có | — | Không áp dụng – chỉ Cài đặt mới bật lại được |
| Android 12 trở xuống | (không có quyền runtime) | — | Không có hộp thoại; nếu thông báo bị tắt thì chỉ bật lại trong Cài đặt |

Vì "chưa hỏi lần nào" và "đã chặn" đều cho `rationale = false`, `MainActivity` lưu thêm vào SharedPreferences `mama_permission_state`:

- `notifications_asked` – đặt `true` ngay trước mỗi lần gọi `requestPermissions`.
- `notifications_blocked` – đặt `true` khi biết chắc hệ thống đã ngừng hỏi.

Trong `onRequestPermissionsResult` (`recordPermissionResult`):

1. Được cấp → xoá cả hai cờ.
2. Bị từ chối và kết quả về trong ≤ 350 ms mà `rationale` vẫn false → hệ thống không hiện UI → `blocked = true`.
3. `rationale` trước khi hỏi = true, sau khi hỏi = false → đây là lần "Không cho phép" thứ hai → `blocked = true`.
4. `rationale` trước và sau đều false (lần hỏi đầu) → người dùng chỉ đóng hộp thoại → xoá `asked` (lần sau vẫn coi là "lần đầu").

`permissionState` quyết định:

```
API < 33 ............................ allowed ? granted : blocked
API ≥ 33, đã có quyền ............... areNotificationsEnabled ? granted : blocked
API ≥ 33, rationale = true .......... canAsk (rationale: true)
API ≥ 33, blocked || asked .......... blocked
còn lại ............................. canAsk (rationale: false)
```

Phía Dart (`ReminderBridge.permissionState()`) đổi thành enum `NotificationPermission { granted, canAsk, askAgain, blocked, unsupported }`. Nếu bản native cũ chưa có method → fallback về `status` (true → granted, false → canAsk) để giữ hành vi cũ.

## 4. Luồng mới trong ứng dụng

Hàm chung `ensureNotificationPermission(context, s, reason:)` trong `lib/notification_permission.dart`, được gọi từ `care.dart` (lịch khám) và `notification_settings.dart` (lưu cài đặt):

```
 Người dùng bật/lưu một tính năng cần thông báo
                    │
                    ▼
          permissionState (không hiện gì)
                    │
   ┌──────────┬─────┴─────────┬──────────────────┐
   ▼          ▼               ▼                  ▼
granted    canAsk          askAgain            blocked
   │     (lần đầu)     (đã từ chối 1 lần)  (hệ thống không hỏi nữa)
   │          │               │                  │
   │          │       ┌───────▼────────┐  ┌──────▼───────────────────┐
   │          │       │ Hộp thoại giải │  │ Hộp thoại của app:       │
   │          │       │ thích (app)    │  │ "Bật thông báo trong     │
   │          │       │ [Tiếp tục]     │  │  Cài đặt"                │
   │          │       │ [Để sau]       │  │ [Mở cài đặt] [Để sau]    │
   │          │       └──┬──────────┬──┘  └──┬───────────────────┬──┘
   │          │   Tiếp tục        Để sau  Mở cài đặt          Để sau
   │          ▼          ▼          │        ▼                    │
   │     Hộp thoại hệ thống ◄───────┘   openSettings              │
   │     (POST_NOTIFICATIONS)  (không)  (Cài đặt → Thông báo)     │
   │          │                          │ quay lại app:          │
   ▼          ▼                          ▼ sheet tự đọc lại status│
 true    true / false                  false                    false
```

- Để sau / Back / chạm nền luôn trả `false` và **không** gọi hệ thống.
- Ở trạng thái `blocked` ứng dụng không bao giờ gọi `requestPermissions` nữa (vô ích).
- Lịch khám vẫn được lưu dù không có quyền; snackbar cũ "Đã lưu lịch, không đặt được nhắc…" vẫn hiện.

## 5. Thiết kế hộp thoại

`NotificationPermissionDialog` có cùng bố cục với `MamaConfirmDialog` (`lib/mama_dialogs.dart`) nhưng mọi màu lấy từ palette đang chọn:

- Nền: gradient `surface` → `surface` pha `heroBottom`; viền trắng; bóng `ink` 20 %.
- Lớp phủ: `ink` 50 % (giống `showMamaSheet`).
- Minh hoạ: `ClayArt` (`Clay.calendar` cho lịch khám/chung, `Clay.mother` cho nhắc hằng ngày) trên vòng tròn `heroGradient`, huy hiệu `lavender` + icon `MamaIcons.notification` / `notificationOff`.
- Danh sách lợi ích trong `claySurface(color: lavender)` với `MamaIcons.checkCircle` màu `purple`.
- Nút chính: `PrimaryAction` (`buttonGradient`), nút phụ: `OutlinedButton` viền `lilacBorder`. Màn hẹp / chữ lớn → xếp dọc, nút chính ở trên.
- Không dùng Material icons. Đã kiểm tra ở cả 5 palette (lavender, forest, terracotta, tide, washi), cả tiếng Việt và tiếng Anh, màn 320×568 không tràn (`test/notification_permission_test.dart`).

## 6. Kiểm thử

`test/notification_permission_test.dart`:

- `permissionState` đọc đúng mọi kết quả native và fallback về `status`.
- granted → không hộp thoại; lần đầu → gọi thẳng hệ thống; đã từ chối 1 lần → hộp thoại giải thích rồi mới gọi hệ thống; "Để sau"/chạm nền → không gọi; blocked → hộp thoại riêng, nút chính gọi `openSettings`, không bao giờ gọi `permission`.
- 20 test giao diện: 5 palette × 2 ngôn ngữ × 2 trạng thái.
- Ảnh xem trước: `PERMISSION_PREVIEW_DIR=/thư/mục flutter test test/notification_permission_test.dart`.

Cần thử thêm trên máy thật Android 13+: từ chối 2 lần rồi bật lại tính năng → phải thấy hộp thoại "Bật thông báo trong Cài đặt".

## Strings to translate

Các chuỗi tiếng Anh mới (khoá cho `translation_catalog.dart` / `translations_extra.dart`). Tiếng Việt tương ứng nằm trong `lib/notification_permission.dart`.

- `Turn on notifications in Settings`
- `Allow notifications?`
- `We'll remind you before each appointment so you never miss one.`
- `A gentle daily nudge helps you keep logging and caring for yourself.`
- `Notifications let you get appointment and routine reminders on time.`
- `Notifications are off for this app, so your phone can't ask again.`
- `On-time prenatal appointment reminders`
- `Medication, vitamin and daily routine reminders`
- `You can turn them off anytime`
- `In Settings: tap Notifications, then turn on Allow notifications.`
- `Next, tap “Allow” in the system dialog.`
- `Open settings`
- `Continue`
- `Not now`
- `Could not open device settings.` (đã có sẵn ở `notification_settings.dart`)
