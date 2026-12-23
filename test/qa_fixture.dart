import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mama_journey/state.dart';
import 'package:mama_journey/theme.dart';
import 'package:mama_journey/guide_data.dart';
import 'package:mama_journey/screens/profile.dart';
import 'package:mama_journey/screens/home.dart';
import 'package:mama_journey/screens/calendar.dart';
import 'package:mama_journey/screens/care.dart';
import 'package:mama_journey/screens/tools.dart';
import 'package:mama_journey/screens/insights.dart';
import 'package:mama_journey/screens/extras.dart';
import 'package:mama_journey/screens/routines.dart';
import 'package:mama_journey/screens/photos.dart';
import 'package:mama_journey/screens/medical_disclaimer.dart';
import 'package:mama_journey/screens/pregnancy_extras.dart';
import 'package:mama_journey/screens/paywall.dart';

/// Synthetic, repeatable demo data; never loads or exports real user data.
Future<MamaState> qaState({bool english = false, bool populated = true}) async {
  SharedPreferences.setMockInitialValues({});
  final s = MamaState(await SharedPreferences.getInstance());
  final now = dayOnly(DateTime.now());
  await s.setDatingProfile(
      'Linh',
      PregnancyDating(
          method: PregnancyDatingMethod.lastPeriod,
          referenceDate: datingOffset(now, -140)));
  s.english = english;
  if (populated) {
    final date = datingOffset(now, 3);
    s.logs = [
      LogEntry(
          id: 'qa-diary',
          type: 'diary',
          title: english ? 'A little moment together' : 'Hôm nay bé đạp nhẹ',
          note: english
              ? 'A special memory for our family.'
              : 'Ghi lại khoảnh khắc đáng nhớ.',
          date: now),
      LogEntry(
          id: 'qa-appt',
          type: 'appointment',
          title: english ? 'Prenatal check-up' : 'Khám thai định kỳ',
          date: DateTime(date.year, date.month, date.day, 9, 30),
          location: english ? 'Maternity clinic' : 'Phòng khám sản',
          note: english ? 'Bring the medical record.' : 'Mang hồ sơ khám.'),
      LogEntry(
          id: 'qa-scan',
          type: 'scan',
          title: english ? 'Ultrasound record' : 'Kết quả siêu âm',
          date: datingOffset(now, -5),
          note: english ? 'Sample note' : 'Ghi chú minh họa',
          location: english ? 'Clinic' : 'Phòng khám'),
      LogEntry(
          id: 'qa-weight1',
          type: 'weight',
          title: '56.4 kg',
          date: datingOffset(now, -7),
          note: ''),
      LogEntry(
          id: 'qa-weight2',
          type: 'weight',
          title: '56.8 kg',
          date: now,
          note: ''),
      LogEntry(
          id: 'qa-note',
          type: 'note',
          title: english
              ? 'Questions for my appointment'
              : 'Các câu hỏi khi đi khám',
          note: '',
          date: now),
    ];
    s.daily = {
      for (int i = 0; i < 14; i++)
        if (i != 3 && i != 8)
          dayKey(datingOffset(now, -i)): DailyRecord(
              day: dayKey(datingOffset(now, -i)),
              mood: i % 5,
              waterMl: 1000 + i * 50,
              sleepHours: 6.5 + (i % 3),
              activityMinutes: 15 + i,
              symptoms: i % 2 == 0 ? {'fatigue': 1, 'back': 2} : {},
              note: i == 0
                  ? (english ? 'Sample journal entry' : 'Nhật ký minh họa')
                  : '')
    };
    s.vitals = [
      VitalRecord(
          id: 'qa-vital', time: now, systolic: 112, diastolic: 72, pulse: 78)
    ];
    s.expenses = [
      ExpenseRecord(
          id: 'qa-expense',
          title: english ? 'Prenatal visit' : 'Khám thai',
          date: now,
          category: 'care',
          currency: 'VND',
          minorUnits: 350000),
      ExpenseRecord(
          id: 'qa-expense2',
          title: english ? 'Baby supplies' : 'Đồ cho bé',
          date: datingOffset(now, -1),
          category: 'baby',
          currency: 'VND',
          minorUnits: 220000),
      ExpenseRecord(
          id: 'qa-expense3',
          title: 'Book',
          date: now,
          category: 'other',
          currency: 'USD',
          minorUnits: 1250),
    ];
    s.routines = [
      RoutineRecord(
          id: 'qa-routine1',
          title: english ? 'Read and relax' : 'Đọc sách và nghỉ ngơi',
          category: 'rest',
          startDay: dayKey(datingOffset(now, -5)),
          minuteOfDay: 780,
          weekdays: [1, 2, 3, 4, 5, 6, 7],
          completedDays: {dayKey(now)}),
      RoutineRecord(
          id: 'qa-routine2',
          title: english ? 'Prepare questions' : 'Chuẩn bị câu hỏi',
          category: 'personal',
          startDay: dayKey(now),
          minuteOfDay: 1080,
          weekdays: [1, 2, 3, 4, 5, 6, 7]),
    ];
    s.kickHistory = [
      KickSession(datingOffset(now, -1),
          datingOffset(now, -1).add(const Duration(minutes: 5)), [
        datingOffset(now, -1),
        datingOffset(now, -1).add(const Duration(minutes: 3))
      ])
    ];
    s.contractions = [
      Contraction(datingOffset(now, -1).add(const Duration(minutes: 10)),
          datingOffset(now, -1).add(const Duration(minutes: 11))),
      Contraction(datingOffset(now, -1),
          datingOffset(now, -1).add(const Duration(seconds: 45))),
    ];
    s.customBabyNames = [
      BabyNameIdea('qa-name', english ? 'Mila' : 'Hạ An',
          english ? 'Family favorite' : 'Cả nhà đều thích')
    ];
    s.favoriteBabyNames = {'qa-name'};
    s.visitQuestions = [
      VisitQuestion(
          'qa-q1',
          english
              ? 'When is my next appointment?'
              : 'Lần khám tiếp theo khi nào?'),
      VisitQuestion('qa-q2',
          english ? 'What should I bring?' : 'Cần mang theo giấy tờ gì?',
          answer: english ? 'My pregnancy records' : 'Hồ sơ theo dõi thai kỳ',
          answered: true),
    ];
    s.glucoseReadings = [
      GlucoseReading(
          'qa-g1',
          5.2,
          GlucoseUnit.mmolL,
          GlucoseContext.fasting,
          now.add(const Duration(hours: 7)),
          english ? 'Sample reading' : 'Số đo minh họa'),
      GlucoseReading('qa-g2', 98, GlucoseUnit.mgDl, GlucoseContext.afterMeal,
          now.subtract(const Duration(days: 1))),
    ];
    s.careContacts = [
      CareContact(
          'qa-c1',
          english ? 'Family support' : 'Người thân',
          english ? 'Support' : 'Hỗ trợ',
          '000 000 000',
          english ? 'Example contact' : 'Liên hệ minh họa'),
    ];
    s.bag[0] = s.bag[0].toggle();
    s.tasks[0] = s.tasks[0].toggle();
    s.shopping[0] = s.shopping[0].toggle();
    s.savedArticles = {guideArticles.first.id};
    s.birthPlan = BirthPlan(
        hospital: english ? 'Maternity hospital' : 'Bệnh viện sản',
        companion: english ? 'Family member' : 'Người thân');
  }
  await s.save();
  return s;
}

typedef QAScreen = ({String name, Widget Function(MamaState) page});
Widget wrapTab(Widget page) => Scaffold(body: SafeArea(child: page));
List<QAScreen> get qaScreens => [
      (name: 'profile', page: (s) => ProfileScreen(state: s)),
      (
        name: 'home',
        page: (s) => wrapTab(HomeScreen(
            state: s, onCalendar: () {}, onTools: () {}, onInsights: () {}))
      ),
      (name: 'calendar', page: (s) => wrapTab(CalendarScreen(state: s))),
      (name: 'tools', page: (s) => wrapTab(ToolsScreen(state: s))),
      (name: 'insights', page: (s) => wrapTab(InsightsScreen(state: s))),
      (name: 'settings', page: (s) => wrapTab(SettingsScreen(state: s))),
      (name: 'week', page: (s) => WeekScreen(state: s)),
      (name: 'disclaimer', page: (s) => MedicalDisclaimerScreen(state: s)),
      (name: 'baby-size', page: (s) => BabySizeScreen(state: s)),
      (name: 'album', page: (s) => PhotoAlbumScreen(state: s)),
      (
        name: 'article',
        page: (s) => ArticleScreen(state: s, article: guideArticles.first)
      ),
      (name: 'journal-search', page: (s) => JournalSearchScreen(state: s)),
      (name: 'daily-health', page: (s) => DailyHealthScreen(state: s)),
      (name: 'health-report', page: (s) => HealthHistoryScreen(state: s)),
      (name: 'vitals', page: (s) => VitalsScreen(state: s)),
      (name: 'appointments', page: (s) => AppointmentsScreen(state: s)),
      (name: 'kicks', page: (s) => KickScreen(state: s)),
      (name: 'contractions', page: (s) => ContractionsScreen(state: s)),
      (name: 'bag', page: (s) => BagScreen(state: s)),
      (name: 'weight', page: (s) => WeightScreen(state: s)),
      (name: 'routines', page: (s) => RoutinesScreen(state: s)),
      (name: 'todo', page: (s) => PreparationScreen(state: s)),
      (
        name: 'shopping',
        page: (s) => PreparationScreen(state: s, shopping: true)
      ),
      (name: 'birth-plan', page: (s) => BirthPlanScreen(state: s)),
      (name: 'medical-records', page: (s) => MedicalRecordsScreen(state: s)),
      (name: 'expenses', page: (s) => ExpensesScreen(state: s)),
      (name: 'baby-names', page: (s) => BabyNamesScreen(state: s)),
      (name: 'visit-questions', page: (s) => VisitQuestionsScreen(state: s)),
      (name: 'glucose', page: (s) => GlucoseScreen(state: s)),
      (name: 'care-contacts', page: (s) => CareContactsScreen(state: s)),
      (name: 'paywall', page: (s) => PaywallScreen(state: s)),
    ];

String? qaFont;
Future<void> loadQAFonts() async {
  final sdk = Platform.environment['FLUTTER_ROOT'] ?? '../../toolchain/flutter';
  final dir = '$sdk/bin/cache/artifacts/material_fonts';
  if (await File('$dir/Roboto-Regular.ttf').exists()) {
    final text = FontLoader('QARoboto');
    for (final weight in ['Regular', 'Medium', 'Bold', 'Black']) {
      text.addFont(File('$dir/Roboto-$weight.ttf')
          .readAsBytes()
          .then(ByteData.sublistView));
    }
    await text.load();
    qaFont = 'QARoboto';
    final icons = FontLoader('MaterialIcons');
    icons.addFont(File('$dir/MaterialIcons-Regular.otf')
        .readAsBytes()
        .then(ByteData.sublistView));
    await icons.load();
  }
  // The real app typeface, so overflow checks see production metrics.
  final app = FontLoader(appFontFamily);
  for (final f in Directory('assets/fonts/mplus_rounded')
      .listSync()
      .whereType<File>()
      .where((f) => f.path.endsWith('.ttf'))) {
    app.addFont(f.readAsBytes().then(ByteData.sublistView));
  }
  await app.load();
  qaFont = appFontFamily;
  final custom = FontLoader(MamaIcons.fontFamily);
  custom.addFont(File('assets/fonts/MamaJourneyIcons.ttf')
      .readAsBytes()
      .then(ByteData.sublistView));
  await custom.load();
  final emojiFile = File('/usr/share/fonts/truetype/noto/NotoColorEmoji.ttf');
  if (await emojiFile.exists()) {
    final emoji = FontLoader('QAEmoji');
    emoji.addFont(emojiFile.readAsBytes().then(ByteData.sublistView));
    await emoji.load();
  }
}

ThemeData qaTheme() {
  final base = mamaTheme();
  if (qaFont == null) return base;
  final family = qaFont!;
  return base.copyWith(
    textTheme: base.textTheme
        .apply(fontFamily: family, fontFamilyFallback: ['QAEmoji']),
    primaryTextTheme: base.primaryTextTheme.apply(fontFamily: family),
    appBarTheme: base.appBarTheme.copyWith(
        titleTextStyle:
            base.appBarTheme.titleTextStyle?.copyWith(fontFamily: family)),
    chipTheme: base.chipTheme.copyWith(
        labelStyle: base.chipTheme.labelStyle?.copyWith(fontFamily: family)),
    filledButtonTheme: FilledButtonThemeData(
        style: base.filledButtonTheme.style?.copyWith(
            textStyle: WidgetStatePropertyAll(TextStyle(
                fontFamily: family,
                fontSize: 16,
                fontWeight: FontWeight.w700)))),
    outlinedButtonTheme: OutlinedButtonThemeData(
        style: base.outlinedButtonTheme.style?.copyWith(
            textStyle: WidgetStatePropertyAll(
                TextStyle(fontFamily: family, fontWeight: FontWeight.w700)))),
    floatingActionButtonTheme: base.floatingActionButtonTheme.copyWith(
        extendedTextStyle:
            TextStyle(fontFamily: family, fontWeight: FontWeight.w700)),
    navigationBarTheme: base.navigationBarTheme.copyWith(
        labelTextStyle: WidgetStateProperty.resolveWith((states) => TextStyle(
            fontFamily: family,
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: states.contains(WidgetState.selected) ? coral : muted))),
  );
}

Widget qaApp(Widget page,
        {required bool english, double scale = 1, bool detail = false}) =>
    MaterialApp(
      theme: qaTheme(),
      debugShowCheckedModeBanner: false,
      locale: Locale(english ? 'en' : 'vi'),
      supportedLocales: const [Locale('vi'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: (c, child) => MediaQuery(
          data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(scale)),
          child: child!),
      home: detail ? const Scaffold() : page,
      initialRoute: detail ? '/qa' : '/',
      routes: detail ? {'/qa': (_) => page} : const {},
    );
