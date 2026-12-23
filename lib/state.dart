import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show MethodChannel, MissingPluginException;
import 'package:shared_preferences/shared_preferences.dart';
import 'records.dart';
import 'weight_units.dart';
export 'weight_units.dart';
import 'extra_records.dart';
export 'extra_records.dart';
import 'reminders.dart';
import 'notification_prefs.dart';
import 'daily_engagement.dart';
import 'postpartum.dart';
export 'postpartum.dart';
export 'notification_prefs.dart';
import 'pregnancy_dating.dart';
import 'photo_store.dart';
import 'app_language.dart';
import 'app_palette.dart';
export 'app_language.dart';
export 'photo_store.dart';
export 'records.dart';
export 'pregnancy_dating.dart';

DateTime dayOnly(DateTime d) => DateTime(d.year, d.month, d.day);
String dayKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
int daysBetween(DateTime a, DateTime b) => DateTime.utc(
      b.year,
      b.month,
      b.day,
    ).difference(DateTime.utc(a.year, a.month, a.day)).inDays;
String fmtDate(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
String fmtClock(DateTime d) =>
    '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
String fmtDuration(Duration d) {
  final n = d.inSeconds.clamp(0, 999999999).toInt();
  final h = n ~/ 3600;
  final m = (n ~/ 60) % 60;
  final s = n % 60;
  return '${h > 0 ? '${h.toString().padLeft(2, '0')}:' : ''}${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
}

class PregnancyProgress {
  final DateTime dueDate;
  final DateTime today;
  PregnancyProgress(this.dueDate, this.today);
  int get remaining => daysBetween(today, dueDate);
  int get elapsed => (280 - remaining).clamp(0, 999).toInt();
  int get week => elapsed ~/ 7;
  int get day => elapsed % 7;
  double get fraction => (elapsed / 280).clamp(0, 1).toDouble();
  int get trimester => week < 14 ? 1 : (week < 28 ? 2 : 3);
}

class LogEntry {
  final String id, type, title, note;
  final DateTime date;
  final String location;
  final bool completed;
  final int reminderMinutes;
  // Numeric measurement is lossless across display unit changes. Older
  // serialized records may have only the title, which is parsed on demand.
  final double? measuredWeightKg;
  double? get weightKg {
    if (type != 'weight') return null;
    if (WeightUnit.validKilograms(measuredWeightKg)) return measuredWeightKg;
    return WeightUnit.legacyKilograms(title);
  }

  const LogEntry({
    required this.id,
    required this.type,
    required this.title,
    required this.note,
    required this.date,
    this.location = '',
    this.completed = false,
    this.reminderMinutes = -1,
    this.measuredWeightKg,
  });
  factory LogEntry.fromJson(Map<String, dynamic> j) => LogEntry(
        id: j['id'] as String,
        type: j['type'] as String,
        title: j['title'] as String,
        note: j['note'] as String? ?? '',
        date: DateTime.parse(j['date'] as String),
        location: j['location'] as String? ?? '',
        completed: j['completed'] as bool? ?? false,
        reminderMinutes: j['reminderMinutes'] as int? ?? -1,
        measuredWeightKg:
            j['weightKg'] is num ? (j['weightKg'] as num).toDouble() : null,
      );
  LogEntry copyWith({bool? completed, int? reminderMinutes}) => LogEntry(
        id: id,
        type: type,
        title: title,
        note: note,
        date: date,
        location: location,
        completed: completed ?? this.completed,
        reminderMinutes: reminderMinutes ?? this.reminderMinutes,
        measuredWeightKg: measuredWeightKg,
      );
  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'title': title,
        'note': note,
        'date': date.toIso8601String(),
        'location': location,
        'completed': completed,
        'reminderMinutes': reminderMinutes,
        if (weightKg != null) 'weightKg': weightKg,
      };
}

class BagItem {
  final String id, vi, en, group;
  final bool done;
  const BagItem(this.id, this.vi, this.en, this.group, [this.done = false]);
  BagItem toggle() => BagItem(id, vi, en, group, !done);
  factory BagItem.fromJson(Map<String, dynamic> j) => BagItem(
        j['id'] as String,
        j['vi'] as String,
        j['en'] as String,
        j['group'] as String,
        j['done'] as bool? ?? false,
      );
  Map<String, dynamic> toJson() => {
        'id': id,
        'vi': vi,
        'en': en,
        'group': group,
        'done': done,
      };
}

class KickSession {
  final DateTime start, end;
  final List<DateTime> kicks;
  const KickSession(this.start, this.end, this.kicks);
  factory KickSession.fromJson(Map<String, dynamic> j) => KickSession(
        DateTime.parse(j['start'] as String),
        DateTime.parse(j['end'] as String),
        (j['kicks'] as List).map((e) => DateTime.parse(e as String)).toList(),
      );
  Map<String, dynamic> toJson() => {
        'start': start.toIso8601String(),
        'end': end.toIso8601String(),
        'kicks': kicks.map((e) => e.toIso8601String()).toList(),
      };
}

class Contraction {
  final DateTime start, end;
  const Contraction(this.start, this.end);
  Duration get duration => end.difference(start);
  factory Contraction.fromJson(Map<String, dynamic> j) => Contraction(
        DateTime.parse(j['start'] as String),
        DateTime.parse(j['end'] as String),
      );
  Map<String, dynamic> toJson() => {
        'start': start.toIso8601String(),
        'end': end.toIso8601String(),
      };
}

const starterBag = [
  BagItem('b1', 'Giấy tờ cá nhân', 'Personal documents', 'mom'),
  BagItem('b2', 'Quần áo thoải mái', 'Comfortable clothing', 'mom'),
  BagItem('b3', 'Đồ vệ sinh cá nhân', 'Personal toiletries', 'mom'),
  BagItem('b4', 'Dép đi trong nhà', 'Slippers', 'mom'),
  BagItem('b5', 'Quần áo sơ sinh', 'Newborn clothes', 'baby'),
  BagItem('b6', 'Tã sơ sinh', 'Newborn diapers', 'baby'),
  BagItem('b7', 'Khăn mềm', 'Soft towels', 'baby'),
  BagItem('b8', 'Sạc điện thoại', 'Phone charger', 'other'),
  BagItem('b9', 'Túi đựng đồ bẩn', 'Laundry bag', 'other'),
];

class MamaState extends ChangeNotifier {
  static const storageKey = 'mama_journey.v1';
  final SharedPreferences prefs;
  final PhotoStore photoStore;
  MamaState(this.prefs, {this.photoStore = const PhotoStore()}) {
    _restore();
  }

  AppLanguage language = AppLanguage.vi;
  // Existing bilingual health content remains in the original Vietnamese or
  // English. New languages use the English original when not yet localized.
  bool get english => language != AppLanguage.vi;
  set english(bool value) => language = value ? AppLanguage.en : AppLanguage.vi;
  bool languageConfirmed = false;
  bool welcomeSeen = false;
  bool onboardingIntroSeen = false;
  String name = '';
  DateTime? dueDate, kickStart, contractionStart;
  PregnancyDating? pregnancyDating;
  BabyProfile? babyProfile;
  String? dueMilestoneSeen;
  bool dueMilestoneMuted = false;
  List<BabyCareLog> babyCareLogs = [];
  bool get isPostpartum => babyProfile != null;
  int babyAgeAt(DateTime date) => babyProfile == null
      ? 0
      : daysBetween(babyProfile!.birthday, date).clamp(0, 99999).toInt();
  bool shouldCelebrateDueDate(DateTime now) =>
      ready &&
      !isPostpartum &&
      !dueMilestoneMuted &&
      dayKey(now) == dayKey(dueDate!) &&
      dueMilestoneSeen != dayKey(dueDate!);
  DateTime get earliestBirthDate {
    final start = dueDate == null
        ? DateTime.now()
        : DateTime(dueDate!.year, dueDate!.month, dueDate!.day - 280);
    return start.isAfter(DateTime.now())
        ? dayOnly(DateTime.now())
        : dayOnly(start);
  }

  Future<bool> markDueMilestone() async {
    if (dueDate == null) return false;
    final old = dueMilestoneSeen;
    dueMilestoneSeen = dayKey(dueDate!);
    if (await save()) return true;
    dueMilestoneSeen = old;
    return false;
  }

  Future<bool> muteDueMilestone() async {
    final old = dueMilestoneMuted;
    dueMilestoneMuted = true;
    if (await save()) return true;
    dueMilestoneMuted = old;
    return false;
  }

  Future<bool> confirmBirth(BabyProfile value) async {
    final day = dayOnly(value.birthday);
    if (!ready ||
        day.isBefore(earliestBirthDate) ||
        day.isAfter(dayOnly(DateTime.now())) ||
        value.name.trim().length > 40 ||
        babyCareLogs.any((e) => dayOnly(e.time).isBefore(day))) return false;
    final old = babyProfile;
    final oldKick = kickStart, oldContraction = contractionStart;
    final oldKicks = List<DateTime>.of(currentKicks);
    final oldHistory = List<KickSession>.of(kickHistory);
    // Preserve recorded kicks; do not fabricate an end time for an unfinished contraction.
    if (kickStart != null && currentKicks.isNotEmpty) {
      kickHistory.add(
        KickSession(kickStart!, currentKicks.last, List.of(currentKicks)),
      );
    }
    kickStart = null;
    currentKicks = [];
    contractionStart = null;
    babyProfile = BabyProfile(birthday: day, name: value.name.trim());
    if (!await save()) {
      babyProfile = old;
      kickStart = oldKick;
      contractionStart = oldContraction;
      currentKicks = oldKicks;
      kickHistory = oldHistory;
      notifyListeners();
      return false;
    }
    await syncNotifications();
    return true;
  }

  Future<bool> returnToPregnancy() async {
    final old = babyProfile;
    final oldMuted = dueMilestoneMuted;
    babyProfile = null;
    dueMilestoneMuted = true;
    if (!await save()) {
      babyProfile = old;
      dueMilestoneMuted = oldMuted;
      notifyListeners();
      return false;
    }
    await syncNotifications();
    return true;
  }

  List<BabyCareLog> babyLogsOn(DateTime date) =>
      babyCareLogs.where((e) => dayKey(e.time) == dayKey(date)).toList()
        ..sort((a, b) => b.time.compareTo(a.time));
  Future<bool> putBabyLog(BabyCareLog log, {WeightUnit? unit}) async {
    if (!isPostpartum ||
        !log.valid ||
        dayOnly(log.time).isBefore(babyProfile!.birthday) ||
        log.time.isAfter(DateTime.now())) return false;
    final previous = List<BabyCareLog>.of(babyCareLogs);
    final previousUnit = weightUnit;
    if (log.kind == CareLogKind.growth && unit != null) weightUnit = unit;
    babyCareLogs.removeWhere((e) => e.id == log.id);
    babyCareLogs.add(log);
    if (await save()) return true;
    babyCareLogs = previous;
    weightUnit = previousUnit;
    notifyListeners();
    return false;
  }

  Future<bool> removeBabyLog(String id) async {
    final previous = List<BabyCareLog>.of(babyCareLogs);
    babyCareLogs.removeWhere((e) => e.id == id);
    if (await save()) return true;
    babyCareLogs = previous;
    notifyListeners();
    return false;
  }

  int kickGoal = 10;

  /// Optional, for the IOM 2009 weight-gain reference (pregnancy_calcs.dart).
  double? heightCm, prePregnancyWeightKg;
  WeightUnit weightUnit = WeightUnit.kg;
  NotificationPrefs notificationPrefs = const NotificationPrefs();
  bool dailyInviteDismissed = false;

  /// The notification sheet has been opened once (hides the "new" dot).
  bool notificationsSeen = false;

  /// One-time reminder suggestions already shown ('kick', 'water').
  Set<String> reminderTips = {};

  Future<void> markNotificationsSeen() async {
    if (notificationsSeen) return;
    notificationsSeen = true;
    await save();
  }

  /// True the first time only; records the tip so it never repeats.
  Future<bool> takeReminderTip(String id) async {
    if (!reminderTips.add(id)) return false;
    await save();
    return true;
  }

  /// Reminder types the user has switched on (shown in Profile).
  int get activeReminderCount {
    final p = notificationPrefs;
    if (!p.configured) return 0;
    return [
      p.daily,
      p.water,
      p.weekly,
      p.kick && !isPostpartum,
      p.reminders,
      p.routines,
    ].where((on) => on).length;
  }

  Future<void> dismissDailyInvite() async {
    dailyInviteDismissed = true;
    await save();
  }

  Future<void> _notificationQueue = Future.value();
  List<LogEntry> logs = [];
  List<MemoryPhoto> photos = [];
  List<BagItem> bag = List.of(starterBag);
  List<DateTime> currentKicks = [];
  List<KickSession> kickHistory = [];
  List<Contraction> contractions = [];
  bool storageError = false;
  Map<String, DailyRecord> daily = {};
  List<VitalRecord> vitals = [];
  List<ExpenseRecord> expenses = [];
  List<RoutineRecord> routines = [];
  List<PlanTask> tasks = List.of(starterTasks);
  List<PlanTask> shopping = List.of(starterShopping);
  Set<String> savedArticles = {}, readArticles = {};
  BirthPlan birthPlan = const BirthPlan();
  List<BabyNameIdea> customBabyNames = [];
  Set<String> favoriteBabyNames = {};
  List<VisitQuestion> visitQuestions = [];
  List<GlucoseReading> glucoseReadings = [];
  List<CareContact> careContacts = [];

  Future<bool> upsertExtra<T extends ExtraRecord>(List<T> list, T record) {
    final index = list.indexWhere((e) => e.id == record.id);
    if (index < 0) {
      list.insert(0, record);
    } else {
      list[index] = record;
    }
    return save();
  }

  Future<bool> deleteExtra<T extends ExtraRecord>(List<T> list, String id) {
    list.removeWhere((e) => e.id == id);
    if (identical(list, customBabyNames)) favoriteBabyNames.remove(id);
    return save();
  }

  Future<bool> toggleBabyName(String id) {
    if (!favoriteBabyNames.remove(id)) favoriteBabyNames.add(id);
    return save();
  }

  DailyRecord dailyOn(DateTime date) =>
      daily[dayKey(date)] ?? DailyRecord(day: dayKey(date));
  List<LogEntry> get appointments =>
      logs.where((e) => e.type == 'appointment').toList()
        ..sort((a, b) => a.date.compareTo(b.date));
  List<LogEntry> get upcomingAppointments => appointments
      .where((e) => !e.completed && !e.date.isBefore(DateTime.now()))
      .toList();
  int get currentWeek => progress.week.clamp(0, 42).toInt();

  String t(String vi, String en) => language.translate(vi, en);
  String logTitle(LogEntry entry) {
    final kg = entry.weightKg;
    return kg == null ? entry.title : weightUnit.reading(kg);
  }

  Future<bool> setWeightUnit(WeightUnit unit) async {
    if (weightUnit == unit) return true;
    weightUnit = unit;
    return save();
  }

  Future<bool> putWeight({
    required String id,
    required double kilograms,
    required WeightUnit unit,
    required DateTime date,
    required String note,
  }) {
    if (!WeightUnit.validKilograms(kilograms)) return Future.value(false);
    final record = LogEntry(
      id: id,
      type: 'weight',
      title: WeightUnit.kg.reading(kilograms),
      measuredWeightKg: kilograms,
      date: date,
      note: note,
    );
    weightUnit = unit;
    final index = logs.indexWhere((e) => e.id == id);
    if (index < 0) {
      logs.add(record);
    } else {
      logs[index] = record;
    }
    return save();
  }

  String newId() => DateTime.now().microsecondsSinceEpoch.toString();
  bool get ready => dueDate != null;
  PregnancyProgress get progress => PregnancyProgress(dueDate!, DateTime.now());
  List<LogEntry> logsOn(DateTime date) =>
      logs.where((e) => dayKey(e.date) == dayKey(date)).toList()
        ..sort((a, b) => a.title.compareTo(b.title));

  void _restore() {
    final raw = prefs.getString(storageKey);
    if (raw == null) return;
    try {
      _applyJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      storageError = true;
    }
  }

  /// Loads every persisted field from [j]. Throws when the data is malformed;
  /// callers decide whether that is a storage error or a rejected backup.
  void _applyJson(Map<String, dynamic> j) {
    {
      DateTime? date(String k) => DateTime.tryParse(j[k] as String? ?? '');
      language = AppLanguage.fromCode(j['language'] as String?) ??
          (j['english'] == true ? AppLanguage.en : AppLanguage.vi);
      // Existing profiles and users who already advanced to the form should
      // not be forced through the newly introduced launch screens.
      final legacyStarted =
          j['dueDate'] != null || j['onboardingIntroSeen'] == true;
      weightUnit = WeightUnit.fromStorage(j['weightUnit']);
      MamaPalette.current = MamaPalette.byId(j['palette']);
      notificationPrefs = NotificationPrefs.fromJson(j['notifications']);
      dailyInviteDismissed = j['dailyInviteDismissed'] == true;
      notificationsSeen = j['notificationsSeen'] == true;
      reminderTips = {
        for (final v in (j['reminderTips'] as List? ?? const []))
          if (v is String) v,
      };
      languageConfirmed = j['languageConfirmed'] as bool? ?? legacyStarted;
      welcomeSeen = j['welcomeSeen'] as bool? ?? legacyStarted;
      onboardingIntroSeen = j['onboardingIntroSeen'] == true;
      name = j['name'] as String? ?? '';
      dueDate = date('dueDate');
      babyProfile =
          dueDate == null ? null : BabyProfile.tryFromJson(j['babyProfile']);
      dueMilestoneSeen = j['dueMilestoneSeen'] as String?;
      dueMilestoneMuted = j['dueMilestoneMuted'] == true;
      babyCareLogs = (j['babyCareLogs'] as List? ?? [])
          .map(BabyCareLog.tryFromJson)
          .whereType<BabyCareLog>()
          .toList();
      final restoredDating = PregnancyDating.tryFromJson(j['pregnancyDating']);
      if (dueDate != null) {
        // Legacy profiles keep their original estimated due date.
        pregnancyDating = restoredDating != null &&
                dayKey(restoredDating.dueDate) == dayKey(dueDate!)
            ? restoredDating
            : PregnancyDating(
                method: PregnancyDatingMethod.dueDate,
                referenceDate: dueDate!,
              );
      }
      kickStart = date('kickStart');
      contractionStart = date('contractionStart');
      kickGoal = (j['kickGoal'] as int? ?? 10).clamp(1, 30).toInt();
      heightCm = (j['heightCm'] as num?)?.toDouble();
      prePregnancyWeightKg = (j['prePregnancyWeightKg'] as num?)?.toDouble();
      logs = (j['logs'] as List? ?? [])
          .map(
            (e) => LogEntry.fromJson(Map<String, dynamic>.from(e as Map)),
          )
          .toList();
      if (j['bag'] != null) {
        bag = (j['bag'] as List)
            .map(
              (e) => BagItem.fromJson(Map<String, dynamic>.from(e as Map)),
            )
            .toList();
      }
      currentKicks = (j['currentKicks'] as List? ?? [])
          .map((e) => DateTime.parse(e as String))
          .toList();
      kickHistory = (j['kickHistory'] as List? ?? [])
          .map(
            (e) => KickSession.fromJson(Map<String, dynamic>.from(e as Map)),
          )
          .toList();
      daily = {
        for (final v in (j['daily'] as List? ?? []))
          (v as Map)['day'] as String: DailyRecord.fromJson(
            Map<String, dynamic>.from(v),
          ),
      };
      routines = (j['routines'] as List? ?? [])
          .map(
            (e) => RoutineRecord.fromJson(Map<String, dynamic>.from(e as Map)),
          )
          .toList();
      expenses = (j['expenses'] as List? ?? [])
          .map(
            (e) => ExpenseRecord.fromJson(Map<String, dynamic>.from(e as Map)),
          )
          .toList();
      vitals = (j['vitals'] as List? ?? [])
          .map(
            (e) => VitalRecord.fromJson(Map<String, dynamic>.from(e as Map)),
          )
          .toList();
      if (j['tasks'] != null)
        tasks = (j['tasks'] as List)
            .map(
              (e) => PlanTask.fromJson(Map<String, dynamic>.from(e as Map)),
            )
            .toList();
      if (j['shopping'] != null)
        shopping = (j['shopping'] as List)
            .map(
              (e) => PlanTask.fromJson(Map<String, dynamic>.from(e as Map)),
            )
            .toList();
      savedArticles = Set<String>.from(j['savedArticles'] as List? ?? []);
      readArticles = Set<String>.from(j['readArticles'] as List? ?? []);
      photos = (j['photos'] as List? ?? [])
          .map(MemoryPhoto.tryFromJson)
          .whereType<MemoryPhoto>()
          .toList();
      if (j['birthPlan'] != null)
        birthPlan = BirthPlan.fromJson(
          Map<String, dynamic>.from(j['birthPlan'] as Map),
        );
      customBabyNames = decodeExtras(
        j['customBabyNames'],
        BabyNameIdea.fromJson,
      );
      favoriteBabyNames = (j['favoriteBabyNames'] is List
          ? (j['favoriteBabyNames'] as List).whereType<String>().toSet()
          : <String>{});
      visitQuestions = decodeExtras(
        j['visitQuestions'],
        VisitQuestion.fromJson,
      );
      glucoseReadings = decodeExtras(
        j['glucoseReadings'],
        GlucoseReading.fromJson,
      );
      careContacts = decodeExtras(j['careContacts'], CareContact.fromJson);
      contractions = (j['contractions'] as List? ?? [])
          .map(
            (e) => Contraction.fromJson(Map<String, dynamic>.from(e as Map)),
          )
          .toList();
    }
  }

  Future<bool> save() async {
    notifyListeners();
    final data = {
      'english': english,
      'language': language.code,
      'palette': MamaPalette.current.id,
      'languageConfirmed': languageConfirmed,
      'welcomeSeen': welcomeSeen,
      'onboardingIntroSeen': onboardingIntroSeen,
      'name': name,
      'dueDate': dueDate?.toIso8601String(),
      'pregnancyDating': pregnancyDating?.toJson(),
      'babyProfile': babyProfile?.toJson(),
      'dueMilestoneSeen': dueMilestoneSeen,
      'dueMilestoneMuted': dueMilestoneMuted,
      'babyCareLogs': babyCareLogs.map((e) => e.toJson()).toList(),
      'kickStart': kickStart?.toIso8601String(),
      'contractionStart': contractionStart?.toIso8601String(),
      'kickGoal': kickGoal,
      if (heightCm != null) 'heightCm': heightCm,
      if (prePregnancyWeightKg != null)
        'prePregnancyWeightKg': prePregnancyWeightKg,
      'weightUnit': weightUnit.name,
      'notifications': notificationPrefs.toJson(),
      'dailyInviteDismissed': dailyInviteDismissed,
      'notificationsSeen': notificationsSeen,
      'reminderTips': reminderTips.toList(),
      'logs': logs.map((e) => e.toJson()).toList(),
      'photos': photos.map((e) => e.toJson()).toList(),
      'bag': bag.map((e) => e.toJson()).toList(),
      'currentKicks': currentKicks.map((e) => e.toIso8601String()).toList(),
      'kickHistory': kickHistory.map((e) => e.toJson()).toList(),
      'contractions': contractions.map((e) => e.toJson()).toList(),
      'daily': daily.values.map((v) => v.toJson()).toList(),
      'vitals': vitals.map((v) => v.toJson()).toList(),
      'expenses': expenses.map((v) => v.toJson()).toList(),
      'routines': routines.map((v) => v.toJson()).toList(),
      'tasks': tasks.map((v) => v.toJson()).toList(),
      'shopping': shopping.map((v) => v.toJson()).toList(),
      'savedArticles': savedArticles.toList(),
      'readArticles': readArticles.toList(),
      'birthPlan': birthPlan.toJson(),
      'customBabyNames': customBabyNames.map((e) => e.toJson()).toList(),
      'favoriteBabyNames': favoriteBabyNames.toList(),
      'visitQuestions': visitQuestions.map((e) => e.toJson()).toList(),
      'glucoseReadings': glucoseReadings.map((e) => e.toJson()).toList(),
      'careContacts': careContacts.map((e) => e.toJson()).toList(),
    };
    try {
      final ok = await prefs.setString(storageKey, jsonEncode(data));
      if (!ok) {
        storageError = true;
        notifyListeners();
      }
      return ok;
    } catch (_) {
      storageError = true;
      notifyListeners();
      return false;
    }
  }

  int? photoWeek(DateTime date) {
    if (dueDate == null ||
        (isPostpartum && !dayOnly(date).isBefore(babyProfile!.birthday)))
      return null;
    final age = 280 - daysBetween(date, dueDate!);
    return age < 0 || age >= 301 ? null : age ~/ 7;
  }

  Future<bool> putPhoto(MemoryPhoto photo) async {
    if (MemoryPhoto.tryFromJson(photo.toJson()) == null) return false;
    final old = List<MemoryPhoto>.of(photos);
    final index = photos.indexWhere((p) => p.id == photo.id);
    if (index < 0 && photos.length >= PhotoStore.maxPhotoCount) return false;
    if (photos.any((p) => p.fileName == photo.fileName && p.id != photo.id))
      return false;
    try {
      final f = await photoStore.file(photo.fileName);
      if (!await f.exists()) return false;
    } catch (_) {
      return false;
    }
    if (index < 0)
      photos.add(photo);
    else
      photos[index] = photo;
    if (!await save()) {
      photos = old;
      notifyListeners();
      return false;
    }
    if (index >= 0 && old[index].fileName != photo.fileName) {
      try {
        await photoStore.remove(old[index].fileName);
      } catch (_) {
        storageError = true;
        notifyListeners();
      }
    }
    return true;
  }

  Future<bool> removePhoto(String id) async {
    final index = photos.indexWhere((p) => p.id == id);
    if (index < 0) return false;
    final old = List<MemoryPhoto>.of(photos);
    final p = photos.removeAt(index);
    if (!await save()) {
      photos = old;
      notifyListeners();
      return false;
    }
    try {
      await photoStore.remove(p.fileName);
    } catch (_) {
      storageError = true;
      notifyListeners();
      return false;
    }
    return true;
  }

  Future<void> setProfile(String value, DateTime date) => setDatingProfile(
        value,
        PregnancyDating(
            method: PregnancyDatingMethod.dueDate, referenceDate: date),
      );

  Future<void> setDatingProfile(String value, PregnancyDating dating) async {
    name = value.trim();
    pregnancyDating = dating;
    dueDate = dating.dueDate;
    await save();
  }

  Future<void> markOnboardingIntroSeen() async {
    if (onboardingIntroSeen) return;
    onboardingIntroSeen = true;
    await save();
  }

  Future<void> setLanguage(AppLanguage value) async {
    language = value;
    languageConfirmed = true;
    await save();
    await syncNotifications(appointmentsToo: true);
  }

  MamaPalette get palette => MamaPalette.current;
  Future<bool> setPalette(MamaPalette value) async {
    if (value.id == MamaPalette.current.id) return true;
    MamaPalette.current = value;
    syncSplashTheme();
    return save();
  }

  /// Tells Android 13+ which system splash to show on the next cold start.
  static void syncSplashTheme() {
    if (kIsWeb || !Platform.isAndroid) return;
    const MethodChannel('com.mitora.mama_journey/appearance')
        .invokeMethod('setSplash', {'palette': MamaPalette.current.id})
        .catchError((_) => null);
  }

  Future<void> setEnglish(bool value) =>
      setLanguage(value ? AppLanguage.en : AppLanguage.vi);

  Future<void> markWelcomeSeen() async {
    if (welcomeSeen) return;
    welcomeSeen = true;
    await save();
  }

  Future<void> upsertLog(LogEntry value) async {
    final i = logs.indexWhere((e) => e.id == value.id);
    if (i < 0) {
      logs.add(value);
    } else {
      logs[i] = value;
    }
    await save();
  }

  Future<void> removeLog(String id) async {
    await ReminderBridge.cancel(id);
    logs.removeWhere((e) => e.id == id);
    await save();
  }

  Future<void> toggleBag(String id) async {
    final i = bag.indexWhere((e) => e.id == id);
    if (i >= 0) {
      bag[i] = bag[i].toggle();
      await save();
    }
  }

  Future<void> addBag(String value, String group) async {
    bag.add(BagItem(newId(), value.trim(), value.trim(), group));
    await save();
  }

  Future<void> removeBag(String id) async {
    bag.removeWhere((e) => e.id == id);
    await save();
  }

  Future<void> setWeightGainBaseline(
      {double? heightCm, double? prePregnancyWeightKg}) async {
    this.heightCm = heightCm;
    this.prePregnancyWeightKg = prePregnancyWeightKg;
    await save();
  }

  Future<void> setKickGoal(int value) async {
    kickGoal = value.clamp(1, 30).toInt();
    await save();
  }

  Future<void> addKick() async {
    final now = DateTime.now();
    kickStart ??= now;
    currentKicks.add(now);
    await save();
  }

  Future<void> undoKick() async {
    if (currentKicks.isEmpty) return;
    currentKicks.removeLast();
    if (currentKicks.isEmpty) kickStart = null;
    await save();
  }

  Future<void> finishKicks() async {
    if (kickStart != null && currentKicks.isNotEmpty) {
      kickHistory.insert(
        0,
        KickSession(kickStart!, DateTime.now(), List.of(currentKicks)),
      );
    }
    kickStart = null;
    currentKicks = [];
    await save();
  }

  Future<void> removeKicks(int index) async {
    kickHistory.removeAt(index);
    await save();
  }

  Future<void> toggleContraction() async {
    final now = DateTime.now();
    if (contractionStart == null) {
      contractionStart = now;
    } else {
      contractions.insert(0, Contraction(contractionStart!, now));
      contractionStart = null;
    }
    await save();
  }

  Future<void> removeContraction(int index) async {
    contractions.removeAt(index);
    await save();
  }

  /// Quick check-in changes only the mood field and preserves all existing
  /// journal details. Restore the previous record if persistence fails.
  Future<bool> putQuickMood(DateTime date, int mood) async {
    if (!ready ||
        isPostpartum ||
        mood < 0 ||
        mood > 4 ||
        dayKey(date) != dayKey(DateTime.now())) return false;
    final key = dayKey(date);
    final previous = daily[key];
    daily[key] = dailyOn(date).copyWith(mood: mood);
    if (await save()) return true;
    if (previous == null) {
      daily.remove(key);
    } else {
      daily[key] = previous;
    }
    notifyListeners();
    return false;
  }

  Future<void> putDaily(DailyRecord value) async {
    if (value.hasData) {
      daily[value.day] = value;
    } else {
      daily.remove(value.day);
    }
    await save();
  }

  Future<void> removeDaily(String day) async {
    daily.remove(day);
    await save();
  }

  Future<void> addWater(DateTime date, int delta) async {
    final r = dailyOn(date);
    await putDaily(
      r.copyWith(waterMl: ((r.waterMl ?? 0) + delta).clamp(0, 20000).toInt()),
    );
  }

  Future<void> putVital(VitalRecord value) async {
    vitals.removeWhere((v) => v.id == value.id);
    vitals.add(value);
    await save();
  }

  Future<void> removeVital(String id) async {
    vitals.removeWhere((p) => p.id == id);
    await save();
  }

  Future<void> toggleTask(String id, {bool isShopping = false}) async {
    final items = isShopping ? shopping : tasks;
    final index = items.indexWhere((e) => e.id == id);
    if (index >= 0) {
      items[index] = items[index].toggle();
      await save();
    }
  }

  Future<void> addTask(
    String text,
    String group, {
    bool isShopping = false,
    int? week,
  }) async {
    if (text.trim().isEmpty) return;
    (isShopping ? shopping : tasks).add(
      PlanTask(newId(), text.trim(), text.trim(), group, week: week),
    );
    await save();
  }

  Future<void> removeTask(String id, {bool isShopping = false}) async {
    (isShopping ? shopping : tasks).removeWhere((e) => e.id == id);
    await save();
  }

  Future<void> putBirthPlan(BirthPlan value) async {
    birthPlan = value;
    await save();
  }

  Future<void> toggleArticle(String id) async {
    if (!savedArticles.remove(id)) savedArticles.add(id);
    await save();
  }

  Future<void> markArticleRead(String id) async {
    if (readArticles.add(id)) await save();
  }

  List<RecurringAlert> recurringAlerts({DateTime? now}) {
    final p = notificationPrefs;
    final today = dayKey(now ?? DateTime.now());
    if (!ready || !p.configured) return [];
    final messages = dailyJourneyMessages(language, postpartum: isPostpartum);
    return [
      if (p.daily)
        RecurringAlert(
          id: 'daily-journey',
          kind: 'daily',
          startDay: today,
          minute: p.dailyMinute,
          weekdays: const [1, 2, 3, 4, 5, 6, 7],
          message: messages.first,
          messages: messages,
          destinations: dailyJourneyDestinations(
            postpartum: isPostpartum,
          ).map((v) => v.name).toList(),
        ),
      ..._journeyAlerts(p, today, now ?? DateTime.now()),
      if (p.routineAlerts)
        for (final routine in routines)
          if (routine.weekdays.isNotEmpty)
            RecurringAlert(
              id: 'routine-${routine.id}',
              kind: 'routine',
              startDay: routine.startDay,
              minute: routine.minuteOfDay,
              weekdays: routine.weekdays,
              skipDays: routine.completedDays
                  .where((day) => day.compareTo(today) >= 0)
                  .toList(),
              message: t(
                'Đến giờ cho một lịch chăm sóc mẹ đã đặt.',
                'A care routine you planned is due.',
              ),
            ),
    ];
  }

  /// Week, kick and water rules. Generic texts only: no names or health data.
  List<RecurringAlert> _journeyAlerts(
    NotificationPrefs p,
    String today,
    DateTime now,
  ) {
    const everyDay = [1, 2, 3, 4, 5, 6, 7];
    final out = <RecurringAlert>[];
    final todayDate = dayOnly(now);
    if (p.weekly) {
      // Pregnancy weeks start every 7 days from the LMP; baby weeks from birth.
      final anchor = isPostpartum
          ? babyProfile!.birthday
          : dayOnly(dueDate!).subtract(const Duration(days: 280));
      out.add(
        RecurringAlert(
          id: 'journey-weekly',
          kind: 'weekly',
          startDay: today,
          minute: p.weeklyMinute,
          weekdays: [anchor.weekday],
          message: isPostpartum
              ? t(
                'Bé vừa tròn thêm một tuần. Ghi lại khoảnh khắc tuần này nhé!',
                'Your baby is one week older. Capture this week\'s moments!',
              )
              : t(
                'Tuần thai mới đã bắt đầu. Xem bé thay đổi thế nào nhé!',
                'A new pregnancy week has begun. See how your baby is growing!',
              ),
          destination: JourneyDestination.week.name,
        ),
      );
    }
    if (p.kick && !isPostpartum) {
      final week28 = dayOnly(
        dueDate!,
      ).subtract(const Duration(days: 280 - 28 * 7));
      out.add(
        RecurringAlert(
          id: 'journey-kick',
          kind: 'kick',
          startDay: dayKey(week28.isAfter(todayDate) ? week28 : todayDate),
          minute: p.kickMinute,
          weekdays: everyDay,
          message: t(
            'Đến giờ đếm cử động thai. Nằm nghiêng và cảm nhận bé nhé.',
            'Time for a kick count. Lie on your side and notice your baby\'s movements.',
          ),
          destination: JourneyDestination.kicks.name,
        ),
      );
    }
    if (p.water) {
      final times = p.waterMinutes;
      for (var i = 0; i < times.length; i++) {
        out.add(
          RecurringAlert(
            id: 'journey-water-$i',
            kind: 'water',
            startDay: today,
            minute: times[i],
            weekdays: everyDay,
            message: t(
              'Uống một cốc nước nhé mẹ.',
              'Time for a glass of water.',
            ),
            destination: JourneyDestination.checkIn.name,
          ),
        );
      }
    }
    return out;
  }

  /// Serialize native replacements so successive edits cannot leave stale rules.
  Future<bool> syncNotifications({
    bool appointmentsToo = false,
    bool force = false,
  }) {
    if (!force && !notificationPrefs.configured) return Future.value(true);
    final result = _notificationQueue.then((_) async {
      final p = notificationPrefs;
      final gateOk = appointmentsToo
          ? await ReminderBridge.setAppointmentGate(p.reminders)
          : true;
      if (appointmentsToo && p.reminders && ready) {
        for (final entry in appointments) {
          final when = entry.date.subtract(
            Duration(minutes: entry.reminderMinutes),
          );
          if (!entry.completed &&
              entry.reminderMinutes >= 0 &&
              when.isAfter(DateTime.now())) {
            await ReminderBridge.schedule(entry.id, when, english);
          }
        }
      }
      final recurringOk = await ReminderBridge.replaceRecurring(
        recurringAlerts(),
      );
      return gateOk && recurringOk;
    });
    _notificationQueue = result.then<void>(
      (_) {},
      onError: (Object _, StackTrace __) {},
    );
    return result;
  }

  Future<bool> setNotificationPrefs(NotificationPrefs value) async {
    final previous = notificationPrefs;
    notificationPrefs = value.copyWith(configured: true);
    final saved = await save();
    if (!saved) {
      notificationPrefs = previous;
      notifyListeners();
      return false;
    }
    return syncNotifications(appointmentsToo: true, force: true);
  }

  Future<bool> putAppointment(LogEntry value) async {
    await ReminderBridge.cancel(value.id);
    bool scheduled = false;
    if (notificationPrefs.reminders &&
        value.reminderMinutes >= 0 &&
        !value.completed) {
      scheduled = await ReminderBridge.schedule(
        value.id,
        value.date.subtract(Duration(minutes: value.reminderMinutes)),
        english,
      );
    }
    // Preserve the user's selected offset while globally disabled or denied.
    // This is a planned reminder, not a guarantee of delivery.
    await upsertLog(value);
    return scheduled;
  }

  Future<void> toggleAppointment(LogEntry value) async {
    await putAppointment(value.copyWith(completed: !value.completed));
  }

  String exportData() => prefs.getString(storageKey) ?? '{}';
  Future<void> putExpense(ExpenseRecord record) async {
    final i = expenses.indexWhere((e) => e.id == record.id);
    if (i < 0) {
      expenses.add(record);
    } else {
      expenses[i] = record;
    }
    await save();
  }

  Future<void> removeExpense(String id) async {
    expenses.removeWhere((e) => e.id == id);
    await save();
  }

  List<RoutineRecord> routinesOn(DateTime date) {
    final key = dayKey(date);
    return routines
        .where(
          (r) =>
              r.plannedOn(key, date.weekday) || r.completedDays.contains(key),
        )
        .toList()
      ..sort((a, b) => a.minuteOfDay.compareTo(b.minuteOfDay));
  }

  int completedRoutinesOn(DateTime date) => routinesOn(
        date,
      ).where((r) => r.completedDays.contains(dayKey(date))).length;

  Future<void> putRoutine(RoutineRecord record) async {
    if (record.title.trim().isEmpty ||
        record.weekdays.isEmpty ||
        record.minuteOfDay < 0 ||
        record.minuteOfDay >= 1440) return;
    final i = routines.indexWhere((r) => r.id == record.id);
    if (i < 0) {
      routines.add(record);
    } else {
      // Preserve all recorded checkmarks even when the plan changes.
      routines[i] = RoutineRecord(
        id: record.id,
        title: record.title,
        category: record.category,
        startDay: record.startDay,
        minuteOfDay: record.minuteOfDay,
        weekdays: record.weekdays,
        note: record.note,
        completedDays: Set.of(routines[i].completedDays),
      );
    }
    await save();
    await syncNotifications();
  }

  Future<void> toggleRoutine(String id, DateTime date) async {
    if (dayOnly(date).isAfter(dayOnly(DateTime.now()))) return;
    final key = dayKey(date);
    final i = routines.indexWhere((r) => r.id == id);
    if (i < 0) return;
    final r = routines[i];
    final done = r.completedDays.contains(key);
    if (!done && !r.plannedOn(key, date.weekday)) return;
    routines[i] = r.withCompletion(key, !done);
    await save();
    await syncNotifications();
  }

  Future<void> removeRoutine(String id) async {
    routines.removeWhere((r) => r.id == id);
    await save();
    await syncNotifications();
  }

  Future<void> reset() async {
    try {
      await photoStore.clear();
    } catch (_) {
      storageError = true;
      notifyListeners();
      return;
    }
    for (final item in appointments) {
      await ReminderBridge.cancel(item.id);
    }
    final hadNotifications = notificationPrefs.configured;
    _resetFields();
    storageError = false;
    await save();
    if (hadNotifications)
      await syncNotifications(appointmentsToo: true, force: true);
  }

  /// Returns every journal field to the state of a fresh install. Language
  /// choice is kept; it is not personal journal data.
  void _resetFields() {
    photos = [];
    daily = {};
    vitals = [];
    expenses = [];
    routines = [];
    tasks = List.of(starterTasks);
    shopping = List.of(starterShopping);
    savedArticles = {};
    readArticles = {};
    birthPlan = const BirthPlan();
    customBabyNames = [];
    favoriteBabyNames = {};
    visitQuestions = [];
    glucoseReadings = [];
    careContacts = [];
    name = '';
    onboardingIntroSeen = false;
    welcomeSeen = false;
    dueDate = null;
    pregnancyDating = null;
    logs = [];
    bag = List.of(starterBag);
    kickStart = null;
    kickGoal = 10;
    heightCm = null;
    prePregnancyWeightKg = null;
    weightUnit = WeightUnit.kg;
    babyProfile = null;
    babyCareLogs = [];
    dueMilestoneSeen = null;
    dueMilestoneMuted = false;
    notificationPrefs = const NotificationPrefs();
    dailyInviteDismissed = false;
    notificationsSeen = false;
    reminderTips = {};
    currentKicks = [];
    kickHistory = [];
    contractionStart = null;
    contractions = [];
  }

  /// The JSON object written by [save], used as the data part of a backup.
  Map<String, dynamic> backupData() {
    final raw = prefs.getString(storageKey);
    if (raw == null) return {};
    return Map<String, dynamic>.from(jsonDecode(raw) as Map);
  }

  /// Replaces all journal data with a validated backup.
  ///
  /// [stagedPhotos] holds the backup's JPEG files (null: no photo storage). Nothing on the device is
  /// changed until [data] has been parsed successfully; if parsing fails the
  /// previous data is reloaded and false is returned.
  Future<bool> restoreBackup(
      Map<String, dynamic> data, Directory? stagedPhotos) async {
    final previousRaw = prefs.getString(storageKey);
    final oldAppointments = List<LogEntry>.of(appointments);
    _resetFields();
    try {
      _applyJson(data);
      if (dueDate == null) throw const FormatException('No profile');
    } catch (_) {
      _resetFields();
      if (previousRaw != null) {
        try {
          _applyJson(jsonDecode(previousRaw) as Map<String, dynamic>);
        } catch (_) {
          storageError = true;
        }
      }
      notifyListeners();
      return false;
    }
    try {
      if (stagedPhotos != null) {
        await photoStore.replaceAll(stagedPhotos);
      } else {
        await photoStore.clear();
      }
    } on MissingPluginException {
      // Platforms without native photo storage restore journal data only.
    } catch (_) {
      storageError = true;
    }
    final dir = await _photoDirectoryOrNull();
    photos = dir == null
        ? []
        : photos
            .where((p) => File('${dir.path}${Platform.pathSeparator}'
                    '${p.fileName}')
                .existsSync())
            .toList();
    for (final item in oldAppointments) {
      await ReminderBridge.cancel(item.id);
    }
    final ok = await save();
    await syncNotifications(appointmentsToo: true, force: true);
    return ok;
  }

  Future<Directory?> _photoDirectoryOrNull() async {
    try {
      return await photoStore.directory();
    } catch (_) {
      return null;
    }
  }
}
