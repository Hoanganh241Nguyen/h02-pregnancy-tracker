// Manual render of the themed splash; not part of the suite.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lottie/lottie.dart';
import 'package:mama_journey/app_palette.dart';
import 'package:mama_journey/splash_theme.dart';
import 'package:mama_journey/screens/splash.dart';
import 'qa_fixture.dart';

const _out = String.fromEnvironment('OUT_DIR');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadQAFonts);
  testWidgets('render splash', (t) async {
    const size = Size(390, 844);
    await t.binding.setSurfaceSize(size);
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = size;
    for (final p in MamaPalette.all) {
      MamaPalette.current = p;
      for (final v in [.45, 1.0]) {
        final c = AnimationController(vsync: const TestVSync(), duration: AnimatedSplash.duration);
        final key = GlobalKey();
        await t.pumpWidget(const SizedBox.shrink());
        // Preload so the lottie draws in the fake-async test clock.
        await t.runAsync(() async {
          final raw = await rootBundle.loadString(AnimatedSplash.animationAsset);
          await LottieComposition.fromBytes(Uint8List.fromList(utf8.encode(themedLottieJson(raw, p))));
          await precacheImage(AssetImage(SplashTheme.of(p).iconAsset), t.binding.rootElement!);
        });
        await t.pumpWidget(RepaintBoundary(key: key, child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: ThemeData(fontFamily: 'MamaRounded'),
            home: AnimatedSplash(controller: c, adsNote: 'This action may contain ads.'))));
        await t.runAsync(() => Future.delayed(const Duration(milliseconds: 600)));
        await t.pump(const Duration(milliseconds: 50));
        c.stop();
        c.value = v;
        await t.pump();
        await t.runAsync(() async {
          final r = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          final img = await r.toImage(pixelRatio: 1);
          final b = await img.toByteData(format: ui.ImageByteFormat.png);
          await File('$_out/splash_${p.id}_${(v * 100).round()}.png').writeAsBytes(b!.buffer.asUint8List());
        });
        c.dispose();
      }
    }
    MamaPalette.current = MamaPalette.lavenderDream;
  });
}
