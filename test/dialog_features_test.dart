import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mama_journey/reminders.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mama_journey/state.dart';
import 'package:mama_journey/theme.dart';
import 'package:mama_journey/sheets.dart';
import 'package:mama_journey/screens/calendar.dart';
import 'package:mama_journey/screens/care.dart';
import 'package:mama_journey/screens/extras.dart';
import 'package:mama_journey/screens/tools.dart';

Future<MamaState> fresh() async {
  SharedPreferences.setMockInitialValues({});
  final s = MamaState(await SharedPreferences.getInstance());
  await s.setProfile('Linh', DateTime.now().add(const Duration(days: 120)));
  return s;
}

Future<void> editor(
    WidgetTester t, Future<void> Function(BuildContext) open) async {
  await t.binding.setSurfaceSize(const Size(390, 844));
  await t.pumpWidget(MaterialApp(
      theme: mamaTheme(),
      home: Scaffold(
          body: Builder(
              builder: (c) => Center(
                  child: FilledButton(
                      onPressed: () => open(c), child: const Text('Open')))))));
  await t.tap(find.text('Open'));
  await t.pumpAndSettle();
  expect(find.byType(MamaSheet), findsOneWidget);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('expense data migration, overwrite, currency and reset', () async {
    final s = await fresh();
    final day = DateTime(2026, 12, 19);
    await s.putExpense(ExpenseRecord(
        id: '1',
        title: 'Visit',
        category: 'care',
        currency: 'VND',
        minorUnits: 400000,
        date: day));
    await s.putExpense(ExpenseRecord(
        id: '1',
        title: 'Visit',
        category: 'care',
        currency: 'VND',
        minorUnits: 500000,
        date: day));
    await s.putExpense(ExpenseRecord(
        id: '2',
        title: 'Baby',
        category: 'baby',
        currency: 'USD',
        minorUnits: 1250,
        date: day));
    final restored = MamaState(await SharedPreferences.getInstance());
    expect(restored.expenses.length, 2);
    expect(restored.expenses.first.minorUnits, 500000);
    expect(
        expenseAmount(restored.expenses.last.minorUnits, 'USD'), '12.50 USD');
    await restored.removeExpense('1');
    expect(restored.expenses.single.id, '2');
    await restored.reset();
    expect(restored.expenses, isEmpty);
  });
  test('currency amount validation is exact', () {
    expect(parseExpenseAmount('12.54', 'USD'), 1254);
    expect(parseExpenseAmount('12,5', 'USD'), 1250);
    expect(parseExpenseAmount('12000', 'VND'), 12000);
    expect(parseExpenseAmount('1.2', 'VND'), isNull);
    expect(parseExpenseAmount('-2', 'USD'), isNull);
    expect(parseExpenseAmount('1e3', 'USD'), isNull);
    expect(parseExpenseAmount('0', 'USD'), isNull);
  });
  testWidgets('log editor saves a valid record', (t) async {
    final s = await fresh();
    await editor(t, (c) => showLogEditor(c, s, DateTime.now()));
    await t.enterText(find.byType(TextFormField).first, 'Bé yêu');
    await t.enterText(find.byType(TextFormField).last, 'Bản ghi hôm nay');
    await t.tap(find.text('Lưu ghi chép'));
    await t.pumpAndSettle();
    expect(s.logs.single.title, 'Bé yêu');
    expect(t.takeException(), isNull);
    await t.binding.setSurfaceSize(null);
  });
  testWidgets('appointment quick-select saves real appointment', (t) async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(ReminderBridge.channel, (_) async => null);
    addTearDown(() => TestDefaultBinaryMessengerBinding
        .instance.defaultBinaryMessenger
        .setMockMethodCallHandler(ReminderBridge.channel, null));
    final s = await fresh();
    await editor(t, (c) => showAppointmentEditor(c, s));
    await t.tap(find.text('Siêu âm'));
    await t.pumpAndSettle();
    await t.tap(find.text('Lưu lịch hẹn'));
    await t.pumpAndSettle();
    expect(s.appointments.single.title, 'Siêu âm');
    expect(t.takeException(), isNull);
    await t.binding.setSurfaceSize(null);
  });
  testWidgets('weight supports edit and retains id', (t) async {
    final s = await fresh();
    await s.upsertLog(LogEntry(
        id: 'w',
        type: 'weight',
        title: '54.0 kg',
        note: '',
        date: DateTime.now()));
    await editor(t, (c) => showWeightEditor(c, s, entry: s.logs.single));
    await t.enterText(find.byType(TextFormField).first, '55.4');
    await t.tap(find.text('Lưu cân nặng'));
    await t.pumpAndSettle();
    expect(s.logs.single.id, 'w');
    expect(s.logs.single.title, '55.4 kg');
    expect(t.takeException(), isNull);
    await t.binding.setSurfaceSize(null);
  });
  testWidgets('new medical record saved, linked to journal', (t) async {
    final s = await fresh();
    await editor(t, (c) => showMedicalEditor(c, s));
    await t.tap(find.text('Xét nghiệm'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextFormField).first, 'Kết quả mẫu');
    await t.tap(find.text('Lưu hồ sơ'));
    await t.pumpAndSettle();
    expect(s.logs.single.type, 'test');
    expect(s.logsOn(DateTime.now()).single.title, 'Kết quả mẫu');
    expect(MamaState(await SharedPreferences.getInstance()).logs.single.type,
        'test');
    expect(t.takeException(), isNull);
    await t.binding.setSurfaceSize(null);
  });
  testWidgets('expense editor saves amount and category', (t) async {
    final s = await fresh();
    await editor(t, (c) => showExpenseEditor(c, s));
    await t.enterText(find.byType(TextFormField).first, '500000');
    await t.tap(find.text('Đồ cho bé'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextFormField).last, 'Tã sơ sinh');
    await t.tap(find.text('Lưu khoản chi'));
    await t.pumpAndSettle();
    expect(s.expenses.single.minorUnits, 500000);
    expect(s.expenses.single.category, 'baby');
    expect(t.takeException(), isNull);
    await t.binding.setSurfaceSize(null);
  });
  testWidgets('vital editor keyboard insets leave save visible', (t) async {
    final s = await fresh();
    await editor(t, (c) => editVital(c, s));
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(390, 844);
    t.view.viewInsets = const FakeViewPadding(bottom: 320);
    await t.pumpAndSettle();
    final save = t.getRect(find.text('Lưu chỉ số'));
    expect(save.bottom, lessThanOrEqualTo(844 - 320));
    expect(t.takeException(), isNull);
    t.view.resetViewInsets();
    t.view.resetPhysicalSize();
    t.view.resetDevicePixelRatio();
    await t.pumpAndSettle();
    await t.binding.setSurfaceSize(null);
  });
}
