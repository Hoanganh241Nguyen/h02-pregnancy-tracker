import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mama_journey/event_motion.dart';
import 'package:mama_journey/screens/security.dart';
import 'package:mama_journey/screens/tools.dart';
import 'package:mama_journey/state.dart';
import 'qa_fixture.dart';

/// A counter that drives a [ClayPop] and a [HeartBurst].
class _Probe extends StatelessWidget {
  const _Probe(this.value, {this.style = PopStyle.hop, this.reduce = false});
  final int value;
  final PopStyle style;
  final bool reduce;

  @override
  Widget build(BuildContext context) => MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: reduce),
          child: Center(
            child: HeartBurst(
              trigger: value,
              when: triggerIncreased,
              child: ClayPop(
                key: const ValueKey('probe'),
                trigger: value,
                when: triggerIncreased,
                style: style,
                child: const SizedBox(
                    key: ValueKey('probe-box'), width: 60, height: 60),
              ),
            ),
          ),
        ),
      );
}

Offset drawnAt(WidgetTester t, Finder f) =>
    (t.renderObject(f) as RenderBox).localToGlobal(Offset.zero);

Finder get burst => find.byKey(const ValueKey('heart-burst'));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadQAFonts);

  testWidgets('a hop and heart burst play once on increase, never on undo',
      (t) async {
    final box = find.byKey(const ValueKey('probe-box'));
    await t.pumpWidget(const _Probe(0));
    final rest = drawnAt(t, box);
    expect(burst, findsNothing);

    await t.pumpWidget(const _Probe(1));
    await t.pump(const Duration(milliseconds: 160));
    expect(drawnAt(t, box).dy, lessThan(rest.dy - 3), reason: 'in the air');
    expect(burst, findsOneWidget);
    await t.pumpAndSettle();
    expect(drawnAt(t, box), rest);
    expect(burst, findsNothing);
    expect(t.binding.hasScheduledFrame, false);

    // Undo (a decrease) stays still.
    await t.pumpWidget(const _Probe(0));
    await t.pump(const Duration(milliseconds: 160));
    expect(drawnAt(t, box), rest);
    expect(burst, findsNothing);
  });

  testWidgets('each style returns exactly to rest', (t) async {
    for (final style in PopStyle.values) {
      final box = find.byKey(const ValueKey('probe-box'));
      await t.pumpWidget(_Probe(0, style: style));
      final rest = t.getRect(box);
      await t.pumpWidget(_Probe(1, style: style));
      await t.pump(ClayPop.durationOf(style) * .3);
      final moving = find.descendant(
          of: find.byKey(const ValueKey('probe')),
          matching: find.byType(Transform));
      expect(moving, findsWidgets, reason: style.name);
      await t.pumpAndSettle();
      expect(
          find.descendant(
              of: find.byKey(const ValueKey('probe')),
              matching: find.byType(Transform)),
          findsNothing,
          reason: style.name);
      expect(t.getRect(box), rest, reason: style.name);
      await t.pumpWidget(const SizedBox.shrink());
    }
  });

  testWidgets('reduce motion skips the one-shot motion', (t) async {
    await t.pumpWidget(const _Probe(0, reduce: true));
    await t.pumpWidget(const _Probe(1, reduce: true));
    expect(t.binding.hasScheduledFrame, false);
    expect(burst, findsNothing);
  });

  testWidgets('kick counter hops and bursts hearts on each recorded movement',
      (t) async {
    await t.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => t.binding.setSurfaceSize(null));
    final s = await qaState(populated: false);
    await t.pumpWidget(qaApp(KickScreen(state: s), english: false));
    await t.pump();
    final feet = find.byKey(const ValueKey('kick-pop'));
    final rest =
        drawnAt(t, find.descendant(of: feet, matching: find.byType(Image)));
    await t.tap(find.text('Bé vừa chuyển động'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 150));
    expect(burst, findsOneWidget);
    expect(
        drawnAt(t, find.descendant(of: feet, matching: find.byType(Image))).dy,
        lessThan(rest.dy - 3));
    // The ring animates towards the new value instead of jumping.
    final ring = t.widget<CircularProgressIndicator>(
        find.byType(CircularProgressIndicator));
    expect(ring.value, greaterThan(0));
    expect(ring.value, lessThan(1 / s.kickGoal));
    await t.pump(const Duration(seconds: 2));
    expect(burst, findsNothing);
    expect(
        t
            .widget<CircularProgressIndicator>(
                find.byType(CircularProgressIndicator))
            .value,
        closeTo(1 / s.kickGoal, 1e-9));
    await t.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('packing the last bag item celebrates once', (t) async {
    await t.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => t.binding.setSurfaceSize(null));
    final s = await qaState(populated: false);
    s.bag = [for (final e in s.bag) e.done ? e : e.toggle()];
    await t.pumpWidget(qaApp(BagScreen(state: s), english: false));
    await t.pump();
    final hearts = find.descendant(
        of: find.byKey(const ValueKey('bag-burst')), matching: burst);
    expect(hearts, findsNothing, reason: 'already packed on open: no party');
    // Unpacking an item stays quiet.
    await t.tap(find.byType(Checkbox).first);
    await t.pump(const Duration(milliseconds: 200));
    expect(hearts, findsNothing);
    await t.pump(const Duration(seconds: 1));
    // Packing it again completes the bag: hop plus hearts, once.
    await t.tap(find.byType(Checkbox).first);
    await t.pump();
    await t.pump(const Duration(milliseconds: 200));
    expect(hearts, findsOneWidget);
    await t.pump(const Duration(seconds: 2));
    expect(hearts, findsNothing);
    await t.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('a rejected PIN shakes the dots', (t) async {
    var pin = '';
    var shakes = 0;
    late StateSetter set;
    await t.pumpWidget(MaterialApp(
      home: Scaffold(
        body: StatefulBuilder(builder: (c, setter) {
          set = setter;
          return PinPad(
              value: pin,
              shake: shakes,
              deleteLabel: 'Delete',
              onChanged: (v) => setter(() => pin = v));
        }),
      ),
    ));
    final dots = find.byKey(const ValueKey('pin-shake'));
    final row = find.descendant(of: dots, matching: find.byType(Row)).first;
    final rest = drawnAt(t, row);
    set(() => shakes++);
    await t.pump();
    await t.pump(const Duration(milliseconds: 30));
    expect((drawnAt(t, row).dx - rest.dx).abs(), greaterThan(2));
    await t.pumpAndSettle();
    expect(drawnAt(t, row), rest);
  });

  testWidgets('tool tiles settle in once, staggered', (t) async {
    await t.pumpWidget(MaterialApp(
      home: Column(children: [
        for (var i = 0; i < 3; i++)
          StaggeredEntrance(
              index: i, child: SizedBox(key: ValueKey('tile-$i'), height: 40)),
      ]),
    ));
    double opacity(int i) {
      final o = find.ancestor(
          of: find.byKey(ValueKey('tile-$i')), matching: find.byType(Opacity));
      return o.evaluate().isEmpty ? 1 : t.widget<Opacity>(o.first).opacity;
    }

    await t.pump(const Duration(milliseconds: 120));
    expect(opacity(0), greaterThan(opacity(2)));
    await t.pumpAndSettle();
    for (var i = 0; i < 3; i++) {
      expect(opacity(i), 1);
    }
    expect(MamaState, isNotNull);
  });

  testWidgets('entrance replays when a hidden tab becomes active again',
      (t) async {
    Widget tab(bool active) => MaterialApp(
          home: TickerMode(
            enabled: active,
            child: const StaggeredEntrance(
                index: 0, child: SizedBox(key: ValueKey('tile'), height: 40)),
          ),
        );
    Finder fade() => find.ancestor(
        of: find.byKey(const ValueKey('tile')), matching: find.byType(Opacity));
    // Built while hidden (IndexedStack): no entrance.
    await t.pumpWidget(tab(false));
    await t.pump(const Duration(milliseconds: 60));
    expect(fade(), findsNothing);
    await t.pumpWidget(tab(true));
    await t.pump(const Duration(milliseconds: 60));
    expect(fade(), findsOneWidget);
    await t.pumpAndSettle();
    expect(fade(), findsNothing);
    // Leaving and coming back plays it again.
    await t.pumpWidget(tab(false));
    await t.pumpWidget(tab(true));
    await t.pump(const Duration(milliseconds: 60));
    expect(fade(), findsOneWidget);
    await t.pumpAndSettle();
  });
}
