// Actual Flutter screenshot test, not a design mockup.
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mama_journey/guide_data.dart';
import 'package:mama_journey/screens/insights.dart';
import 'package:mama_journey/screens/medical_disclaimer.dart';
import 'package:mama_journey/screens/profile.dart';
import 'package:mama_journey/main.dart';
import 'qa_fixture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadQAFonts);
  testWidgets('render article library, reader, filters, and legal notice',
      (t) async {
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
    final dir = Directory('../../article_previews')
      ..createSync(recursive: true);
    final key = GlobalKey();
    Future<void> mount(Widget page, {bool detail = true}) async {
      await t.pumpWidget(const SizedBox.shrink());
      await t.pumpWidget(RepaintBoundary(
          key: key, child: qaApp(page, english: false, detail: detail)));
      await t.pumpAndSettle();
    }

    Future<void> shot(String name) async {
      for (int i = 0; i < 3; i++) {
        await t.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 130)));
        await t.pump();
      }
      expect(t.takeException(), isNull, reason: name);
      await t.runAsync(() async {
        final r =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final img = await r.toImage(pixelRatio: 1.5);
        final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
        File('${dir.path}/$name.png')
            .writeAsBytesSync(bytes!.buffer.asUint8List());
        img.dispose();
      });
    }

    await mount(Shell(state: s), detail: false);
    await t.tap(find.byType(NavigationDestination).at(3));
    await t.pumpAndSettle();
    await shot('library');
    await t.tap(find.text('Mọi chủ đề'));
    await t.pumpAndSettle();
    await shot('topics');
    await t.tap(find.text('Dinh dưỡng').last);
    await t.pumpAndSettle();
    await t.tap(find.text('Áp dụng'));
    await t.pumpAndSettle();
    await shot('nutrition');
    await mount(ArticleScreen(
        state: s,
        article: guideArticles.firstWhere((a) => a.id == 'safe_food')));
    await shot('article');
    await t.drag(find.byType(ListView).first, const Offset(0, -470));
    await t.pumpAndSettle();
    await shot('article-content');
    await mount(ArticleScreen(
        state: s,
        article: guideArticles.firstWhere((a) => a.id == 'blood_pressure')));
    await shot('urgent-article');
    await mount(MedicalDisclaimerScreen(state: s));
    await shot('disclaimer');
    await t.drag(find.byType(ListView).first, const Offset(0, -620));
    await t.pumpAndSettle();
    await shot('disclaimer-more');
    await mount(Scaffold(body: SettingsScreen(state: s)), detail: false);
    await t.scrollUntilVisible(
        find.text('Miễn trừ trách nhiệm y tế').hitTestable(), 280,
        scrollable: find.byType(Scrollable).first);
    await t.pumpAndSettle();
    await shot('settings');
    await mount(ProfileScreen(state: s, onboarding: true), detail: false);
    await t.scrollUntilVisible(
        find.text('Bắt đầu hành trình').hitTestable(), 300,
        scrollable: find.byType(Scrollable).first);
    await t.pumpAndSettle();
    await shot('onboarding');
    await t.pumpWidget(const SizedBox.shrink());
  });
}
