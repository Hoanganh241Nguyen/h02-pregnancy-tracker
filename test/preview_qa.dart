// Manual QA screenshot generation; not a mockup.
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mama_journey/main.dart';
import 'package:mama_journey/theme.dart';
import 'package:mama_journey/mama_dialogs.dart';
import 'package:mama_journey/date_pickers.dart';
import 'package:mama_journey/screens/calendar.dart';
import 'package:mama_journey/screens/care.dart';
import 'package:mama_journey/screens/extras.dart';
import 'package:mama_journey/screens/tools.dart';
import 'package:mama_journey/screens/routines.dart';
import 'package:mama_journey/screens/pregnancy_dating_sheet.dart';
import 'qa_fixture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadQAFonts);
  testWidgets('render real tabs, all tools and shared forms', (t) async {
    const size = Size(390, 844);
    await t.binding.setSurfaceSize(size);
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = size;
    addTearDown(() {
      t.view.resetPhysicalSize();
      t.view.resetDevicePixelRatio();
      return t.binding.setSurfaceSize(null);
    });
    final s = await qaState();
    final dir = Directory('../../qa_previews');
    await t.runAsync(() => dir.create(recursive: true));
    final key = GlobalKey();
    Future<void> mount(Widget page, {bool detail = false}) async {
      await t.pumpWidget(const SizedBox.shrink());
      await t.pumpWidget(RepaintBoundary(
          key: key, child: qaApp(page, english: false, detail: detail)));
      await t.pumpAndSettle();
    }

    Future<void> shot(String name) async {
      await t.pumpAndSettle();
      await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 180)));
      await t.pump();
      expect(t.takeException(), isNull, reason: name);
      await t.runAsync(() async {
        final r =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final img = await r.toImage(pixelRatio: 1.5);
        final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
        await File('${dir.path}/$name.png')
            .writeAsBytes(bytes!.buffer.asUint8List());
        img.dispose();
      });
    }

    await mount(Shell(state: s));
    final tabs = ['home', 'calendar', 'tools', 'insights', 'settings'];
    for (int i = 0; i < tabs.length; i++) {
      if (i > 0) await t.tap(find.byType(NavigationDestination).at(i));
      await shot(tabs[i]);
    }
    for (final entry in qaScreens.where((e) => !tabs.contains(e.name))) {
      await mount(entry.page(s), detail: true);
      await shot(entry.name);
    }
    final editors = <String, Future<dynamic> Function(BuildContext)>{
      'date-picker': (c) => showMamaDatePicker(
          context: c,
          initialDate: DateTime.now(),
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
          english: false),
      'time-picker': (c) => showMamaTimePicker(
          context: c,
          initialTime: const TimeOfDay(hour: 9, minute: 30),
          english: false),
      'dating': (c) =>
          showPregnancyDatingSheet(c, s, initial: s.pregnancyDating),
      'record-actions': (c) => showMamaActions<String>(c,
              title: 'Tùy chọn ghi chép',
              subject: 'Hôm nay bé đạp nhẹ',
              close: 'Đóng',
              art: Clay.diary,
              actions: [
                MamaAction('edit', 'Sửa', MamaIcons.edit),
                MamaAction('copy', 'Sao chép', MamaIcons.copy),
                MamaAction('delete', 'Xóa', MamaIcons.delete,
                    destructive: true),
              ]),
      'quick': (c) => showQuickCapture(c, s),
      'log-editor': (c) => showLogEditor(c, s, DateTime.now()),
      'appointment-editor': (c) => showAppointmentEditor(c, s),
      'weight-editor': (c) => showWeightEditor(c, s),
      'vital-editor': (c) => editVital(c, s),
      'medical-editor': (c) => showMedicalEditor(c, s),
      'expense-editor': (c) => showExpenseEditor(c, s),
      'routine-editor': (c) => showRoutineEditor(c, s),
      'age-picker': (c) =>
          showMamaAgePicker(c, s, initialWeeks: 11, initialDays: 4),
      'currency-picker': (c) => showCurrencyPicker(c, s, 'VND'),
      'confirm': (c) => showMamaConfirm(c,
          title: 'Xóa ghi chép này?',
          message: 'Ghi chép sẽ được xóa khỏi nhật ký của mẹ.',
          confirm: 'Xóa',
          cancel: 'Hủy',
          subject: 'Hôm nay bé đạp nhẹ',
          art: Clay.diary,
          destructive: true),
    };
    for (final e in editors.entries) {
      final page = qaScreens.firstWhere((q) => q.name == 'home').page(s);
      late BuildContext opener;
      await mount(Builder(builder: (c) {
        opener = c;
        return page;
      }));
      e.value(opener);
      await shot('dialog-${e.key}');
      t.state<NavigatorState>(find.byType(Navigator).first).pop();
      await t.pumpAndSettle();
    }
    await mount(Shell(state: s));
    await t.tap(find.byType(NavigationDestination).last);
    await t.pumpAndSettle();
    await t.tap(find.text('Ngôn ngữ'));
    await shot('dialog-language');
    t.state<NavigatorState>(find.byType(Navigator).first).pop();
    await t.pumpAndSettle();
    await t.pumpWidget(const SizedBox.shrink());
  }, timeout: const Timeout(Duration(minutes: 4)));
}
