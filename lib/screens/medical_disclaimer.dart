import 'package:flutter/material.dart';
import '../state.dart';
import '../theme.dart';

void openMedicalDisclaimer(BuildContext context, MamaState state) =>
    Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => MedicalDisclaimerScreen(state: state)));

/// The same accessible link is shown during onboarding and at the point of
/// health education/tracking. It is not a safety gate or a clinical warning.
class MedicalNotice extends StatelessWidget {
  final MamaState state;
  final bool compact;
  const MedicalNotice({super.key, required this.state, this.compact = false});

  @override
  Widget build(BuildContext context) {
    final s = state;
    return SoftCard(
      color: lavender,
      padding:
          EdgeInsets.symmetric(horizontal: 12, vertical: compact ? 10 : 13),
      onTap: () => openMedicalDisclaimer(context, s),
      child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
        Icon(MamaIcons.shield, color: purple, size: 22),
        const SizedBox(width: 10),
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(s.t('Miễn trừ trách nhiệm y tế', 'Medical disclaimer'),
              style: TextStyle(
                  color: purple, fontSize: 13, fontWeight: FontWeight.w800)),
          const SizedBox(height: 3),
          Text(
            s.t('Chỉ để tham khảo, không thay thế tư vấn của bác sĩ.',
                'For information only, not a substitute for medical advice.'),
            style: TextStyle(color: muted, fontSize: 12, height: 1.35),
          ),
        ])),
        Icon(MamaIcons.chevronRight, size: 19, color: purple),
      ]),
    );
  }
}

/// Clear statement of intended use and limitations. This is not a promise
/// of regulatory approval or a waiver of non-excludable consumer rights.
class MedicalDisclaimerScreen extends StatelessWidget {
  final MamaState state;
  const MedicalDisclaimerScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final s = state;
    Widget block(IconData icon, String title, String text,
            {Color? color}) =>
        SoftCard(
            color: color ?? surface,
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Icon(icon, color: purple, size: 24),
                const SizedBox(width: 10),
                Expanded(
                    child: Text(title,
                        style: const TextStyle(
                            fontSize: 17, fontWeight: FontWeight.w800))),
              ]),
              const SizedBox(height: 8),
              Text(text, style: const TextStyle(fontSize: 14, height: 1.55)),
            ]));
    return Scaffold(
        appBar:
            MamaAppBar(title: Text(s.t('Miễn trừ trách nhiệm', 'Disclaimer'))),
        body: ListView(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
            children: [
              SoftCard(
                  color: lavender,
                  child: Row(children: [
                    const ClayArt(Clay.safety, size: 76),
                    const SizedBox(width: 12),
                    Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                          Text(
                              s.t('Thông tin y tế quan trọng',
                                  'Important health information'),
                              style: const TextStyle(
                                  fontSize: 23,
                                  height: 1.13,
                                  fontWeight: FontWeight.w900)),
                          const SizedBox(height: 6),
                          Text(
                              s.t('Mamá Journey · Cập nhật 20/12/2026',
                                  'Mamá Journey · Updated 20 Dec 2026'),
                              style:
                                  TextStyle(color: muted, fontSize: 12)),
                        ])),
                  ])),
              const SizedBox(height: 12),
              block(
                  MamaIcons.health,
                  s.t('1. Mục đích của ứng dụng', '1. Intended use'),
                  s.t('Mamá Journey là ứng dụng giáo dục và nhật ký theo dõi thai kỳ cá nhân. Ứng dụng không phải thiết bị y tế và không được sử dụng để chẩn đoán, điều trị, chữa khỏi hoặc phòng ngừa bất kỳ bệnh lý nào. Nội dung không thay thế lời khuyên, thăm khám, chẩn đoán hoặc điều trị của bác sĩ và nhân viên y tế có chuyên môn.',
                      'Mamá Journey is an educational resource and personal pregnancy diary. It is not a medical device and does not diagnose, treat, cure, or prevent any medical condition. Its content is not a substitute for advice, examination, diagnosis or treatment by qualified healthcare professionals.')),
              const SizedBox(height: 10),
              block(
                  MamaIcons.report,
                  s.t('2. Giới hạn của dữ liệu theo dõi',
                      '2. Limits of tracking data'),
                  s.t('Tuổi thai, ngày dự sinh, kích thước minh họa, biểu đồ, nhật ký triệu chứng, bộ đếm thai máy và cơn gò chỉ hỗ trợ ghi chép và tham khảo. Kết quả có thể sai lệch do dữ liệu nhập, phương pháp ước tính hoặc khác biệt giữa các thai kỳ. Không dùng kết quả để khẳng định mẹ hoặc bé khỏe mạnh, xác định bất thường, tự điều chỉnh thuốc, bỏ qua lịch khám hay quyết định thời điểm sinh.',
                      'Gestational age, estimated due date, size illustrations, charts, symptom records, movement and contraction counters are for record-keeping and general reference. Results can vary due to inputs, estimation methods and individual pregnancies. Do not use them to establish maternal or fetal wellbeing, identify abnormalities, change medicines, skip appointments or decide when to give birth.')),
              const SizedBox(height: 10),
              block(
                  MamaIcons.warning,
                  s.t('3. Khi cần chăm sóc khẩn cấp',
                      '3. When urgent care is needed'),
                  s.t('Ứng dụng không phải dịch vụ cấp cứu và không theo dõi sức khỏe theo thời gian thực. Liên hệ khoa sản ngay nếu thai máy giảm, ngừng hoặc thay đổi khác thường, ra máu, nghi vỡ ối hoặc có dấu hiệu chuyển dạ sớm. Với đau dữ dội, khó thở, đau ngực, ngất, đau đầu dữ dội kèm thay đổi thị lực hoặc tình trạng nguy hiểm khác, hãy gọi cấp cứu địa phương hoặc đến cơ sở cấp cứu ngay. Danh sách không đầy đủ; đừng chờ ứng dụng xác nhận bất thường.',
                      'The app is not an emergency service and does not monitor health in real time. Contact maternity care immediately for reduced, absent or changed fetal movements, bleeding, suspected ruptured membranes or possible preterm labour. For severe pain, breathing difficulties, chest pain, fainting, severe headache with visual changes or other dangerous symptoms, call local emergency services or seek emergency care immediately. This list is not exhaustive; do not wait for an app alert.'),
                  color: peach),
              const SizedBox(height: 10),
              block(
                  MamaIcons.learn,
                  s.t('4. Nội dung và nguồn tham khảo',
                      '4. Content and references'),
                  s.t('Các bài viết là bản tổng hợp, diễn giải giáo dục từ nguồn sức khỏe công cộng như NHS, CDC và MedlinePlus, không phải tài liệu do các tổ chức đó phát hành. Chưa có xác nhận thẩm định bởi bác sĩ sản khoa. Hướng dẫn có thể thay đổi hoặc khác nhau theo quốc gia và tình trạng của từng người. Kiểm tra nguồn và trao đổi với nhân viên y tế trước khi đưa ra quyết định.',
                      'Articles are original educational summaries informed by public health sources such as the NHS, CDC and MedlinePlus; they are not publications issued by those organizations. Obstetric clinician review has not been confirmed. Guidance may change or differ by country and individual circumstances. Check the sources and consult a professional before making decisions.')),
              const SizedBox(height: 10),
              block(
                  MamaIcons.device,
                  s.t('5. Trách nhiệm khi sử dụng', '5. Responsible use'),
                  s.t('Mẹ nên kiểm tra tính chính xác của dữ liệu nhập, lưu hồ sơ y tế chính thức theo hướng dẫn của cơ sở chăm sóc và không dựa duy nhất vào thông báo nhắc nhở. Không có bảo đảm rằng dữ liệu hoặc nhắc nhở luôn đầy đủ hay không bị gián đoạn. Không nội dung nào ở đây giới hạn các quyền không thể bị loại trừ theo pháp luật áp dụng.',
                      'Check the accuracy of inputs, keep official medical records as directed by your care team, and do not rely solely on app reminders. Data and reminders are not guaranteed to be complete or uninterrupted. Nothing here limits rights that cannot be excluded under applicable law.')),
              const SizedBox(height: 12),
              Text(
                  s.t('Hãy hỏi bác sĩ hoặc nhân viên y tế có chuyên môn trước mọi quyết định về sức khỏe.',
                      'Consult a qualified healthcare professional before making health decisions.'),
                  textAlign: TextAlign.center,
                  style:
                      TextStyle(color: muted, height: 1.4, fontSize: 13)),
            ]));
  }
}
