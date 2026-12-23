// Manual render of the baby growth card and screen; not part of the suite.
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mama_journey/state.dart';
import 'package:mama_journey/screens/postpartum.dart';
import 'qa_fixture.dart';

const _out = String.fromEnvironment('OUT_DIR');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadQAFonts);
  testWidgets('render growth', (t) async {
    const size = Size(390, 844);
    await t.binding.setSurfaceSize(size);
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = size;
    final s = await qaState(populated: false);
    final now = DateTime.now().subtract(const Duration(minutes: 1));
    await s.confirmBirth(BabyProfile(
        birthday: dayOnly(now.subtract(const Duration(days: 75))), name: 'Mai'));
    var i = 0;
    for (final (d, w, l, h) in [
      (75, 3.2, 49.0, 34.0),
      (60, 3.9, 51.5, 35.5),
      (45, 4.6, 54.0, 37.0),
      (30, 5.3, 56.5, 38.2),
      (2, 6.1, 59.0, 39.5),
    ]) {
      final at = now.subtract(Duration(days: d));
      for (final (c, v) in [('weight', w), ('length', l), ('head', h)]) {
        await s.putBabyLog(BabyCareLog(
            id: 'g${i++}', kind: CareLogKind.growth, time: at, choice: c, value: v));
      }
    }
    Future<void> shot(Widget w, String name, {String? tap}) async {
      final key = GlobalKey();
      await t.pumpWidget(const SizedBox.shrink());
      await t.pumpWidget(RepaintBoundary(key: key, child: qaApp(w, english: false)));
      await t.pumpAndSettle();
      if (tap != null) {
        await t.tap(find.text(tap).first);
        await t.pumpAndSettle();
      }
      await t.runAsync(() async {
        final r = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final img = await r.toImage(pixelRatio: 1.5);
        final b = await img.toByteData(format: ui.ImageByteFormat.png);
        await File('$_out/$name.png').writeAsBytes(b!.buffer.asUint8List());
      });
    }

    await shot(Scaffold(body: Padding(padding: const EdgeInsets.all(18),
        child: Column(children: [BabyGrowthCard(state: s)]))), 'growth_card');
    await shot(BabyGrowthScreen(state: s), 'growth_length', tap: 'Chiều dài');
    await shot(Scaffold(body: Builder(builder: (c) => Center(
        child: FilledButton(onPressed: () => showBabyCareEditor(c, s, CareLogKind.growth, choice: 'head'),
            child: const Text('open'))))), 'growth_editor', tap: 'open');
  });
}
