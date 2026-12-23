import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mama_journey/state.dart';
import 'package:mama_journey/theme.dart';
import 'package:mama_journey/screens/calendar.dart';
import 'package:mama_journey/screens/tools.dart';
import 'package:mama_journey/screens/care.dart';
import 'package:mama_journey/screens/extras.dart';

ThemeData previewTheme() {
  final t = mamaTheme();
  return t.copyWith(
      textTheme: t.textTheme.apply(fontFamily: 'PreviewRoboto'),
      primaryTextTheme: t.primaryTextTheme.apply(fontFamily: 'PreviewRoboto'),
      appBarTheme: t.appBarTheme.copyWith(
          titleTextStyle: t.appBarTheme.titleTextStyle
              ?.copyWith(fontFamily: 'PreviewRoboto')));
}

void main() {
  testWidgets('render redesigned sheets and extra features at phone size',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await tester.runAsync(() async {
      final folder =
          '../../toolchain/flutter/bin/cache/artifacts/material_fonts';
      final loader = FontLoader('PreviewRoboto');
      for (final file in [
        'Roboto-Regular.ttf',
        'Roboto-Medium.ttf',
        'Roboto-Bold.ttf',
        'Roboto-Black.ttf'
      ]) {
        loader.addFont(
            File('$folder/$file').readAsBytes().then(ByteData.sublistView));
      }
      await loader.load();
      final icons = FontLoader('MaterialIcons');
      icons.addFont(File('$folder/MaterialIcons-Regular.otf')
          .readAsBytes()
          .then(ByteData.sublistView));
      await icons.load();
      await Directory('../../dialog_previews').create(recursive: true);
    });
    SharedPreferences.setMockInitialValues({});
    final s = MamaState(await SharedPreferences.getInstance());
    await s.setProfile('Linh', DateTime.now().add(const Duration(days: 140)));
    await s.upsertLog(LogEntry(
        id: 'test1',
        type: 'scan',
        title: 'Siêu âm định kỳ',
        note: 'Kết quả mẫu ghi lại từ bác sĩ.',
        date: DateTime.now(),
        location: 'Phòng khám sản'));
    await s.upsertLog(LogEntry(
        id: 'test2',
        type: 'test',
        title: 'Kết quả xét nghiệm',
        note: 'Ghi chú minh họa',
        date: DateTime.now().subtract(const Duration(days: 10)),
        location: 'Phòng khám sản'));
    await s.upsertLog(LogEntry(
        id: 'weight',
        type: 'weight',
        title: '54.2 kg',
        note: '',
        date: DateTime.now()));
    await s.putExpense(ExpenseRecord(
        id: 'e1',
        title: 'Khám thai định kỳ',
        category: 'care',
        currency: 'VND',
        minorUnits: 500000,
        date: DateTime.now()));
    await s.putExpense(ExpenseRecord(
        id: 'e2',
        title: 'Quần áo cho bé',
        category: 'baby',
        currency: 'VND',
        minorUnits: 275000,
        date: DateTime.now()));
    await s.putExpense(ExpenseRecord(
        id: 'e3',
        title: 'Đi lại',
        category: 'travel',
        currency: 'VND',
        minorUnits: 100000,
        date: DateTime.now()));
    Future<void> shot(GlobalKey key, String name) async {
      await tester.pumpAndSettle();
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 150)));
      await tester.pump();
      expect(tester.takeException(), isNull, reason: name);
      await tester.runAsync(() async {
        final r =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final img = await r.toImage(pixelRatio: 1.6);
        final data = await img.toByteData(format: ui.ImageByteFormat.png);
        await File('../../dialog_previews/$name.png')
            .writeAsBytes(data!.buffer.asUint8List());
        img.dispose();
      });
    }

    final pages = <String, Widget>{
      '01-medical': MedicalRecordsScreen(state: s),
      '02-expenses': ExpensesScreen(state: s),
    };
    for (final e in pages.entries) {
      final key = GlobalKey();
      await tester.pumpWidget(RepaintBoundary(
          key: key,
          child: MaterialApp(
              theme: previewTheme(),
              debugShowCheckedModeBanner: false,
              home: e.value)));
      await shot(key, e.key);
    }
    final editors = <String, Future<void> Function(BuildContext)>{
      '03-quick': (c) => showQuickCapture(c, s),
      '04-log': (c) => showLogEditor(c, s, DateTime.now()),
      '05-appointment': (c) => showAppointmentEditor(c, s),
      '06-weight': (c) => showWeightEditor(c, s),
      '07-vital': (c) => editVital(c, s),
      '08-medical-editor': (c) => showMedicalEditor(c, s),
      '09-expense-editor': (c) => showExpenseEditor(c, s),
    };
    for (final e in editors.entries) {
      final key = GlobalKey();
      final page = MedicalRecordsScreen(state: s);
      await tester.pumpWidget(RepaintBoundary(
          key: key,
          child: MaterialApp(
              theme: previewTheme(),
              debugShowCheckedModeBanner: false,
              home: Scaffold(
                  body: Builder(
                      builder: (c) => Stack(children: [
                            Positioned.fill(child: page),
                            Positioned(
                                top: 8,
                                right: 12,
                                child: TextButton(
                                    onPressed: () => e.value(c),
                                    child: const Text('Preview'))),
                          ]))))));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Preview'));
      await shot(key, e.key);
      final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
      nav.pop();
      await tester.pumpAndSettle();
    }
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.binding.setSurfaceSize(null);
  }, timeout: const Timeout(Duration(minutes: 2)));
}
