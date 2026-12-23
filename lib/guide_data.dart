// Original summaries based on the linked public-health references.
part 'guide_articles_extra.dart';

// Informational only. Gestational age and care are individualized.
class Bilingual {
  final String vi, en;
  const Bilingual(this.vi, this.en);
  String get(bool english) => english ? en : vi;
}

const developmentSource = 'https://medlineplus.gov/ency/article/002398.htm';
const weekSource =
    'https://www.nhs.uk/best-start-in-life/pregnancy/week-by-week-guide-to-pregnancy/';
const movementSource =
    'https://www.nhs.uk/pregnancy/keeping-well/your-babys-movements/';
const warningSource = 'https://www.cdc.gov/hearher/maternal-warning-signs/';
const appointmentsSource =
    'https://www.nhs.uk/pregnancy/your-pregnancy-care/your-antenatal-care-and-appointments/';
const labourSource =
    'https://www.nhs.uk/pregnancy/labour-and-birth/signs-that-labour-has-begun/';
const bagSource =
    'https://www.nhs.uk/best-start-in-life/pregnancy/preparing-for-labour-and-birth/hospital-bag-checklist/';
const birthPlanSource =
    'https://www.nhs.uk/best-start-in-life/pregnancy/preparing-for-labour-and-birth/what-to-include-in-your-birth-plan/';
const weekPrompts = <Bilingual>[
  Bilingual('Ghi ngày bắt đầu kỳ kinh gần nhất để trao đổi với bác sĩ.',
      'Note the first day of your last period for discussion.'),
  Bilingual('Tìm hiểu cách tuổi thai được tính.',
      'Learn how gestational age is counted.'),
  Bilingual('Ghi lại các câu hỏi về việc chuẩn bị mang thai.',
      'Write down preconception questions.'),
  Bilingual(
      'Ghi lại ngày xét nghiệm hoặc thử thai nếu có.', 'Note any test dates.'),
  Bilingual('Sắp xếp cuộc hẹn chăm sóc thai kỳ.', 'Arrange prenatal care.'),
  Bilingual('Chuẩn bị danh sách thuốc và thực phẩm bổ sung đang dùng.',
      'Prepare a list of medicines and supplements.'),
  Bilingual('Ghi những triệu chứng và điều muốn hỏi.',
      'Record symptoms and questions.'),
  Bilingual('Xác nhận với bác sĩ thời điểm khám tiếp theo.',
      'Confirm your next appointment with your clinician.'),
  Bilingual('Lưu hồ sơ khám và kết quả xét nghiệm.',
      'Organize visit records and results.'),
  Bilingual('Ghi lại chất lượng giấc ngủ và tâm trạng.',
      'Note sleep quality and mood.'),
  Bilingual('Thảo luận các lựa chọn sàng lọc phù hợp.',
      'Discuss appropriate screening options.'),
  Bilingual('Dành thời gian cho hoạt động thư giãn phù hợp.',
      'Make space for suitable relaxation.'),
  Bilingual('Lưu hình ảnh hoặc ghi chú từ buổi khám.',
      'Save visit notes and memories.'),
  Bilingual('Nhìn lại nhật ký tam cá nguyệt đầu tiên.',
      'Review your first-trimester journal.'),
  Bilingual('Ghi những thay đổi mẹ nhận thấy trong cơ thể.',
      'Note changes you notice in your body.'),
  Bilingual('Trao đổi với gia đình về việc hỗ trợ mẹ.',
      'Talk with family about support.'),
  Bilingual('Hỏi bác sĩ về các hoạt động phù hợp với thai kỳ.',
      'Ask your clinician about suitable activities.'),
  Bilingual('Ghi lại điều mẹ mong chờ trong những tuần tới.',
      'Record what you look forward to.'),
  Bilingual('Chuẩn bị câu hỏi trước buổi siêu âm hoặc khám.',
      'Prepare questions before a scan or visit.'),
  Bilingual('Ghi nhận cảm giác chuyển động đầu tiên nếu có.',
      'Record first perceived movements if any.'),
  Bilingual('Lưu các thông tin bác sĩ đã giải thích khi khám.',
      'Save what your clinician explains at visits.'),
  Bilingual('Sắp xếp lịch khám và công việc cá nhân.',
      'Organize appointments and personal commitments.'),
  Bilingual('Viết một lời nhắn hoặc kỷ niệm dành cho bé.',
      'Write a message or memory for your baby.'),
  Bilingual('Ghi các số đo được nhân viên y tế hướng dẫn theo dõi.',
      'Record measurements your healthcare team requested.'),
  Bilingual('Trao đổi với bác sĩ về những xét nghiệm cần thiết.',
      'Discuss relevant tests with your clinician.'),
  Bilingual('Bắt đầu danh sách mua sắm và ngân sách cho bé.',
      'Start a baby shopping list and budget.'),
  Bilingual(
      'Dành thời gian xem lại kế hoạch nghỉ ngơi.', 'Review your rest plans.'),
  Bilingual('Xem lại các lịch hẹn sắp tới trước giai đoạn cuối.',
      'Review upcoming visits before the final stage.'),
  Bilingual('Trao đổi về cách nhận biết chuyển động thường ngày của bé.',
      'Discuss awareness of your baby’s usual movements.'),
  Bilingual('Lập danh sách người có thể hỗ trợ khi cần.',
      'List people who can help when needed.'),
  Bilingual('Xác nhận phương án di chuyển đến nơi sinh.',
      'Confirm transport arrangements.'),
  Bilingual('Ghi những mong muốn khi sinh để cùng trao đổi.',
      'Write birth preferences for discussion.'),
  Bilingual('Sắp xếp giấy tờ, hồ sơ và kết quả khám.',
      'Organize documents and medical records.'),
  Bilingual('Kiểm tra lại danh sách mua sắm đã hoàn thành.',
      'Review completed shopping items.'),
  Bilingual('Chuẩn bị túi đi sinh theo yêu cầu của cơ sở y tế.',
      'Prepare a hospital bag using local facility guidance.'),
  Bilingual('Thảo luận kế hoạch chăm sóc và hỗ trợ sau sinh.',
      'Discuss post-birth support.'),
  Bilingual('Lưu số liên hệ trực tiếp của khoa sản.',
      'Save your maternity unit contact details.'),
  Bilingual('Xem lại dấu hiệu cần liên hệ nhân viên y tế.',
      'Review when to seek medical assistance.'),
  Bilingual('Kiểm tra các vật dụng và người đồng hành.',
      'Check essentials and your support person.'),
  Bilingual('Xác nhận lịch theo dõi và kế hoạch với bác sĩ.',
      'Confirm follow-up and plans with your clinician.'),
  Bilingual('Ngày dự sinh chỉ là ước tính; trao đổi kế hoạch theo dõi.',
      'Your due date is an estimate; discuss ongoing care.'),
  Bilingual('Liên hệ đội ngũ chăm sóc thai kỳ để thống nhất kế hoạch.',
      'Contact your maternity team to agree on a plan.'),
  Bilingual('Giữ liên lạc với đội ngũ chăm sóc về việc theo dõi tiếp theo.',
      'Stay in contact with your maternity team about follow-up.'),
];
Bilingual developmentFor(int w) {
  if (w <= 2)
    return const Bilingual('Tuổi thai bắt đầu tính trước thời điểm thụ thai.',
        'Gestational age starts before conception.');
  if (w == 3)
    return const Bilingual('Tế bào sau thụ tinh bắt đầu phân chia.',
        'The fertilized cell begins dividing.');
  if (w == 4)
    return const Bilingual('Phôi sớm có thể làm tổ trong niêm mạc tử cung.',
        'The early embryo may implant in the uterus.');
  if (w == 5)
    return const Bilingual(
        'Các cấu trúc cơ quan quan trọng bắt đầu hình thành.',
        'Major organ structures begin forming.');
  if (w <= 7)
    return const Bilingual('Các mầm chi, mắt và tai bắt đầu phát triển.',
        'Limb buds, eyes and ears begin developing.');
  if (w <= 10)
    return const Bilingual('Khuôn mặt và các chi dần có hình dạng rõ hơn.',
        'The limbs and face gradually become more distinct.');
  if (w <= 14)
    return const Bilingual('Các ngón tay và ngón chân tiếp tục phát triển.',
        'Fingers and toes continue developing.');
  if (w <= 18)
    return const Bilingual('Cơ và xương phát triển; bé bắt đầu cử động.',
        'Muscles and bones develop as the fetus begins moving.');
  if (w <= 21)
    return const Bilingual(
        'Bé hoạt động nhiều hơn; mẹ có thể bắt đầu cảm nhận chuyển động.',
        'Activity increases; movements may become noticeable.');
  if (w <= 25)
    return const Bilingual(
        'Phổi vẫn đang phát triển và bé bắt đầu tích lũy mỡ.',
        'Lungs continue developing and fat begins accumulating.');
  if (w <= 27)
    return const Bilingual('Mắt và hệ thần kinh tiếp tục trưởng thành.',
        'Eyes and the nervous system continue maturing.');
  if (w <= 30)
    return const Bilingual('Não phát triển nhanh, mí mắt có thể đóng mở.',
        'The brain grows quickly and eyelids can open and close.');
  if (w <= 34)
    return const Bilingual('Bé tăng trưởng nhanh và tiếp tục tích lũy mỡ.',
        'The fetus grows rapidly and continues building fat stores.');
  if (w <= 37)
    return const Bilingual('Các giai đoạn ngủ và thức ngày càng rõ ràng.',
        'Sleeping and waking patterns become more defined.');
  if (w <= 40)
    return const Bilingual(
        'Bé tiếp tục hoàn thiện phát triển trước khi chào đời.',
        'Development continues as birth approaches.');
  return const Bilingual(
      'Thai kỳ đã qua ngày dự sinh ước tính; cần thống nhất kế hoạch theo dõi với bác sĩ.',
      'Pregnancy is beyond the estimated due date; agree on follow-up with your clinician.');
}

class GuideArticle {
  final String id, category, source;
  final Bilingual title, summary, body;

  /// 1–3: pregnancy trimesters; 4: after birth. For discoverability, not
  /// clinical eligibility. Articles remain available at every stage.
  final List<int> stages;
  final bool urgent;
  const GuideArticle(
      this.id, this.category, this.title, this.summary, this.body, this.source,
      {this.stages = const [1, 2, 3], this.urgent = false});

  int readingMinutes(bool english) =>
      (body.get(english).trim().split(RegExp(r'\s+')).length / 125)
          .ceil()
          .clamp(1, 10)
          .toInt();

  String get sourceName {
    final host = Uri.tryParse(source)?.host ?? '';
    if (host.endsWith('nhs.uk')) return 'NHS';
    if (host.endsWith('cdc.gov')) return 'CDC';
    if (host.endsWith('medlineplus.gov')) return 'MedlinePlus';
    return host;
  }
}

const guideArticles = <GuideArticle>[
  GuideArticle(
      'visits',
      'care',
      Bilingual('Chuẩn bị buổi khám thai', 'Prepare for an antenatal visit'),
      Bilingual('Sắp xếp thông tin trước khi đến khám.',
          'Get organized before your appointment.'),
      Bilingual(
          '• Ghi lại triệu chứng, thắc mắc và các thuốc đang sử dụng.\n• Mang hồ sơ khám, kết quả xét nghiệm và giấy tờ cần thiết.\n• Hỏi đội ngũ chăm sóc về lịch theo dõi và những việc cần thực hiện tiếp theo. Lịch khám có thể khác nhau tùy thai kỳ và nơi chăm sóc.',
          '• Note symptoms, questions and medicines.\n• Bring relevant records and test results.\n• Ask about follow-up and next steps. Your care schedule depends on your individual situation and local services.'),
      appointmentsSource),
  GuideArticle(
      'movements',
      'baby',
      Bilingual(
          'Làm quen với chuyển động của bé', 'Getting to know baby movements'),
      Bilingual('Nhận biết kiểu chuyển động của riêng bé.',
          'Recognize your baby’s individual pattern.'),
      Bilingual(
          'Mỗi bé có kiểu chuyển động khác nhau. Ghi chép chỉ giúp mô tả điều mẹ cảm nhận, không xác nhận sức khỏe thai nhi.\n\nNếu bé chuyển động ít hơn bình thường, ngừng chuyển động hoặc kiểu chuyển động thay đổi, hãy liên hệ khoa sản ngay; không đợi đủ số cú đạp hay đến ngày hôm sau.',
          'Each baby has their own movement pattern. A log can describe what you notice but cannot establish fetal wellbeing.\n\nIf movements decrease, stop, or change from the usual pattern, contact maternity care immediately rather than waiting for a count or the next day.'),
      movementSource,
      stages: [2, 3],
      urgent: true),
  GuideArticle(
      'diet',
      'nutrition',
      Bilingual(
          'Ăn uống đa dạng trong thai kỳ', 'Varied eating during pregnancy'),
      Bilingual('Lựa chọn thực phẩm phù hợp, không ép cân.',
          'Choose variety without restrictive dieting.'),
      Bilingual(
          'Ăn các nhóm thực phẩm đa dạng, phù hợp với sức khỏe và khả năng ăn uống của mẹ. Không cần áp dụng chế độ giảm cân hay cố ăn theo một con số do ứng dụng đặt ra.\n\nTrao đổi với bác sĩ về thực phẩm cần tránh, thực phẩm bổ sung và các nhu cầu riêng.',
          'Choose varied foods suited to your health and appetite. Avoid restrictive diets or rigid intake targets from an app.\n\nDiscuss food safety, supplements and individual needs with your clinician.'),
      'https://www.nhs.uk/pregnancy/keeping-well/have-a-healthy-diet/'),
  GuideArticle(
      'activity',
      'wellness',
      Bilingual('Vận động phù hợp', 'Moving comfortably'),
      Bilingual('Lắng nghe cơ thể, điều chỉnh nhịp độ.',
          'Listen to your body and adapt your pace.'),
      Bilingual(
          'Trao đổi với nhân viên y tế về cách vận động phù hợp, đặc biệt nếu có biến chứng hoặc triệu chứng. Bắt đầu nhẹ nhàng với hoạt động mới và dừng nếu cảm thấy không ổn. Nhật ký vận động giúp lưu thông tin để trao đổi, không phải chỉ tiêu bắt buộc.',
          'Discuss appropriate activity with your healthcare team, especially with symptoms or complications. Start new activities gently and stop if unwell. Use the log for discussion, not as a compulsory goal.'),
      'https://www.nhs.uk/pregnancy/keeping-well/exercise/'),
  GuideArticle(
      'first',
      'baby',
      Bilingual('Những tuần đầu của bé', 'The earliest weeks'),
      Bilingual('Từ phôi sớm đến các hệ cơ quan.',
          'From early embryo to developing structures.'),
      Bilingual(
          'Tuổi thai được tính từ ngày đầu kỳ kinh gần nhất, không phải ngày thụ thai chính xác. Trong giai đoạn đầu, các tế bào biệt hóa và cấu trúc cơ thể hình thành dần. Ngày dự sinh có thể được bác sĩ điều chỉnh dựa trên đánh giá thai kỳ.',
          'Gestational age is counted from the last menstrual period rather than the exact date of conception. Early cells differentiate and developing body structures take shape. Your estimated due date may be adjusted by your clinician.'),
      developmentSource,
      stages: [1]),
  GuideArticle(
      'weeks',
      'baby',
      Bilingual(
          'Theo dõi thai kỳ theo từng tuần', 'Track pregnancy week by week'),
      Bilingual('Mốc phát triển mang tính tham khảo.',
          'Milestones are general information.'),
      Bilingual(
          'Các giai đoạn phát triển về cơ, xương, giác quan và hệ thần kinh diễn ra dần trong thai kỳ. Tuần thai là mốc thời gian tham khảo, không phải cam kết rằng mỗi bé phải đạt một kích thước hay khả năng nhất định. Kết quả khám của mẹ và bé quan trọng hơn hình minh họa trong app.',
          'Muscles, bones, senses and the nervous system develop gradually. Week numbers are general milestones, not a requirement for a particular size or ability. Your clinical assessment matters more than app illustrations.'),
      weekSource),
  GuideArticle(
      'birthplan',
      'birth',
      Bilingual('Viết kế hoạch sinh', 'Write your birth preferences'),
      Bilingual('Ghi mong muốn để trao đổi cùng đội ngũ chăm sóc.',
          'Record preferences to discuss with your care team.'),
      Bilingual(
          'Ghi nơi dự kiến sinh, người đồng hành, những điều mẹ muốn trao đổi về việc giảm đau và chăm sóc sau khi bé ra đời. Kế hoạch là điểm bắt đầu của cuộc trò chuyện, không phải chỉ định điều trị. Hãy sẵn sàng điều chỉnh dựa trên tình trạng thực tế.',
          'Write down your planned birth location, support person, pain relief questions and preferences for care after birth. The plan starts a conversation; it is not a treatment directive. Be prepared to adapt to circumstances.'),
      birthPlanSource,
      stages: [2, 3]),
  GuideArticle(
      'bag',
      'birth',
      Bilingual('Chuẩn bị túi đi sinh', 'Pack your hospital bag'),
      Bilingual('Tổ chức đồ cần thiết cho mẹ và bé.',
          'Organize essentials for you and baby.'),
      Bilingual(
          'Chia đồ thành nhóm giấy tờ, vật dụng của mẹ, đồ sơ sinh và vật dụng hỗ trợ. Kiểm tra yêu cầu của nơi sinh trước khi mua, vì mỗi cơ sở có thể cung cấp các vật dụng khác nhau. Sử dụng checklist trong app và thêm các mục phù hợp với mình.',
          'Group documents, maternal essentials, newborn items and support items. Check what your facility supplies before buying. Use the app checklist and customize it for your own needs.'),
      bagSource,
      stages: [3]),
  GuideArticle(
      'labour',
      'birth',
      Bilingual('Khi nghi ngờ chuyển dạ', 'If you think labour is starting'),
      Bilingual('Dùng bộ đếm giờ để ghi chép, không chẩn đoán.',
          'Time contractions for your records, not diagnosis.'),
      Bilingual(
          'Bấm giờ có thể giúp mô tả thời lượng và khoảng cách giữa các cơn gò. Khi nghi ngờ chuyển dạ hoặc không chắc chắn, liên hệ đội ngũ chăm sóc. Nếu vỡ ối, ra máu, bé chuyển động ít đi hoặc nghi chuyển dạ trước 37 tuần, hãy liên hệ khoa sản khẩn cấp.',
          'Timing can help describe contraction duration and intervals. Contact maternity care if you suspect labour or are unsure. Seek urgent maternity advice if waters break, bleeding occurs, movements decrease or labour is suspected before 37 weeks.'),
      labourSource,
      stages: [3],
      urgent: true),
  GuideArticle(
      'warning',
      'care',
      Bilingual('Dấu hiệu cần chăm sóc ngay', 'Urgent maternal warning signs'),
      Bilingual('Không chờ ứng dụng xác nhận bất thường.',
          'Do not wait for the app to confirm a problem.'),
      Bilingual(
          'Hãy tìm chăm sóc y tế ngay nếu ra máu hoặc rỉ dịch âm đạo, đau bụng dữ dội, đau đầu không hết hoặc thay đổi thị lực, khó thở, đau ngực, ngất, sốt cao, sưng mặt/tay bất thường hoặc thai máy giảm/ngừng. Nếu không liên hệ được đội ngũ chăm sóc, đến khoa cấp cứu. Danh sách này không đầy đủ.',
          'Seek immediate medical attention for vaginal bleeding or fluid leakage, severe abdominal pain, persistent headache or vision changes, breathing difficulty, chest pain, fainting, high fever, unusual face/hand swelling, or reduced/stopped fetal movements. If care is unreachable, go to emergency care. This is not an exhaustive list.'),
      warningSource,
      urgent: true),
  ...extraGuideArticles,
];

/// Search Vietnamese with or without diacritics, including đ, and normalize
/// repeated spaces. Matching all query tokens supports phrases in either language.
String normalizeGuideSearch(String input) {
  var value = input.toLowerCase();
  const groups = {
    'a': 'àáạảãâầấậẩẫăằắặẳẵ',
    'e': 'èéẹẻẽêềếệểễ',
    'i': 'ìíịỉĩ',
    'o': 'òóọỏõôồốộổỗơờớợởỡ',
    'u': 'ùúụủũưừứựửữ',
    'y': 'ỳýỵỷỹ',
    'd': 'đ',
  };
  for (final pair in groups.entries) {
    value = value.replaceAll(RegExp('[${pair.value}]'), pair.key);
  }
  return value
      .replaceAll(RegExp(r'[\u0300-\u036f]'), '')
      .replaceAll(RegExp(r'[^a-z0-9]+'), ' ')
      .trim();
}

bool matchesGuideSearch(GuideArticle article, String query) {
  final tokens =
      normalizeGuideSearch(query).split(' ').where((t) => t.isNotEmpty);
  final index = normalizeGuideSearch(
      '${article.title.vi} ${article.title.en} ${article.summary.vi} ${article.summary.en} ${article.body.vi} ${article.body.en}');
  return tokens.every(index.contains);
}

int guideStageForWeek(int week) => week < 14
    ? 1
    : week < 28
        ? 2
        : 3;

/// Prioritize relevant unread articles while keeping all articles accessible.
/// This is educational sorting only, not a clinical recommendation.
List<GuideArticle> guideForWeek(int week, Set<String> read) {
  final stage = guideStageForWeek(week);
  final picks = guideArticles
      .where((a) => a.stages.contains(stage) && !a.urgent)
      .toList();
  picks.sort((a, b) {
    final unread =
        (read.contains(a.id) ? 1 : 0).compareTo(read.contains(b.id) ? 1 : 0);
    if (unread != 0) return unread;
    final specificity = a.stages.length.compareTo(b.stages.length);
    if (specificity != 0) return specificity;
    return guideArticles.indexOf(a).compareTo(guideArticles.indexOf(b));
  });
  return picks;
}
