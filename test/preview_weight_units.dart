import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mama_journey/screens/tools.dart';
import 'package:mama_journey/state.dart';
import 'qa_fixture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadQAFonts);
  testWidgets('render weight editor and converted history', (t) async {
    const size = Size(390, 844);
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = size;
    await t.binding.setSurfaceSize(size);
    addTearDown(() {
      t.view.resetPhysicalSize();
      t.view.resetDevicePixelRatio();
      return t.binding.setSurfaceSize(null);
    });
    final s = await qaState();
    final key = GlobalKey();
    final dir = Directory('../../weight_previews')..createSync(recursive: true);
    await t.pumpWidget(RepaintBoundary(
        key: key,
        child: qaApp(WeightScreen(state: s), english: false, detail: true)));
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
        final data = await im.toByteData(format: ui.ImageByteFormat.png);
        await File('${dir.path}/$filename.png')
            .writeAsBytes(data!.buffer.asUint8List());
        im.dispose();
      });
    }

    await t.tap(find.text('Ghi cân nặng'));
    await t.pumpAndSettle();
    await t.tap(find.text('Dùng số đo gần nhất'));
    await snap('01-editor-kg');
    await t.tap(find.byKey(const ValueKey('weight-editor-lbs')));
    await snap('02-editor-lbs');
    await t.tap(find.text('Lưu cân nặng'));
    await t.pumpAndSettle();
    expect(s.weightUnit, WeightUnit.lbs);
    await snap('03-history-lbs');
    await t.tap(find.byKey(const ValueKey('weight-screen-kg')));
    await snap('04-history-kg');
  });
}
