import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mama_journey/screens/onboarding.dart';
import 'package:mama_journey/screens/pregnancy_dating_sheet.dart';
import 'package:mama_journey/state.dart';
import 'package:mama_journey/theme.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'qa_fixture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadQAFonts);

  Future<MamaState> mount(
    WidgetTester t, {
    Size size = const Size(390, 844),
    bool english = false,
    bool reducedMotion = false,
    double textScale = 1,
  }) async {
    await t.binding.setSurfaceSize(size);
    addTearDown(() => t.binding.setSurfaceSize(null));
    SharedPreferences.setMockInitialValues({});
    final s = MamaState(await SharedPreferences.getInstance());
    s.english = english;
    await s.markOnboardingIntroSeen();
    await t.pumpWidget(MaterialApp(
      theme: qaTheme(),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          disableAnimations: reducedMotion,
          textScaler: TextScaler.linear(textScale),
        ),
        child: child!,
      ),
      home: OnboardingFlow(state: s),
    ));
    await t.pumpAndSettle();
    final card = find.text(
        s.t('Tính hoặc nhập ngày dự sinh', 'Calculate or enter due date'));
    await t.ensureVisible(card);
    await t.tap(card);
    await t.pumpAndSettle();
    return s;
  }

  final surface = find.byKey(const ValueKey('mama-sheet-surface'));
  final apply = find.descendant(
    of: find.byType(PregnancyDatingSheet),
    matching: find.byType(PrimaryAction),
  );
  Finder method(PregnancyDatingMethod method) =>
      find.byKey(ValueKey('dating-method-${method.name}'));

  testWidgets(
      'painted sheet edge interpolates in both directions; footer stays anchored',
      (t) async {
    await mount(t);
    Future<void> transition(PregnancyDatingMethod target,
        {required bool shrink}) async {
      final from = t.getRect(surface);
      final footer = t.getRect(apply).bottom;
      final tile = method(target);
      await t.ensureVisible(tile);
      await t.tap(tile);
      await t.pump();
      final t0 = t.getRect(surface);
      await t.pump(const Duration(milliseconds: 80));
      final t80 = t.getRect(surface);
      expect(t.getRect(apply).bottom, closeTo(footer, 1.0));
      await t.pump(const Duration(milliseconds: 80));
      final t160 = t.getRect(surface);
      expect(t.getRect(apply).bottom, closeTo(footer, 1.0));
      await t.pumpAndSettle();
      final end = t.getRect(surface);
      // Measure the Material that actually paints the rounded sheet, not
      // the size of the transparent wrapper around it.
      expect(t0.top, closeTo(from.top, 1.0));
      expect((end.top - from.top).abs(), greaterThan(20));
      if (shrink) {
        expect(t80.top, inExclusiveRange(from.top, end.top));
        expect(t160.top, inExclusiveRange(t80.top, end.top));
      } else {
        expect(t80.top, inExclusiveRange(end.top, from.top));
        expect(t160.top, inExclusiveRange(end.top, t80.top));
      }
      expect(t.getRect(apply).bottom, closeTo(footer, 1.0));
      expect(find.byType(BottomSheet), findsOneWidget);
      debugPrint(
          'resize ${target.name}: ${from.top.toStringAsFixed(1)} → ${t80.top.toStringAsFixed(1)} → ${t160.top.toStringAsFixed(1)} → ${end.top.toStringAsFixed(1)} dp');
      expect(t.takeException(), isNull);
    }

    await transition(PregnancyDatingMethod.dueDate, shrink: true);
    await transition(PregnancyDatingMethod.lastPeriod, shrink: false);
    // The other two methods must still work in the same modal after resizing.
    for (final target in [
      PregnancyDatingMethod.conception,
      PregnancyDatingMethod.knownAge
    ]) {
      await t.tap(method(target));
      await t.pumpAndSettle();
      expect(find.byType(BottomSheet), findsOneWidget);
      expect(t.takeException(), isNull);
    }
  });

  testWidgets('reduced motion settles without height animation', (t) async {
    await mount(t, reducedMotion: true);
    final from = t.getRect(surface);
    await t.tap(method(PregnancyDatingMethod.dueDate));
    await t.pump();
    final immediate = t.getRect(surface);
    await t.pumpAndSettle();
    expect((immediate.top - from.top).abs(), greaterThan(20));
    expect(t.getRect(surface).top, closeTo(immediate.top, 1.0));
    expect(t.takeException(), isNull);
  });

  testWidgets(
      'narrow large-text layout can switch rapidly and keep selected method',
      (t) async {
    final s = await mount(t,
        size: const Size(320, 568), english: true, textScale: 1.3);
    for (final target in [
      PregnancyDatingMethod.dueDate,
      PregnancyDatingMethod.conception,
      PregnancyDatingMethod.knownAge,
      PregnancyDatingMethod.lastPeriod,
      PregnancyDatingMethod.dueDate,
    ]) {
      final tile = method(target);
      await t.ensureVisible(tile);
      await t.tap(tile);
      await t.pump(const Duration(milliseconds: 55));
      expect(find.byType(BottomSheet), findsOneWidget);
      expect(t.takeException(), isNull);
    }
    await t.pumpAndSettle();
    final label = find.text('Known due date');
    expect(label, findsOneWidget);
    expect(apply.hitTestable(), findsOneWidget);
    expect(s.ready, false);
    expect(t.takeException(), isNull);
  });
}
