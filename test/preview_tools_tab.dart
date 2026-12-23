// Manual render of the full Tools tab; not part of the regular suite.
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mama_journey/screens/tools.dart';
import 'qa_fixture.dart';

const _out = String.fromEnvironment('OUT_DIR');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadQAFonts);
  testWidgets('render the whole Tools tab', (t) async {
    const size = Size(390, 2300);
    await t.binding.setSurfaceSize(size);
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = size;
    for (final populated in [true, false]) {
      final s = await qaState(populated: populated);
      final key = GlobalKey();
      await t.pumpWidget(const SizedBox.shrink());
      await t.pumpWidget(RepaintBoundary(
          key: key, child: qaApp(wrapTab(ToolsScreen(state: s)), english: false)));
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      await t.runAsync(() async {
        final r = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final img = await r.toImage(pixelRatio: 1.5);
        final b = await img.toByteData(format: ui.ImageByteFormat.png);
        await File('$_out/tools_${populated ? 'data' : 'empty'}.png')
            .writeAsBytes(b!.buffer.asUint8List());
        img.dispose();
      });
    }
  });
}
