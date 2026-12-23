class DailyRecord {
  final String day, note;
  final int? mood, waterMl, activityMinutes;
  final double? sleepHours;
  final Map<String, int> symptoms;
  const DailyRecord(
      {required this.day,
      this.note = '',
      this.mood,
      this.waterMl,
      this.activityMinutes,
      this.sleepHours,
      this.symptoms = const {}});
  bool get hasData =>
      mood != null ||
      waterMl != null ||
      sleepHours != null ||
      activityMinutes != null ||
      symptoms.isNotEmpty ||
      note.trim().isNotEmpty;
  DailyRecord copyWith(
          {String? note,
          int? mood,
          int? waterMl,
          int? activityMinutes,
          double? sleepHours,
          Map<String, int>? symptoms}) =>
      DailyRecord(
          day: day,
          note: note ?? this.note,
          mood: mood ?? this.mood,
          waterMl: waterMl ?? this.waterMl,
          activityMinutes: activityMinutes ?? this.activityMinutes,
          sleepHours: sleepHours ?? this.sleepHours,
          symptoms: symptoms ?? this.symptoms);
  factory DailyRecord.fromJson(Map<String, dynamic> j) => DailyRecord(
      day: j['day'] as String,
      note: j['note'] as String? ?? '',
      mood: j['mood'] as int?,
      waterMl: j['waterMl'] as int?,
      activityMinutes: j['activityMinutes'] as int?,
      sleepHours: (j['sleepHours'] as num?)?.toDouble(),
      symptoms: Map<String, int>.from(j['symptoms'] as Map? ?? {}));
  Map<String, dynamic> toJson() => {
        'day': day,
        'note': note,
        'mood': mood,
        'waterMl': waterMl,
        'activityMinutes': activityMinutes,
        'sleepHours': sleepHours,
        'symptoms': symptoms
      };
}

class VitalRecord {
  final String id, note;
  final DateTime time;
  final int? systolic, diastolic, pulse;
  const VitalRecord(
      {required this.id,
      required this.time,
      this.systolic,
      this.diastolic,
      this.pulse,
      this.note = ''});
  factory VitalRecord.fromJson(Map<String, dynamic> j) => VitalRecord(
      id: j['id'] as String,
      time: DateTime.parse(j['time'] as String),
      systolic: j['systolic'] as int?,
      diastolic: j['diastolic'] as int?,
      pulse: j['pulse'] as int?,
      note: j['note'] as String? ?? '');
  Map<String, dynamic> toJson() => {
        'id': id,
        'time': time.toIso8601String(),
        'systolic': systolic,
        'diastolic': diastolic,
        'pulse': pulse,
        'note': note
      };
}

class PlanTask {
  final String id, vi, en, group;
  final int? week;
  final bool done, suggested;
  final DateTime? completedAt;
  const PlanTask(this.id, this.vi, this.en, this.group,
      {this.week, this.done = false, this.suggested = false, this.completedAt});
  PlanTask toggle() => PlanTask(id, vi, en, group,
      week: week,
      done: !done,
      suggested: suggested,
      completedAt: done ? null : DateTime.now());
  factory PlanTask.fromJson(Map<String, dynamic> j) => PlanTask(
      j['id'] as String,
      j['vi'] as String,
      j['en'] as String,
      j['group'] as String,
      week: j['week'] as int?,
      done: j['done'] as bool? ?? false,
      suggested: j['suggested'] as bool? ?? false,
      completedAt: DateTime.tryParse(j['completedAt'] as String? ?? ''));
  Map<String, dynamic> toJson() => {
        'id': id,
        'vi': vi,
        'en': en,
        'group': group,
        'week': week,
        'done': done,
        'suggested': suggested,
        'completedAt': completedAt?.toIso8601String()
      };
}

const starterTasks = <PlanTask>[
  PlanTask(
      't1', 'Đặt lịch chăm sóc thai kỳ', 'Arrange prenatal care', 'journey',
      week: 4, suggested: true),
  PlanTask('t2', 'Ghi ngày dự sinh được xác nhận', 'Note confirmed due date',
      'journey',
      week: 6, suggested: true),
  PlanTask('t3', 'Chuẩn bị câu hỏi về thuốc và thực phẩm bổ sung',
      'Prepare medication and supplement questions', 'journey',
      week: 8, suggested: true),
  PlanTask('t4', 'Lưu kết quả khám và siêu âm', 'Organize scan and visit notes',
      'journey',
      week: 12, suggested: true),
  PlanTask('t5', 'Lên kế hoạch nghỉ ngơi, hỗ trợ gia đình',
      'Plan rest and family support', 'journey',
      week: 16, suggested: true),
  PlanTask('t6', 'Trao đổi lịch khám tiếp theo với bác sĩ',
      'Discuss next visits with your clinician', 'journey',
      week: 20, suggested: true),
  PlanTask('t7', 'Lập ngân sách đồ sơ sinh', 'Plan a baby supplies budget',
      'journey',
      week: 24, suggested: true),
  PlanTask('t8', 'Thảo luận cách theo dõi chuyển động của bé',
      'Discuss baby movement tracking', 'journey',
      week: 28, suggested: true),
  PlanTask('t9', 'Lên phương án người hỗ trợ và di chuyển',
      'Arrange transport and support', 'journey',
      week: 30, suggested: true),
  PlanTask('t10', 'Ghi mong muốn khi sinh để trao đổi tại viện',
      'Write birth preferences for discussion', 'journey',
      week: 32, suggested: true),
  PlanTask('t11', 'Kiểm tra đồ dùng đi sinh', 'Review hospital bag', 'journey',
      week: 34, suggested: true),
  PlanTask('t12', 'Lưu số liên hệ khoa sản', 'Save maternity contact details',
      'journey',
      week: 36, suggested: true),
  PlanTask('t13', 'Xác nhận kế hoạch chăm sóc sau sinh',
      'Confirm post-birth support', 'journey',
      week: 38, suggested: true),
  PlanTask('t14', 'Trao đổi kế hoạch theo dõi nếu chưa sinh',
      'Discuss follow-up if pregnancy continues', 'journey',
      week: 40, suggested: true),
];
const starterShopping = <PlanTask>[
  PlanTask('s1', 'Quần áo sơ sinh', 'Newborn clothes', 'baby', suggested: true),
  PlanTask('s2', 'Tã và khăn mềm', 'Diapers and soft cloths', 'baby',
      suggested: true),
  PlanTask('s3', 'Chỗ ngủ riêng phù hợp cho bé',
      'Suitable separate sleep space', 'baby',
      suggested: true),
  PlanTask(
      's4', 'Đồ vệ sinh cá nhân cho mẹ', 'Personal toiletries for mama', 'mom',
      suggested: true),
  PlanTask('s5', 'Quần áo sau sinh thoải mái',
      'Comfortable post-birth clothing', 'mom',
      suggested: true),
  PlanTask(
      's6', 'Vật dụng cho chuyến đi viện', 'Hospital travel supplies', 'other',
      suggested: true),
];

class BirthPlan {
  final String hospital,
      contact,
      companion,
      painPreferences,
      newbornPreferences,
      notes;
  const BirthPlan(
      {this.hospital = '',
      this.contact = '',
      this.companion = '',
      this.painPreferences = '',
      this.newbornPreferences = '',
      this.notes = ''});
  factory BirthPlan.fromJson(Map<String, dynamic> j) => BirthPlan(
      hospital: j['hospital'] as String? ?? '',
      contact: j['contact'] as String? ?? '',
      companion: j['companion'] as String? ?? '',
      painPreferences: j['painPreferences'] as String? ?? '',
      newbornPreferences: j['newbornPreferences'] as String? ?? '',
      notes: j['notes'] as String? ?? '');
  Map<String, dynamic> toJson() => {
        'hospital': hospital,
        'contact': contact,
        'companion': companion,
        'painPreferences': painPreferences,
        'newbornPreferences': newbornPreferences,
        'notes': notes
      };
}

class ExpenseRecord {
  final String id, title, category, currency, note;
  final int minorUnits;
  final DateTime date;
  const ExpenseRecord(
      {required this.id,
      required this.title,
      required this.category,
      required this.currency,
      required this.minorUnits,
      required this.date,
      this.note = ''});
  factory ExpenseRecord.fromJson(Map<String, dynamic> j) => ExpenseRecord(
      id: j['id'] as String,
      title: j['title'] as String,
      category: j['category'] as String,
      currency: j['currency'] as String,
      minorUnits: j['minorUnits'] as int,
      date: DateTime.parse(j['date'] as String),
      note: j['note'] as String? ?? '');
  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'category': category,
        'currency': currency,
        'minorUnits': minorUnits,
        'date': date.toIso8601String(),
        'note': note
      };
}

/// A personal recurring checklist entry; the schedule is a user-entered plan,
/// not a prescription or an automatically delivered notification.
class RoutineRecord {
  final String id, title, category, startDay, note;
  final int minuteOfDay;
  final List<int> weekdays;
  final Set<String> completedDays;
  const RoutineRecord({
    required this.id,
    required this.title,
    required this.category,
    required this.startDay,
    required this.minuteOfDay,
    required this.weekdays,
    this.note = '',
    this.completedDays = const {},
  });

  factory RoutineRecord.fromJson(Map<String, dynamic> j) => RoutineRecord(
        id: j['id'] as String,
        title: j['title'] as String,
        category: j['category'] as String? ?? 'personal',
        startDay: j['startDay'] as String,
        minuteOfDay: (j['minuteOfDay'] as int).clamp(0, 1439),
        weekdays: List<int>.from(j['weekdays'] as List)
            .where((e) => e >= 1 && e <= 7)
            .toSet()
            .toList(),
        note: j['note'] as String? ?? '',
        completedDays: Set<String>.from(j['completedDays'] as List? ?? []),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'category': category,
        'startDay': startDay,
        'minuteOfDay': minuteOfDay,
        'weekdays': weekdays,
        'note': note,
        'completedDays': completedDays.toList()..sort(),
      };

  bool plannedOn(String date, int weekday) =>
      date.compareTo(startDay) >= 0 && weekdays.contains(weekday);

  RoutineRecord withCompletion(String day, bool done) {
    final set = Set<String>.of(completedDays);
    if (done) {
      set.add(day);
    } else {
      set.remove(day);
    }
    return RoutineRecord(
        id: id,
        title: title,
        category: category,
        startDay: startDay,
        minuteOfDay: minuteOfDay,
        weekdays: weekdays,
        note: note,
        completedDays: set);
  }
}
