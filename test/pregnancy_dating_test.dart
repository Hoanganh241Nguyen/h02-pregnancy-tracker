import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mama_journey/screens/pregnancy_dating_sheet.dart';
import 'package:mama_journey/screens/profile.dart';
import 'package:mama_journey/state.dart';
import 'package:mama_journey/sheets.dart';
import 'package:mama_journey/theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('all dates use calendar days, leap years and regular cycle length', () {
    final lmp = DateTime(2026, 12, 20, 19, 59);
    PregnancyDating fromPeriod(int cycle) => PregnancyDating(
        method: PregnancyDatingMethod.lastPeriod,
        referenceDate: lmp,
        cycleLength: cycle);
    expect(fromPeriod(28).dueDate, DateTime(2027, 9, 26));
    expect(fromPeriod(30).dueDate, DateTime(2027, 9, 28));
    expect(fromPeriod(25).dueDate, DateTime(2027, 9, 23));
    expect(
      PregnancyDating(
              method: PregnancyDatingMethod.conception,
              referenceDate: DateTime(2027, 1, 3))
          .dueDate,
      fromPeriod(28).dueDate,
    );
    expect(
        PregnancyDating(
                method: PregnancyDatingMethod.knownAge,
                referenceDate: DateTime(2027, 2, 17),
                weeks: 8,
                days: 3)
            .dueDate,
        fromPeriod(28).dueDate);
    expect(datingOffset(DateTime(2024, 2, 28), 1), DateTime(2024, 2, 29));
    expect(datingOffset(DateTime(2024, 2, 29), 1), DateTime(2024, 3, 1));
    expect(
        PregnancyDating(
                method: PregnancyDatingMethod.dueDate,
                referenceDate: DateTime(2027, 9, 26, 10))
            .dueDate,
        DateTime(2027, 9, 26));
  });

  test('invalid lengths, future reference dates and tracking range', () {
    expect(
        () => PregnancyDating(
            method: PregnancyDatingMethod.lastPeriod,
            referenceDate: DateTime(2026, 8, 1),
            cycleLength: 19),
        throwsArgumentError);
    expect(
        () => PregnancyDating(
            method: PregnancyDatingMethod.knownAge,
            referenceDate: DateTime(2026, 12, 20),
            weeks: 12,
            days: 7),
        throwsArgumentError);
    final now = DateTime(2026, 12, 20);
    expect(
        PregnancyDating(
                method: PregnancyDatingMethod.conception,
                referenceDate: datingOffset(now, 1))
            .plausibleOn(now),
        false);
    expect(
        PregnancyDating(
                method: PregnancyDatingMethod.lastPeriod,
                referenceDate: now,
                cycleLength: 44)
            .plausibleOn(now),
        false);
    expect(
        PregnancyDating(
                method: PregnancyDatingMethod.lastPeriod,
                referenceDate: datingOffset(now, -60))
            .plausibleOn(now),
        true);
    expect(PregnancyDating.tryFromJson({'method': 'bad'}), isNull);
  });

  test('persistent dating and migration preserve previous due date', () async {
    final oldDue = DateTime(2027, 6, 17);
    SharedPreferences.setMockInitialValues({
      MamaState.storageKey: jsonEncode({
        'name': 'Linh',
        'dueDate': oldDue.toIso8601String(),
      })
    });
    final prefs = await SharedPreferences.getInstance();
    final s = MamaState(prefs);
    expect(s.pregnancyDating!.method, PregnancyDatingMethod.dueDate);
    expect(s.dueDate, oldDue);
    final newDating = PregnancyDating(
        method: PregnancyDatingMethod.lastPeriod,
        referenceDate: DateTime(2026, 10, 1),
        cycleLength: 32);
    await s.setDatingProfile('Linh', newDating);
    final restored = MamaState(prefs);
    expect(restored.dueDate, newDating.dueDate);
    expect(restored.pregnancyDating!.method, PregnancyDatingMethod.lastPeriod);
    expect(restored.pregnancyDating!.referenceDate, newDating.referenceDate);
    expect(restored.pregnancyDating!.cycleLength, 32);
    await restored.reset();
    expect(MamaState(prefs).pregnancyDating, isNull);
    expect(MamaState(prefs).dueDate, isNull);
  });

  testWidgets('last period calculator previews date and cycle changes',
      (t) async {
    SharedPreferences.setMockInitialValues({});
    final s = MamaState(await SharedPreferences.getInstance());
    final now = DateTime(2026, 12, 20);
    final lmp = DateTime(2026, 10, 25);
    PregnancyDating? result;
    await t.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(MaterialApp(
        theme: mamaTheme(),
        home: Scaffold(body: Builder(builder: (c) {
          return FilledButton(
              onPressed: () async {
                result = await showPregnancyDatingSheet(c, s, today: now);
              },
              child: const Text('Open'));
        }))));
    await t.tap(find.text('Open'));
    await t.pumpAndSettle();
    expect(
        find.byKey(const ValueKey('dating-method-lastPeriod')), findsOneWidget);
    final reference = find.byKey(const ValueKey('dating-reference'));
    await t.ensureVisible(reference);
    await t.tap(reference);
    await t.pumpAndSettle();
    final dateKey = find.byKey(ValueKey('date-${dayKey(lmp)}'));
    await t.ensureVisible(dateKey);
    await t.tap(dateKey);
    await t.pumpAndSettle();
    await t.tap(find.text('Xác nhận ngày'));
    await t.pumpAndSettle();
    final plus = find.byTooltip('Tăng độ dài chu kỳ');
    await t.ensureVisible(plus);
    await t.tap(plus);
    await t.pumpAndSettle();
    expect(find.text('29 ngày'), findsOneWidget);
    await t.ensureVisible(find.byKey(const ValueKey('dating-result')));
    expect(find.text(fmtDate(datingOffset(lmp, 281))), findsOneWidget);
    await t.tap(find.text('Áp dụng ngày dự sinh'));
    await t.pumpAndSettle();
    expect(result!.cycleLength, 29);
    expect(result!.referenceDate, lmp);
    expect(result!.dueDate, datingOffset(lmp, 281));
    expect(t.takeException(), isNull);
  });

  testWidgets('known age opens on narrow screen, changes method without saving',
      (t) async {
    SharedPreferences.setMockInitialValues({});
    final s = MamaState(await SharedPreferences.getInstance());
    await t.binding.setSurfaceSize(const Size(320, 568));
    addTearDown(() => t.binding.setSurfaceSize(null));
    final previous = PregnancyDating(
        method: PregnancyDatingMethod.knownAge,
        referenceDate: DateTime(2026, 12, 17),
        weeks: 10,
        days: 4);
    PregnancyDating? result = previous;
    await t.pumpWidget(MaterialApp(
        theme: mamaTheme(),
        home: Scaffold(body: Builder(builder: (c) {
          return FilledButton(
              onPressed: () async {
                result = await showPregnancyDatingSheet(c, s,
                    initial: previous, today: DateTime(2026, 12, 20));
              },
              child: const Text('Open'));
        }))));
    await t.tap(find.text('Open'));
    await t.pumpAndSettle();
    final resultKey = find.byKey(const ValueKey('dating-result'));
    await t.ensureVisible(resultKey);
    expect(find.text(fmtDate(previous.dueDate)), findsOneWidget);
    final methodKey = find.byKey(const ValueKey('dating-method-dueDate'));
    await t.ensureVisible(methodKey);
    await t.tap(methodKey);
    await t.pumpAndSettle();
    expect(find.text('Ngày dự sinh đã biết'), findsOneWidget);
    await t.tap(find.byTooltip('Close'));
    await t.pumpAndSettle();
    expect(result, isNull);
    expect(s.ready, false);
    expect(t.takeException(), isNull);
  });

  testWidgets('enter known gestational age and save a calculated due date',
      (t) async {
    SharedPreferences.setMockInitialValues({});
    final s = MamaState(await SharedPreferences.getInstance());
    final now = DateTime(2026, 12, 20);
    PregnancyDating? result;
    await t.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(MaterialApp(
        theme: mamaTheme(),
        home: Scaffold(
            body: Builder(
                builder: (c) => FilledButton(
                    onPressed: () async {
                      result = await showPregnancyDatingSheet(c, s, today: now);
                    },
                    child: const Text('Open'))))));
    await t.tap(find.text('Open'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('dating-method-knownAge')));
    await t.pumpAndSettle();
    final agePicker = find.byKey(const ValueKey('dating-age-picker'));
    await t.ensureVisible(agePicker);
    await t.tap(agePicker);
    await t.pumpAndSettle();
    final weeks = t
        .widget<MamaNumberWheel>(find.byKey(const ValueKey('age-weeks-wheel')));
    final days =
        t.widget<MamaNumberWheel>(find.byKey(const ValueKey('age-days-wheel')));
    weeks.controller.jumpToItem(8);
    days.controller.jumpToItem(3);
    await t.pumpAndSettle();
    expect(find.text('8 tuần 3 ngày'), findsOneWidget);
    await t.tap(find.text('Xác nhận tuổi thai'));
    await t.pumpAndSettle();
    await t.ensureVisible(find.byKey(const ValueKey('dating-result')));
    expect(find.text(fmtDate(datingOffset(now, 280 - 59))), findsOneWidget);
    await t.tap(find.text('Áp dụng ngày dự sinh'));
    await t.pumpAndSettle();
    expect(result!.weeks, 8);
    expect(result!.days, 3);
    expect(result!.referenceDate, now);
    expect(t.takeException(), isNull);
  });

  testWidgets('editing profile keeps the selected dating method on save',
      (t) async {
    SharedPreferences.setMockInitialValues({});
    final s = MamaState(await SharedPreferences.getInstance());
    final original = PregnancyDating(
        method: PregnancyDatingMethod.lastPeriod,
        referenceDate: datingOffset(DateTime.now(), -70),
        cycleLength: 30);
    await s.setDatingProfile('Linh', original);
    await t.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(MaterialApp(
        theme: mamaTheme(),
        home: Scaffold(body: Builder(builder: (c) {
          return FilledButton(
              onPressed: () => Navigator.push(c,
                  MaterialPageRoute(builder: (_) => ProfileScreen(state: s))),
              child: const Text('Open'));
        }))));
    await t.tap(find.text('Open'));
    await t.pumpAndSettle();
    expect(find.text('Theo: Kỳ kinh cuối'), findsOneWidget);
    await t.enterText(find.byType(TextField), 'Mai');
    await t.ensureVisible(find.text('Lưu thay đổi'));
    await t.tap(find.text('Lưu thay đổi'));
    await t.pumpAndSettle();
    expect(s.name, 'Mai');
    expect(s.dueDate, original.dueDate);
    expect(s.pregnancyDating!.cycleLength, 30);
  });
}
