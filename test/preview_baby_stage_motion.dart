// Capture the actual WeekScreen, including the original layout and its
// articulated image, at deterministic 30fps. No simulated app screenshot.
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mama_journey/screens/insights.dart';
import 'package:mama_journey/baby_stage_motion.dart';
import 'qa_fixture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadQAFonts);
  testWidgets('render a real 4.8-second weekly baby animation with rest',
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
    final key = GlobalKey();
    final dir = Directory('../../baby_motion_frames')
      ..createSync(recursive: true);
    await t.pumpWidget(RepaintBoundary(
      key: key,
      child: qaApp(WeekScreen(state: s, initial: 20), english: false),
    ));
    for (int i = 0; i < 3; i++) {
      await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 100)));
      await t.pump();
    }
    final hero = find.byType(BabyStageMotion);
    expect(hero, findsOneWidget);
    debugPrint('hero rectangle: ${t.getRect(hero)}');
    Future<void> capture(int frame) async {
      expect(t.takeException(), isNull);
      await t.runAsync(() async {
        final rb =
            key.currentContext!.findRenderObject() as RenderRepaintBoundary;
        final image = await rb.toImage(pixelRatio: 2);
        final data = (await image.toByteData(format: ui.ImageByteFormat.png))!;
        await File('${dir.path}/${frame.toString().padLeft(4, '0')}.png')
            .writeAsBytes(data.buffer.asUint8List());
        image.dispose();
      });
    }

    // Start at a rest frame, then record the entire motion plus 0.8s at rest.
    for (int i = 0; i < 169; i++) {
      await capture(i);
      await t.pump(const Duration(microseconds: 33333));
    }
    await t.pumpWidget(const SizedBox.shrink());
  });
}
