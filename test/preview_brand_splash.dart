import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lottie/lottie.dart';
import 'package:mama_journey/screens/splash.dart';
import 'package:mama_journey/theme.dart';

void main() {
  testWidgets('render every frame of the actual vector splash', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    final fontPath =
        '../../toolchain/flutter/bin/cache/artifacts/material_fonts';
    await tester.runAsync(() async {
      final loader = FontLoader('SplashPreviewRoboto');
      for (final weight in ['Regular', 'Medium', 'Bold', 'Black']) {
        loader.addFont(File('$fontPath/Roboto-$weight.ttf')
            .readAsBytes()
            .then(ByteData.sublistView));
      }
      await loader.load();
      await AssetLottie(AnimatedSplash.animationAsset).load();
      await Directory('../../brand_splash_frames').create(recursive: true);
    });
    final controller =
        AnimationController(vsync: tester, duration: AnimatedSplash.duration);
    final key = GlobalKey();
    final theme = mamaTheme();
    await tester.pumpWidget(RepaintBoundary(
        key: key,
        child: MaterialApp(
            theme: theme.copyWith(
              textTheme:
                  theme.textTheme.apply(fontFamily: 'SplashPreviewRoboto'),
            ),
            debugShowCheckedModeBanner: false,
            home: AnimatedSplash(controller: controller))));
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1));
    expect(find.byType(Lottie), findsOneWidget);
    controller.stop();
    for (var i = 0; i < 198; i++) {
      controller.value = i / 198;
      await tester.pump();
      expect(tester.takeException(), isNull);
      await tester.runAsync(() async {
        final r =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final img = await r.toImage(pixelRatio: 1.5);
        final data = await img.toByteData(format: ui.ImageByteFormat.png);
        await File(
                '../../brand_splash_frames/frame_${i.toString().padLeft(3, '0')}.png')
            .writeAsBytes(data!.buffer.asUint8List());
        img.dispose();
      });
    }
    await tester.pumpWidget(const SizedBox.shrink());
    controller.dispose();
    tester.view.resetDevicePixelRatio();
    tester.view.resetPhysicalSize();
    await tester.binding.setSurfaceSize(null);
  }, timeout: const Timeout(Duration(minutes: 3)));
}
