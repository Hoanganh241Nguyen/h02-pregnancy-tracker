abstract interface class ExtraRecord {
  String get id;
  Map<String, dynamic> toJson();
}

class BabyNameIdea implements ExtraRecord {
  @override
  final String id;
  final String name, note;
  const BabyNameIdea(this.id, this.name, [this.note = '']);
  factory BabyNameIdea.fromJson(Map<String, dynamic> j) {
    final name = (j['name'] as String).trim();
    if (name.isEmpty) throw const FormatException('Empty name');
    return BabyNameIdea(j['id'] as String, name, j['note'] as String? ?? '');
  }
  @override
  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'note': note};
}

class VisitQuestion implements ExtraRecord {
  @override
  final String id;
  final String question, answer;
  final bool answered;
  const VisitQuestion(this.id, this.question,
      {this.answer = '', this.answered = false});
  factory VisitQuestion.fromJson(Map<String, dynamic> j) =>
      VisitQuestion(j['id'] as String, j['question'] as String,
          answer: j['answer'] as String? ?? '',
          answered: j['answered'] == true);
  @override
  Map<String, dynamic> toJson() =>
      {'id': id, 'question': question, 'answer': answer, 'answered': answered};
}

enum GlucoseUnit { mgDl, mmolL }

enum GlucoseContext { fasting, beforeMeal, afterMeal, other }

extension GlucoseUnitLabel on GlucoseUnit {
  String get label => this == GlucoseUnit.mgDl ? 'mg/dL' : 'mmol/L';
}

class GlucoseReading implements ExtraRecord {
  @override
  final String id;
  final double value;
  final GlucoseUnit unit;
  final GlucoseContext context;
  final DateTime time;
  final String note;
  const GlucoseReading(this.id, this.value, this.unit, this.context, this.time,
      [this.note = '']);
  static double? parseValue(String text) {
    final normalized = text.trim().replaceAll(',', '.');
    if (!RegExp(r'^([0-9]+(\.[0-9]+)?|\.[0-9]+)$').hasMatch(normalized)) {
      return null;
    }
    final n = double.tryParse(normalized);
    return n != null && n.isFinite && n > 0 ? n : null;
  }

  factory GlucoseReading.fromJson(Map<String, dynamic> j) {
    final value = (j['value'] as num).toDouble();
    if (!value.isFinite || value <= 0) {
      throw const FormatException('Invalid measurement');
    }
    return GlucoseReading(
        j['id'] as String,
        value,
        GlucoseUnit.values.byName(j['unit'] as String),
        GlucoseContext.values.byName(j['context'] as String),
        DateTime.parse(j['time'] as String),
        j['note'] as String? ?? '');
  }
  @override
  Map<String, dynamic> toJson() => {
        'id': id,
        'value': value,
        'unit': unit.name,
        'context': context.name,
        'time': time.toIso8601String(),
        'note': note,
      };
}

class CareContact implements ExtraRecord {
  @override
  final String id;
  final String name, role, phone, note;
  const CareContact(this.id, this.name, this.role, this.phone,
      [this.note = '']);
  factory CareContact.fromJson(Map<String, dynamic> j) => CareContact(
      j['id'] as String,
      j['name'] as String,
      j['role'] as String,
      j['phone'] as String,
      j['note'] as String? ?? '');
  @override
  Map<String, dynamic> toJson() =>
      {'id': id, 'name': name, 'role': role, 'phone': phone, 'note': note};
}

/// Isolate malformed optional records from existing pregnancy data.
List<T> decodeExtras<T>(
    Object? value, T Function(Map<String, dynamic>) decode) {
  final result = <T>[];
  if (value is List) {
    for (final item in value) {
      try {
        if (item is Map) result.add(decode(Map<String, dynamic>.from(item)));
      } catch (_) {
        // A damaged individual record must not prevent restoring the others.
      }
    }
  }
  return result;
}

List<BabyNameIdea> suggestedBabyNames(bool english) => [
      for (final name in (english
          ? [
              'Emma',
              'Olivia',
              'Amelia',
              'Sophia',
              'Mia',
              'Luna',
              'Ava',
              'Isla',
              'Aria',
              'Leo',
              'Noah',
              'Oliver',
              'Liam',
              'Theo',
              'Lucas',
              'Finn',
              'Alex',
              'Avery',
              'Riley',
              'Jordan',
              'Kai',
              'Rowan',
              'Elliot',
              'Charlie'
            ]
          : [
              'An',
              'An Nhiên',
              'Minh Anh',
              'Bảo An',
              'Khánh An',
              'Tuệ Anh',
              'Hà My',
              'Ngọc Linh',
              'Gia Hân',
              'Bảo Ngọc',
              'Diệu An',
              'Thiên Kim',
              'Minh Khang',
              'Gia Bảo',
              'Đức Anh',
              'Hoàng Nam',
              'Tuấn Kiệt',
              'Thiên Phúc',
              'Minh Quân',
              'Nhật Minh',
              'Khôi Nguyên',
              'Gia Khánh',
              'Thanh An',
              'Hải An'
            ]))
        BabyNameIdea('suggested:$name', name),
    ];

/// Short, commonly cited meanings for the suggested names. Shown as a
/// friendly hint only; families give names their own meaning.
const babyNameMeanings = <String, (String, String)>{
  'An': ('Bình an, yên ổn', 'Peace, calm'),
  'An Nhiên': ('Bình yên, tự tại', 'Peaceful and carefree'),
  'Minh Anh': ('Sáng suốt, tinh anh', 'Bright and clever'),
  'Bảo An': ('Báu vật bình an', 'A treasured, peaceful child'),
  'Khánh An': ('Niềm vui và bình an', 'Joy and peace'),
  'Tuệ Anh': ('Trí tuệ, tinh anh', 'Wise and bright'),
  'Hà My': ('Dịu dàng, xinh đẹp', 'Gentle and lovely'),
  'Ngọc Linh': ('Viên ngọc quý', 'A precious jewel'),
  'Gia Hân': ('Niềm vui của gia đình', 'The joy of the family'),
  'Bảo Ngọc': ('Ngọc quý', 'Precious jade'),
  'Diệu An': ('Bình an diệu kỳ', 'Wonderful peace'),
  'Thiên Kim': ('Nghìn vàng, quý giá', 'Worth a thousand gold'),
  'Minh Khang': ('Sáng suốt, khỏe mạnh', 'Bright and healthy'),
  'Gia Bảo': ('Báu vật của gia đình', 'The family treasure'),
  'Đức Anh': ('Đức độ, giỏi giang', 'Kind and talented'),
  'Hoàng Nam': ('Rạng rỡ, mạnh mẽ', 'Radiant and strong'),
  'Tuấn Kiệt': ('Tài giỏi, xuất chúng', 'Gifted and outstanding'),
  'Thiên Phúc': ('Phúc lành trời ban', 'A blessing from heaven'),
  'Minh Quân': ('Người dẫn dắt sáng suốt', 'A wise leader'),
  'Nhật Minh': ('Ánh mặt trời rực rỡ', 'Bright sunlight'),
  'Khôi Nguyên': ('Khởi đầu tốt đẹp', 'A bright beginning'),
  'Gia Khánh': ('Niềm vui của gia đình', 'The joy of the family'),
  'Thanh An': ('Trong sáng, bình an', 'Pure and peaceful'),
  'Hải An': ('Biển lặng bình yên', 'A calm sea'),
  'Emma': ('Trọn vẹn', 'Whole, universal'),
  'Olivia': ('Cây ô liu', 'Olive tree'),
  'Amelia': ('Chăm chỉ', 'Hard-working'),
  'Sophia': ('Trí tuệ', 'Wisdom'),
  'Mia': ('Người thương', 'Beloved'),
  'Luna': ('Mặt trăng', 'Moon'),
  'Ava': ('Sự sống', 'Life'),
  'Isla': ('Hòn đảo', 'Island'),
  'Aria': ('Giai điệu', 'Melody'),
  'Leo': ('Sư tử', 'Lion'),
  'Noah': ('Bình yên', 'Rest, comfort'),
  'Oliver': ('Cây ô liu', 'Olive tree'),
  'Liam': ('Người bảo vệ kiên định', 'Strong-willed protector'),
  'Theo': ('Món quà quý', 'Gift of God'),
  'Lucas': ('Ánh sáng', 'Light'),
  'Finn': ('Sáng, trong trẻo', 'Fair, bright'),
  'Alex': ('Người che chở', 'Defender'),
  'Avery': ('Lời khuyên khôn ngoan', 'Wise counsel'),
  'Riley': ('Can đảm', 'Courageous'),
  'Jordan': ('Dòng chảy', 'To flow down'),
  'Kai': ('Biển cả', 'Sea'),
  'Rowan': ('Cây thanh lương trà', 'Rowan tree'),
  'Elliot': ('Niềm tin', 'Faith'),
  'Charlie': ('Tự do', 'Free'),
};

/// Keep favorites accessible when the app language changes.
List<BabyNameIdea> allSuggestedBabyNames() =>
    [...suggestedBabyNames(false), ...suggestedBabyNames(true)];
