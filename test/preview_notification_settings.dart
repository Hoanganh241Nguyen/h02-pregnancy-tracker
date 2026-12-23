import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mama_journey/onboarding_ads.dart';
import 'package:mama_journey/reminders.dart';
import 'package:mama_journey/screens/home.dart';
import 'package:mama_journey/theme.dart';
import 'qa_fixture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadQAFonts);
  testWidgets('render settings with and without a native slot', (t) async {
    const size = Size(390, 844);
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = size;
    await t.binding.setSurfaceSize(size);
    addTearDown(() {
      t.view.resetPhysicalSize();
      t.view.resetDevicePixelRatio();
      return t.binding.setSurfaceSize(null);
    });
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(ReminderBridge.channel, (call) async => true);
    addTearDown(() => TestDefaultBinaryMessengerBinding
        .instance.defaultBinaryMessenger
        .setMockMethodCallHandler(ReminderBridge.channel, null));
    final ads = OnboardingAdSlots();
    addTearDown(ads.dispose);
    final s = await qaState();
    final key = GlobalKey();
    final dir = Directory('../../notification_previews')
      ..createSync(recursive: true);
    await t.pumpWidget(RepaintBoundary(
        key: key,
        child: qaApp(
            Scaffold(
                body: HomeScreen(
                    state: s,
                    onCalendar: () {},
                    onTools: () {},
                    onInsights: () {},
                    notificationAds: ads)),
            english: false)));
    await t.pumpAndSettle();
    Future<void> snap(String filename) async {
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
        final d = await im.toByteData(format: ui.ImageByteFormat.png);
        await File('${dir.path}/$filename.png')
            .writeAsBytes(d!.buffer.asUint8List());
        im.dispose();
      });
    }

    await t.tap(find.byKey(const ValueKey('home-notification-settings')));
    await snap('01-no-ads');
    ads.setReady(
        OnboardingNativePlacement.notificationSettings,
        (_) => SoftCard(
            padding: const EdgeInsets.all(14),
            child:
                Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Container(
                  padding:
                      const EdgeInsets.symmetric(vertical: 5, horizontal: 10),
                  decoration: BoxDecoration(
                      color: lavender, borderRadius: BorderRadius.circular(12)),
                  child: Text('MINH HỌA',
                      style: TextStyle(
                          color: purple,
                          fontWeight: FontWeight.w800,
                          fontSize: 12))),
              const SizedBox(height: 12),
              Icon(Icons.ad_units_rounded, color: purple, size: 32),
              const SizedBox(height: 10),
              const Text('Native ad',
                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
              Text('native_notification_settings',
                  style: TextStyle(color: muted, fontSize: 11)),
              const SizedBox(height: 6),
              Text('Không phải quảng cáo thật',
                  style: TextStyle(color: muted, fontSize: 12)),
            ])));
    await snap('02-ad-slot');
    ads.clear(OnboardingNativePlacement.notificationSettings);
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('notification-daily')));
    await snap('03-daily-time');
  });
}
