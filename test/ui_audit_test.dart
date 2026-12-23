import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mama_journey/screens/profile.dart';
import 'package:mama_journey/screens/tools.dart';
import 'package:mama_journey/screens/insights.dart';
import 'qa_fixture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadQAFonts);
  for (final spec in [
    (
      id: 'compact VI',
      size: const Size(320, 568),
      english: false,
      scale: 1.0,
      data: true
    ),
    (
      id: 'standard VI',
      size: const Size(390, 844),
      english: false,
      scale: 1.0,
      data: true
    ),
    (
      id: 'large text EN',
      size: const Size(430, 932),
      english: true,
      scale: 1.3,
      data: true
    ),
    (
      id: 'empty EN',
      size: const Size(390, 844),
      english: true,
      scale: 1.0,
      data: false
    ),
  ]) {
    for (final entry in qaScreens) {
      testWidgets('UI ${spec.id} / ${entry.name}: top and scroll', (t) async {
        await t.binding.setSurfaceSize(spec.size);
        t.view.devicePixelRatio = 1;
        t.view.physicalSize = spec.size;
        addTearDown(() {
          t.view.resetPhysicalSize();
          t.view.resetDevicePixelRatio();
          return t.binding.setSurfaceSize(null);
        });
        final s = await qaState(english: spec.english, populated: spec.data);
        await t.pumpWidget(
            qaApp(entry.page(s), english: spec.english, scale: spec.scale));
        await t.pumpAndSettle();
        expect(t.takeException(), isNull, reason: 'top');
        final list = find.byType(ListView);
        if (list.evaluate().isNotEmpty) {
          final nested = find.descendant(
              of: list.first, matching: find.byType(Scrollable));
          if (nested.evaluate().isNotEmpty) {
            final scroll = t.state<ScrollableState>(nested.first);
            final p = scroll.position;
            // Exercise lazy children throughout the scrollable page, not just
            // everything that happened to fit above the fold.
            for (int n = 0; n < 12 && p.pixels < p.maxScrollExtent; n++) {
              p.jumpTo(math.min(
                  p.maxScrollExtent, p.pixels + spec.size.height * .70));
              await t.pumpAndSettle();
              expect(t.takeException(), isNull, reason: 'scroll step $n');
            }
            if (p.pixels < p.maxScrollExtent) {
              p.jumpTo(p.maxScrollExtent);
              await t.pumpAndSettle();
              expect(t.takeException(), isNull, reason: 'bottom');
            }
          }
        }
        await t.pumpWidget(const SizedBox.shrink());
      });
    }
  }
  testWidgets('onboarding fits compact screen with keyboard', (t) async {
    await t.binding.setSurfaceSize(const Size(320, 568));
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(320, 568);
    addTearDown(() {
      t.view.resetPhysicalSize();
      t.view.resetDevicePixelRatio();
      t.view.resetViewInsets();
      return t.binding.setSurfaceSize(null);
    });
    final s = await qaState(populated: false);
    await s.reset();
    await t.pumpWidget(
        qaApp(ProfileScreen(state: s, onboarding: true), english: false));
    await t.pumpAndSettle();
    await t.scrollUntilVisible(find.byType(TextField), 280,
        scrollable: find.byType(Scrollable).first);
    await t.tap(find.byType(TextField));
    await t.enterText(find.byType(TextField), 'Linh');
    t.view.viewInsets = const FakeViewPadding(bottom: 260);
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    t.view.resetViewInsets();
    await t.pumpWidget(const SizedBox.shrink());
  });
  for (final kicks in [false, true]) {
    testWidgets(
        'active ${kicks ? 'kick counter' : 'contraction'} timer, large text on compact screen',
        (t) async {
      const size = Size(320, 568);
      await t.binding.setSurfaceSize(size);
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = size;
      addTearDown(() {
        t.view.resetPhysicalSize();
        t.view.resetDevicePixelRatio();
        return t.binding.setSurfaceSize(null);
      });
      final s = await qaState(english: true, populated: false);
      final start = DateTime.now().subtract(const Duration(hours: 13));
      if (kicks) {
        s.kickStart = start;
        s.currentKicks =
            List.generate(30, (i) => start.add(Duration(minutes: i)));
      } else {
        s.contractionStart = start;
      }
      await t.pumpWidget(qaApp(
          kicks ? KickScreen(state: s) : ContractionsScreen(state: s),
          english: true,
          scale: 1.3));
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      await t.pump(const Duration(seconds: 1));
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox.shrink());
    });
  }
  testWidgets(
      'week selector centers current week and recenters after navigation',
      (t) async {
    const size = Size(390, 844);
    await t.binding.setSurfaceSize(size);
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = size;
    addTearDown(() {
      t.view.resetPhysicalSize();
      t.view.resetDevicePixelRatio();
      return t.binding.setSurfaceSize(null);
    });
    final s = await qaState();
    await t
        .pumpWidget(qaApp(WeekScreen(state: s, initial: 20), english: false));
    await t.pumpAndSettle();
    final chip = find.text('20');
    expect(chip.hitTestable(), findsOneWidget);
    expect(t.getCenter(chip).dx, closeTo(195, 2));
    await t.tap(find.text('21'));
    await t.pumpAndSettle();
    expect(find.text('Tuần 21'), findsOneWidget);
    expect(t.getCenter(find.text('21')).dx, closeTo(195, 2));
  });
}
