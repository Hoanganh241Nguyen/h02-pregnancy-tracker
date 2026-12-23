import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mama_journey/theme.dart';
import 'package:mama_journey/state.dart';
import 'package:mama_journey/screens/care.dart';
import 'package:mama_journey/screens/routines.dart';

void main() {
  testWidgets('render date, month, year, time, routine and report screens',
      (t) async {
    await t.binding.setSurfaceSize(const Size(390, 844));
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(390, 844);
    await t.runAsync(() async {
      final sdk =
          Platform.environment['FLUTTER_ROOT'] ?? '../../toolchain/flutter';
      final dir = '$sdk/bin/cache/artifacts/material_fonts';
      final text = FontLoader('PreviewRoboto');
      for (final weight in ['Regular', 'Medium', 'Bold', 'Black']) {
        text.addFont(File('$dir/Roboto-$weight.ttf')
            .readAsBytes()
            .then(ByteData.sublistView));
      }
      await text.load();
      final emojiFile =
          File('/usr/share/fonts/truetype/noto/NotoColorEmoji.ttf');
      if (await emojiFile.exists()) {
        final emoji = FontLoader('PreviewEmoji');
        emoji.addFont(emojiFile.readAsBytes().then(ByteData.sublistView));
        await emoji.load();
      }
      final icons = FontLoader(MamaIcons.fontFamily);
      icons.addFont(File('assets/fonts/MamaJourneyIcons.ttf')
          .readAsBytes()
          .then(ByteData.sublistView));
      await icons.load();
      final material = FontLoader('MaterialIcons');
      material.addFont(File('$dir/MaterialIcons-Regular.otf')
          .readAsBytes()
          .then(ByteData.sublistView));
      await material.load();
      await Directory('../../picker_routine_previews').create(recursive: true);
    });
    SharedPreferences.setMockInitialValues({});
    final s = MamaState(await SharedPreferences.getInstance());
    final now = dayOnly(DateTime.now());
    await s.setProfile('Linh', DateTime(now.year, now.month, now.day + 140));
    for (int i = 0; i < 12; i++) {
      final d = DateTime(now.year, now.month, now.day - i);
      if (i % 4 == 0 && i > 0) continue;
      await s.putDaily(DailyRecord(
          day: dayKey(d),
          mood: (i % 4) + 1,
          waterMl: 1200 + (i % 5) * 180,
          sleepHours: 6 + (i % 3),
          activityMinutes: 15 + i % 4 * 5,
          symptoms: i % 3 == 0 ? {'fatigue': 1, 'back': 2} : {},
          note: 'Ghi chép minh họa'));
    }
    for (final r in [
      RoutineRecord(
          id: '1',
          title: 'Đi bộ cùng gia đình',
          category: 'activity',
          startDay: dayKey(now),
          minuteOfDay: 450,
          weekdays: [1, 2, 3, 4, 5, 6, 7]),
      RoutineRecord(
          id: '2',
          title: 'Đọc sách & nghỉ ngơi',
          category: 'rest',
          startDay: dayKey(now),
          minuteOfDay: 780,
          weekdays: [1, 2, 3, 4, 5, 6, 7]),
      RoutineRecord(
          id: '3',
          title: 'Chuẩn bị câu hỏi khám thai',
          category: 'personal',
          startDay: dayKey(now),
          minuteOfDay: 1080,
          weekdays: [1, 2, 3, 4, 5, 6, 7]),
    ]) {
      await s.putRoutine(r);
    }
    await s.toggleRoutine('1', now);
    final key = GlobalKey();
    final base = mamaTheme();
    final theme = base.copyWith(
        textTheme: base.textTheme.apply(
            fontFamily: 'PreviewRoboto', fontFamilyFallback: ['PreviewEmoji']),
        chipTheme: base.chipTheme.copyWith(
            labelStyle: base.chipTheme.labelStyle
                ?.copyWith(fontFamily: 'PreviewRoboto')),
        floatingActionButtonTheme: base.floatingActionButtonTheme.copyWith(
            extendedTextStyle: const TextStyle(fontFamily: 'PreviewRoboto')),
        appBarTheme: base.appBarTheme.copyWith(
            titleTextStyle: TextStyle(
                fontFamily: 'PreviewRoboto',
                fontWeight: FontWeight.w800,
                color: ink,
                fontSize: 21)));
    Future<void> show(Widget w) async {
      await t.pumpWidget(RepaintBoundary(
          key: key,
          child: MaterialApp(
              theme: theme, debugShowCheckedModeBanner: false, home: w)));
      await t.pumpAndSettle();
    }

    Future<void> shot(String n) async {
      await t.pumpAndSettle();
      await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 100)));
      await t.pump();
      expect(t.takeException(), isNull, reason: n);
      await t.runAsync(() async {
        final boundary =
            key.currentContext!.findRenderObject() as RenderRepaintBoundary;
        final im = await boundary.toImage(pixelRatio: 1.65);
        final bytes = await im.toByteData(format: ui.ImageByteFormat.png);
        await File('../../picker_routine_previews/$n.png')
            .writeAsBytes(bytes!.buffer.asUint8List());
        im.dispose();
      });
    }

    await show(Scaffold(
        body: Builder(
            builder: (c) => Center(
                child: FilledButton(
                    onPressed: () => showAppointmentEditor(c, s,
                        initialDate:
                            DateTime(now.year, now.month, now.day + 3, 9, 30)),
                    child: const Text('Thêm lịch khám'))))));
    await t.tap(find.text('Thêm lịch khám'));
    await t.pumpAndSettle();
    await t.tap(find.text('Khám thai'));
    await t.pumpAndSettle();
    await t.ensureVisible(find.text('Ngày khám'));
    await t.tap(find.text('Ngày khám'));
    await shot('01-date');
    await t.tap(find.byKey(const ValueKey('date-month-selector')));
    await shot('02-month');
    await t.tap(find.byKey(const ValueKey('date-year-selector')));
    await shot('03-year');
    await t.tap(find.byTooltip('Hủy'));
    await t.pumpAndSettle();
    await t.ensureVisible(find.text('Giờ khám'));
    await t.tap(find.text('Giờ khám'));
    await shot('04-time');
    await t.tap(find.text('Xác nhận giờ'));
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Close'));
    await t.pumpAndSettle();
    await show(RoutinesScreen(state: s));
    await shot('05-routines');
    await t.tap(find.text('Thêm lịch'));
    await shot('06-routine-editor');
    await t.tap(find.byTooltip('Close'));
    await t.pumpAndSettle();
    await show(HealthHistoryScreen(state: s));
    await t.tap(find.text('30 ngày'));
    await shot('07-health-report');
    await t.drag(find.byType(ListView), const Offset(0, -620));
    await shot('08-health-charts');
    await t.pumpWidget(const SizedBox.shrink());
    t.view.resetPhysicalSize();
    t.view.resetDevicePixelRatio();
    await t.binding.setSurfaceSize(null);
  }, timeout: const Timeout(Duration(minutes: 2)));
}
