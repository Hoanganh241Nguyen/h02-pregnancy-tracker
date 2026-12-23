import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lottie/lottie.dart';
import 'package:mama_journey/screens/splash.dart';

void main() {
  testWidgets('Lottie is a 60 fps pure-vector 2.4-second animation',
      (tester) async {
    late LottieComposition composition;
    await tester.runAsync(() async {
      final doc =
          jsonDecode(await rootBundle.loadString(AnimatedSplash.animationAsset))
              as Map<String, dynamic>;
      expect(doc['assets'], isEmpty);
      expect(doc['fr'], 60);
      expect((doc['layers'] as List).every((l) => l['ty'] == 4), isTrue);
      composition = await AssetLottie(AnimatedSplash.animationAsset).load();
    });
    expect(composition.duration.inMilliseconds, closeTo(2400, 30));
    for (final point in [0.05, 0.2, 0.42, 0.65, 0.82, 0.98]) {
      await tester.pumpWidget(MaterialApp(
        home: Center(
          child: Lottie(
            composition: composition,
            controller: AlwaysStoppedAnimation(point),
            width: 320,
            height: 320,
            fit: BoxFit.contain,
          ),
        ),
      ));
      expect(tester.takeException(), isNull);
    }
    await tester.pumpWidget(const SizedBox.shrink());
  });
  testWidgets('reduced motion immediately shows stationary icon',
      (tester) async {
    final controller =
        AnimationController(vsync: tester, duration: AnimatedSplash.duration);
    await tester.pumpWidget(MaterialApp(
      home: MediaQuery(
        data:
            const MediaQueryData(size: Size(320, 568), disableAnimations: true),
        child: AnimatedSplash(controller: controller),
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.byType(Lottie), findsNothing);
    expect(find.byKey(const ValueKey('mama-static-icon')), findsOneWidget);
    expect(controller.isCompleted, isTrue);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    controller.dispose();
  });
}
