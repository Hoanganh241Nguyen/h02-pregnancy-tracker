import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mama_journey/main.dart';
import 'package:mama_journey/screens/due_date_fireworks.dart';
import 'package:mama_journey/state.dart';
import 'qa_fixture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadQAFonts);
  testWidgets('capture actual milestone with fireworks from Flutter frames',
      (t) async {
    const size = Size(390, 844);
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = size;
    await t.binding.setSurfaceSize(size);
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    addTearDown(() => t.binding.setSurfaceSize(null));
    final s = await qaState(populated: false);
    await s.setProfile('Linh', dayOnly(DateTime.now()));
    final key = GlobalKey();
    final dir = Directory('qa/fireworks_v271/frames')
      ..createSync(recursive: true);
    await t.pumpWidget(RepaintBoundary(
        key: key,
        child: AnimatedBuilder(
            animation: s,
            builder: (_, __) => qaApp(Shell(state: s), english: false))));
    // Decode the real clay assets without advancing the fake animation clock.
    for (var i = 0; i < 4; i++) {
      await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 100)));
      await t.pump();
    }
    expect(find.byType(DueDateFireworks), findsOneWidget);
    await t.pump(const Duration(milliseconds: 300));
    for (var i = 0; i < 42; i++) {
      await t.pump(const Duration(milliseconds: 90));
      expect(t.takeException(), isNull);
      await t.runAsync(() async {
        final boundary =
            key.currentContext!.findRenderObject() as RenderRepaintBoundary;
        final im = await boundary.toImage(pixelRatio: 1.4);
        final bytes = await im.toByteData(format: ui.ImageByteFormat.png);
        await File('${dir.path}/frame_${i.toString().padLeft(3, '0')}.png')
            .writeAsBytes(bytes!.buffer.asUint8List());
        im.dispose();
      });
    }
    await t.pumpAndSettle();
    await t.pumpWidget(const SizedBox.shrink());
  });
}
