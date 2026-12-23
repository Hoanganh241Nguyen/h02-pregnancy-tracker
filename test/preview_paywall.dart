import 'dart:io';
import 'package:flutter/services.dart';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mama_journey/premium.dart';
import 'package:mama_journey/screens/paywall.dart';
import 'package:mama_journey/theme.dart';
import 'qa_fixture.dart';

/// Design fixture only: illustrative prices, never connected to a store.
class _PreviewStore implements PremiumStore {
  @override
  Future<List<PremiumOffer>> loadOffers() async => const [
        PremiumOffer(
            period: PremiumPeriod.yearly,
            productId: 'preview-year',
            formattedPrice: '349.000 ₫',
            billingSummary: 'GIÁ MINH HỌA · KHÔNG THANH TOÁN',
            priceAmountMicros: 349000000000,
            currencyCode: 'VND',
            freeTrialDays: 7),
        PremiumOffer(
            period: PremiumPeriod.monthly,
            productId: 'preview-month',
            formattedPrice: '59.000 ₫',
            billingSummary: 'GIÁ MINH HỌA · KHÔNG THANH TOÁN',
            priceAmountMicros: 59000000000,
            currencyCode: 'VND'),
        PremiumOffer(
            period: PremiumPeriod.lifetime,
            productId: 'preview-life',
            formattedPrice: '799.000 ₫',
            billingSummary: 'GIÁ MINH HỌA · KHÔNG THANH TOÁN'),
      ];
  @override
  Future<PremiumResult> purchase(PremiumOffer offer) async =>
      PremiumResult.unavailable;
  @override
  Future<PremiumResult> restore() async => PremiumResult.unavailable;
}

/// Renders the paywall in every palette to build/paywall_previews.
/// Run: flutter test test/preview_paywall.dart
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    await loadQAFonts();
    // The shared fixture loads only the default icon font; each theme ships
    // its own icon set.
    for (final p
        in MamaPalette.all.where((p) => p.motif != PaletteMotif.none)) {
      final loader = FontLoader('${MamaIcons.fontFamily}_${p.id}');
      loader.addFont(File('assets/fonts/MamaJourneyIcons_${p.id}.ttf')
          .readAsBytes()
          .then(ByteData.sublistView));
      await loader.load();
    }
  });
  testWidgets('render paywall in all palettes', (t) async {
    const size = Size(390, 1500); // tall enough for the whole page
    await t.binding.setSurfaceSize(size);
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = size;
    addTearDown(() {
      MamaPalette.current = MamaPalette.lavenderDream;
      t.view.resetPhysicalSize();
      t.view.resetDevicePixelRatio();
      return t.binding.setSurfaceSize(null);
    });
    final s = await qaState();
    final directory = Directory('build/paywall_previews')
      ..createSync(recursive: true);
    final key = GlobalKey();

    Future<void> snap(String name, Widget page) async {
      await t.pumpWidget(const SizedBox.shrink());
      await t.pumpAndSettle();
      await t.pumpWidget(
          RepaintBoundary(key: key, child: qaApp(page, english: false)));
      await t.pumpAndSettle();
      for (var i = 0; i < 4; i++) {
        await t.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 120)));
        await t.pump();
      }
      await t.pumpAndSettle();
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

    for (final palette in MamaPalette.all) {
      MamaPalette.current = palette;
      await snap('paywall-${palette.id}-store',
          PaywallScreen(state: s, store: _PreviewStore()));
    }
    for (final palette in MamaPalette.all) {
      MamaPalette.current = palette;
      await snap('paywall-${palette.id}-coming-soon', PaywallScreen(state: s));
    }
  });
}
