import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mama_journey/main.dart';
import 'package:mama_journey/state.dart';
import 'package:mama_journey/screens/postpartum.dart';
import 'package:mama_journey/screens/home.dart';
import 'package:mama_journey/screens/tools.dart';
import 'package:mama_journey/screens/insights.dart';
import 'qa_fixture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadQAFonts);
  test('due date is exact and one-shot; overdue never assumes birth', () async {
    final s = await qaState(populated: false);
    final now = dayOnly(DateTime.now());
    await s.setProfile('Linh', now);
    expect(s.shouldCelebrateDueDate(now), true);
    expect(s.shouldCelebrateDueDate(now.add(const Duration(days: 1))), false);
    expect(s.isPostpartum, false);
    expect(await s.markDueMilestone(), true);
    expect(MamaState(s.prefs).shouldCelebrateDueDate(now), false);
    expect(s.isPostpartum, false);
    await s.setProfile('Linh', now.add(const Duration(days: 2)));
    expect(s.shouldCelebrateDueDate(now.add(const Duration(days: 2))), true);
    await s.muteDueMilestone();
    expect(
        MamaState(s.prefs)
            .shouldCelebrateDueDate(now.add(const Duration(days: 2))),
        false);
  });
  test(
      'birth confirmation preserves history, stops active timers, persists and can correct',
      () async {
    final s = await qaState();
    final now = dayOnly(DateTime.now());
    final count = s.logs.length, kickCount = s.kickHistory.length;
    s.kickStart = now;
    s.currentKicks = [now, now.add(const Duration(minutes: 1))];
    s.contractionStart = now;
    expect(
        await s.confirmBirth(
            BabyProfile(birthday: now.add(const Duration(days: 1)))),
        false);
    expect(
        await s.confirmBirth(BabyProfile(birthday: now, name: ' Mai ')), true);
    expect(s.logs.length, count);
    expect(s.kickHistory.length, kickCount + 1);
    expect(s.kickStart, isNull);
    expect(s.contractionStart, isNull);
    expect(s.photoWeek(now), isNull);
    final restored = MamaState(s.prefs);
    expect(restored.babyProfile!.name, 'Mai');
    expect(restored.babyAgeAt(now.add(const Duration(days: 8))), 8);
    expect(restored.shouldCelebrateDueDate(now), false);
    expect(await restored.returnToPregnancy(), true);
    expect(restored.isPostpartum, false);
    expect(restored.logs.length, count);
  });
  test('care log validation, persist edit, unit and delete', () async {
    final s = await qaState(populated: false);
    final now = DateTime.now().subtract(const Duration(seconds: 1));
    final birth = dayOnly(now.subtract(const Duration(days: 3)));
    await s.confirmBirth(BabyProfile(birthday: birth));
    final e = BabyCareLog(
        id: 'feed',
        kind: CareLogKind.feeding,
        time: now,
        choice: 'bottle',
        value: 65);
    expect(await s.putBabyLog(e), true);
    expect(
        await s.putBabyLog(BabyCareLog(
            id: 'feed',
            kind: CareLogKind.feeding,
            time: now,
            choice: 'breast')),
        true);
    expect(s.babyLogsOn(now).single.choice, 'breast');
    expect(
        await s.putBabyLog(BabyCareLog(
            id: 'bad',
            kind: CareLogKind.sleep,
            time: now,
            choice: 'sleep',
            value: 0)),
        false);
    expect(
        await s.putBabyLog(BabyCareLog(
            id: 'future',
            kind: CareLogKind.diaper,
            time: now.add(const Duration(days: 1)),
            choice: 'wet')),
        false);
    expect(
        await s.putBabyLog(
            BabyCareLog(
                id: 'weight',
                kind: CareLogKind.growth,
                time: now,
                choice: 'weight',
                value: 3.4),
            unit: WeightUnit.lbs),
        true);
    final restored = MamaState(s.prefs);
    expect(restored.weightUnit, WeightUnit.lbs);
    expect(restored.babyCareLogs.length, 2);
    expect(await restored.removeBabyLog('feed'), true);
    expect(restored.babyCareLogs.single.id, 'weight');
    expect(await restored.returnToPregnancy(), true);
    expect(restored.babyCareLogs.length, 1);
    expect(await restored.confirmBirth(BabyProfile(birthday: birth)), true);
    expect(restored.babyCareLogs.single.id, 'weight');
  });
  test('companion package guard', () {
    expect(PeriodCompanion.validPackage('com.example.period_tracker'), true);
    expect(PeriodCompanion.validPackage('https://play.google.com'), false);
    expect(PeriodCompanion.validPackage('com.example/a'), false);
  });
  Future<void> mount(WidgetTester t, MamaState s, Widget child,
      {Size size = const Size(390, 844), double scale = 1}) async {
    await t.binding.setSurfaceSize(size);
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = size;
    addTearDown(() {
      t.view.resetPhysicalSize();
      t.view.resetDevicePixelRatio();
      return t.binding.setSurfaceSize(null);
    });
    await t.pumpWidget(AnimatedBuilder(
        animation: s,
        builder: (_, __) => qaApp(child, english: s.english, scale: scale)));
    await t.pumpAndSettle();
  }

  testWidgets(
      'due milestone one-shot, waiting keeps pregnancy, then explicit birth switches tabs',
      (t) async {
    final s = await qaState(populated: false);
    await s.setProfile('Linh', dayOnly(DateTime.now()));
    await mount(t, s, Shell(state: s));
    expect(find.text('Ngày dự sinh đã đến!'), findsOneWidget);
    await t.tap(find.text('Mẹ vẫn đang chờ bé'));
    await t.pumpAndSettle();
    expect(s.isPostpartum, false);
    expect(find.byType(HomeScreen), findsOneWidget);
    await t.ensureVisible(find.byKey(const ValueKey('confirm-birth')));
    await t.tap(find.byKey(const ValueKey('confirm-birth')));
    await t.pumpAndSettle();
    expect(find.text('Bắt đầu sau sinh'), findsOneWidget);
    await t.tap(find.text('Bắt đầu sau sinh'));
    await t.pumpAndSettle();
    expect(s.isPostpartum, true);
    expect(find.byType(PostpartumHome), findsOneWidget);
    expect(find.byType(ToolsScreen, skipOffstage: false), findsNothing);
    expect(find.byType(InsightsScreen, skipOffstage: false), findsNothing);
    expect(find.byType(PostpartumTools, skipOffstage: false), findsOneWidget);
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox.shrink());
    await t.pumpAndSettle();
  });
  testWidgets('compact postpartum dashboard saves feeding and journal updates',
      (t) async {
    final s = await qaState(populated: false);
    await s.confirmBirth(BabyProfile(
        birthday: dayOnly(DateTime.now().subtract(const Duration(days: 2))),
        name: 'Mai'));
    await mount(t, s, Shell(state: s), size: const Size(320, 568), scale: 1.2);
    final quick = find.byKey(const ValueKey('baby-quick-feeding'));
    await t.scrollUntilVisible(quick, 140,
        scrollable: find.byType(Scrollable).first);
    await t.pumpAndSettle();
    await t.ensureVisible(quick);
    await t.pumpAndSettle();
    expect(quick.hitTestable(), findsOneWidget);
    await t.tap(quick);
    await t.pumpAndSettle();
    await t.tap(find.text('Bú bình'));
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const ValueKey('baby-care-number')), '60');
    await t.tap(find.text('Lưu ghi chép'));
    await t.pumpAndSettle();
    expect(s.babyCareLogs.single.value, 60);
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox.shrink());
    await t.pumpAndSettle();
  });
  testWidgets('all eight languages render postpartum tools on compact screen',
      (t) async {
    final s = await qaState(populated: false);
    await s.confirmBirth(
        BabyProfile(birthday: dayOnly(DateTime.now()), name: 'Mia'));
    await t.binding.setSurfaceSize(const Size(320, 568));
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(320, 568);
    addTearDown(() {
      t.view.resetPhysicalSize();
      t.view.resetDevicePixelRatio();
      return t.binding.setSurfaceSize(null);
    });
    for (final lang in AppLanguage.values) {
      s.language = lang;
      await t.pumpWidget(qaApp(Scaffold(body: PostpartumTools(state: s)),
          english: lang != AppLanguage.vi, scale: 1.2));
      await t.pumpAndSettle();
      expect(t.takeException(), isNull, reason: lang.code);
      if (!lang.hasOriginalContent) {
        expect(lang.translate('Mẹ & bé', 'Mom & baby'), isNot('Mom & baby'));
        expect(lang.translate('Cữ bú', 'Feeding'), isNot('Feeding'));
      }
    }
  });
}
