# Mamá Journey — Articles & Medical Disclaimer QA

Ngày cập nhật: 20/12/2026. Chỉ cập nhật source, không build APK.

## Nội dung và trải nghiệm

- 48 bài song ngữ Việt–Anh (38 bài mới; giữ 10 ID cũ, dữ liệu đã lưu/đã đọc).
- 8 chủ đề: em bé, dinh dưỡng, triệu chứng, sức khỏe, tinh thần, khám & chăm sóc, sinh nở, sau sinh. Có nguồn HTTPS NH‌S, CDC hoặc MedlinePlus ở mỗi bài.
- 48 minh họa bài viết riêng; 28 icon clay WebP mới, 62 clay asset icons trong bộ chung. Không thêm dependency.
- Tìm cả nội dung, hỗ trợ tiếng Việt có dấu/không dấu và tiếng Anh. Lọc chủ đề, giai đoạn, đã lưu, đã đọc; số bài theo kết quả; bỏ lọc; ưu tiên bài chưa đọc và phù hợp giai đoạn trên Home. Bài liên quan, đánh dấu đã đọc, lưu/bỏ lưu, hiển thị tên nguồn và sao chép liên kết.
- Miễn trừ song ngữ: onboarding, thư viện kiến thức, bài viết, Công cụ, Cá nhân. Thông tin về mục đích, giới hạn của ước tính và nhật ký, cấp cứu, nguồn nội dung và sử dụng có trách nhiệm. Bài có dấu hiệu cảnh báo được bổ sung thông báo rõ ràng; không đánh giá hay xác nhận an toàn bằng ứng dụng.
- Nội dung được diễn giải từ nguồn tham khảo sức khỏe công cộng. Chưa được bác sĩ sản khoa thẩm định. Mẫu miễn trừ store nằm trong qa/Mama_Journey_Store_Disclaimer.md; chưa thay đổi listing Google Play.

## Kết quả QA

- Flutter test: 202/202 pass, gồm kiểm tra dữ liệu, tìm kiếm, bộ lọc ghép, lưu/đọc, bảo toàn ID, mở màn miễn trừ, bài có cảnh báo và responsive; toàn bộ test hồi quy từ bản trước chạy lại.
- Dart analysis: 0 error, 0 warning, 119 lint/info.
- Test render riêng: 1/1 pass, tạo 10 ảnh thật từ widget Flutter; rà soát đủ 10 trạng thái trong hai preview tổng hợp.
- Không APK/AAB, không đổi package/version/signing, không thay dependency, không thay native code.
- Chưa xác nhận trên thiết bị Android/iOS thật, chưa kiểm thử screen reader, hiệu năng FPS hoặc chuyển liên kết nguồn trực tiếp đến browser (bản này hỗ trợ sao chép URL). Kiểm thử kỹ thuật không phải thẩm định y khoa, không chứng minh tuân thủ pháp lý hay bảo đảm được store phê duyệt.

## Các điểm kiểm tra hồi quy

| Kiểm tra | Kết quả |
|---|---|
| 48 ID độc lập, 2 ngôn ngữ, nguồn, giai đoạn, asset duy nhất | PASS |
| Tìm tiếng Việt có dấu/không dấu, Unicode tổ hợp, tiếng Anh | PASS |
| Lọc sau sinh, chủ đề, lưu bài và reset | PASS |
| Giữ trạng thái đọc/lưu cũ khi khôi phục | PASS |
| Bài gợi ý phù hợp giai đoạn, ưu tiên chưa đọc | PASS |
| Trang bài mở miễn trừ, nguồn, bài liên quan, đánh dấu đọc | PASS |
| Truy cập miễn trừ từ hồ sơ và thiết lập lần đầu; tiếng Anh | PASS |
| Kiểm tra bố cục screen mẫu và các bài UI audit hiện có | PASS |
| Render 10 trạng thái từ Flutter | PASS |

Tệp log: mama_articles_full_tests.log; mama_articles_analyze_final.log; mama_articles_preview.log. Preview: Mama_Journey_Articles_Preview.png; Mama_Journey_Disclaimer_Preview.png. Các dữ liệu hồ sơ trên ảnh là dữ liệu giả lập QA.
