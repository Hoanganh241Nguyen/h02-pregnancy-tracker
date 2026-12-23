// Manual font comparison renders; not part of the regular suite.
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mama_journey/main.dart';
import 'package:mama_journey/guide_data.dart';
import 'package:mama_journey/screens/insights.dart';
import 'package:mama_journey/screens/tools.dart';
import 'qa_fixture.dart';

const _src = String.fromEnvironment('FONT_DIR');
const _out = String.fromEnvironment('OUT_DIR');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadQAFonts);
  testWidgets('render screens with candidate fonts', (t) async {
    const size = Size(390, 844);
    await t.binding.setSurfaceSize(size);
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = size;
    final s = await qaState();
    final key = GlobalKey();
    final fonts = ['QARoboto', 'Nunito', 'Quicksand', 'MPLUSRounded1c', 'Baloo2', 'Soft'];
    for (final f in fonts.skip(1)) {
      await t.runAsync(() async {
        final l = FontLoader(f);
        for (final file in Directory('$_src/$f').listSync().whereType<File>()) {
          l.addFont(file.readAsBytes().then(ByteData.sublistView));
        }
        await l.load();
      });
    }
    for (final f in fonts) {
      qaFont = f;
      final pages = <String, Widget>{
        'home': Shell(state: s),
        'tools': wrapTab(ToolsScreen(state: s)),
        'article': ArticleScreen(state: s, article: guideArticles[3]),
      };
      for (final p in pages.entries) {
        await t.pumpWidget(const SizedBox.shrink());
        await t.pumpWidget(RepaintBoundary(
            key: key, child: qaApp(p.value, english: false, detail: p.key == 'article')));
        await t.pumpAndSettle();
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 150)));
        await t.pump();
        expect(t.takeException(), isNull, reason: '$f ${p.key}');
        await t.runAsync(() async {
          final r = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          final img = await r.toImage(pixelRatio: 1.5);
          final b = await img.toByteData(format: ui.ImageByteFormat.png);
          await File('$_out/${p.key}_$f.png').writeAsBytes(b!.buffer.asUint8List());
          img.dispose();
        });
      }
    }
    await t.pumpWidget(const SizedBox.shrink());
  }, timeout: const Timeout(Duration(minutes: 4)));
}
