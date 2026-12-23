import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mama_journey/state.dart';
import 'package:mama_journey/theme.dart';
import 'package:mama_journey/screens/routines.dart';
import 'package:mama_journey/screens/care.dart';

Future<MamaState> fresh() async {
  SharedPreferences.setMockInitialValues({});
  final s = MamaState(await SharedPreferences.getInstance());
  await s.setProfile('Linh', DateTime.now().add(const Duration(days: 140)));
  return s;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('recurring plan persists independent daily checkmarks and edits',
      () async {
    final s = await fresh();
    final today = dayOnly(DateTime.now()),
        previous = DateTime(today.year, today.month, today.day - 1),
        future = DateTime(today.year, today.month, today.day + 1);
    final r = RoutineRecord(
        id: 'routine',
        title: 'Việc cá nhân',
        category: 'personal',
        startDay: dayKey(previous),
        minuteOfDay: 510,
        weekdays: [1, 2, 3, 4, 5, 6, 7]);
    await s.putRoutine(r);
    await s.toggleRoutine(r.id, today);
    await s.toggleRoutine(r.id, previous);
    await s.toggleRoutine(r.id, future);
    expect(s.completedRoutinesOn(today), 1);
    expect(s.completedRoutinesOn(previous), 1);
    expect(s.completedRoutinesOn(future), 0);
    await s.putRoutine(RoutineRecord(
        id: r.id,
        title: 'Lịch sửa',
        category: r.category,
        startDay: r.startDay,
        minuteOfDay: 575,
        weekdays: [today.weekday]));
    final restored = MamaState(await SharedPreferences.getInstance());
    expect(restored.routines.single.title, 'Lịch sửa');
    expect(restored.routines.single.completedDays.length, 2);
    expect(restored.routinesOn(previous).length, 1);
    await restored.toggleRoutine(r.id, today);
    expect(restored.completedRoutinesOn(today), 0);
    expect(restored.completedRoutinesOn(previous), 1);
    await restored.removeRoutine(r.id);
    expect(restored.routines, isEmpty);
  });
  test('missing days are not treated as zero in report', () {
    expect(recordedMean([null, 1000, null, 2000]), 1500);
    expect(recordedMean([null, null]), isNull);
    expect(recordedMean([0, 100]), 50);
  });
  testWidgets('routine screen creates a repeat plan and checks it off',
      (t) async {
    final s = await fresh();
    await t.binding.setSurfaceSize(const Size(390, 844));
    await t.pumpWidget(
        MaterialApp(theme: mamaTheme(), home: RoutinesScreen(state: s)));
    await t.tap(find.text('Thêm lịch'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextFormField).first, 'Đọc sách');
    await t.tap(find.text('Lưu lịch'));
    await t.pumpAndSettle();
    expect(s.routines.single.title, 'Đọc sách');
    expect(s.routines.single.weekdays.length, 7);
    await t.ensureVisible(find.byTooltip('Đánh dấu hoàn thành'));
    await t.tap(find.byTooltip('Đánh dấu hoàn thành'));
    await t.pumpAndSettle();
    expect(s.completedRoutinesOn(DateTime.now()), 1);
    expect(find.text('1/1 mục đã hoàn thành'), findsOneWidget);
    expect(t.takeException(), isNull);
    await t.binding.setSurfaceSize(null);
  });
  testWidgets(
      'health report filters 7 and 30 days and handles missing days at 320dp',
      (t) async {
    final s = await fresh();
    final now = DateTime.now();
    await s.putDaily(DailyRecord(
        day: dayKey(now), waterMl: 1000, mood: 4, symptoms: {'fatigue': 1}));
    await s.putDaily(DailyRecord(
        day: dayKey(DateTime(now.year, now.month, now.day - 12)),
        waterMl: 2000,
        mood: 2));
    await t.binding.setSurfaceSize(const Size(320, 700));
    await t.pumpWidget(
        MaterialApp(theme: mamaTheme(), home: HealthHistoryScreen(state: s)));
    expect(find.text('1/7'), findsOneWidget);
    await t.tap(find.text('30 ngày'));
    await t.pumpAndSettle();
    expect(find.text('2/30'), findsOneWidget);
    await t.drag(find.byType(ListView), const Offset(0, -480));
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    await t.binding.setSurfaceSize(null);
  });
}
