// Only for rendering QA screenshots. This sample has no ad SDK, no real ad,
// no clickable advertiser assets, and cannot enter the production app.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mama_journey/onboarding_ads.dart';
import 'package:mama_journey/screens/onboarding.dart';
import 'package:mama_journey/state.dart';
import 'package:mama_journey/theme.dart';
import 'qa_fixture.dart';

class _AdLayoutPreview extends StatelessWidget {
  final String label;
  const _AdLayoutPreview(this.label);

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFFFFCFF),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFD3BFE9)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(children: [
              Container(
                decoration: BoxDecoration(
                  color: lavender,
                  borderRadius: BorderRadius.circular(6),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                child: Text('MÔ PHỎNG',
                    style: TextStyle(
                        color: purple,
                        fontSize: 10,
                        fontWeight: FontWeight.w800)),
              ),
              const Spacer(),
              Text('Native • small',
                  style: TextStyle(fontSize: 11, color: muted)),
            ]),
            const SizedBox(height: 10),
            Expanded(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: const Color(0xFFF4EDF9),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Center(
                    child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(MamaIcons.info, color: purple, size: 30),
                    const SizedBox(height: 6),
                    const Text('Vị trí native ads',
                        style: TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Text(label,
                        style: TextStyle(color: muted, fontSize: 12)),
                  ],
                )),
              ),
            ),
            const SizedBox(height: 8),
            Text('Chỉ hiển thị khi quảng cáo tải thành công.',
                style: TextStyle(color: muted, fontSize: 10)),
          ],
        ),
      );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadQAFonts);
  testWidgets('render actual onboarding UI with and without QA ad slots',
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
    SharedPreferences.setMockInitialValues({});
    final s = MamaState(await SharedPreferences.getInstance());
    final ads = OnboardingAdSlots();
    addTearDown(ads.dispose);
    for (final placement in OnboardingNativePlacement.values) {
      ads.setReady(placement, (_) => _AdLayoutPreview(placement.id));
    }
    final dir = Directory('../../onboarding_previews')
      ..createSync(recursive: true);
    final key = GlobalKey();
    await t.pumpWidget(RepaintBoundary(
      key: key,
      child: MaterialApp(
        theme: qaTheme(),
        debugShowCheckedModeBanner: false,
        home: OnboardingFlow(state: s, ads: ads),
      ),
    ));
    await t.pumpAndSettle();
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

    final next = find.byKey(const ValueKey('intro-next'));
    await shot('01-baby');
    await t.tap(next);
    await t.pumpAndSettle();
    await shot('02-tracking-ad');
    ads.clear(OnboardingNativePlacement.tracking);
    await t.pumpAndSettle();
    await shot('02-tracking-no-ad');
    await t.tap(next);
    await t.pumpAndSettle();
    await shot('03-memories-ad');
    ads.clear(OnboardingNativePlacement.memories);
    await t.pumpAndSettle();
    await shot('03-memories-no-ad');
    await t.tap(next);
    await t.pumpAndSettle();
    await shot('04-profile');
    await t.tap(find.text('Tính hoặc nhập ngày dự sinh'));
    await t.pumpAndSettle();
    await shot('05-method');
    final reference = find.byKey(const ValueKey('dating-reference'));
    await t.ensureVisible(reference);
    await t.tap(reference);
    await t.pumpAndSettle();
    await shot('06-date');
    await t.tap(find.byTooltip('Quay lại').last);
    await t.pumpAndSettle();
    final ageMethod = find.byKey(const ValueKey('dating-method-knownAge'));
    await t.ensureVisible(ageMethod);
    await t.tap(ageMethod);
    await t.pumpAndSettle();
    final age = find.byKey(const ValueKey('dating-age-picker'));
    await t.ensureVisible(age);
    await t.tap(age);
    await t.pumpAndSettle();
    await shot('07-age');
    await t.tap(find.text('Xác nhận tuổi thai'));
    await t.pumpAndSettle();
    await shot('08-method-result');
    await t.pumpWidget(const SizedBox.shrink());
  });
}
