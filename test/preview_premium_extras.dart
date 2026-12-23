import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mama_journey/theme.dart';
import 'package:mama_journey/premium.dart';
import 'package:mama_journey/screens/paywall.dart';
import 'package:mama_journey/screens/pregnancy_extras.dart';
import 'package:mama_journey/screens/profile.dart';
import 'qa_fixture.dart';

/// Design fixture only. Never connected to a purchase SDK.
class PreviewStore implements PremiumStore {
  @override
  Future<List<PremiumOffer>> loadOffers() async => const [
        PremiumOffer(
            period: PremiumPeriod.yearly,
            productId: 'preview-year',
            formattedPrice: '399.000 ₫',
            billingSummary: 'GIÁ MINH HỌA · KHÔNG THANH TOÁN'),
        PremiumOffer(
            period: PremiumPeriod.monthly,
            productId: 'preview-month',
            formattedPrice: '59.000 ₫',
            billingSummary: 'GIÁ MINH HỌA · KHÔNG THANH TOÁN'),
      ];
  @override
  Future<PremiumResult> purchase(PremiumOffer offer) async =>
      PremiumResult.unavailable;
  @override
  Future<PremiumResult> restore() async => PremiumResult.unavailable;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadQAFonts);
  testWidgets('render actual premium and extras pages', (t) async {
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
    final directory = Directory('../../premium_previews')
      ..createSync(recursive: true);
    final key = GlobalKey();
    Future<void> mount(Widget page) async {
      await t.pumpWidget(const SizedBox.shrink());
      await t.pumpAndSettle();
      await t.pumpWidget(RepaintBoundary(
          key: key,
          child: qaApp(page,
              english: false, detail: page is! Scaffold && page is! SizedBox)));
      await t.pumpAndSettle();
    }

    Future<void> snap(String name) async {
      await t.pumpAndSettle();
      for (var i = 0; i < 3; i++) {
        await t.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 100)));
        await t.pump();
      }
      expect(t.takeException(), isNull, reason: name);
      await t.runAsync(() async {
        final boundary =
            key.currentContext!.findRenderObject() as RenderRepaintBoundary;
        final image = await boundary.toImage(pixelRatio: 1.5);
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        await File('${directory.path}/$name.png')
            .writeAsBytes(data!.buffer.asUint8List());
        image.dispose();
      });
    }

    await mount(PaywallScreen(state: s, store: PreviewStore()));
    await snap('01-paywall-demo');
    await mount(const SizedBox());
    await mount(PaywallScreen(state: s));
    await snap('02-paywall-live');
    await mount(Scaffold(body: SettingsScreen(state: s)));
    await snap('03-settings');
    await mount(BabyNamesScreen(state: s));
    await snap('04-names');
    await mount(VisitQuestionsScreen(state: s));
    await snap('05-questions');
    await mount(GlucoseScreen(state: s));
    await snap('06-glucose');
    await t.tap(find.byType(PrimaryAction));
    await snap('07-glucose-editor');
    await t.tap(find.byTooltip('Đóng').last);
    await t.pumpAndSettle();
    await mount(CareContactsScreen(state: s));
    await snap('08-contacts');
    await t.tap(find.byType(PrimaryAction));
    await snap('09-contact-editor');
  });
}
