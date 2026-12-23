part of 'guide_data.dart';

const _keep = 'https://www.nhs.uk/pregnancy/keeping-well/';
const _sym = 'https://www.nhs.uk/pregnancy/common-symptoms/';
const _care = 'https://www.nhs.uk/pregnancy/your-pregnancy-care/';
const _mind =
    'https://www.nhs.uk/pregnancy/mental-health-in-pregnancy-and-after-the-birth/';
const _birth = 'https://www.nhs.uk/pregnancy/labour-and-birth/';

/// Original, bilingual educational summaries. Reviewed against the linked
/// public-health resources on 20 December 2026. Not reviewed by a clinician.
/// We deliberately avoid individualized diagnoses, dosing, treatment plans,
/// national screening schedules and universal numerical targets.
const extraGuideArticles = <GuideArticle>[
  GuideArticle(
      'positive_test',
      'care',
      Bilingual('Hai vạch: mẹ nên làm gì?', 'A positive pregnancy test'),
      Bilingual('Các bước chuẩn bị sau khi biết mình mang thai.',
          'Practical next steps after finding out.'),
      Bilingual(
          'Que thử thai phát hiện hormone hCG trong nước tiểu. Hãy đọc kết quả theo đúng thời gian trong hướng dẫn của sản phẩm. Nếu kết quả chưa rõ hoặc nghi ngờ dù thử âm tính, trao đổi với cơ sở y tế về việc kiểm tra lại.\n\nKhi có kết quả dương tính, liên hệ nơi chăm sóc thai kỳ để đặt lịch. Ghi ngày đầu kỳ kinh cuối, các bệnh đang điều trị, thuốc và thực phẩm bổ sung đang dùng.\n\nQue thử không cho biết thai đang ở đâu hay phát triển thế nào. Nếu ra máu, đau bụng dữ dội, choáng hoặc ngất, cần chăm sóc y tế ngay.',
          'Home tests detect hCG in urine. Read the result within the manufacturer’s specified time. If the result is unclear or you still suspect pregnancy after a negative test, ask a healthcare professional about repeat testing.\n\nAfter a positive result, arrange prenatal care and record the first day of your last period, existing conditions and medicines.\n\nA test cannot establish the location or wellbeing of a pregnancy. Seek immediate medical care for bleeding, severe abdominal pain, marked dizziness or fainting.'),
      'https://www.nhs.uk/pregnancy/trying-for-a-baby/doing-a-pregnancy-test/',
      stages: [1]),
  GuideArticle(
      'due_date',
      'care',
      Bilingual('Ngày dự sinh được tính thế nào?',
          'Understanding your estimated due date'),
      Bilingual('Vì sao ngày dự sinh có thể thay đổi?',
          'Why the estimated date may change.'),
      Bilingual(
          'Tuổi thai thường được tính từ ngày đầu của kỳ kinh cuối, nên không trùng với số ngày từ lúc thụ thai. Chu kỳ kinh khác nhau có thể làm sai lệch ngày ước tính.\n\nSiêu âm và thông tin từ buổi khám có thể giúp bác sĩ xác định tuổi thai phù hợp hơn. Ứng dụng cho phép cập nhật ngày dự sinh khi mẹ nhận được kết quả mới.\n\nNgày dự sinh là mốc để lên kế hoạch, không dự báo chính xác ngày bé ra đời. Hãy thống nhất lịch khám và thời điểm theo dõi với đội ngũ chăm sóc.',
          'Gestational age is usually counted from the first day of the last period, not conception. Variation in menstrual cycles can affect the estimate.\n\nUltrasound and clinical information can help your healthcare team refine the date. Update the app when your team provides a new estimate.\n\nA due date is a planning aid, not a prediction of the exact birth day. Agree on follow-up appointments with your clinician.'),
      'https://www.nhs.uk/pregnancy/finding-out/due-date-calculator/',
      stages: [1]),
  GuideArticle(
      'scans',
      'care',
      Bilingual('Siêu âm thai giúp tìm hiểu điều gì?',
          'What pregnancy ultrasound can tell you'),
      Bilingual('Hiểu mục đích của các lần siêu âm.',
          'Understand why scans are offered.'),
      Bilingual(
          'Siêu âm sử dụng sóng âm để tạo hình ảnh. Một lần siêu âm có thể giúp ước tính tuổi thai, kiểm tra số thai, quan sát sự phát triển hoặc đánh giá một vấn đề mà bác sĩ cần theo dõi.\n\nMục đích và thời điểm siêu âm phụ thuộc vào từng thai kỳ. Không phải mọi tình trạng đều có thể được phát hiện qua siêu âm. Hỏi về ý nghĩa của kết quả và bước tiếp theo.\n\nMẹ có thể lưu ảnh và ghi chú trong album; ảnh lưu trong app không được dùng để tự diễn giải kết quả y khoa.',
          'Ultrasound uses sound waves to produce images. Scans may help estimate gestational age, identify multiple pregnancies, check development or investigate a particular concern.\n\nThe timing and purpose of scans vary by individual circumstances. Scans cannot detect every condition. Ask what the findings mean and whether follow-up is needed.\n\nSave a picture or notes in your album if you wish, but do not use the app to interpret medical images.'),
      '${_care}ultrasound-scans/',
      stages: [1, 2]),
  GuideArticle(
      'screening',
      'care',
      Bilingual(
          'Xét nghiệm sàng lọc trước sinh', 'Understanding prenatal screening'),
      Bilingual('Phân biệt sàng lọc và chẩn đoán.',
          'Understand screening versus diagnosis.'),
      Bilingual(
          'Sàng lọc giúp ước tính khả năng có một số tình trạng sức khỏe ở mẹ hoặc bé. Kết quả nguy cơ cao không nhất thiết có nghĩa là bé mắc bệnh; nguy cơ thấp cũng không loại trừ mọi vấn đề.\n\nTrước khi quyết định xét nghiệm, hỏi bác sĩ xét nghiệm tìm gì, giới hạn của kết quả, thời điểm thực hiện và lựa chọn nếu cần kiểm tra thêm.\n\nLưu tên xét nghiệm và kết quả do cơ sở y tế cung cấp. Chỉ đội ngũ chăm sóc mới có thể diễn giải chúng trong bối cảnh thai kỳ của mẹ.',
          'Screening estimates the chance of certain conditions in you or your baby. A higher-chance result does not establish a diagnosis, and a lower-chance result cannot rule out every problem.\n\nAsk what a test looks for, its limitations, timing and options for follow-up testing before deciding.\n\nKeep the test name and results supplied by your healthcare team. Interpretation belongs with your clinician, who knows your individual circumstances.'),
      '${_care}screening-tests/',
      stages: [1, 2]),
  GuideArticle(
      'medicine',
      'care',
      Bilingual('Dùng thuốc khi mang thai', 'Medicines during pregnancy'),
      Bilingual('Đừng tự ý bắt đầu, đổi hoặc ngừng thuốc.',
          'Check medicines with a professional.'),
      Bilingual(
          'Một số thuốc cần đánh giá lại khi mang thai, kể cả thuốc mua không cần đơn, vitamin và thảo dược. Thuốc có nguồn gốc tự nhiên không mặc nhiên an toàn.\n\nMang danh sách tên thuốc, liều đang dùng, thời điểm dùng và lý do sử dụng khi đi khám. Báo cho bác sĩ, dược sĩ và nha sĩ biết mình đang mang thai.\n\nKhông tự ngừng thuốc đã được kê để điều trị bệnh mạn tính. Nhật ký thuốc chỉ giúp mẹ ghi nhớ hướng dẫn đã được kê, không đề xuất loại thuốc hay liều mới.',
          'Some medicines need review during pregnancy, including over-the-counter products, vitamins and herbal remedies. Natural origin is not proof of safety.\n\nBring a list of names, current doses, timings and reasons for use. Tell doctors, pharmacists and dentists that you are pregnant.\n\nDo not stop prescribed treatment without professional advice. The medication log records your existing instructions; it does not recommend medicines or new doses.'),
      '${_keep}medicines/'),
  GuideArticle(
      'vaccines',
      'care',
      Bilingual('Tiêm chủng trong thai kỳ', 'Vaccinations during pregnancy'),
      Bilingual('Chuẩn bị câu hỏi về vắc-xin phù hợp.',
          'Discuss which vaccines are right for you.'),
      Bilingual(
          'Một số vắc-xin trong thai kỳ giúp bảo vệ mẹ và trẻ sơ sinh trước các bệnh nhiễm trùng. Loại vắc-xin, thời điểm khuyến nghị và lịch tiêm thay đổi theo quốc gia và tình trạng sức khỏe.\n\nKiểm tra tiền sử tiêm chủng, dị ứng và hồ sơ khám cùng nhân viên y tế. Một số vắc-xin sống thường không được khuyến nghị khi mang thai; không nên tự chọn lịch tiêm theo ứng dụng.\n\nGhi ngày tiêm và hướng dẫn của cơ sở y tế để hỏi về những lần hẹn kế tiếp.',
          'Some vaccinations during pregnancy protect the pregnant person and newborn from infections. Recommended products and timing depend on local guidance and your health.\n\nReview your vaccination history, allergies and medical records with a professional. Some live vaccines are generally avoided in pregnancy; do not choose a schedule based on the app.\n\nRecord the dates and instructions from your provider to help organize follow-up visits.'),
      '${_keep}vaccinations/'),
  GuideArticle(
      'blood_pressure',
      'care',
      Bilingual(
          'Huyết áp và tiền sản giật', 'Blood pressure and pre-eclampsia'),
      Bilingual('Vì sao không nên bỏ các lần kiểm tra huyết áp.',
          'Understand why blood pressure checks matter.'),
      Bilingual(
          'Tiền sản giật là tình trạng liên quan đến thai kỳ có thể gây huyết áp cao và ảnh hưởng các cơ quan. Đôi khi mẹ không cảm thấy triệu chứng, nên việc kiểm tra huyết áp và nước tiểu định kỳ rất quan trọng.\n\nHãy tìm chăm sóc y tế ngay nếu đau đầu dữ dội kéo dài, nhìn mờ hoặc có chớp sáng, đau vùng dưới sườn, sưng mặt hoặc tay đột ngột, hoặc thấy rất bất thường. Tình trạng này cũng có thể xuất hiện sau sinh.\n\nBiểu đồ huyết áp trong app không phát hiện hay loại trừ tiền sản giật. Không chờ số đo hoặc cảnh báo từ ứng dụng.',
          'Pre-eclampsia is a pregnancy-related condition involving elevated blood pressure that can affect organs. It may have no noticeable symptoms, making regular blood pressure and urine checks important.\n\nSeek immediate medical care for a severe persistent headache, visual disturbances, pain beneath the ribs, sudden face or hand swelling, or feeling very unwell. It may also occur after delivery.\n\nThe app’s blood pressure chart cannot detect or rule out pre-eclampsia. Do not wait for an app reading or alert.'),
      'https://www.nhs.uk/conditions/pre-eclampsia/',
      stages: [2, 3],
      urgent: true),
  GuideArticle(
      'glucose',
      'care',
      Bilingual('Tìm hiểu đái tháo đường thai kỳ',
          'Understanding gestational diabetes'),
      Bilingual('Vai trò của xét nghiệm và theo dõi chuyên môn.',
          'Why testing and professional follow-up matter.'),
      Bilingual(
          'Đái tháo đường thai kỳ xảy ra khi lượng đường trong máu tăng trong thai kỳ. Có thể không có triệu chứng rõ, vì vậy xét nghiệm do nhân viên y tế chỉ định là cách đánh giá chính.\n\nNếu được chẩn đoán, bác sĩ sẽ trao đổi về theo dõi đường huyết, chế độ ăn phù hợp, vận động và điều trị nếu cần. Không tự áp dụng chế độ nhịn ăn hoặc cắt bỏ nhóm thực phẩm.\n\nHỏi về lịch theo dõi trong thai kỳ và sau sinh. Ứng dụng không tính mục tiêu đường huyết hoặc điều chỉnh thuốc.',
          'Gestational diabetes involves elevated blood glucose during pregnancy. Symptoms may be absent, so clinician-directed testing is important.\n\nIf diagnosed, your team will discuss glucose monitoring, suitable nutrition, activity and treatment when needed. Do not independently fast or eliminate food groups.\n\nAsk about follow-up during pregnancy and after birth. The app does not calculate glucose targets or adjust treatments.'),
      'https://www.nhs.uk/conditions/gestational-diabetes/',
      stages: [2, 3]),
  GuideArticle(
      'folic',
      'nutrition',
      Bilingual('Axit folic và vitamin trước sinh',
          'Folic acid and prenatal vitamins'),
      Bilingual('Hiểu mục đích của thực phẩm bổ sung.',
          'Understand the role of supplements.'),
      Bilingual(
          'Axit folic là dạng vitamin B giúp giảm nguy cơ một số dị tật ống thần kinh khi được bổ sung phù hợp trước và trong giai đoạn đầu thai kỳ. Nhu cầu về vitamin và khoáng chất khác cũng tùy chế độ ăn và sức khỏe.\n\nTrao đổi với bác sĩ về loại, liều và thời gian sử dụng phù hợp. Không tự uống nhiều sản phẩm cùng chứa một chất; tránh bổ sung vitamin A dạng retinol nếu không được chỉ định.\n\nMang theo nhãn sản phẩm để dược sĩ kiểm tra thành phần và ghi lại hướng dẫn đã nhận.',
          'Folic acid is a B vitamin that helps lower the chance of certain neural tube defects when taken appropriately around conception and in early pregnancy. Other nutrient needs depend on diet and health.\n\nDiscuss the appropriate product, dose and duration with a professional. Avoid combining products that contain the same nutrient and do not take retinol-containing vitamin A supplements unless advised.\n\nBring product labels so a pharmacist can check their ingredients and help you record instructions.'),
      '${_keep}pregnancy-vitamins-and-supplements/',
      stages: [1]),
  GuideArticle(
      'safe_food',
      'nutrition',
      Bilingual('An toàn thực phẩm khi mang thai', 'Food safety in pregnancy'),
      Bilingual('Giảm nguy cơ nhiễm khuẩn qua thực phẩm.',
          'Reduce the risk of foodborne illness.'),
      Bilingual(
          'Khi chuẩn bị bữa ăn, rửa tay và rau quả kỹ, giữ thực phẩm sống tách khỏi đồ đã nấu, bảo quản lạnh đúng cách và nấu chín thực phẩm phù hợp.\n\nMột số loại thịt, trứng hoặc hải sản sống, sữa chưa tiệt trùng và một số loại cá có thể chứa vi khuẩn hoặc chất không phù hợp với thai kỳ. Hướng dẫn cụ thể khác nhau tùy nguồn thực phẩm và nơi sinh sống.\n\nHỏi nhân viên y tế nếu mẹ chưa chắc về một món ăn. Không cần loại bỏ nhiều nhóm thực phẩm một cách tùy tiện.',
          'Wash hands and produce, separate raw from cooked foods, refrigerate appropriately and cook foods thoroughly as relevant.\n\nCertain raw meats, eggs and seafood, unpasteurized milk products and some fish can carry infections or contaminants of concern during pregnancy. Food-specific advice depends on local products and guidance.\n\nAsk a healthcare professional if you are uncertain about a food. Avoid unnecessarily excluding broad food groups.'),
      '${_keep}foods-to-avoid/'),
  GuideArticle(
      'caffeine',
      'nutrition',
      Bilingual('Caffeine trong cà phê và trà', 'Caffeine in coffee and tea'),
      Bilingual('Đọc nhãn để biết lượng caffeine.',
          'Read labels to understand caffeine intake.'),
      Bilingual(
          'Caffeine không chỉ có trong cà phê mà còn xuất hiện trong trà, cola, chocolate và một số nước tăng lực. Hàm lượng có thể thay đổi đáng kể theo loại và cách pha.\n\nNHS khuyến nghị giới hạn tổng caffeine trong thai kỳ ở mức không quá 200 mg mỗi ngày. Đây là giới hạn chung chứ không phải mục tiêu cần đạt; hỏi bác sĩ nếu mẹ có tình trạng cần điều chỉnh.\n\nThử lựa chọn đồ uống ít hoặc không caffeine nếu muốn. Đừng dựa vào kích thước cốc để ước lượng chính xác hàm lượng.',
          'Caffeine appears in coffee, tea, cola, chocolate and some energy drinks. Content varies with the product and preparation.\n\nNHS guidance advises no more than 200 mg of caffeine daily during pregnancy. This is a general upper limit, not a target to reach; ask your clinician whether your circumstances require different advice.\n\nConsider lower-caffeine or caffeine-free drinks if desired. Cup size alone cannot establish the caffeine content.'),
      '${_keep}foods-to-avoid/'),
  GuideArticle(
      'hydration',
      'nutrition',
      Bilingual('Uống đủ nước mỗi ngày', 'Staying hydrated'),
      Bilingual('Thói quen uống nước linh hoạt, không ép chỉ tiêu.',
          'Flexible hydration without rigid targets.'),
      Bilingual(
          'Nhu cầu dịch thay đổi theo thời tiết, hoạt động, thai kỳ và sức khỏe. Nước là lựa chọn đơn giản; đặt chai nước ở nơi dễ lấy và uống từng ngụm trong ngày nếu phù hợp.\n\nNhật ký nước chỉ giúp mẹ nhớ lượng đã uống. Không cần cố đạt một con số nếu bác sĩ yêu cầu điều chỉnh dịch hoặc mẹ cảm thấy không khỏe.\n\nNếu nôn nhiều, không giữ được nước, tiểu rất ít, chóng mặt hoặc yếu lả, hãy liên hệ cơ sở y tế ngay để được hướng dẫn.',
          'Fluid needs vary with weather, activity, pregnancy and health. Water is a simple option; keep it nearby and sip throughout the day if comfortable.\n\nThe hydration log is a memory aid, not a compulsory target. Follow individual advice if a clinician has recommended fluid adjustment or you feel unwell.\n\nSeek prompt medical care if repeated vomiting prevents drinking, urine output is very low, or you feel markedly dizzy or weak.'),
      'https://www.nhs.uk/live-well/eat-well/food-guidelines-and-food-labels/water-drinks-nutrition/'),
  GuideArticle(
      'alcohol',
      'nutrition',
      Bilingual('Đồ uống có cồn và thai kỳ', 'Alcohol and pregnancy'),
      Bilingual('Vì sao tránh rượu bia là lựa chọn an toàn hơn.',
          'Why avoiding alcohol is the safest choice.'),
      Bilingual(
          'Cồn đi qua nhau thai và có thể ảnh hưởng quá trình phát triển của bé. Lựa chọn an toàn nhất là không uống đồ uống có cồn trong thai kỳ.\n\nNếu từng uống trước khi biết có thai, đừng tự trách mình. Ngừng uống và trao đổi với bác sĩ về thời điểm, tần suất và lượng đã dùng để nhận tư vấn phù hợp.\n\nNếu gặp khó khăn trong việc ngừng uống, hãy tìm sự hỗ trợ chuyên môn. Không dùng ứng dụng để xác định một lượng cồn “an toàn”.',
          'Alcohol crosses the placenta and can affect a baby’s development. The safest option during pregnancy is to avoid alcoholic drinks.\n\nIf you drank before knowing you were pregnant, try not to blame yourself. Stop drinking and discuss the timing, frequency and amount with your clinician for individual advice.\n\nIf stopping is difficult, seek professional support. The app cannot establish a safe amount of alcohol.'),
      '${_keep}drinking-alcohol-while-pregnant/'),
  GuideArticle(
      'smoking',
      'wellness',
      Bilingual('Không gian không khói thuốc', 'A smoke-free pregnancy'),
      Bilingual('Hỗ trợ mẹ giảm tiếp xúc với khói thuốc.',
          'Reduce exposure to tobacco smoke.'),
      Bilingual(
          'Hút thuốc trong thai kỳ có thể làm tăng nguy cơ biến chứng cho mẹ và bé. Khói thuốc từ người khác cũng là vấn đề cần quan tâm.\n\nNếu đang hút thuốc, mẹ có thể trao đổi với nhân viên y tế để lập kế hoạch cai thuốc và nhận hỗ trợ phù hợp. Không tự lựa chọn sản phẩm thay thế nicotine khi chưa trao đổi với người có chuyên môn.\n\nNhờ người ở cùng giữ nhà và xe không khói thuốc. Cùng gia đình thống nhất cách hỗ trợ thay vì đổ lỗi.',
          'Smoking during pregnancy increases the chance of complications for the pregnant person and baby. Second-hand smoke is also a concern.\n\nIf you smoke, discuss a quitting plan and appropriate support with a healthcare professional. Seek advice before selecting nicotine replacement products.\n\nAsk people you live with to keep shared indoor spaces and vehicles smoke-free. Work together on support rather than blame.'),
      '${_keep}stop-smoking/'),
  GuideArticle(
      'nausea',
      'symptoms',
      Bilingual('Ốm nghén và buồn nôn', 'Nausea and morning sickness'),
      Bilingual('Những cách nhẹ nhàng để dễ chịu hơn.',
          'Gentle strategies and when to seek help.'),
      Bilingual(
          'Buồn nôn có thể xuất hiện bất kỳ lúc nào trong ngày, nhất là đầu thai kỳ. Thử ăn những phần nhỏ phù hợp khả năng chịu đựng, nghỉ ngơi, uống từng ngụm và tránh mùi gây khó chịu.\n\nNếu nôn ảnh hưởng sinh hoạt hoặc ăn uống, nói với bác sĩ; có những phương án điều trị phù hợp mà nhân viên y tế có thể xem xét.\n\nNếu không giữ được nước, tiểu rất ít, có dấu hiệu mất nước, nôn ra máu, đau bụng hoặc yếu lả, hãy đi khám ngay. Không tự chịu đựng vì nghĩ đó luôn là ốm nghén thông thường.',
          'Nausea can occur at any time, especially in early pregnancy. Try small portions you tolerate, rest, sips of fluid and avoiding triggering smells.\n\nDiscuss symptoms that interfere with daily life or eating with a clinician; appropriate treatments may be available.\n\nSeek medical care promptly if you cannot keep fluids down, urinate very little, have signs of dehydration, vomit blood, develop abdominal pain or feel extremely weak. Do not assume every episode is routine morning sickness.'),
      '${_sym}vomiting-and-morning-sickness/',
      stages: [1, 2]),
  GuideArticle(
      'heartburn',
      'symptoms',
      Bilingual('Ợ nóng và khó tiêu', 'Heartburn and indigestion'),
      Bilingual('Điều chỉnh thói quen ăn uống và nghỉ ngơi.',
          'Adjust everyday habits for comfort.'),
      Bilingual(
          'Ợ nóng có thể xảy ra do thay đổi nội tiết và áp lực trong ổ bụng khi thai lớn. Một số mẹ dễ chịu hơn khi ăn phần vừa phải, ngồi thẳng sau ăn và tránh nằm ngay.\n\nGhi lại những món hoặc thời điểm làm triệu chứng nặng hơn. Nếu khó chịu kéo dài, hỏi dược sĩ hoặc bác sĩ về phương án phù hợp trong thai kỳ trước khi dùng thuốc.\n\nĐau ngực, khó thở, đau dữ dội dưới sườn hoặc khó chịu bất thường cần được đánh giá y tế ngay; không tự quy mọi triệu chứng là ợ nóng.',
          'Hormonal changes and abdominal pressure can contribute to heartburn as pregnancy progresses. Some people feel better with smaller comfortable portions, staying upright after eating and avoiding lying down immediately.\n\nNote foods or times that aggravate symptoms. Ask a pharmacist or clinician about pregnancy-appropriate options if discomfort persists.\n\nChest pain, breathing difficulty, severe pain beneath the ribs or unusual symptoms need immediate medical assessment. Do not assume every symptom is indigestion.'),
      '${_sym}indigestion-and-heartburn/',
      stages: [2, 3]),
  GuideArticle(
      'constipation',
      'symptoms',
      Bilingual('Táo bón trong thai kỳ', 'Constipation in pregnancy'),
      Bilingual('Quan tâm đến chất xơ, dịch và vận động phù hợp.',
          'Consider fiber, fluids and suitable activity.'),
      Bilingual(
          'Thay đổi nội tiết có thể làm nhu động ruột chậm hơn. Một số loại thuốc hoặc thực phẩm bổ sung cũng có thể ảnh hưởng đến việc đi tiêu.\n\nThêm thực phẩm giàu chất xơ từ từ, uống nước phù hợp nhu cầu và hoạt động nhẹ nếu được phép. Đi vệ sinh khi có nhu cầu, tránh cố rặn mạnh.\n\nNếu vấn đề không cải thiện, đau đáng kể, có máu hoặc mẹ băn khoăn về thuốc nhuận tràng, hãy trao đổi với bác sĩ hay dược sĩ. Không tự ngừng viên sắt đã được kê.',
          'Hormonal changes may slow bowel movement, and some medicines or supplements can also affect bowel habits.\n\nIncrease fiber gradually, drink according to your needs and stay gently active if appropriate. Respond to the urge to use the toilet instead of straining.\n\nIf symptoms persist, pain is significant, bleeding occurs or you are considering laxatives, ask a clinician or pharmacist. Do not independently stop prescribed iron.'),
      '${_sym}common-health-problems/'),
  GuideArticle(
      'back_pain',
      'symptoms',
      Bilingual('Đau lưng khi mang thai', 'Back pain in pregnancy'),
      Bilingual('Điều chỉnh tư thế và hoạt động khi khó chịu.',
          'Adapt posture and activities for comfort.'),
      Bilingual(
          'Dây chằng mềm hơn và trọng tâm thay đổi có thể khiến lưng chịu tải khác trước. Khi cúi nhặt đồ, tránh vặn người đột ngột; chọn tư thế ngồi và nghỉ dễ chịu, dùng gối hỗ trợ nếu thích hợp.\n\nNếu đau tái diễn, hỏi nhân viên y tế về vật lý trị liệu hoặc các hoạt động phù hợp thay vì cố tập qua đau.\n\nĐau lưng kèm sốt, ra máu, đau khi tiểu, mất cảm giác hoặc cơn gò khác thường cần được đánh giá khẩn cấp, đặc biệt khi nghi ngờ chuyển dạ sớm.',
          'Softer ligaments and changes to body balance may alter the load on your back. Avoid sudden twisting when picking things up, choose comfortable sitting and resting positions and use support cushions if helpful.\n\nAsk about physiotherapy or suitable activities for recurrent pain rather than exercising through it.\n\nBack pain with fever, bleeding, painful urination, loss of sensation or unusual contractions needs urgent assessment, particularly when preterm labour is possible.'),
      '${_sym}back-pain/'),
  GuideArticle(
      'pelvic_pain',
      'symptoms',
      Bilingual('Đau vùng chậu và khớp mu', 'Pelvic girdle discomfort'),
      Bilingual('Nhận biết những hoạt động làm đau tăng.',
          'Notice activities that worsen discomfort.'),
      Bilingual(
          'Đau vùng chậu có thể rõ hơn khi leo cầu thang, trở mình hoặc đứng một chân. Cơn đau không giống nhau ở mọi người và có thể ảnh hưởng đáng kể đến sinh hoạt.\n\nChia nhỏ công việc, chọn tư thế ít đau và nhờ người thân hỗ trợ những việc cần nâng hoặc mang đồ. Ghi lại nơi đau và những động tác gây khó chịu.\n\nHỏi bác sĩ hoặc chuyên viên vật lý trị liệu để được đánh giá, nhất là khi khó đi lại. Nếu đau dữ dội, kèm ra máu hay rỉ dịch, hãy tìm chăm sóc y tế ngay.',
          'Pelvic discomfort may be more noticeable on stairs, turning in bed or standing on one leg. Its severity differs and can disrupt everyday activities.\n\nBreak tasks into smaller steps, choose comfortable positions and ask for help with lifting. Note where the pain is and which movements trigger it.\n\nDiscuss assessment with your clinician or a physiotherapist, especially if walking is difficult. Seek immediate care for severe pain, bleeding or fluid leakage.'),
      '${_sym}pelvic-pain/',
      stages: [2, 3]),
  GuideArticle(
      'swelling',
      'symptoms',
      Bilingual('Phù chân và sưng tay', 'Swelling in pregnancy'),
      Bilingual('Phân biệt khó chịu thường gặp với dấu hiệu cần khám.',
          'Know when swelling needs attention.'),
      Bilingual(
          'Sưng nhẹ ở chân, mắt cá hoặc ngón tay có thể tăng dần về cuối ngày và ở giai đoạn thai lớn. Chọn giày thoải mái, thay đổi tư thế và nghỉ với chân được kê nếu thấy dễ chịu.\n\nSưng đột ngột, nhất là mặt hoặc tay, kèm đau đầu dữ dội, rối loạn thị lực hay đau dưới sườn có thể là dấu hiệu cần xử trí khẩn cấp. Đau, đỏ hoặc sưng rõ một bên chân cũng cần được đánh giá ngay.\n\nĐừng dựa trên mức phù tự ghi để kết luận mẹ không có biến chứng.',
          'Mild swelling of feet, ankles or fingers may develop gradually and become more noticeable later in the day or pregnancy. Comfortable shoes, changes of position and resting with feet supported may help.\n\nSudden swelling, especially of the face or hands, with severe headache, visual problems or pain under the ribs requires urgent assessment. A painful, red or markedly swollen single leg also needs immediate care.\n\nA swelling log cannot establish that complications are absent.'),
      '${_sym}swollen-ankles-feet-and-fingers/',
      stages: [2, 3],
      urgent: true),
  GuideArticle(
      'headache',
      'symptoms',
      Bilingual('Đau đầu: khi nào cần lưu ý?', 'Headaches: when to seek care'),
      Bilingual('Theo dõi triệu chứng, không tự chẩn đoán.',
          'Understand when a headache needs assessment.'),
      Bilingual(
          'Đau đầu có nhiều nguyên nhân. Ghi thời điểm, mức độ, triệu chứng đi kèm và điều gì làm mẹ cảm thấy tốt hơn để trao đổi với nhân viên y tế. Nghỉ ngơi và uống nước phù hợp có thể giúp một số người dễ chịu hơn.\n\nNếu đau đầu dữ dội, dai dẳng hoặc xuất hiện đột ngột, nhìn mờ, thấy chớp sáng, đau dưới sườn, sưng mặt hay tay, hãy đi khám ngay.\n\nHỏi dược sĩ hoặc bác sĩ trước khi dùng thuốc giảm đau trong thai kỳ. Không dùng điểm triệu chứng trong app để trì hoãn khám.',
          'Headaches have many possible causes. Note timing, severity, accompanying symptoms and what helps, so you can describe them to your clinician. Rest and appropriate hydration may help some people feel more comfortable.\n\nSeek immediate assessment for severe, persistent or sudden headache, blurred vision, flashing lights, pain under the ribs, or sudden face or hand swelling.\n\nAsk a pharmacist or clinician before using pain medicines. Do not delay care because of the app’s symptom score.'),
      '${_sym}headaches/',
      urgent: true),
  GuideArticle(
      'itching',
      'symptoms',
      Bilingual('Ngứa da trong thai kỳ', 'Itching during pregnancy'),
      Bilingual('Khi ngứa cần được kiểm tra khẩn cấp.',
          'Know when itching needs urgent assessment.'),
      Bilingual(
          'Thay đổi của da trong thai kỳ có thể gây ngứa. Sản phẩm dưỡng ẩm dịu nhẹ và quần áo thoáng có thể giúp giảm cảm giác khó chịu.\n\nNgứa dữ dội, ngứa lòng bàn tay hoặc lòng bàn chân, hoặc ngứa nặng hơn vào ban đêm có thể liên quan một tình trạng gan trong thai kỳ. Liên hệ cơ sở sản khoa khẩn cấp để được đánh giá, kể cả khi không có phát ban.\n\nNhật ký có thể ghi vị trí và thời điểm ngứa, nhưng không thay thế xét nghiệm hoặc theo dõi chuyên môn.',
          'Pregnancy-related skin changes may cause itching. Gentle moisturizer and comfortable loose clothes may help some discomfort.\n\nSevere itching, itching on the palms or soles, or itching that worsens at night may relate to a pregnancy liver condition. Seek urgent maternity assessment, even without a rash.\n\nA journal can record location and timing, but it does not replace testing or professional follow-up.'),
      'https://www.nhs.uk/pregnancy/complications/itching-and-intrahepatic-cholestasis/',
      stages: [2, 3],
      urgent: true),
  GuideArticle(
      'tiredness',
      'wellness',
      Bilingual('Mệt mỏi và giấc ngủ', 'Tiredness and sleep in pregnancy'),
      Bilingual('Nghỉ ngơi phù hợp, không ép lịch ngủ.',
          'Make rest comfortable and flexible.'),
      Bilingual(
          'Mẹ có thể thấy mệt ở đầu thai kỳ và khó tìm tư thế ngủ thoải mái khi bụng lớn. Cho phép bản thân nghỉ ngơi, chia sẻ công việc và tạo thói quen thư giãn trước giờ ngủ.\n\nTừ tuần 28, NHS khuyên bắt đầu giấc ngủ ở tư thế nằm nghiêng. Nếu tỉnh dậy thấy đang nằm ngửa, chỉ cần đổi sang nằm nghiêng, không cần hoảng sợ.\n\nNếu mệt bất thường, khó thở, chóng mặt hoặc mất ngủ kéo dài ảnh hưởng sinh hoạt, hãy trao đổi với cơ sở y tế; nếu triệu chứng nghiêm trọng, cần trợ giúp ngay.',
          'Fatigue may be noticeable early in pregnancy, while a growing bump can make sleep less comfortable. Allow time for rest, share chores and develop a calming bedtime routine.\n\nFrom week 28, NHS guidance recommends going to sleep on your side. If you wake on your back, simply turn onto your side rather than becoming alarmed.\n\nDiscuss unusual fatigue, breathlessness, dizziness or persistent sleep problems with your clinician; seek immediate help for severe symptoms.'),
      '${_sym}tiredness/'),
  GuideArticle(
      'bleeding',
      'symptoms',
      Bilingual('Ra máu âm đạo khi mang thai', 'Vaginal bleeding in pregnancy'),
      Bilingual('Không nên tự đánh giá mức độ an toàn.',
          'Bleeding needs medical guidance.'),
      Bilingual(
          'Ra máu trong thai kỳ có nhiều nguyên nhân và không thể xác định nguyên nhân chỉ qua màu hay lượng máu nhìn thấy. Liên hệ cơ sở sản khoa ngay khi xuất hiện ra máu để được hướng dẫn.\n\nNếu máu ra nhiều, đau bụng dữ dội, đau vai, choáng hoặc ngất, hãy gọi cấp cứu hoặc đến cơ sở cấp cứu ngay.\n\nNếu cần, ghi thời điểm và thông tin triệu chứng để nói với nhân viên y tế, nhưng ưu tiên nhận chăm sóc trước. Không chờ ứng dụng lưu xong hay đưa ra thông báo.',
          'Bleeding during pregnancy has multiple possible causes. Color and apparent quantity alone cannot establish the cause. Contact maternity care promptly for any bleeding.\n\nFor heavy bleeding, severe abdominal pain, shoulder pain, marked dizziness or fainting, call emergency services or get emergency care immediately.\n\nRecord timing and symptoms if useful for communication, but prioritize care. Do not wait for the app to save an entry or produce an alert.'),
      '${_sym}vaginal-bleeding/',
      urgent: true),
  GuideArticle(
      'anxiety',
      'mental',
      Bilingual('Lo lắng trong thai kỳ', 'Anxiety in pregnancy'),
      Bilingual('Mẹ không cần đối mặt với lo âu một mình.',
          'You do not have to face anxiety alone.'),
      Bilingual(
          'Lo lắng về sức khỏe của bé, việc sinh nở hay những thay đổi sắp tới là điều nhiều người trải qua. Nếu nỗi lo khó kiểm soát và làm gián đoạn giấc ngủ, công việc hoặc sinh hoạt, mẹ xứng đáng nhận được hỗ trợ.\n\nThử chia sẻ với người tin cậy, dành vài phút thở chậm hoặc nghỉ ngơi khi thấy phù hợp. Ghi lại những điều khiến mẹ lo để chuẩn bị cho buổi trao đổi với nhân viên y tế.\n\nNhật ký tâm trạng không sàng lọc hay chẩn đoán rối loạn lo âu. Hãy tìm hỗ trợ chuyên môn khi cần.',
          'Many people worry about the baby, birth and upcoming changes. Anxiety that feels difficult to control or disrupts sleep, work or daily life deserves support.\n\nTry talking with a trusted person, taking a quiet pause or gentle breathing if helpful. Record concerns you want to discuss with your healthcare team.\n\nThe mood journal does not screen for or diagnose an anxiety disorder. Seek professional support whenever you need it.'),
      '${_mind}anxiety-in-pregnancy/'),
  GuideArticle(
      'depression',
      'mental',
      Bilingual(
          'Khi tâm trạng buồn kéo dài', 'Persistent low mood in pregnancy'),
      Bilingual('Nhận biết lúc cần hỗ trợ về tinh thần.',
          'Recognize when emotional support is needed.'),
      Bilingual(
          'Cảm thấy buồn, mất hứng thú hoặc khó đối phó với cuộc sống trong thai kỳ không phải là lỗi của mẹ. Nếu tình trạng kéo dài hoặc ảnh hưởng khả năng sinh hoạt, hãy nói với bác sĩ hoặc chuyên gia sức khỏe tâm thần.\n\nNhờ người thân giúp các công việc hằng ngày và đồng hành khi đi khám nếu muốn. Không tự ngừng thuốc điều trị tâm thần đang dùng.\n\nNếu có ý nghĩ làm hại bản thân hoặc cảm thấy không an toàn, hãy tìm trợ giúp khẩn cấp ngay và ở cùng người đáng tin cậy nếu có thể.',
          'Low mood, loss of interest or difficulty coping during pregnancy is not a personal failure. If these feelings persist or affect daily life, speak with a clinician or mental health professional.\n\nAsk trusted people for help with everyday tasks or accompaniment to appointments if desired. Do not stop prescribed mental health medicines on your own.\n\nIf you have thoughts of harming yourself or feel unsafe, seek immediate emergency help and stay with a trusted person if possible.'),
      '${_mind}depression/'),
  GuideArticle(
      'selfcare',
      'mental',
      Bilingual('Nhật ký cảm xúc của mẹ', 'A gentle emotional check-in'),
      Bilingual('Ghi nhận cảm xúc mà không đánh giá bản thân.',
          'Notice feelings without judging yourself.'),
      Bilingual(
          'Mỗi ngày thai kỳ có thể khác nhau. Chọn cách ghi chép đơn giản: một cảm xúc, điều khiến mẹ mệt và một điều mẹ muốn được hỗ trợ. Không cần viết mỗi ngày hoặc duy trì chuỗi hoàn hảo.\n\nMẹ có thể chọn chia sẻ những ghi chú với người thân hoặc nhân viên y tế khi thấy hữu ích. Dữ liệu tâm trạng là trải nghiệm tự ghi, không phải thang điểm chẩn đoán.\n\nHãy tìm sự hỗ trợ nếu căng thẳng hoặc buồn bã kéo dài. Nghỉ ngơi và chăm sóc tinh thần cũng là một phần của hành trình.',
          'Every day of pregnancy can feel different. Keep journaling simple: one feeling, something that was tiring, and one kind of support you would like. There is no need for a perfect daily streak.\n\nShare notes with a trusted person or healthcare professional if useful. Mood entries describe your experience; they are not diagnostic scores.\n\nSeek support for persistent stress or low mood. Rest and emotional wellbeing are meaningful parts of pregnancy.'),
      '${_mind}mental-health/'),
  GuideArticle(
      'travel',
      'wellness',
      Bilingual('Chuẩn bị cho chuyến đi', 'Travel during pregnancy'),
      Bilingual('Lên kế hoạch đi lại và phương án chăm sóc.',
          'Plan travel and access to care.'),
      Bilingual(
          'Trước chuyến đi, trao đổi với bác sĩ về tình trạng thai kỳ, phương tiện, thời gian di chuyển và những rủi ro tại điểm đến. Kiểm tra quy định của hãng vận chuyển và phạm vi bảo hiểm nếu có.\n\nMang hồ sơ chăm sóc thai kỳ, thuốc đã được hướng dẫn sử dụng và thông tin liên hệ cơ sở y tế gần nơi đến. Với hành trình dài, hỏi về nghỉ giữa chặng và vận động phù hợp.\n\nNếu có biến chứng hoặc triệu chứng bất thường, ưu tiên đánh giá y tế trước khi đi. Ứng dụng không xác nhận mẹ đủ điều kiện bay hoặc đi xa.',
          'Before travelling, discuss your pregnancy, transport, journey length and destination risks with your clinician. Check carrier policies and insurance coverage if applicable.\n\nCarry your maternity records, instructed medicines and contact details for care near your destination. For longer journeys, ask about suitable breaks and movement.\n\nIf you have complications or concerning symptoms, obtain medical advice before travelling. The app cannot certify fitness to fly or travel.'),
      '${_keep}travelling/'),
  GuideArticle(
      'urinary',
      'care',
      Bilingual('Triệu chứng đường tiết niệu', 'Urinary symptoms in pregnancy'),
      Bilingual('Khi nào nên kiểm tra nhiễm trùng tiết niệu.',
          'Know when urinary symptoms need checking.'),
      Bilingual(
          'Đi tiểu thường xuyên có thể xảy ra khi mang thai, nhưng đau buốt khi tiểu, máu trong nước tiểu hoặc cảm giác khó chịu khác thường có thể gợi ý vấn đề cần được đánh giá.\n\nLiên hệ cơ sở y tế nếu nghi nhiễm trùng tiết niệu. Sốt, rét run, đau lưng hoặc cảm thấy rất không khỏe cần đánh giá khẩn cấp.\n\nNhân viên y tế có thể chỉ định xét nghiệm và phương án điều trị phù hợp. Không tự dùng thuốc kháng sinh còn thừa hoặc dựa vào ứng dụng để xác định nhiễm trùng.',
          'Frequent urination can occur in pregnancy, but burning, blood in the urine or unusual discomfort may need assessment.\n\nContact your healthcare team if a urinary infection is suspected. Fever, chills, back pain or feeling very unwell warrants urgent assessment.\n\nA clinician can arrange tests and appropriate treatment. Do not take leftover antibiotics or use the app to establish an infection.'),
      'https://www.somersetft.nhs.uk/maternity-new/maternity/health-and-wellbeing-in-pregnancy/pregnancy-concerns/urinary-tract-infections/'),
  GuideArticle(
      'preterm',
      'birth',
      Bilingual('Nhận biết nguy cơ chuyển dạ sớm',
          'Recognizing possible preterm labour'),
      Bilingual('Các dấu hiệu trước tuần 37 cần được kiểm tra.',
          'Symptoms before week 37 need assessment.'),
      Bilingual(
          'Chuyển dạ trước 37 tuần được gọi là chuyển dạ sinh non. Nếu xuất hiện cơn gò đều đặn, đau giống đau kỳ kinh, đau lưng khác thường hoặc dịch chảy từ âm đạo trước thời điểm này, liên hệ khoa sản ngay.\n\nCơ sở y tế có thể kiểm tra mẹ và bé để xác định điều gì đang xảy ra. Mỗi trường hợp có kế hoạch theo dõi khác nhau.\n\nKhông đợi ứng dụng đo đủ cơn gò, đếm đủ thai máy hay đến lịch khám tiếp theo. Nếu không thể liên hệ khoa sản, đến nơi cấp cứu.',
          'Labour before 37 completed weeks is preterm labour. Regular tightenings, period-like pains, unusual backache or leaking fluid before that point warrant immediate maternity contact.\n\nYour care team can assess you and your baby to understand what is happening. Follow-up will depend on the circumstances.\n\nDo not wait for a timer, kick count or the next appointment. If maternity services are unreachable, seek emergency care.'),
      '${_birth}premature-labour-and-birth/',
      stages: [2, 3],
      urgent: true),
  GuideArticle(
      'waters',
      'birth',
      Bilingual('Khi nghi ngờ vỡ ối', 'If you think your waters have broken'),
      Bilingual('Liên hệ nơi chăm sóc thay vì tự kiểm tra.',
          'Contact maternity services for guidance.'),
      Bilingual(
          'Dịch ối có thể chảy thành dòng hoặc rỉ ít, đôi khi khó phân biệt với nước tiểu. Nếu nghi vỡ ối, gọi khoa sản ngay cả khi chưa có cơn gò.\n\nNếu thuận tiện và không làm chậm chăm sóc, ghi thời điểm, màu sắc và mùi dịch. Báo ngay khi dịch đổi màu, có mùi bất thường, ra máu, sốt, hoặc bé cử động khác bình thường.\n\nỨng dụng không xác định được dịch ối, thời điểm sinh hay nguy cơ nhiễm trùng. Hãy làm theo hướng dẫn của cơ sở y tế.',
          'Amniotic fluid may leak slowly or come in a gush, and it can be hard to distinguish from urine. If you suspect your waters have broken, contact maternity care straight away even without contractions.\n\nIf it does not delay care, note timing, color and odor. Immediately report discolored or unusual-smelling fluid, bleeding, fever or changed baby movements.\n\nThe app cannot identify amniotic fluid, predict birth timing or assess infection risk. Follow your maternity team’s instructions.'),
      labourSource,
      stages: [3],
      urgent: true),
  GuideArticle(
      'induction',
      'birth',
      Bilingual(
          'Khởi phát chuyển dạ là gì?', 'Understanding induction of labour'),
      Bilingual('Chuẩn bị câu hỏi trước khi thảo luận.',
          'Prepare questions for a clinical discussion.'),
      Bilingual(
          'Khởi phát chuyển dạ là việc nhân viên y tế sử dụng các phương pháp để bắt đầu chuyển dạ khi có lý do phù hợp. Quyết định phụ thuộc tình trạng sức khỏe, tuổi thai và lựa chọn của mẹ sau khi được giải thích.\n\nHỏi vì sao được đề nghị, lợi ích và rủi ro, phương pháp có thể dùng, cách theo dõi mẹ và bé, và nếu chờ thêm thì có những lựa chọn nào.\n\nKhông tự thử phương pháp kích sinh, thuốc hoặc thảo dược theo lời mách. Bộ đếm cơn gò trong app không quyết định khi nào khởi phát.',
          'Induction uses clinical methods to start labour when appropriate. Decisions depend on health, gestational age and informed preferences.\n\nAsk why induction is being offered, the benefits and risks, possible methods, how you and baby will be monitored, and alternatives if waiting is considered.\n\nDo not independently try methods, medicines or herbs to start labour. The app’s contraction timer cannot determine when induction is needed.'),
      '${_birth}inducing-labour/',
      stages: [3]),
  GuideArticle(
      'cesarean',
      'birth',
      Bilingual('Sinh mổ: những điều nên trao đổi',
          'Caesarean birth: questions to discuss'),
      Bilingual('Hiểu phương án sinh và kế hoạch hồi phục.',
          'Understand birth options and recovery.'),
      Bilingual(
          'Sinh mổ là phẫu thuật đưa bé ra đời qua đường bụng và tử cung. Có thể được lên kế hoạch trước hoặc thực hiện khi tình huống chuyển dạ thay đổi.\n\nTrao đổi với bác sĩ về lý do, lợi ích, nguy cơ, gây tê hoặc gây mê, người đồng hành và khả năng chăm sóc bé sau sinh. Hỏi cách chuẩn bị trước phẫu thuật theo hướng dẫn của nơi sinh.\n\nSau sinh, thực hiện chăm sóc vết mổ và vận động theo hướng dẫn cá nhân. Nếu sốt, đau tăng, chảy máu nhiều hoặc khó thở, cần chăm sóc y tế ngay.',
          'A caesarean is an operation to deliver a baby through the abdomen and uterus. It may be planned in advance or become necessary as labour circumstances change.\n\nDiscuss reasons, benefits, risks, anaesthesia, support people and newborn care. Ask your facility how to prepare for surgery.\n\nAfter birth, follow individual wound-care and activity instructions. Seek immediate medical attention for fever, worsening pain, heavy bleeding or breathing difficulty.'),
      'https://www.nhs.uk/tests-and-treatments/caesarean-section/',
      stages: [3, 4]),
  GuideArticle(
      'feeding',
      'postpartum',
      Bilingual(
          'Chuẩn bị cho những cữ bú đầu tiên', 'Preparing for early feeds'),
      Bilingual('Tìm người hỗ trợ cho mẹ và bé.',
          'Plan for feeding support after birth.'),
      Bilingual(
          'Những ngày đầu, mẹ và bé cần thời gian làm quen với cách cho bú. Nếu muốn cho bú mẹ, hỏi nữ hộ sinh hoặc nhân viên có chuyên môn cách hỗ trợ tư thế và ngậm bắt vú.\n\nCác cữ bú có thể khác nhau ở mỗi bé. Nhân viên y tế sẽ giúp đánh giá việc bú, cân nặng và dấu hiệu bé nhận đủ sữa; không dựa vào một con số từ app.\n\nNếu đau, bé bú khó, bé lừ đừ hoặc mẹ lo về lượng bú, liên hệ nhân viên chăm sóc trẻ sơ sinh. Mẹ xứng đáng nhận hỗ trợ không phán xét với phương án nuôi dưỡng phù hợp.',
          'Parents and newborns need time to learn feeding together. If you want to breastfeed, ask trained maternity staff for help with positioning and attachment.\n\nFeeding patterns vary. Healthcare professionals assess feeding, weight and signs of adequate intake; an app target cannot establish this.\n\nIf feeding hurts, the baby struggles to feed, seems unusually sleepy or you are worried about intake, contact newborn care. Families deserve nonjudgmental support for suitable feeding choices.'),
      'https://www.nhs.uk/baby/breastfeeding-and-bottle-feeding/breastfeeding/the-first-few-days/',
      stages: [3, 4]),
  GuideArticle(
      'skin_contact',
      'postpartum',
      Bilingual('Da kề da sau sinh', 'Skin-to-skin after birth'),
      Bilingual('Gắn kết với bé một cách an toàn.',
          'Bonding safely with your newborn.'),
      Bilingual(
          'Da kề da có thể giúp bé ổn định nhiệt độ và làm quen với hơi ấm, giọng nói của người chăm sóc sau sinh. Hỏi đội ngũ chăm sóc khi nào và cách thực hiện phù hợp với tình trạng của mẹ và bé.\n\nĐảm bảo người đang ôm bé tỉnh táo, có hỗ trợ và quan sát được đường thở. Nếu thấy buồn ngủ, hãy đặt bé ở nơi ngủ riêng an toàn.\n\nNếu chưa thể thực hiện ngay vì cần chăm sóc y tế, mẹ vẫn có thể xây dựng sự gắn kết về sau. Không cần cố đạt một thời lượng.',
          'Skin-to-skin contact can support temperature regulation and help a newborn become familiar with a caregiver’s warmth and voice. Ask your care team when and how it is appropriate for you and baby.\n\nThe person holding baby should be awake, supported and able to observe the baby’s airway. If sleepy, place baby in a separate safe sleep space.\n\nIf medical care means contact is delayed, bonding can still develop later. There is no compulsory duration to reach.'),
      'https://www.nhs.uk/best-start-in-life/baby/baby-basics/caring-for-your-baby/skin-to-skin-contact-with-your-newborn/',
      stages: [3, 4]),
  GuideArticle(
      'post_check',
      'postpartum',
      Bilingual('Chuẩn bị lịch khám sau sinh', 'Preparing for postnatal care'),
      Bilingual('Quan tâm cả quá trình hồi phục của mẹ.',
          'Make your own recovery a priority too.'),
      Bilingual(
          'Sau khi bé ra đời, mẹ cũng cần được chăm sóc. Lịch khám sau sinh tùy cơ sở y tế và hoàn cảnh, có thể trao đổi về hồi phục, vết thương, chảy máu, cảm xúc, việc cho bé bú và các nhu cầu khác.\n\nGhi những khó chịu còn tồn tại, câu hỏi, thuốc đang dùng và điều mẹ cần hỗ trợ. Nhờ người thân giúp đưa đón nếu cần.\n\nKhông chờ lịch khám định kỳ nếu có chảy máu nhiều, sốt, đau ngực, khó thở, đau đầu dữ dội hoặc cảm thấy không an toàn.',
          'Your health needs attention after birth as well. Postnatal visit timing varies by service and circumstances. Topics may include recovery, wounds, bleeding, emotions, feeding and other individual needs.\n\nNote persistent discomfort, questions, current medicines and support you need. Ask a trusted person for transport or help if useful.\n\nDo not wait for routine follow-up with heavy bleeding, fever, chest pain, breathlessness, severe headache or feeling unsafe.'),
      'https://www.nhs.uk/baby/support-and-services/your-6-week-postnatal-check/',
      stages: [4]),
  GuideArticle(
      'safe_sleep',
      'postpartum',
      Bilingual(
          'Chuẩn bị không gian ngủ an toàn', 'Prepare a safer sleep space'),
      Bilingual('Những nguyên tắc cơ bản cho trẻ sơ sinh.',
          'Basic safer-sleep principles for newborns.'),
      Bilingual(
          'Chuẩn bị nôi hoặc cũi riêng với bề mặt nằm chắc và phẳng. Đặt bé nằm ngửa khi ngủ, không để gối, thú bông, đồ mềm hoặc vật rời quanh đầu bé. Giữ khu vực ngủ không khói thuốc.\n\nNơi ngủ riêng trong phòng người chăm sóc là lựa chọn an toàn hơn trong những tháng đầu. Tránh ngủ cùng bé trên ghế sofa hoặc ghế bành.\n\nHỏi cơ sở chăm sóc sơ sinh nếu bé sinh non hoặc có nhu cầu đặc biệt. Hình minh họa chỉ giúp mẹ chuẩn bị, không thay thế tư vấn về giấc ngủ an toàn.',
          'Prepare a separate cot or crib with a firm, flat sleep surface. Place baby on their back to sleep, with no pillows, stuffed toys, loose or soft objects near their head. Keep the sleep area smoke-free.\n\nA separate sleep space in the caregiver’s room is safer in the early months. Never sleep with a baby on a sofa or armchair.\n\nAsk newborn care staff about premature babies or individual needs. The illustration supports preparation; it does not replace safer-sleep guidance.'),
      'https://www.nhs.uk/baby/caring-for-a-newborn/sudden-infant-death-syndrome-sids/',
      stages: [3, 4]),
  GuideArticle(
      'postpartum_depression',
      'postpartum',
      Bilingual(
          'Sức khỏe tinh thần sau sinh', 'Emotional wellbeing after birth'),
      Bilingual('Nhận hỗ trợ khi những cảm xúc khó khăn kéo dài.',
          'Find help if difficult feelings persist.'),
      Bilingual(
          'Những thay đổi cảm xúc sau sinh có thể xuất hiện ở nhiều thời điểm. Nếu mẹ buồn kéo dài, mất hứng thú, cảm thấy khó gắn kết với bé hoặc khó đối phó với sinh hoạt, hãy nói với nhân viên y tế.\n\nNhờ người thân giúp chăm sóc, sắp xếp nghỉ ngơi và đồng hành đến buổi khám nếu mẹ muốn. Có các hình thức hỗ trợ và điều trị chuyên môn.\n\nNếu có ý nghĩ làm hại bản thân hoặc bé, hoặc cảm thấy mình hay bé không an toàn, hãy tìm trợ giúp khẩn cấp ngay. Nhật ký không sàng lọc hay chẩn đoán trầm cảm.',
          'Emotional changes can occur at different times after birth. Speak with a healthcare professional if low mood persists, you lose interest, struggle to bond with baby or find daily life hard to manage.\n\nAsk trusted people for help with care, rest and attending appointments if desired. Professional support and treatment are available.\n\nIf you have thoughts of harming yourself or baby, or feel either of you is unsafe, seek immediate emergency help. The journal does not screen for or diagnose depression.'),
      'https://www.nhs.uk/mental-health/conditions/postnatal-depression/',
      stages: [4],
      urgent: true),
];
