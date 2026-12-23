import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mama_journey/main.dart';
import 'package:mama_journey/state.dart';
import 'package:mama_journey/screens/calendar.dart';
import 'package:mama_journey/screens/care.dart';
import 'package:mama_journey/screens/tools.dart';
import 'package:mama_journey/theme.dart';
import 'package:mama_journey/sheets.dart';
import 'qa_fixture.dart';

Future<void> mount(WidgetTester t, Widget page) async {
  const size = Size(390, 844);
  await t.binding.setSurfaceSize(size);
  t.view.devicePixelRatio = 1;
  t.view.physicalSize = size;
  addTearDown(() {
    t.view.resetPhysicalSize();
    t.view.resetDevicePixelRatio();
    return t.binding.setSurfaceSize(null);
  });
  await t.pumpWidget(qaApp(page, english: false));
  await t.pumpAndSettle();
}

Future<void> tap(WidgetTester t, Finder f) async {
  await t.ensureVisible(f);
  await t.pumpAndSettle();
  await t.tap(f);
  await t.pumpAndSettle();
}

Future<void> approve(WidgetTester t) async =>
    tap(t, find.byKey(const ValueKey('mama-confirm-approve')));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadQAFonts);
  testWidgets('QA-01 shell: all five actual tabs navigate and return',
      (t) async {
    final s = await qaState();
    await mount(t, Shell(state: s));
    final titles = ['Lịch thai kỳ', 'Công cụ', 'Kiến thức', 'Cá nhân'];
    for (int i = 1; i < 5; i++) {
      await tap(t, find.byType(NavigationDestination).at(i));
      expect(
          t.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex, i);
      expect(find.text(titles[i - 1]), findsWidgets);
    }
    await tap(t, find.byType(NavigationDestination).first);
    expect(
        t.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex, 0);
    await t.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('QA-02 kicks: goal, count/undo, restore active, save/remove',
      (t) async {
    final s = await qaState(populated: false);
    await mount(t, KickScreen(state: s));
    await tap(t, find.byTooltip('Mục tiêu cá nhân'));
    await tap(t, find.text('15'));
    await tap(t, find.text('Lưu'));
    expect(s.kickGoal, 15);
    final add = find.text('Bé vừa chuyển động');
    await tap(t, add);
    await tap(t, add);
    expect(s.currentKicks.length, 2);
    expect(MamaState(s.prefs).currentKicks.length, 2);
    await tap(t, find.text('Hoàn tác'));
    expect(s.currentKicks.length, 1);
    await tap(t, find.text('Lưu phiên'));
    expect(s.currentKicks, isEmpty);
    expect(MamaState(s.prefs).kickHistory.single.kicks.length, 1);
    // First save offers the daily kick reminder once; decline it.
    expect(find.byKey(const ValueKey('reminder-offer-kick')), findsOneWidget);
    await tap(t, find.text('Để sau'));
    expect(s.reminderTips, contains('kick'));
    expect(s.notificationPrefs.kick, isFalse);
    await t.scrollUntilVisible(find.byTooltip('Xóa'), 200,
        scrollable: find.byType(Scrollable).first);
    await tap(t, find.byTooltip('Xóa'));
    await approve(t);
    expect(MamaState(s.prefs).kickHistory, isEmpty);
    await t.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('QA-03 contractions: start, restore, stop, delete', (t) async {
    final s = await qaState(populated: false);
    await mount(t, ContractionsScreen(state: s));
    await tap(t, find.text('Bắt đầu'));
    final start = s.contractionStart!;
    expect(MamaState(s.prefs).contractionStart, start);
    await t.pump(const Duration(seconds: 3));
    await tap(t, find.text('Kết thúc & lưu'));
    expect(s.contractionStart, isNull);
    expect(MamaState(s.prefs).contractions.single.start, start);
    await t.scrollUntilVisible(find.byTooltip('Xóa'), 200,
        scrollable: find.byType(Scrollable).first);
    await tap(t, find.byTooltip('Xóa'));
    await approve(t);
    expect(MamaState(s.prefs).contractions, isEmpty);
    await t.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('QA-04 bag: reject empty, create baby item, tick, remove',
      (t) async {
    final s = await qaState(populated: false);
    await mount(t, BagScreen(state: s));
    await tap(t, find.text('Thêm vật dụng'));
    expect(
        t
            .widget<PrimaryAction>(find.descendant(
                of: find.byType(MamaSheet),
                matching: find.byType(PrimaryAction)))
            .onPressed,
        isNull);
    await tap(t, find.text('Cho bé').last);
    await t.enterText(find.byType(TextField), 'Túi mẫu QA');
    await t.pumpAndSettle();
    await tap(t, find.text('Thêm vào túi'));
    final e = s.bag.singleWhere((e) => e.vi == 'Túi mẫu QA');
    expect(e.group, 'baby');
    await t.scrollUntilVisible(find.text(e.vi), 250,
        scrollable: find.byType(Scrollable).first);
    final row =
        find.ancestor(of: find.text(e.vi), matching: find.byType(Row)).first;
    await tap(t, find.descendant(of: row, matching: find.byType(Checkbox)));
    expect(
        MamaState(s.prefs).bag.singleWhere((v) => v.id == e.id).done, isTrue);
    await tap(t, find.descendant(of: row, matching: find.byTooltip('Xóa')));
    await approve(t);
    expect(s.bag.any((v) => v.id == e.id), isFalse);
  });

  for (final shopping in [false, true]) {
    testWidgets(
        'QA-05/06 ${shopping ? 'shopping' : 'todo'}: create, toggle, filter and delete',
        (t) async {
      final s = await qaState(populated: false);
      await mount(t, PreparationScreen(state: s, shopping: shopping));
      await tap(t, find.text('Thêm mục'));
      await t.enterText(find.byType(TextField), 'Mục cá nhân QA');
      await t.pumpAndSettle();
      if (shopping) await tap(t, find.text('Cho mẹ').last);
      await tap(t, find.text('Thêm'));
      final e = (shopping ? s.shopping : s.tasks).last;
      expect(e.vi, 'Mục cá nhân QA');
      if (shopping) {
        expect(e.group, 'mom');
      } else {
        expect(e.week, s.currentWeek);
      }
      await t.scrollUntilVisible(find.text(e.vi), 250,
          scrollable: find.byType(Scrollable).first);
      final row =
          find.ancestor(of: find.text(e.vi), matching: find.byType(Row)).first;
      await tap(t, find.descendant(of: row, matching: find.byType(Checkbox)));
      final restored = MamaState(s.prefs);
      expect((shopping ? restored.shopping : restored.tasks).last.done, isTrue);
      await t.scrollUntilVisible(find.text('Đã xong'), -220,
          scrollable: find.byType(Scrollable).first);
      await tap(t, find.text('Đã xong'));
      await t.scrollUntilVisible(find.text(e.vi), 200,
          scrollable: find.byType(Scrollable).first);
      await tap(t, find.descendant(of: row, matching: find.byType(IconButton)));
      await approve(t);
      expect(
          (shopping ? s.shopping : s.tasks).any((v) => v.id == e.id), isFalse);
    });
  }

  testWidgets('QA-07 birth plan edits persist on reopen', (t) async {
    final s = await qaState();
    await mount(t, BirthPlanScreen(state: s));
    await t.enterText(
        find.widgetWithText(TextField, 'Nơi dự kiến sinh'), 'Bệnh viện QA');
    await t.enterText(
        find.widgetWithText(TextField, 'Người đồng hành'), 'Người thân QA');
    await tap(t, find.text('Lưu kế hoạch'));
    final restored = MamaState(s.prefs);
    expect(restored.birthPlan.hospital, 'Bệnh viện QA');
    expect(restored.birthPlan.companion, 'Người thân QA');
    await t.pumpWidget(const SizedBox.shrink());
    await t.pumpWidget(qaApp(BirthPlanScreen(state: restored), english: false));
    await t.pumpAndSettle();
    expect(find.text('Bệnh viện QA'), findsOneWidget);
  });

  testWidgets('QA-08 calendar navigation and journal search / empty state',
      (t) async {
    final s = await qaState();
    await mount(t, wrapTab(CalendarScreen(state: s)));
    final local =
        MaterialLocalizations.of(t.element(find.byType(CalendarScreen)));
    final now = DateTime.now();
    await tap(t, find.byTooltip('Tháng trước'));
    expect(find.text(local.formatMonthYear(DateTime(now.year, now.month - 1))),
        findsOneWidget);
    await tap(t, find.byTooltip('Tháng sau'));
    expect(find.text(local.formatMonthYear(now)), findsOneWidget);
    t.state<ScrollableState>(find.byType(Scrollable).first).position.jumpTo(0);
    await t.pumpAndSettle();
    await t.tap(find.widgetWithText(TextButton, 'Hôm nay'));
    await t.pumpAndSettle();
    await tap(t, find.byTooltip('Tìm trong nhật ký'));
    await t.enterText(find.byType(TextField), 'khoảnh khắc');
    await t.pumpAndSettle();
    expect(find.text('Hôm nay bé đạp nhẹ'), findsOneWidget);
    expect(find.text('1 bản ghi'), findsOneWidget);
    await t.enterText(find.byType(TextField), 'không có kết quả qa xyz');
    await t.pumpAndSettle();
    expect(find.text('Không tìm thấy ghi chép.'), findsOneWidget);
  });

  testWidgets('QA-09 readings reject empty/invalid, then save and restore',
      (t) async {
    final s = await qaState(populated: false);
    await mount(t, VitalsScreen(state: s));
    await tap(t, find.text('Ghi số đo'));
    final fields = find.byType(TextFormField);
    await t.enterText(fields.at(0), '-1');
    await t.enterText(fields.at(1), '72');
    await t.enterText(fields.at(2), '78');
    await tap(
        t,
        find.descendant(
            of: find.byType(MamaSheet), matching: find.byType(PrimaryAction)));
    expect(s.vitals, isEmpty);
    expect(find.byType(MamaSheet), findsOneWidget);
    await t.enterText(fields.at(0), '115');
    await tap(
        t,
        find.descendant(
            of: find.byType(MamaSheet), matching: find.byType(PrimaryAction)));
    expect(MamaState(s.prefs).vitals.single.systolic, 115);
  });
}
