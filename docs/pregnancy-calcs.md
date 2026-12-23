# Các phép tính thai kỳ — đánh giá và triển khai

Ngày: 2026-12-23. Phạm vi: 10 tính năng trong danh sách đề xuất. Nguyên tắc: app là **nhật ký cá nhân, không phải thiết bị y tế** (chính sách sức khỏe của Google Play). Chỉ dùng công thức/bảng đã công bố với giá trị chính xác; không chẩn đoán, không percentile, không nhãn "bình thường/bất thường", không tự đặt quy tắc "đi viện". Mọi màn hình kết quả có dòng *"Chỉ để tham khảo, không phải lời khuyên y tế."*

## 1. Bảng kết luận

| # | Tính năng | Đã có trong app? | Nguồn dữ liệu | Rủi ro y khoa / chính sách | Kết luận |
|---|---|---|---|---|---|
| 1 | Ngày dự sinh (Naegele, siêu âm) | **Có**: `lib/pregnancy_dating.dart` — kỳ kinh cuối (280 ngày + chênh lệch chu kỳ), ngày dự sinh đã biết, ngày thụ thai (+266), tuổi thai đã biết tại một ngày khám | Naegele; MSD Manual; NHS | Thấp — đã ghi "ưu tiên ngày bác sĩ xác định" | **Giữ nguyên.** Siêu âm: phiếu siêu âm luôn in sẵn tuổi thai → nhập qua "Tuổi thai đã biết" + ngày siêu âm. **Không thêm tính từ CRL**: có nhiều phiên bản công thức (Robinson 1975 gốc, Robinson hiệu chỉnh ×1,037, INTERGROWTH-21st 2014) cho kết quả lệch nhau 1–2 ngày; tôi không xác minh được phiên bản máy siêu âm ở Việt Nam dùng, nên kết quả có thể khác phiếu và gây hoang mang |
| 2 | Tuổi thai | **Có**: `PregnancyProgress` (`lib/state.dart`) tính từ ngày dự sinh | Như trên | Thấp | **Giữ nguyên** |
| 3 | Kích thước thai nhi tham khảo | **Có**: `lib/baby_size.dart` — chiều dài theo NHS, cân nặng 50th percentile Hadlock 1991 từ tuần 20 | NHS; Hadlock 1991 | Thấp khi chỉ là minh hoạ theo tuần | **Giữ nguyên, không thêm percentile WHO/INTERGROWTH.** Xếp percentile cho số đo của chính người dùng là đánh giá tăng trưởng (chẩn đoán) → vi phạm phạm vi nhật ký |
| 4 | Cân nặng thai qua siêu âm (Hadlock) | Chưa | Hadlock 1985 (AJOG 151:333) — công thức công khai, đã đối chiếu | Trung bình — chỉ hiện con số ước tính, không percentile, không nhận xét to/nhỏ | **Đã xây** (có giới hạn) |
| 5 | Mức tăng cân khuyến nghị (BMI + IOM) | Chưa (app cố ý không đặt mục tiêu) | IOM 2009, Bảng S-1 — giá trị chính xác | Trung bình — chỉ hiển thị khoảng tham khảo trung tính, không tô màu, không "đúng/sai hướng" | **Đã xây** (có giới hạn: chỉ đơn thai, chỉ tổng mức tăng) |
| 6 | Xác suất chuyển dạ theo tuần | Không | Có nghiên cứu dân số nhưng khác nhau theo quần thể, năm, tỉ lệ khởi phát chuyển dạ/mổ chủ động; không có bảng chuẩn quốc tế duy nhất | Cao — con số "xác suất sinh tuần này" dễ bị hiểu như dự đoán cá nhân | **Không xây** |
| 7 | Khung giờ bé đạp | Có dữ liệu (phiên đếm) nhưng chưa có thống kê | Lịch sử của chính người dùng | Thấp nếu chỉ mô tả | **Đã xây**: biểu đồ 24 giờ + khung 3 giờ ghi nhiều nhất (30 ngày) — *mô tả lúc mẹ đếm*, không đánh giá sức khỏe bé |
| 8 | Xu hướng cơn gò | Có bấm giờ, chưa có thống kê | Lịch sử của chính người dùng | Trung bình — không được kèm quy tắc 5-1-1 hay "đi viện" tự đặt | **Đã xây**: số cơn, thời lượng TB, khoảng cách TB trong 60 phút + 2 biểu đồ 12 cơn gần nhất. Giữ nguyên lời nhắc khẩn cấp đã có |
| 9 | Dự đoán triệu chứng | Không | Không có mô hình được kiểm chứng; dữ liệu một người quá ít | Cao — "dự đoán" triệu chứng là tuyên bố y khoa | **Không xây.** Báo cáo sức khỏe hiện đã liệt kê triệu chứng + số ngày; thêm mẫu theo thứ trong tuần có giá trị thấp |
| 10 | Dự đoán tâm trạng | Không | Như trên; ML cần dữ liệu lớn, có thể đưa ra dự báo sai về sức khỏe tâm thần | Cao — liên quan trầm cảm chu sinh | **Không xây.** Báo cáo hiện có đếm 5 mức tâm trạng; biểu đồ tâm trạng theo thời gian (mô tả) có thể làm sau, xem `docs/charts-audit.md` mục 9 |

## 2. Công thức đã dùng

### 2.1 Cân nặng thai ước tính — Hadlock 1985
Số đo theo **cm**, kết quả theo gam (`lib/pregnancy_calcs.dart`):

- HC, AC, FL (mặc định — mô hình chính xác nhất trong tổng quan hệ thống, xem nguồn):
  `log10(EFW) = 1.326 − 0.00326·AC·FL + 0.0107·HC + 0.0438·AC + 0.158·FL`
- BPD, HC, AC, FL (khi người dùng nhập thêm BPD):
  `log10(EFW) = 1.3596 − 0.00386·AC·FL + 0.0064·HC + 0.00061·BPD·AC + 0.0424·AC + 0.174·FL`

Ví dụ kiểm thử: HC 33,5 · AC 34 · FL 7,2 cm → ≈ 3 260 g; thêm BPD 9,3 → ≈ 3 284 g. HC 18 · AC 15,5 · FL 3,3 → ≈ 357 g (gần mốc 331 g tuần 20 của Hadlock 1991 trong `baby_size.dart`).
Giới hạn nhập (chỉ để bắt lỗi gõ mm↔cm, không phải ngưỡng y khoa): BPD 2–11, HC 8–40, AC 8–45, FL 1–9 cm. Người dùng chọn mm hoặc cm.
Không lưu kết quả, không percentile, không so sánh với tuần thai.

### 2.2 Mức tăng cân tham khảo — IOM 2009 (đơn thai)

| BMI trước mang thai (WHO) | Tổng mức tăng |
|---|---|
| < 18,5 | 12,5–18 kg |
| 18,5–24,9 | 11,5–16 kg |
| 25,0–29,9 | 7–11,5 kg |
| ≥ 30 | 5–9 kg |

BMI = cân nặng (kg) / chiều cao (m)². Chiều cao và cân nặng trước mang thai lưu trong `MamaState.heightCm`, `prePregnancyWeightKg` (tuỳ chọn, có trong bản sao lưu). Hiển thị: BMI, nhóm, khoảng tổng mức tăng, và "đã thay đổi so với trước mang thai" (số đo mới nhất − cân nặng trước). Không hiển thị tốc độ tăng theo tuần (các nguồn thứ cấp làm tròn khác nhau: 0,5/0,4/0,3/0,2 so với 0,51/0,42/0,28/0,22 kg/tuần) và không có hướng dẫn song thai (IOM chỉ đưa "tạm thời"). Chỉ hiện khi đang mang thai (ẩn ở chế độ hậu sản).

### 2.3 Thống kê mô tả
- **Khung giờ đạp**: đếm từng lần ghi chuyển động theo giờ (0–23) trong 30 ngày; khung 3 giờ (0,3,…,21) có tổng lớn nhất; hoà thì lấy khung sớm hơn.
- **Cơn gò**: các cơn bắt đầu trong 60 phút trước hiện tại; thời lượng TB = trung bình (kết thúc − bắt đầu); khoảng cách TB = (bắt đầu cơn cuối − bắt đầu cơn đầu) / (số cơn − 1).

## 3. Nguồn

- Naegele / cách tính theo kỳ kinh: MSD Manual Professional — Gestational Age; NHS Due date calculator (đã dùng trong `pregnancy_dating.dart`).
- Hadlock FP, Harrist RB, Sharman RS, Deter RL, Park SK. *Estimation of fetal weight with the use of head, body, and femur measurements — a prospective study.* Am J Obstet Gynecol 1985;151(3):333–337. Bản PDF: <https://obgyn.utoronto.ca/sites/default/files/Hadlock%20Model%20for%20EFW%20AC-FL-HC%20-%20AJOG%201985.pdf>. Công thức 4 chỉ số cũng được liệt kê tại <https://perinatology.com/calculators/hadlock%204.htm>.
- Tổng quan hệ thống so sánh các mô hình EFW (Hadlock 1985 HC/AC/FL chính xác nhất): Hammami A, et al. Ultrasound Obstet Gynecol 2018 — <https://obgyn.utoronto.ca/sites/default/files/Comparison%20of%20models%20-%20Nicolaides%20-%20UOG%202018.pdf>.
- Institute of Medicine & National Research Council. *Weight Gain During Pregnancy: Reexamining the Guidelines.* National Academies Press, 2009 — <https://www.ncbi.nlm.nih.gov/books/NBK32799/>; bảng tóm tắt: MSD Manual — <https://msdmanuals.com/professional/multimedia/table/guidelines-for-weight-gain-during-pregnancy>.
- Hadlock FP, et al. *In utero analysis of fetal growth: a sonographic weight standard.* Radiology 1991;181:129–133 (đã dùng trong `baby_size.dart`).
- CRL (không triển khai): Robinson HP, Fleming JE. Br J Obstet Gynaecol 1975;82:702–710 — <https://pubmed.ncbi.nlm.nih.gov/1182090/>; Papageorghiou AT, et al. INTERGROWTH-21st, Ultrasound Obstet Gynecol 2014 — <https://openaccess.sgul.ac.uk/id/eprint/107358/1/International_standards_early_fetal_size_pregnancy_dating_ultrasound_measurement_crown_rump.pdf>.

## 4. Đã triển khai ở đâu

- `lib/pregnancy_calcs.dart` (mới) — hàm thuần: Hadlock, BMI/IOM, thống kê đạp, thống kê cơn gò.
- `lib/screens/pregnancy_calcs_screens.dart` (mới) — `FetalWeightScreen`, `WeightGainReferenceCard` + sheet nhập chiều cao/cân nặng trước mang thai, `KickPatternCard`, `ContractionTrendCard`, `ReferenceOnlyNote`. Dùng token theme (`claySurface`, `heroGradient`, `purple`, `muted`, `lavender`, `violet`, `coral`, `lilacBorder`), `ClayArt`, `MamaIcons`, `SoftCard`, `MamaTrendChart`; không mã màu cứng, không icon Material.
- `lib/screens/tools.dart` — thêm ô "Cân nặng thai ước tính" (nhóm Theo dõi bé); thẻ khung giờ trong màn Đếm cú đạp (khi có lịch sử); thẻ xu hướng trong Bấm giờ cơn gò (khi có dữ liệu); thẻ IOM trong Nhật ký cân nặng (chỉ khi mang thai).
- `lib/state.dart` — thêm `heightCm`, `prePregnancyWeightKg` (tải/lưu tương thích ngược, xoá khi reset, nằm trong backup vì backup lưu toàn bộ JSON), `setWeightGainBaseline()`.
- Test: `test/pregnancy_calcs_test.dart` (12 test công thức), `test/pregnancy_calcs_widgets_test.dart` (10 test widget, gồm 5 bảng màu).

## 5. Strings to translate

Tiếng Việt nằm ngay trong code (`s.t(vi, en)`); dưới đây là chuỗi tiếng Anh mới cần thêm vào catalog dịch (không sửa `translation_catalog.dart` / `translations_extra.dart` trong lượt này):

- For reference only, not medical advice.
- Estimated fetal weight
- From scan measurements
- Copy the measurements from your scan report to see the Hadlock (1985) weight estimate.
- Report measurements
- Head circumference (HC)
- Abdominal circumference (AC)
- Femur length (FL)
- Biparietal diameter (BPD)
- Optional
- HC, AC and FL are all needed and must be valid. Check the mm or cm unit.
- Enter HC, AC and FL to see the estimate. BPD enables the four-measurement formula.
- Ultrasound estimates carry error. The result does not say whether growth is fast or slow; ask your clinician about your scan.
- Estimated weight
- BMI under 18.5
- BMI 18.5–24.9
- BMI 25.0–29.9
- BMI 30 or more
- Reference weight gain (IOM 2009)
- Add your height and pre-pregnancy weight
- Edit
- Pre-pregnancy BMI
- Total gain over the pregnancy (singleton)
- Change since before pregnancy
- General IOM guidance for singleton pregnancies; twins, health conditions or teen pregnancy need a target set by your clinician.
- Before pregnancy
- Used for BMI and the reference weight gain
- Save
- Height
- Pre-pregnancy weight
- Saved
- Time of day
- When you logged movements
- Last $days days · $total logged
- No data yet
- Most from $start to $end
- Save a few sessions to see the time pattern.
- You logged the most between $start and $end.
- It shows when you counted and does not assess your baby’s wellbeing.
- Trend
- Last 60 minutes
- Count
- Avg duration
- Avg interval
- Duration of the last $chartCount (seconds)
- s
- Start-to-start interval (minutes)
- min
- Figures only summarise the times you recorded.
