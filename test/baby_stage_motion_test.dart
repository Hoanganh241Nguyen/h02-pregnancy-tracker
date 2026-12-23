import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mama_journey/baby_stage_motion.dart';
import 'package:mama_journey/baby_size_widgets.dart';
import 'package:mama_journey/screens/insights.dart';
import 'package:mama_journey/theme.dart';
import 'qa_fixture.dart';

Future<void> loadArt(WidgetTester t) async {
  await t
      .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
  await t.pump();
  await t.pump();
}

Future<Uint8List> capture(WidgetTester t, GlobalKey key) async {
  return (await t.runAsync(() async {
    final rb = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
    final img = await rb.toImage(pixelRatio: 1);
    final data = (await img.toByteData(format: ui.ImageByteFormat.rawRgba))!;
    final bytes = Uint8List.fromList(data.buffer.asUint8List());
    img.dispose();
    return bytes;
  }))!;
}

Widget display(GlobalKey key, BabyArtStage stage,
        {bool reduce = false, bool tick = true}) =>
    MaterialApp(
      home: Scaffold(
        body: MediaQuery(
          data: MediaQueryData(
              size: const Size(390, 844), disableAnimations: reduce),
          child: Center(
            child: TickerMode(
              enabled: tick,
              child: RepaintBoundary(
                key: key,
                child: BabyStageMotion(stage: stage, size: 336),
              ),
            ),
          ),
        ),
      ),
    );

int changes(Uint8List a, Uint8List b, {bool rimOnly = false}) {
  var count = 0;
  for (var y = 0; y < 336; y++) {
    for (var x = 0; x < 336; x++) {
      // The top and outer corners are outside all four art rigs. They must
      // remain unchanged as the inner body moves.
      if (rimOnly && !(y < 32 || x < 15 || x > 322 || y > 322)) continue;
      final i = (y * 336 + x) * 4;
      final delta = (a[i] - b[i]).abs() +
          (a[i + 1] - b[i + 1]).abs() +
          (a[i + 2] - b[i + 2]).abs() +
          (a[i + 3] - b[i + 3]).abs();
      if (delta > 12) count++;
    }
  }
  return count;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadQAFonts);

  test('stage mapping matches the original artwork and early weeks stay static',
      () {
    expect(BabyArtStage.forWeek(0), isNull);
    expect(BabyArtStage.forWeek(3), isNull);
    expect(BabyArtStage.forWeek(4), BabyArtStage.early);
    expect(BabyArtStage.forWeek(8), BabyArtStage.early);
    expect(BabyArtStage.forWeek(9), BabyArtStage.first);
    expect(BabyArtStage.forWeek(13), BabyArtStage.second);
    expect(BabyArtStage.forWeek(27), BabyArtStage.second);
    expect(BabyArtStage.forWeek(28), BabyArtStage.third);
    expect(BabyArtStage.forWeek(42), BabyArtStage.third);
  });

  testWidgets(
      'each original stage moves locally, while the image rim stays put',
      (t) async {
    await t.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => t.binding.setSurfaceSize(null));
    for (final stage in BabyArtStage.values) {
      final key = GlobalKey();
      await t.pumpWidget(display(key, stage));
      await loadArt(t);
      expect(find.byKey(const ValueKey('baby-stage-motion-painter')),
          findsOneWidget);
      final from = await capture(t, key);
      await t.pump(const Duration(milliseconds: 1800));
      final moving = await capture(t, key);
      final inner = changes(from, moving);
      final rim = changes(from, moving, rimOnly: true);
      debugPrint('${stage.name}: changed pixels=$inner; rim=$rim');
      expect(inner, greaterThan(100), reason: stage.name);
      expect(rim, lessThan(30), reason: stage.name);
      // Return to exactly the rest pose; no sudden jump, and no endless
      // request for frames at rest.
      await t.pumpAndSettle();
      final rest = await capture(t, key);
      expect(changes(from, rest), lessThan(35), reason: stage.name);
      expect(t.binding.hasScheduledFrame, false, reason: stage.name);
      expect(t.takeException(), isNull, reason: stage.name);
      await t.pumpWidget(const SizedBox.shrink());
    }
  });

  testWidgets(
      'reduce motion, static thumbnails and ticker-disabled states do not animate',
      (t) async {
    final key = GlobalKey();
    await t.pumpWidget(display(key, BabyArtStage.second, reduce: true));
    await loadArt(t);
    expect(
        find.byKey(const ValueKey('baby-stage-motion-painter')), findsNothing);
    await t.pumpWidget(display(key, BabyArtStage.second, tick: false));
    await loadArt(t);
    final a = await capture(t, key);
    await t.pump(const Duration(seconds: 7));
    final b = await capture(t, key);
    expect(changes(a, b), 0);
    await t
        .pumpWidget(const MaterialApp(home: Scaffold(body: BabyStageArt(20))));
    await t.pumpAndSettle();
    expect(find.byType(BabyStageMotion), findsNothing);
  });

  testWidgets(
      'week switch keeps the hero geometry fixed, and leaves the fruit card still',
      (t) async {
    await t.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => t.binding.setSurfaceSize(null));
    final s = await qaState();
    await t
        .pumpWidget(qaApp(WeekScreen(state: s, initial: 27), english: false));
    await loadArt(t);
    final hero = find.byType(BabyStageMotion);
    expect(hero, findsOneWidget);
    expect(t.widget<BabyStageMotion>(hero).stage, BabyArtStage.second);
    final before = t.getRect(hero);
    final sizeCard = t.getRect(find.byType(BabySizeCard));
    await t.tap(find.byIcon(MamaIcons.chevronRight).first);
    await t.pumpAndSettle();
    expect(find.text('Tuần 28'), findsOneWidget);
    expect(t.widget<BabyStageMotion>(hero).stage, BabyArtStage.third);
    expect(t.getRect(hero), before);
    expect(t.getRect(find.byType(BabySizeCard)).top, sizeCard.top);
    expect(t.takeException(), isNull);
  });

  testWidgets('offscreen motion stops and resumes when scrolled back',
      (t) async {
    await t.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => t.binding.setSurfaceSize(null));
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    final key = GlobalKey();
    await t.pumpWidget(MaterialApp(
      home: Scaffold(
          body: SingleChildScrollView(
        controller: scroll,
        child: Column(children: [
          RepaintBoundary(
              key: key,
              child:
                  const BabyStageMotion(stage: BabyArtStage.second, size: 336)),
          const SizedBox(height: 1400),
        ]),
      )),
    ));
    await loadArt(t);
    await t.pump(const Duration(milliseconds: 1700));
    scroll.jumpTo(650);
    await t.pump();
    await t.pump();
    await t.pump(const Duration(seconds: 8));
    expect(t.binding.hasScheduledFrame, false);
    scroll.jumpTo(0);
    await t.pump();
    await t.pump();
    final a = await capture(t, key);
    await t.pump(const Duration(milliseconds: 1700));
    final b = await capture(t, key);
    expect(changes(a, b), greaterThan(100));
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox.shrink());
  });
  testWidgets('rest resumes a new cycle and app background pauses playback',
      (t) async {
    await t.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => t.binding.setSurfaceSize(null));
    final key = GlobalKey();
    await t.pumpWidget(display(key, BabyArtStage.second));
    await loadArt(t);
    await t.pumpAndSettle();
    final rest = await capture(t, key);
    await t.pump(const Duration(milliseconds: 1600));
    await t.pump();
    await t.pump(const Duration(milliseconds: 1800));
    final repeated = await capture(t, key);
    expect(changes(rest, repeated), greaterThan(100));
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await t.pump();
    await t.pump(const Duration(seconds: 10));
    expect(t.binding.hasScheduledFrame, false);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await t.pump();
    await t.pump();
    final from = await capture(t, key);
    await t.pump(const Duration(milliseconds: 1800));
    final to = await capture(t, key);
    expect(changes(from, to), greaterThan(100));
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox.shrink());
  });
}
