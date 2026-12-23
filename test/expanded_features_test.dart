import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mama_journey/state.dart';
import 'package:mama_journey/theme.dart';
import 'package:mama_journey/reminders.dart';
import 'package:mama_journey/guide_data.dart';
import 'package:mama_journey/screens/care.dart';
import 'package:mama_journey/screens/insights.dart';

Future<MamaState> fresh() async {
  SharedPreferences.setMockInitialValues({});
  final s = MamaState(await SharedPreferences.getInstance());
  await s.setProfile('Anna', DateTime.now().add(const Duration(days: 140)));
  return s;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('legacy profile, diary and bag are preserved with new features',
      () async {
    SharedPreferences.setMockInitialValues({
      MamaState.storageKey: jsonEncode({
        'name': 'Old profile',
        'dueDate': '2027-03-01',
        'logs': [
          {
            'id': 'old',
            'type': 'note',
            'title': 'Old note',
            'note': 'Kept',
            'date': '2026-11-01'
          }
        ],
        'bag': [
          {'id': 'x', 'vi': 'Túi', 'en': 'Bag', 'group': 'mom', 'done': true}
        ]
      })
    });
    final s = MamaState(await SharedPreferences.getInstance());
    expect(s.name, 'Old profile');
    expect(s.logs.single.id, 'old');
    expect(s.bag.single.done, isTrue);
    expect(s.tasks.length, 14);
    expect(s.daily, isEmpty);
    expect(s.storageError, isFalse);
  });
  test('daily check-in is date-keyed, editable, persisted and deletable',
      () async {
    final s = await fresh();
    final date = DateTime(2026, 12, 19);
    await s.putDaily(DailyRecord(
        day: dayKey(date),
        mood: 3,
        sleepHours: 7.5,
        waterMl: 1000,
        activityMinutes: 20,
        symptoms: {'fatigue': 2},
        note: 'Today'));
    await s.addWater(date, 250);
    await s.putDaily(s.dailyOn(date).copyWith(note: 'Edited'));
    final reopened = MamaState(await SharedPreferences.getInstance());
    expect(reopened.dailyOn(date).waterMl, 1250);
    expect(reopened.dailyOn(date).note, 'Edited');
    expect(reopened.dailyOn(date).symptoms['fatigue'], 2);
    await reopened.removeDaily(dayKey(date));
    expect(reopened.daily, isEmpty);
  });
  test('vitals edit replaces existing reading and persists', () async {
    final s = await fresh();
    await s.putVital(VitalRecord(
        id: 'bp',
        time: DateTime.now(),
        systolic: 120,
        diastolic: 80,
        pulse: 76));
    await s.putVital(VitalRecord(
        id: 'bp',
        time: DateTime.now(),
        systolic: 121,
        diastolic: 81,
        pulse: 77));
    final restored = MamaState(await SharedPreferences.getInstance());
    expect(restored.vitals.single.pulse, 77);
    await restored.removeVital('bp');
    expect(restored.vitals, isEmpty);
  });
  test('task and shopping CRUD independently persist', () async {
    final s = await fresh();
    await s.addTask('Custom task', 'journey', week: 20);
    final id = s.tasks.last.id;
    await s.toggleTask(id);
    await s.addTask('Baby item', 'baby', isShopping: true);
    await s.toggleTask(s.shopping.last.id, isShopping: true);
    final r = MamaState(await SharedPreferences.getInstance());
    expect(r.tasks.last.done, isTrue);
    expect(r.shopping.last.done, isTrue);
    expect(r.tasks.last.week, 20);
    await r.removeTask(id);
    expect(r.tasks.any((x) => x.id == id), isFalse);
  });
  test('birth plan and article states persist and erase', () async {
    final s = await fresh();
    await s.putBirthPlan(
        const BirthPlan(hospital: 'Clinic', companion: 'Partner'));
    await s.toggleArticle('visits');
    await s.markArticleRead('visits');
    final r = MamaState(await SharedPreferences.getInstance());
    expect(r.birthPlan.hospital, 'Clinic');
    expect(r.savedArticles, contains('visits'));
    expect(r.readArticles, contains('visits'));
    await r.reset();
    expect(r.birthPlan.hospital, isEmpty);
    expect(r.savedArticles, isEmpty);
  });
  test('appointment reminder calls bridge; edit and deletion cancel previous',
      () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    final calls = <String>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(ReminderBridge.channel, (call) async {
      calls.add(call.method);
      return call.method == 'schedule' || call.method == 'permission'
          ? true
          : null;
    });
    final s = await fresh();
    final when = DateTime.now().add(const Duration(days: 2));
    final e = LogEntry(
        id: 'ap',
        type: 'appointment',
        title: 'Visit',
        note: 'Questions',
        date: when,
        location: 'Clinic',
        reminderMinutes: 30);
    expect(await s.putAppointment(e), true);
    expect(s.logsOn(when).single.location, 'Clinic');
    expect(s.upcomingAppointments.single.reminderMinutes, 30);
    await s.toggleAppointment(s.appointments.single);
    expect(s.upcomingAppointments, isEmpty);
    expect(s.appointments.single.completed, isTrue);
    await s.removeLog('ap');
    expect(s.appointments, isEmpty);
    expect(calls, contains('schedule'));
    expect(calls.where((e) => e == 'cancel').length, 3);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(ReminderBridge.channel, null);
    debugDefaultTargetPlatformOverride = null;
  });
  test('guide has all 43 weeks, 48 unique source-linked articles', () {
    expect(weekPrompts.length, 43);
    expect(guideArticles.length, 48);
    expect(guideArticles.map((a) => a.id).toSet().length, 48);
    for (int i = 0; i <= 42; i++) {
      expect(developmentFor(i).vi, isNotEmpty);
      expect(weekPrompts[i].en, isNotEmpty);
    }
  });
  testWidgets('daily check-in saves a real mood and symptom', (tester) async {
    final s = await fresh();
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await tester.pumpWidget(
        MaterialApp(theme: mamaTheme(), home: DailyHealthScreen(state: s)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('🙂'));
    await tester.tap(find.text('Mệt mỏi'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lưu nhật ký'));
    await tester.pumpAndSettle();
    expect(s.dailyOn(DateTime.now()).mood, 3);
    expect(s.dailyOn(DateTime.now()).symptoms['fatigue'], 1);
    expect(tester.takeException(), isNull);
    await tester.binding.setSurfaceSize(null);
  });
  testWidgets('insights search produces matching article and saves it',
      (tester) async {
    final s = await fresh();
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await tester.pumpWidget(MaterialApp(
        theme: mamaTheme(), home: Scaffold(body: InsightsScreen(state: s))));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'túi đi sinh');
    await tester.pumpAndSettle();
    expect(find.text('Chuẩn bị túi đi sinh'), findsOneWidget);
    await tester.tap(find.byTooltip('Lưu bài').first);
    await tester.pumpAndSettle();
    expect(s.savedArticles, contains('bag'));
    await tester.binding.setSurfaceSize(null);
  });
  testWidgets('week navigator changes selected week', (tester) async {
    final s = await fresh();
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await tester.pumpWidget(MaterialApp(
        theme: mamaTheme(), home: WeekScreen(state: s, initial: 20)));
    await tester.pumpAndSettle();
    expect(find.text('Tuần 20'), findsOneWidget);
    await tester.tap(find.byIcon(MamaIcons.chevronRight).first);
    await tester.pumpAndSettle();
    expect(find.text('Tuần 21'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.binding.setSurfaceSize(null);
  });
}
