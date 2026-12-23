import 'package:flutter/material.dart';
import 'package:mama_journey/reminders.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mama_journey/mama_dialogs.dart';
import 'package:mama_journey/sheets.dart';
import 'package:mama_journey/screens/calendar.dart';
import 'package:mama_journey/screens/care.dart';
import 'package:mama_journey/screens/extras.dart';
import 'package:mama_journey/screens/profile.dart';
import 'package:mama_journey/state.dart';
import 'package:mama_journey/theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<MamaState> freshState() async {
  SharedPreferences.setMockInitialValues({});
  final s = MamaState(await SharedPreferences.getInstance());
  await s.setProfile('Linh', datingOffset(DateTime.now(), 120));
  return s;
}

void main() {
  testWidgets('dialog cancel and barrier are safe, explicit deletion approves',
      (t) async {
    await t.binding.setSurfaceSize(const Size(320, 568));
    addTearDown(() => t.binding.setSurfaceSize(null));
    bool? approved;
    await t.pumpWidget(MaterialApp(
        theme: mamaTheme(),
        home: Scaffold(
            body: Builder(
                builder: (c) => Center(
                    child: FilledButton(
                        onPressed: () async {
                          approved = await showMamaConfirm(c,
                              title: 'Xóa mục này?',
                              message: 'Thao tác này không thể hoàn tác.',
                              cancel: 'Hủy',
                              confirm: 'Xóa',
                              art: Clay.diary,
                              subject: 'Mục cần xóa');
                        },
                        child: const Text('Open')))))));
    await t.tap(find.text('Open'));
    await t.pumpAndSettle();
    expect(find.byType(MamaConfirmDialog), findsOneWidget);
    expect(find.text('Mục cần xóa'), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('mama-confirm-cancel')));
    await t.pumpAndSettle();
    expect(approved, false);
    await t.tap(find.text('Open'));
    await t.pumpAndSettle();
    await t.tapAt(const Offset(3, 5));
    await t.pumpAndSettle();
    expect(approved, false);
    await t.tap(find.text('Open'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('mama-confirm-approve')));
    await t.pumpAndSettle();
    expect(approved, true);
    expect(t.takeException(), isNull);
  });

  testWidgets('large text destructive dialog fits a narrow viewport',
      (t) async {
    await t.binding.setSurfaceSize(const Size(320, 568));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(MaterialApp(
        theme: mamaTheme(),
        builder: (c, child) => MediaQuery(
            data: MediaQuery.of(c)
                .copyWith(textScaler: const TextScaler.linear(1.5)),
            child: child!),
        home: Scaffold(
            body: Builder(
                builder: (c) => TextButton(
                    onPressed: () => showMamaConfirm(c,
                        title: 'Xóa toàn bộ dữ liệu?',
                        message:
                            'Hồ sơ, lịch sử và tất cả ghi chép sẽ bị đặt lại. Không thể hoàn tác.',
                        subject: 'Dữ liệu lưu trên thiết bị này',
                        confirm: 'Xóa dữ liệu',
                        cancel: 'Giữ lại',
                        art: Clay.safety),
                    child: const Text('Open'))))));
    await t.tap(find.text('Open'));
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('mama-confirm-approve')), findsOneWidget);
    expect(t.takeException(), isNull);
    await t.tap(find.byKey(const ValueKey('mama-confirm-cancel')));
    await t.pumpAndSettle();
  });

  testWidgets(
      'record action opens editor after close and deletion requires consent',
      (t) async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(ReminderBridge.channel, (_) async => null);
    addTearDown(() => TestDefaultBinaryMessengerBinding
        .instance.defaultBinaryMessenger
        .setMockMethodCallHandler(ReminderBridge.channel, null));
    final s = await freshState();
    final day = dayOnly(DateTime.now());
    final e = LogEntry(
        id: 'a', type: 'diary', title: 'Bản ghi kiểm thử', note: '', date: day);
    await s.upsertLog(e);
    await t.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(MaterialApp(
        theme: mamaTheme(),
        home: Scaffold(
            body: AnimatedBuilder(
                animation: s,
                builder: (c, _) => Column(children: [
                      if (s.logs.isNotEmpty)
                        LogCard(state: s, entry: s.logs.first),
                    ])))));
    final more = find.byTooltip('Tùy chọn ghi chép');
    await t.tap(more);
    await t.pumpAndSettle();
    expect(find.text('Bản ghi kiểm thử'), findsWidgets);
    await t.tap(find.text('Sửa'));
    await t.pumpAndSettle();
    expect(find.text('Sửa ghi chép'), findsOneWidget);
    expect(find.byType(MamaSheet), findsOneWidget);
    await t.tap(find.byTooltip('Close'));
    await t.pumpAndSettle();
    await t.tap(more);
    await t.pumpAndSettle();
    await t.tap(find.text('Xóa'));
    await t.pumpAndSettle();
    expect(find.byType(MamaConfirmDialog), findsOneWidget);
    await t.tap(find.text('Hủy'));
    await t.pumpAndSettle();
    expect(s.logs.length, 1);
    await t.tap(more);
    await t.pumpAndSettle();
    await t.tap(find.text('Xóa'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('mama-confirm-approve')));
    await t.pumpAndSettle();
    expect(s.logs, isEmpty);
    expect(t.takeException(), isNull);
  });

  testWidgets(
      'currency choice is applied only after confirmation inside editor',
      (t) async {
    final s = await freshState();
    await t.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(MaterialApp(
        theme: mamaTheme(),
        home: Scaffold(
            body: Builder(
                builder: (c) => FilledButton(
                    onPressed: () => showExpenseEditor(c, s),
                    child: const Text('Open'))))));
    await t.tap(find.text('Open'));
    await t.pumpAndSettle();
    await t.tap(find.byType(MamaSelectTrigger));
    await t.pumpAndSettle();
    await t.tap(find.text('USD'));
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Close').last);
    await t.pumpAndSettle();
    expect(find.text('VND'), findsOneWidget);
    await t.tap(find.byType(MamaSelectTrigger));
    await t.pumpAndSettle();
    await t.tap(find.text('USD'));
    await t.pumpAndSettle();
    await t.tap(find.text('Áp dụng'));
    await t.pumpAndSettle();
    expect(find.text('USD'), findsOneWidget);
    expect(find.byType(MamaSheet), findsOneWidget);
    await t.enterText(find.byType(TextFormField).first, '12.50');
    final entryTitle = find.byType(TextFormField).at(1);
    await t.ensureVisible(entryTitle);
    await t.enterText(entryTitle, 'Ghi thử USD');
    await t.pumpAndSettle();
    await t.tap(find.text('Lưu khoản chi'));
    await t.pumpAndSettle();
    expect(s.expenses.single.currency, 'USD');
    expect(s.expenses.single.minorUnits, 1250);
    expect(t.takeException(), isNull);
  });

  testWidgets('settings language selection and erase cancellation', (t) async {
    final s = await freshState();
    await t.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(MaterialApp(
        theme: mamaTheme(),
        home: Scaffold(
            body: AnimatedBuilder(
                animation: s, builder: (c, _) => SettingsScreen(state: s)))));
    final lang = find.text('Ngôn ngữ');
    await t.ensureVisible(lang);
    await t.tap(lang);
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('language-en')));
    await t.pumpAndSettle();
    expect(s.english, false);
    await t.tap(find.byKey(const ValueKey('language-confirm')));
    await t.pumpAndSettle();
    expect(s.english, true);
    final erase = find.text('Erase all data');
    await t.ensureVisible(erase);
    await t.tap(erase);
    await t.pumpAndSettle();
    expect(find.byType(MamaConfirmDialog), findsOneWidget);
    await t.tap(find.text('Keep data'));
    await t.pumpAndSettle();
    expect(s.ready, true);
    expect(s.name, 'Linh');
    expect(t.takeException(), isNull);
  });

  testWidgets('journal changing a clean date does not prompt; dirty date does',
      (t) async {
    final s = await freshState();
    final now = dayOnly(DateTime.now());
    await t.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(MaterialApp(
        theme: mamaTheme(), home: DailyHealthScreen(state: s, date: now)));
    final choose = find.byTooltip('Chọn ngày');
    await t.tap(choose);
    await t.pumpAndSettle();
    await t.tap(find.text('Hôm qua'));
    await t.pumpAndSettle();
    await t.tap(find.text('Xác nhận ngày'));
    await t.pumpAndSettle();
    expect(find.byType(MamaConfirmDialog), findsNothing);
    expect(find.text(fmtDate(datingOffset(now, -1))), findsOneWidget);
    // Tap a mood, which dirties the draft.
    final mood = find.text('Tốt');
    await t.ensureVisible(mood);
    await t.tap(mood);
    await t.pumpAndSettle();
    await t.scrollUntilVisible(choose, -280,
        scrollable: find.byType(Scrollable).first);
    await t.tap(choose);
    await t.pumpAndSettle();
    await t.tap(find.text('Hôm nay'));
    await t.pumpAndSettle();
    await t.tap(find.text('Xác nhận ngày'));
    await t.pumpAndSettle();
    expect(find.byType(MamaConfirmDialog), findsOneWidget);
    await t.tap(find.text('Ở lại'));
    await t.pumpAndSettle();
    expect(find.text(fmtDate(datingOffset(now, -1))), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
