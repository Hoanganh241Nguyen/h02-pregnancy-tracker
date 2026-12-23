/// Local, user-controlled notification preferences.
/// Legacy users keep their appointment reminders. Daily and routine alerts
/// are opt-in: routines are enabled only after confirming this settings sheet.
class NotificationPrefs {
  final bool daily, reminders, configured;
  final int dailyMinute;

  /// Care routines can be muted apart from appointment reminders.
  final bool routines;

  /// A new pregnancy week (or baby's week birthday) begins.
  final bool weekly;
  final int weeklyMinute;

  /// Pregnancy only: a daily kick-count prompt from week 28.
  final bool kick;
  final int kickMinute;

  /// Water reminders every [waterEvery] hours from [waterStart] to [waterEnd].
  final bool water;
  final int waterStart, waterEnd, waterEvery;

  static const waterIntervals = [1, 2, 3, 4];

  const NotificationPrefs({
    this.daily = false,
    this.reminders = true,
    this.configured = false,
    this.dailyMinute = 20 * 60,
    this.routines = true,
    this.weekly = false,
    this.weeklyMinute = 9 * 60,
    this.kick = false,
    this.kickMinute = 19 * 60,
    this.water = false,
    this.waterStart = 9 * 60,
    this.waterEnd = 21 * 60,
    this.waterEvery = 2,
  });

  static int _minute(Object? v, int fallback) =>
      v is int ? v.clamp(0, 1439).toInt() : fallback;

  factory NotificationPrefs.fromJson(Object? raw) {
    if (raw is! Map) return const NotificationPrefs();
    final reminders = raw['reminders'] != false;
    final every = raw['waterEvery'];
    return NotificationPrefs(
      daily: raw['daily'] == true,
      reminders: reminders,
      configured: raw['configured'] == true,
      dailyMinute: _minute(
        raw['dailyMinute'],
        raw['configured'] == true ? 9 * 60 : 20 * 60,
      ),
      // Legacy prefs: routines followed the single reminders switch.
      routines: raw['routines'] is bool ? raw['routines'] as bool : reminders,
      weekly: raw['weekly'] == true,
      weeklyMinute: _minute(raw['weeklyMinute'], 9 * 60),
      kick: raw['kick'] == true,
      kickMinute: _minute(raw['kickMinute'], 19 * 60),
      water: raw['water'] == true,
      waterStart: _minute(raw['waterStart'], 9 * 60),
      waterEnd: _minute(raw['waterEnd'], 21 * 60),
      waterEvery: waterIntervals.contains(every) ? every as int : 2,
    );
  }

  bool get routineAlerts => configured && routines;

  /// Times of day for water reminders, at most 16, inside the window.
  List<int> get waterMinutes {
    if (waterEnd <= waterStart) return [waterStart];
    return [
      for (var m = waterStart; m <= waterEnd; m += waterEvery * 60) m,
    ].take(16).toList();
  }

  bool get anyOn => daily || reminders || routines || weekly || kick || water;

  NotificationPrefs copyWith({
    bool? daily,
    bool? reminders,
    bool? configured,
    int? dailyMinute,
    bool? routines,
    bool? weekly,
    int? weeklyMinute,
    bool? kick,
    int? kickMinute,
    bool? water,
    int? waterStart,
    int? waterEnd,
    int? waterEvery,
  }) => NotificationPrefs(
    daily: daily ?? this.daily,
    reminders: reminders ?? this.reminders,
    configured: configured ?? this.configured,
    dailyMinute: (dailyMinute ?? this.dailyMinute).clamp(0, 1439),
    routines: routines ?? this.routines,
    weekly: weekly ?? this.weekly,
    weeklyMinute: (weeklyMinute ?? this.weeklyMinute).clamp(0, 1439),
    kick: kick ?? this.kick,
    kickMinute: (kickMinute ?? this.kickMinute).clamp(0, 1439),
    water: water ?? this.water,
    waterStart: (waterStart ?? this.waterStart).clamp(0, 1439),
    waterEnd: (waterEnd ?? this.waterEnd).clamp(0, 1439),
    waterEvery: waterEvery ?? this.waterEvery,
  );
  Map<String, dynamic> toJson() => {
    'daily': daily,
    'reminders': reminders,
    'configured': configured,
    'dailyMinute': dailyMinute,
    'routines': routines,
    'weekly': weekly,
    'weeklyMinute': weeklyMinute,
    'kick': kick,
    'kickMinute': kickMinute,
    'water': water,
    'waterStart': waterStart,
    'waterEnd': waterEnd,
    'waterEvery': waterEvery,
  };
}

/// A privacy-preserving native recurring rule. No personal health data,
/// routine names, profile names, or medication details are transmitted.
class RecurringAlert {
  final String id, kind, startDay, message;
  final int minute;
  final List<int> weekdays;
  final List<String> skipDays;
  final List<String> messages, destinations;

  /// Screen to open for non-daily kinds (weekly, kick, water).
  final String? destination;
  const RecurringAlert({
    required this.id,
    required this.kind,
    required this.startDay,
    required this.message,
    required this.minute,
    required this.weekdays,
    this.skipDays = const [],
    this.messages = const [],
    this.destinations = const [],
    this.destination,
  });
  Map<String, dynamic> toJson() => {
    'id': id,
    'kind': kind,
    'startDay': startDay,
    'message': message,
    'minute': minute,
    'weekdays': weekdays,
    'skipDays': skipDays,
    if (messages.isNotEmpty) 'messages': messages,
    if (destinations.isNotEmpty) 'destinations': destinations,
    if (destination != null) 'destination': destination,
  };
}
