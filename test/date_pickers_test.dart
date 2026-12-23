import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mama_journey/reminders.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mama_journey/date_pickers.dart';
import 'package:mama_journey/theme.dart';
import 'package:mama_journey/state.dart';
import 'package:mama_journey/screens/care.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('custom date calendar respects bounds, month and confirm',
      (t) async {
    await t.binding.setSurfaceSize(const Size(390, 844));
    DateTime? result;
    await t.pumpWidget(MaterialApp(
        theme: mamaTheme(),
        home: Scaffold(
            body: Builder(
                builder: (c) => FilledButton(
                    onPressed: () async {
                      result = await showMamaDatePicker(
                          context: c,
                          initialDate: DateTime(2026, 12, 20),
                          firstDate: DateTime(2026, 12, 10),
                          lastDate: DateTime(2027, 2, 12),
                          today: DateTime(2026, 12, 20),
                          english: false);
                    },
                    child: const Text('Open'))))));
    await t.tap(find.text('Open'));
    await t.pumpAndSettle();
    expect(find.byType(MamaDateSheet), findsOneWidget);
    expect(find.text('20 tháng 12, 2026'), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('date-2026-12-09')));
    await t.pumpAndSettle();
    expect(find.text('20 tháng 12, 2026'), findsOneWidget);
    await t.tap(find.byTooltip('Tháng sau'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('date-2027-01-08')));
    await t.pumpAndSettle();
    expect(find.text('8 tháng 1, 2027'), findsOneWidget);
    await t.tap(find.text('Xác nhận ngày'));
    await t.pumpAndSettle();
    expect(result, DateTime(2027, 1, 8));
    expect(t.takeException(), isNull);
    await t.binding.setSurfaceSize(null);
  });

  testWidgets('year and month shortcuts work on narrow screen; cancel is safe',
      (t) async {
    await t.binding.setSurfaceSize(const Size(320, 568));
    DateTime? result = DateTime(1999);
    await t.pumpWidget(MaterialApp(
        theme: mamaTheme(),
        home: Scaffold(
            body: Builder(
                builder: (c) => FilledButton(
                    onPressed: () async {
                      result = await showMamaDatePicker(
                          context: c,
                          initialDate: DateTime(2026, 12, 31),
                          firstDate: DateTime(1900),
                          lastDate: DateTime(2100, 12, 31),
                          english: true,
                          today: DateTime(2026, 12, 20));
                    },
                    child: const Text('Open'))))));
    await t.tap(find.text('Open'));
    await t.pumpAndSettle();
    await t.ensureVisible(find.byKey(const ValueKey('date-year-selector')));
    await t.tap(find.byKey(const ValueKey('date-year-selector')));
    await t.pumpAndSettle();
    await t.ensureVisible(find.byKey(const ValueKey('year-2027')));
    await t.tap(find.byKey(const ValueKey('year-2027')));
    await t.pumpAndSettle();
    await t.ensureVisible(find.byKey(const ValueKey('month-2')));
    await t.tap(find.byKey(const ValueKey('month-2')));
    await t.pumpAndSettle();
    await t.ensureVisible(find.byKey(const ValueKey('date-2027-02-28')));
    await t.tap(find.byKey(const ValueKey('date-2027-02-28')));
    await t.pumpAndSettle();
    expect(find.text('February 28, 2027'), findsOneWidget);
    await t.ensureVisible(find.byTooltip('Cancel'));
    await t.tap(find.byTooltip('Cancel'));
    await t.pumpAndSettle();
    expect(result, isNull);
    expect(t.takeException(), isNull);
    await t.binding.setSurfaceSize(null);
  });

  testWidgets(
      'appointment uses custom date and custom hour picker in nested editor',
      (t) async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(ReminderBridge.channel, (_) async => null);
    addTearDown(() => TestDefaultBinaryMessengerBinding
        .instance.defaultBinaryMessenger
        .setMockMethodCallHandler(ReminderBridge.channel, null));
    SharedPreferences.setMockInitialValues({});
    final s = MamaState(await SharedPreferences.getInstance());
    await s.setProfile('Linh', DateTime.now().add(const Duration(days: 140)));
    await t.binding.setSurfaceSize(const Size(390, 844));
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    await t.pumpWidget(MaterialApp(
        theme: mamaTheme(),
        home: Scaffold(
            body: Builder(
                builder: (c) => FilledButton(
                    onPressed: () => showAppointmentEditor(c, s,
                        initialDate: DateTime(tomorrow.year, tomorrow.month,
                            tomorrow.day, 9, 30)),
                    child: const Text('Open'))))));
    await t.tap(find.text('Open'));
    await t.pumpAndSettle();
    await t.tap(find.text('Khám thai'));
    await t.pumpAndSettle();
    await t.ensureVisible(find.text('Ngày khám'));
    await t.tap(find.text('Ngày khám'));
    await t.pumpAndSettle();
    expect(find.byType(MamaDateSheet), findsOneWidget);
    await t.tap(find.text('Hôm nay'));
    await t.pumpAndSettle();
    await t.tap(find.text('Xác nhận ngày'));
    await t.pumpAndSettle();
    await t.ensureVisible(find.text('Giờ khám'));
    await t.tap(find.text('Giờ khám'));
    await t.pumpAndSettle();
    expect(find.text('09:30'), findsWidgets);
    await t.tap(find.text('Xác nhận giờ'));
    await t.pumpAndSettle();
    await t.tap(find.text('Lưu lịch hẹn'));
    await t.pumpAndSettle();
    expect(s.appointments.single.date.hour, 9);
    expect(s.appointments.single.date.minute, 30);
    expect(dayOnly(s.appointments.single.date), dayOnly(DateTime.now()));
    expect(t.takeException(), isNull);
    await t.binding.setSurfaceSize(null);
  });
}
