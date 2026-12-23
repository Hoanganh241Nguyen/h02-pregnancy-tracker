# Kiểm kê màn hình biểu đồ — Mamá Journey

Chỉ đọc code (không sửa, không chạy emulator). Ngày: 2026-12-23.

## 1. Thành phần biểu đồ dùng chung

- Chỉ có **một** widget biểu đồ: `MamaTrendChart` (`lib/trend_chart.dart:7`), vẽ bằng `CustomPaint` (`_TrendPainter`, `trend_chart.dart:188`). Không dùng thư viện chart ngoài.
- `HistoryChart` (`lib/screens/care.dart:387`) chỉ là wrapper mỏng của `MamaTrendChart`.
- Đặc điểm: đường nối các điểm, **ngắt đoạn ở ngày thiếu** (không nội suy, không coi thiếu = 0, `trend_chart.dart:262`); chạm/kéo để xem giá trị (`:125-140`); trục "đẹp" 1/2/5×10ⁿ (`niceAxis`, `:173`); `zeroBaseline` bật/tắt; 1 điểm thì hiện "Ghi thêm 1 lần nữa" (`:98`); không có mục tiêu/ngưỡng/màu tốt-xấu (ghi rõ ở `:5`).
- Hạn chế chung: trục X là **chỉ số mẫu cách đều**, không phải trục thời gian thực (các lần đo cách nhau 1 ngày hay 1 tháng đều vẽ cùng khoảng cách); nhãn chỉ dạng `d/m` (không có năm); chỉ một series mỗi biểu đồ; không có đường tham chiếu; không zoom/cuộn.

## 2. Bảng theo từng chỉ số

| Chỉ số | Có biểu đồ? | Vào bằng đường nào | Hiển thị gì | Khoảng thiếu sót |
|---|---|---|---|---|
| **Cân nặng mẹ** | Có | Công cụ → Cân nặng (`tools.dart:117`); hậu sản: `postpartum.dart:733` → `WeightScreen` (`tools.dart:1307`, chart ở `:1414`) | Đường cân nặng của N lần đo gần nhất, chip 7/14/30 **lần** (`:1387`), đơn vị kg/lb theo cài đặt, `zeroBaseline:false`, ô "thay đổi trong giai đoạn" | Trục là số lần đo, không phải tuần thai; không mốc trước mang thai; không chọn khoảng ngày |
| **Cân nặng bé** | Có | Home hậu sản → thẻ "Tăng trưởng của bé" (`postpartum.dart:1592`, mở `:1623`) hoặc Công cụ hậu sản (`:716`) → `BabyGrowthScreen` (`:1651`, chart `:1713`) | `SegmentedButton` đổi cân nặng/chiều dài/vòng đầu (`:1692`); mọi lần đo, kg/lb; có danh sách lần đo + tuổi bé | Không có đường percentile WHO; trục X không theo tuổi (tháng); chỉ khi có đo |
| **Chiều dài bé** | Có | Cùng màn hình trên (tab "length") | cm, cùng biểu đồ | Như trên |
| **Vòng đầu bé** | Có | Cùng màn hình trên (tab "head") | cm | Như trên |
| **Huyết áp tâm thu / tâm trương / mạch** | Có | Công cụ → Huyết áp (`tools.dart:126`) / `postpartum.dart:740` → `VitalsScreen` (`care.dart:822`, biểu đồ `:845-905`) | 3 biểu đồ riêng, 7 lần ghi gần nhất, mmHg/bpm; kèm lời nhắc app không phân loại | Cố định 7 lần, không đổi khoảng; không gộp tâm thu+tâm trương cùng 1 biểu đồ |
| **Nước uống** | Có | Báo cáo sức khỏe `HealthHistoryScreen` (`care.dart:418`; mở từ `tools.dart:108`, `home.dart:317`, `postpartum.dart:849`, `care.dart:175`) | Trung bình các ngày có ghi trong 7/30/90 ngày (gộp theo nhóm 1/5/15 ngày, `care.dart:449`), ml | Gộp trung bình làm mất chi tiết ở 30/90 ngày |
| **Giấc ngủ mẹ** | Có | Cùng Báo cáo sức khỏe | giờ ngủ, 7/30/90 ngày | Như trên |
| **Vận động** | Có | Cùng Báo cáo sức khỏe | phút | Như trên |
| **Tâm trạng** | Không phải đường | Cùng Báo cáo sức khỏe, mục Tâm trạng (`care.dart:~660`) | Thanh đếm số ngày theo 5 mức | Không có diễn biến theo thời gian |
| **Triệu chứng** | Không phải biểu đồ | Cùng màn hình (`care.dart:~725`) | Danh sách + số ngày + mức | Không có xu hướng |
| **Đường huyết** | **Không** | `GlucoseScreen` (`pregnancy_extras.dart:602`; mở từ `tools.dart:157`) | Chỉ "Số đo gần nhất" + danh sách, lọc theo đơn vị (`:751`) | Thiếu biểu đồ; khó vì lẫn mg/dL & mmol/L và nhiều bối cảnh (đói, sau ăn) |
| **Đếm cử động thai** | **Không** | `KickScreen` (`tools.dart:502`; `:205`) | Bộ đếm phiên + danh sách phiên đã lưu (~`:705`) | Không có biểu đồ số cử động/phiên theo ngày |
| **Cơn co** | **Không** | `ContractionsScreen` (`tools.dart:822`) | Cơn gần nhất, khoảng cách, danh sách (`:855-991`) | Không có biểu đồ độ dài / khoảng cách giữa cơn |
| **Bú / ngủ / tã của bé** | **Không** | `BabyJournalScreen` (`postpartum.dart:1407`) | Nhật ký theo ngày, chip lọc loại (`:1477-1484`), thêm cữ bú | Không có tổng theo ngày (số cữ bú, giờ ngủ, số tã) hay xu hướng nhiều ngày |
| **Dung tích/cân nặng bé theo tuần thai (bầu)** | Không | `BabySizeScreen`/`WeekScreen` (`insights.dart:378,113`) | Kích thước minh hoạ theo tuần | Không phải dữ liệu người dùng; không cần biểu đồ |

## 3. Khoảng trống chính

1. Không có biểu đồ: đường huyết, cử động thai, cơn co, bú/ngủ/tã của bé (chỉ danh sách).
2. Cân nặng bé/mẹ: trục X theo số lần đo, không theo thời gian thực/tuần thai/tuổi bé; không đường tham chiếu (WHO, IOM).
3. Khoảng thời gian không đồng nhất: Báo cáo sức khỏe 7/30/90 ngày; cân nặng mẹ 7/14/30 lần; huyết áp cố định 7 lần; cân nặng bé toàn bộ.
4. Nhãn trục chỉ `d/m`, không năm → mơ hồ khi dữ liệu kéo dài > 1 năm.
5. Gộp 30/90 ngày bằng trung bình theo nhóm, không thấy biến động từng ngày.

## 4. Đề xuất ưu tiên

Cột "An toàn" = chỉ hiển thị số người dùng tự ghi, không cần diễn giải y khoa.

| # | Đề xuất | Công sức | An toàn? |
|---|---|---|---|
| 1 | **Biểu đồ nhật ký bé theo ngày** (số cữ bú, tổng giờ ngủ, số tã/ngày; cột 7/14 ngày) trong `BabyJournalScreen`. Cần widget cột mới hoặc mở rộng `MamaTrendChart` | Trung bình | Có (chỉ đếm/tổng) |
| 2 | **Trục thời gian thực** cho `MamaTrendChart` (vị trí theo ngày thay vì chỉ số; nhãn có năm khi cần) — sửa cho cân nặng, huyết áp, cân nặng bé | Trung bình | Có |
| 3 | **Chọn khoảng thời gian thống nhất** (7/30/90 ngày / Tất cả) cho cân nặng mẹ, huyết áp | Thấp | Có |
| 4 | **Biểu đồ cử động thai**: số cử động và thời gian mỗi phiên theo ngày (dùng lại `MamaTrendChart`) | Thấp | Có, nhưng không kèm ngưỡng "bình thường/đáng lo" |
| 5 | **Biểu đồ đường huyết**: chọn đơn vị (mg/dL hoặc mmol/L, không trộn), lọc theo bối cảnh; chỉ vẽ số đo | Trung bình | Có nếu không tô màu/ngưỡng; đây là dữ liệu nhạy cảm nên giữ dòng nhắc hỏi bác sĩ |
| 6 | **Biểu đồ cơn co** (độ dài + khoảng cách giữa các cơn của một đợt) | Trung bình | Chỉ khi không nêu quy tắc "đi viện" (5-1-1) — đó là diễn giải y khoa |
| 7 | **Cân nặng mẹ theo tuần thai** (trục = tuần, dựa `currentWeek`/ngày dự sinh) | Trung bình | Trục tuần: có. Đường khuyến nghị tăng cân theo BMI: **không**, cần nội dung y khoa được duyệt |
| 8 | **Đường percentile WHO cho bé** (trục tuổi, theo giới tính) | Cao (bảng LMS, giới tính, tháng tuổi/non tháng) | **Không** — đó là đánh giá tăng trưởng; chỉ làm khi có nguồn WHO chính thức, có duyệt y khoa và disclaimer; hiện app cố ý không làm (`postpartum.dart:1646`) |
| 9 | Xu hướng tâm trạng theo thời gian, gộp tâm thu+tâm trương cùng biểu đồ, nhãn 30/90 ngày không gộp trung bình | Thấp | Có |

Nên làm theo thứ tự 2 → 3 → 1 → 4 → 5 (nền tảng trước, rồi các biểu đồ chỉ-số-liệu); 6–8 chỉ làm sau khi chốt phạm vi y khoa.

## 5. Lưu ý

- Số dòng có thể lệch vì các session khác đang sửa cùng thư mục; vị trí đánh dấu `~` là ước lượng.
- Chưa kiểm tra mô-đun xuất PDF/báo cáo (nếu có) và `insights.dart` ngoài những chỗ trên.
