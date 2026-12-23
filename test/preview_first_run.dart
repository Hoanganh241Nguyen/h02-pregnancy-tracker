import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mama_journey/screens/first_run.dart';
import 'package:mama_journey/state.dart';
import 'qa_fixture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    await loadQAFonts();
    final devanagari =
        File('/usr/share/fonts/truetype/noto/NotoSansDevanagari-Regular.ttf');
    if (devanagari.existsSync()) {
      final loader = FontLoader('QADevanagari');
      loader.addFont(devanagari.readAsBytes().then(ByteData.sublistView));
      await loader.load();
    }
  });
  testWidgets('Render actual multilingual first run', (t) async {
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
    final key = GlobalKey();
    final directory = Directory('../../first_run_previews')
      ..createSync(recursive: true);
    final theme = qaTheme();
    await t.pumpWidget(RepaintBoundary(
        key: key,
        child: AnimatedBuilder(
            animation: s,
            builder: (_, __) => MaterialApp(
                  theme: theme.copyWith(
                      textTheme: theme.textTheme.apply(
                          fontFamilyFallback: ['QADevanagari', 'QAEmoji'])),
                  debugShowCheckedModeBanner: false,
                  locale: s.language.locale,
                  supportedLocales:
                      AppLanguage.values.map((l) => l.locale).toList(),
                  localizationsDelegates: GlobalMaterialLocalizations.delegates,
                  home: FirstRunFlow(state: s),
                ))));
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

    await snap('01-language-vi');
    await t.tap(find.byKey(const ValueKey('language-confirm')));
    await snap('02-welcome-vi');
    await t.tap(find.byTooltip('Quay lại'));
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const ValueKey('language-search')), 'Spanish');
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('language-es')));
    await snap('03-language-es');
    await t.tap(find.byKey(const ValueKey('language-confirm')));
    await snap('04-welcome-es');
    await t.tap(find.byKey(const ValueKey('welcome-start')));
    await snap('05-intro-es');
    await t.tap(find.byKey(const ValueKey('intro-skip')));
    await snap('06-profile-es');
  });
}
