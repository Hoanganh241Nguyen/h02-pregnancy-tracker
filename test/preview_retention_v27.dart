import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mama_journey/main.dart';
import 'package:mama_journey/reminders.dart';
import 'package:mama_journey/state.dart';
import 'qa_fixture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadQAFonts);
  testWidgets('render retention cards from actual Flutter screens', (t) async {
    const size = Size(390, 844);
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = size;
    await t.binding.setSurfaceSize(size);
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    addTearDown(() => t.binding.setSurfaceSize(null));
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
        ReminderBridge.channel, (call) async => true);
    addTearDown(
        () => messenger.setMockMethodCallHandler(ReminderBridge.channel, null));
    final s = await qaState(populated: false);
    final key = GlobalKey();
    final dir = Directory('qa/retention_v27')..createSync(recursive: true);
    await t.pumpWidget(RepaintBoundary(
      key: key,
      child: AnimatedBuilder(
          animation: s,
          builder: (_, __) => qaApp(Shell(state: s), english: false)),
    ));
    Future<void> snap(String name) async {
      await t.pumpAndSettle();
      for (int i = 0; i < 3; i++) {
        await t.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 100)));
        await t.pump();
      }
      expect(t.takeException(), isNull);
      await t.runAsync(() async {
        final boundary =
            key.currentContext!.findRenderObject() as RenderRepaintBoundary;
        final im = await boundary.toImage(pixelRatio: 1.5);
        final bytes = await im.toByteData(format: ui.ImageByteFormat.png);
        await File('${dir.path}/$name.png')
            .writeAsBytes(bytes!.buffer.asUint8List());
        im.dispose();
      });
    }

    final card = find.byKey(const ValueKey('daily-journey-card'));
    await t.scrollUntilVisible(card, 260,
        scrollable: find.byType(Scrollable).first);
    await snap('01-daily-checkin');
    final today = DateTime.now();
    await s.putDaily(DailyRecord(day: dayKey(today), mood: 2));
    await s.putDaily(DailyRecord(
        day: dayKey(DateTime(today.year, today.month, today.day - 2)),
        mood: 3));
    await t.pumpAndSettle();
    final invite = find.byKey(const ValueKey('daily-reminder-invite'));
    await t.scrollUntilVisible(invite, 220,
        scrollable: find.byType(Scrollable).first);
    await snap('02-reminder-invite');
    await t.tap(find.byKey(const ValueKey('daily-reminder-invite-action')));
    await snap('03-reminder-time');
    await t.pumpWidget(const SizedBox.shrink());
    await t.pumpAndSettle();

    await s.confirmBirth(BabyProfile(birthday: dayOnly(today)));
    await t.pumpWidget(RepaintBoundary(
      key: key,
      child: AnimatedBuilder(
          animation: s,
          builder: (_, __) => qaApp(Shell(state: s), english: false)),
    ));
    await t.pumpAndSettle();
    await t.scrollUntilVisible(card, 220,
        scrollable: find.byType(Scrollable).first);
    await snap('04-postpartum-checkin');
    await t.pumpWidget(const SizedBox.shrink());
  });
}
