/// Store the user's dating method and original reference, separately from
/// the calculated estimated due date. All calculations are calendar-day
/// calculations (not elapsed 24-hour durations, which can cross DST).
enum PregnancyDatingMethod { lastPeriod, dueDate, conception, knownAge }

DateTime datingOffset(DateTime date, int days) =>
    DateTime(date.year, date.month, date.day + days);

class PregnancyDating {
  static const minCycleLength = 20;
  static const maxCycleLength = 44;
  static const maxWeeks = 42;

  final PregnancyDatingMethod method;
  final DateTime referenceDate;
  final int cycleLength, weeks, days;

  PregnancyDating({
    required this.method,
    required DateTime referenceDate,
    this.cycleLength = 28,
    this.weeks = 0,
    this.days = 0,
  }) : referenceDate = datingOffset(referenceDate, 0) {
    if (method == PregnancyDatingMethod.lastPeriod &&
        (cycleLength < minCycleLength || cycleLength > maxCycleLength)) {
      throw ArgumentError.value(cycleLength, 'cycleLength');
    }
    if (method == PregnancyDatingMethod.knownAge &&
        (weeks < 0 || weeks > maxWeeks || days < 0 || days > 6)) {
      throw ArgumentError('Gestational age must be 0–42 weeks and 0–6 days');
    }
  }

  // See MSD Manual: Gestational Age, and NHS Due date calculator.
  // For regular cycles: LMP + 280 + (cycle length − 28).
  // A known conception date is different from the date of intercourse.
  DateTime get dueDate => datingOffset(
        referenceDate,
        switch (method) {
          PregnancyDatingMethod.lastPeriod => 280 + cycleLength - 28,
          PregnancyDatingMethod.dueDate => 0,
          PregnancyDatingMethod.conception => 266,
          PregnancyDatingMethod.knownAge => 280 - (weeks * 7 + days),
        },
      );

  /// Used for new calculations. Existing saved records can still be edited
  /// after this window has passed, without silently changing their due date.
  bool plausibleOn(DateTime today) {
    final now = datingOffset(today, 0);
    if (method != PregnancyDatingMethod.dueDate && referenceDate.isAfter(now)) {
      return false;
    }
    return !dueDate.isAfter(datingOffset(now, 280)) &&
        !dueDate.isBefore(datingOffset(now, -42));
  }

  Map<String, dynamic> toJson() => {
        'method': method.name,
        'referenceDate': referenceDate.toIso8601String(),
        if (method == PregnancyDatingMethod.lastPeriod)
          'cycleLength': cycleLength,
        if (method == PregnancyDatingMethod.knownAge) ...{
          'weeks': weeks,
          'days': days,
        },
      };

  /// Be tolerant of older/partially restored data.
  static PregnancyDating? tryFromJson(Object? value) {
    if (value is! Map) return null;
    try {
      final method =
          PregnancyDatingMethod.values.byName(value['method'] as String);
      return PregnancyDating(
        method: method,
        referenceDate: DateTime.parse(value['referenceDate'] as String),
        cycleLength: method == PregnancyDatingMethod.lastPeriod
            ? value['cycleLength'] as int
            : 28,
        weeks: method == PregnancyDatingMethod.knownAge
            ? value['weeks'] as int
            : 0,
        days:
            method == PregnancyDatingMethod.knownAge ? value['days'] as int : 0,
      );
    } catch (_) {
      return null;
    }
  }
}
