# Đặt tên app để tối ưu lượt cài (Google Play)

Ngày: 23/12/2026. Bổ sung cho `ASO_Mama_Journey.md` (bản đó viết cho thị trường Việt Nam, khi app mới có 2 ngôn ngữ).

## 1. Điều đã thay đổi kể từ lần ASO trước

- App giờ có **20 ngôn ngữ**, nên có thể làm tiêu đề riêng cho từng ngôn ngữ trong Play Console (Store listing → Add translations).
- App có **cả chế độ sau sinh**: theo dõi bé, bú, ngủ, tã. Như vậy tên app có thể bắt cả hai nhóm từ khóa "pregnancy" và "baby". Nhiều đối thủ đang đặt tên theo kiểu này:
  - Koza: Pregnancy & Baby Tracker
  - "Pregnancy Tracker & Baby App" (com.wte.view)

## 2. Nguyên tắc (từ chính sách Google và tài liệu ASO)

1. **Tối đa 30 ký tự.** Không dùng emoji, không viết hoa toàn bộ.
2. **Không dùng từ chỉ thứ hạng hay giá trong tên:** "best", "#1", "free", "new", "miễn phí", "tốt nhất".
3. **Tiêu đề là chỗ có trọng số tìm kiếm cao nhất**, sau đó đến mô tả ngắn (80 ký tự). Google không công bố thuật toán; đây là nhận định của các bên làm ASO như AppTweak và AppsFlyer.
4. **Thương hiệu chưa ai biết thì nên dùng "thương hiệu + từ khóa".** Theo AppTweak, từ khóa trong tên giúp người xem hiểu ngay app làm gì, nên tăng tỉ lệ cài. Chỉ thương hiệu lớn mới dùng tên trơn.
5. **Không có nghiên cứu công khai nào đo con số cụ thể** cho việc đổi tên. Vì vậy phải tự đo bằng Store listing experiments trong Play Console.

## 3. Đề xuất

### Cấu trúc: `Mamá: <từ khóa chính của thị trường>`

- **Giữ "Mamá" làm thương hiệu.** Tên ngắn, dễ nhớ, đọc được ở mọi ngôn ngữ, khớp với icon và splash.
- **Khi chạy quảng cáo, nên viết "Mamá" kèm từ khóa.** Có thể người dùng gõ "mama" không dấu. Mình chưa kiểm chứng việc Play có bỏ qua dấu khi tìm kiếm hay không.
- **Tên dưới icon giữ "Mamá Journey"** (12 ký tự, không bị cắt). Tên này không ảnh hưởng tìm kiếm.

### Tiêu đề theo ngôn ngữ (đã đếm ký tự)

| Ngôn ngữ | Tiêu đề | Ký tự | Ghi chú |
|---|---|---|---|
| vi (chính) | Mamá: Theo dõi thai kỳ mẹ bầu | 29 | Giữ nguyên: "theo dõi thai kỳ" và "mẹ bầu" là 2 cụm mạnh nhất (xem bản ASO trước) |
| vi (test B) | Mamá: Thai kỳ, mẹ bầu & em bé | 29 | Thêm nhóm "em bé" cho người dùng sau sinh |
| en (chính) | Mamá: Pregnancy & Baby Tracker | 30 | Bắt cả "pregnancy tracker" và "baby tracker" |
| en (test B) | Pregnancy Tracker & Baby: Mamá | 30 | Từ khóa lên đầu: dễ đọc hơn khi tên bị cắt trong kết quả tìm kiếm |
| es | Mamá: Embarazo semana a semana | 30 | |
| pt | Mamá: Gravidez semana a semana | 30 | |
| fr | Mamá: Suivi grossesse & bébé | 28 | |
| de | Mamá: Schwangerschaft & Baby | 28 | |
| it | Mamá: Gravidanza e neonato | 26 | |
| pl | Mamá: Kalendarz ciąży | 21 | Bản có "i dziecko" dài 31, vượt giới hạn |
| ru | Mamá: Беременность по неделям | 29 | |
| tr | Mamá: Hamilelik Takibi & Bebek | 30 | |
| id | Mamá: Kalender Kehamilan | 24 | |
| ms | Mamá: Kehamilan & Bayi | 22 | |
| fil | Mamá: Pregnancy Tracker | 23 | Người dùng Philippines thường tìm bằng tiếng Anh |
| hi | Mamá: Pregnancy Tracker हिंदी | 29 | Người dùng Ấn Độ hay gõ "pregnancy tracker" kèm "hindi" |
| bn | Mamá: গর্ভাবস্থা ট্র্যাকার | 26 | |
| ur | Mamá: حمل ٹریکر اور بچہ | 23 | |
| ar | Mamá: متابعة الحمل والطفل | 25 | |
| ja | Mamá: 妊娠・出産・育児記録 | 16 | |
| ko | Mamá: 임신 주차별 & 육아 기록 | 20 | |
| th | Mamá: ติดตามการตั้งครรภ์ | 24 | |

**Cần kiểm chứng trước khi dùng.** Các từ khóa của ngôn ngữ ngoài vi và en dựa trên cách các app cùng nhóm thường đặt tên, chưa có dữ liệu lượng tìm kiếm. Trước khi dùng, với mỗi thị trường:
1. Gõ thử từ khóa trong ô tìm kiếm của Play (đặt quốc gia đó) để xem gợi ý tự động.
2. Xem tên của 5 app đứng đầu.
3. Nhờ người bản ngữ đọc lại.

### Mô tả ngắn (80 ký tự) đi kèm

Mô tả ngắn nên chứa những từ khóa không nhét vừa tiêu đề:
- **vi:** giữ bản cũ (tuần thai, ngày dự sinh, đếm cử động, cơn gò, lịch khám).
- **en:** "Pregnancy week by week, due date, kick counter, contraction timer & baby log" (77 ký tự).

## 4. Thứ tự triển khai

1. **Đổi tiêu đề en** sang "Mamá: Pregnancy & Baby Tracker" và **thêm tiêu đề cho 18 ngôn ngữ còn lại.** Nếu chỉ làm một việc, đây là việc nên làm: listing không có bản dịch sẽ hiện tiếng Anh ở các nước đó.
2. **Chạy Store listing experiment** với tên A và B ở vi và en, tối thiểu 7 ngày mỗi test. Đo bằng *retained first-time installers*.
3. **Sau 4 tuần,** xem Play Console → Acquisition → Search terms. Đổi từ khóa trong tiêu đề sang từ đang thật sự mang lại lượt cài.

## Nguồn

- [Google Play: chính sách metadata](https://support.google.com/googleplay/android-developer/answer/9898842)
- [Google Play: best practice cho store listing](https://support.google.com/googleplay/android-developer/answer/13393723)
- [Android Developers Blog: hướng dẫn metadata 2021](https://android-developers.googleblog.com/2021/04/updated-guidance-to-improve-your-app.html)
- [AppTweak: Keywords vs. brand name trong tiêu đề](https://www.apptweak.com/en/aso-blog/optimizing-your-app-title-keywords-vs-brand-name)
- [AppTweak: App name guidelines](https://www.apptweak.com/en/aso-blog/app-name-guidelines-and-best-practices)
- [AppsFlyer: ASO guide](https://www.appsflyer.com/resources/guides/aso/)
- Đối thủ trên Play:
  - [Koza: Pregnancy & Baby Tracker](https://play.google.com/store/apps/details?id=com.forcell.koza)
  - [Pregnancy Tracker & Baby App](https://play.google.com/store/apps/details?id=com.wte.view)
  - [Carea: Pregnancy Tracker](https://play.google.com/store/apps/details?id=com.carea.app)
