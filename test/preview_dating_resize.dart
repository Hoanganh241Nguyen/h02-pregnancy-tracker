// Records actual Flutter render frames; no simulated UI transition.
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mama_journey/screens/onboarding.dart';
import 'package:mama_journey/state.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'qa_fixture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadQAFonts);
  testWidgets('record rendered dating-sheet height transition at 30fps',
      (t) async {
    await t.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => t.binding.setSurfaceSize(null));
    SharedPreferences.setMockInitialValues({});
    final s = MamaState(await SharedPreferences.getInstance());
    await s.markOnboardingIntroSeen();
    final key = GlobalKey();
    final dir = Directory('../../dating_resize_frames')
      ..createSync(recursive: true);
    var frame = 0;
    await t.pumpWidget(RepaintBoundary(
      key: key,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: qaTheme(),
        home: OnboardingFlow(state: s),
      ),
    ));
    await t.pumpAndSettle();
    await t.tap(find.text('Tính hoặc nhập ngày dự sinh'));
    await t.pumpAndSettle();
    await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)));
    await t.pumpAndSettle();
    Future<void> capture({int repeat = 1}) async {
      expect(t.takeException(), isNull);
      await t.runAsync(() async {
        final rb =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final img = await rb.toImage(pixelRatio: 1.5);
        final bytes = (await img.toByteData(format: ui.ImageByteFormat.png))!
            .buffer
            .asUint8List();
        for (int i = 0; i < repeat; i++) {
          File('${dir.path}/${(frame++).toString().padLeft(4, '0')}.png')
              .writeAsBytesSync(bytes);
        }
        img.dispose();
      });
    }

    await capture(repeat: 20);
    for (final method in [
      PregnancyDatingMethod.dueDate,
      PregnancyDatingMethod.lastPeriod,
      PregnancyDatingMethod.conception,
      PregnancyDatingMethod.knownAge,
      PregnancyDatingMethod.lastPeriod,
    ]) {
      await t.tap(find.byKey(ValueKey('dating-method-${method.name}')));
      await t.pump();
      await capture();
      // 9 × 33.3ms covers the entire 280ms ease curve.
      for (int i = 0; i < 10; i++) {
        await t.pump(const Duration(microseconds: 33333));
        await capture();
      }
      await t.pumpAndSettle();
      await capture(repeat: 14);
    }
    await t.pumpWidget(const SizedBox.shrink());
  });
}
