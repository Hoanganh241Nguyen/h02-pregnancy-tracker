import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mama_journey/clay_motion.dart';
import 'package:mama_journey/theme.dart';

const _side = 300;

Future<void> loadArt(WidgetTester t) async {
  await t
      .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 150)));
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

int changes(Uint8List a, Uint8List b) {
  var count = 0;
  for (var i = 0; i < a.length; i += 4) {
    final delta = (a[i] - b[i]).abs() +
        (a[i + 1] - b[i + 1]).abs() +
        (a[i + 2] - b[i + 2]).abs() +
        (a[i + 3] - b[i + 3]).abs();
    if (delta > 12) count++;
  }
  return count;
}

Widget display(GlobalKey key, Clay art,
        {ClayRig? rig, bool reduce = false, bool tick = true}) =>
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
                child: SizedBox.square(
                  dimension: _side + 40,
                  child: Center(
                      child: ClayMotion(art, size: _side.toDouble(), rig: rig)),
                ),
              ),
            ),
          ),
        ),
      ),
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('every rig starts and ends each cycle at the still pose', () {
    final rigs = {
      'mother': ClayRig.mother,
      'skinContact': ClayRig.skinContact,
      'heartInHands': ClayRig.heartInHands,
      'gentle': ClayRig.gentle,
      'float': ClayRig.float,
    };
    for (final MapEntry(key: name, value: rig) in rigs.entries) {
      for (final t in [0.0, 1.0]) {
        for (final signal in rig.signals) {
          expect(signal(t).abs(), lessThan(1e-9), reason: '$name @ $t');
        }
        expect(rig.swayAt(t).abs(), lessThan(1e-9), reason: name);
        expect(rig.bobAt(t).abs(), lessThan(1e-9), reason: name);
      }
      // Amplitude stays gentle: under 3 degrees and 8% lift.
      expect(rig.sway, lessThanOrEqualTo(.05), reason: name);
      expect(rig.bob, lessThanOrEqualTo(.08), reason: name);
      // Leaves room for the staggered float delay and the shared still window.
      final delay = Duration(milliseconds: name == 'float' ? 1700 : 0);
      expect(rig.span + delay,
          lessThanOrEqualTo(ClayRig.beat - ClayRig.stillWindow),
          reason: name);
    }
    expect(ClayRig.forArt(Clay.mother), same(ClayRig.mother));
    expect(ClayRig.forArt(Clay.skinContact), same(ClayRig.skinContact));
    expect(ClayRig.forArt(Clay.postpartumMood), same(ClayRig.heartInHands));
    expect(ClayRig.forArt(Clay.checklist), same(ClayRig.gentle));
  });

  testWidgets('each hero illustration moves, then rests at the exact still pose',
      (t) async {
    await t.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => t.binding.setSurfaceSize(null));
    for (final art in [
      Clay.mother,
      Clay.skinContact,
      Clay.postpartumMood,
      Clay.photoAlbum,
    ]) {
      final key = GlobalKey();
      ClayMotion.debugResetBeat();
      await t.pumpWidget(display(key, art));
      await loadArt(t);
      final rig = ClayRig.forArt(art);
      expect(find.byKey(const ValueKey('clay-motion-painter')),
          rig.hasMesh ? findsOneWidget : findsNothing,
          reason: art.name);
      final still = await capture(t, key);
      await t.pump(rig.cycle * .3);
      final moving = await capture(t, key);
      final moved = changes(still, moving);
      debugPrint('${art.name}: changed pixels=$moved');
      expect(moved, greaterThan(150), reason: art.name);
      await t.pump(rig.span);
      final rest = await capture(t, key);
      expect(changes(still, rest), lessThan(40), reason: art.name);
      expect(t.binding.hasScheduledFrame, false, reason: art.name);
      expect(t.takeException(), isNull, reason: art.name);
      await t.pumpWidget(const SizedBox.shrink());
    }
  });

  testWidgets('reduce motion and disabled tickers keep the art still',
      (t) async {
    final key = GlobalKey();
    await t.pumpWidget(display(key, Clay.mother, reduce: true));
    await loadArt(t);
    expect(find.byKey(const ValueKey('clay-motion-painter')), findsNothing);
    expect(find.byType(ClayArt), findsOneWidget);
    await t.pumpWidget(display(key, Clay.mother, tick: false));
    await loadArt(t);
    final a = await capture(t, key);
    await t.pump(const Duration(seconds: 7));
    final b = await capture(t, key);
    expect(changes(a, b), 0);
    expect(t.binding.hasScheduledFrame, false);
    await t.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('background pauses motion and foreground resumes it', (t) async {
    final key = GlobalKey();
    ClayMotion.debugResetBeat();
    await t.pumpWidget(display(key, Clay.mother));
    await loadArt(t);
    await t.pump(const Duration(milliseconds: 900));
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await t.pump();
    final a = await capture(t, key);
    await t.pump(const Duration(seconds: 6));
    expect(changes(a, await capture(t, key)), 0);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await t.pump();
    await t.pump();
    // Rejoins on the next shared beat at the latest.
    await t.pump(ClayRig.beat);
    final b = await capture(t, key);
    await t.pump(const Duration(milliseconds: 1400));
    expect(changes(b, await capture(t, key)), greaterThan(150));
    await t.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('floating cards keep their frame and stagger their start',
      (t) async {
    final key = GlobalKey();
    await t.pumpWidget(MaterialApp(
      home: Center(
        child: RepaintBoundary(
          key: key,
          child: SizedBox(
            width: 300,
            height: 160,
            child: Row(children: [
              for (final delay in [0, 1700])
                Expanded(
                  child: Center(
                    child: ClayMotion(
                      Clay.babyBooties,
                      size: 80,
                      rig: ClayRig.float,
                      delay: Duration(milliseconds: delay),
                      frame: (a) => Container(
                          key: ValueKey('card-$delay'),
                          color: Colors.white,
                          child: a),
                    ),
                  ),
                ),
            ]),
          ),
        ),
      ),
    ));
    await loadArt(t);
    expect(find.byKey(const ValueKey('card-0')), findsOneWidget);
    expect(find.byKey(const ValueKey('card-1700')), findsOneWidget);
    final rest0 = t.getRect(find.byKey(const ValueKey('card-0')));
    final rest1 = t.getRect(find.byKey(const ValueKey('card-1700')));
    await t.pump(const Duration(milliseconds: 900));
    // Transforms are paint-only, so read where each card is actually drawn.
    Offset drawn(String k) => (t.renderObject(find.byKey(ValueKey(k)))
            as RenderBox)
        .localToGlobal(Offset.zero);
    expect(drawn('card-0').dy, lessThan(rest0.top - 1));
    expect(drawn('card-1700').dy, closeTo(rest1.top, .01));
    await t.pumpWidget(const SizedBox.shrink());
  });
}
