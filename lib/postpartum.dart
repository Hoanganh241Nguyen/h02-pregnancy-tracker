/// User-confirmed birth and descriptive daily care logs, not clinical assessments.
class BabyProfile {
  final DateTime birthday;
  final String name;
  const BabyProfile({required this.birthday, this.name = ''});
  Map<String, dynamic> toJson() => {
        'birthday': birthday.toIso8601String(),
        'name': name,
      };
  static BabyProfile? tryFromJson(dynamic raw) {
    if (raw is! Map) return null;
    final d = DateTime.tryParse(raw['birthday']?.toString() ?? '');
    if (d == null) return null;
    final date = DateTime(d.year, d.month, d.day);
    final now = DateTime.now();
    if (date.isAfter(DateTime(now.year, now.month, now.day))) return null;
    return BabyProfile(birthday: date, name: raw['name']?.toString() ?? '');
  }
}

enum CareLogKind { feeding, diaper, sleep, mood, growth }

class BabyCareLog {
  final String id;
  final CareLogKind kind;
  final DateTime time;
  final String choice, note;
  // Sleep duration in minutes, bottle volume in mL, baby weight in kg, or
  // baby length / head circumference in cm (growth choice says which).
  final double? value;
  const BabyCareLog({
    required this.id,
    required this.kind,
    required this.time,
    required this.choice,
    this.note = '',
    this.value,
  });
  static const choices = {
    CareLogKind.feeding: ['breast', 'bottle', 'other'],
    CareLogKind.diaper: ['wet', 'dirty', 'both'],
    CareLogKind.sleep: ['sleep'],
    CareLogKind.mood: ['good', 'okay', 'low', 'worried'],
    CareLogKind.growth: ['weight', 'length', 'head'],
  };
  bool get valid {
    if (id.isEmpty || !choices[kind]!.contains(choice) || note.length > 300)
      return false;
    if (value != null && (!value!.isFinite || value! <= 0)) return false;
    return switch (kind) {
      CareLogKind.sleep =>
        value != null && value! <= 1440 && value == value!.roundToDouble(),
      CareLogKind.growth => value != null &&
          value! <=
              switch (choice) {
                'length' => 130,
                'head' => 70,
                _ => 100,
              },
      CareLogKind.feeding =>
        choice == 'bottle' ? value == null || value! <= 2000 : value == null,
      _ => value == null,
    };
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'kind': kind.name,
        'time': time.toIso8601String(),
        'choice': choice,
        'note': note,
        'value': value,
      };
  static BabyCareLog? tryFromJson(dynamic raw) {
    if (raw is! Map) return null;
    try {
      final log = BabyCareLog(
        id: raw['id'] as String,
        kind: CareLogKind.values.byName(raw['kind'] as String),
        time: DateTime.parse(raw['time'] as String).toLocal(),
        choice: raw['choice'] as String,
        note: raw['note'] as String? ?? '',
        value: (raw['value'] as num?)?.toDouble(),
      );
      return log.valid ? log : null;
    } catch (_) {
      return null;
    }
  }
}

/// Optional build-time integration; never guess the sister application's ID.
class PeriodCompanion {
  static const package =
      String.fromEnvironment('PERIOD_TRACKER_ANDROID_PACKAGE');
  static bool validPackage(String value) =>
      RegExp(r'^[A-Za-z][A-Za-z0-9_]*(\.[A-Za-z][A-Za-z0-9_]*)+$')
          .hasMatch(value);
  static bool get configured => validPackage(package);
  static Uri? get storeUri => configured
      ? Uri.https('play.google.com', '/store/apps/details', {'id': package})
      : null;
}
