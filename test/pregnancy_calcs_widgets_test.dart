import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mama_journey/app_palette.dart';
import 'package:mama_journey/screens/pregnancy_calcs_screens.dart';
import 'package:mama_journey/screens/tools.dart';
import 'package:mama_journey/state.dart';
import 'qa_fixture.dart';

void main() {
  setUpAll(loadQAFonts);

  Future<MamaState> pump(WidgetTester t, Widget Function(MamaState) page,
      {bool english = true}) async {
    await t.binding.setSurfaceSize(const Size(390, 900));
    addTearDown(() => t.binding.setSurfaceSize(null));
    final s = await qaState(populated: false, english: english);
    await t.pumpWidget(qaApp(page(s), english: english));
    await t.pumpAndSettle();
    return s;
  }

  testWidgets('fetal weight calculator shows Hadlock estimate from mm',
      (t) async {
    await pump(t, (s) => FetalWeightScreen(state: s));
    expect(find.byKey(const ValueKey('efw-result')), findsNothing);
    await t.enterText(find.byKey(const ValueKey('efw-hc')), '335');
    await t.enterText(find.byKey(const ValueKey('efw-ac')), '340');
    await t.enterText(find.byKey(const ValueKey('efw-fl')), '72');
    await t.pump();
    expect(find.byKey(const ValueKey('efw-result')), findsOneWidget);
    expect(find.text('≈ 3.26 kg'), findsOneWidget);
    expect(find.textContaining('Hadlock 1985 · HC, AC, FL'), findsOneWidget);
    expect(find.byKey(const ValueKey('reference-only-note')), findsOneWidget);

    // Same numbers read as cm are implausible: no estimate.
    await t.tap(find.byKey(const ValueKey('efw-unit-cm')));
    await t.pump();
    expect(find.byKey(const ValueKey('efw-result')), findsNothing);
    expect(t.takeException(), isNull);
  });

  testWidgets('weight diary asks for baseline, then shows IOM range',
      (t) async {
    final s = await pump(t, (s) => WeightScreen(state: s));
    expect(find.byKey(const ValueKey('gain-reference-empty')), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('gain-reference-empty')));
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const ValueKey('baseline-height')), '158');
    await t.enterText(find.byKey(const ValueKey('baseline-weight')), '52');
    await t.pump();
    await t.tap(find.text('Save').last);
    await t.pumpAndSettle();
    expect(s.heightCm, 158);
    expect(s.prePregnancyWeightKg, 52);
    expect(find.byKey(const ValueKey('gain-reference-range')), findsOneWidget);
    expect(find.text('11.5–16.0 kg'), findsOneWidget);
    expect(find.byKey(const ValueKey('reference-only-note')), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('baseline is saved with the journal data', (t) async {
    final s = await qaState(populated: false);
    await s.setWeightGainBaseline(heightCm: 160, prePregnancyWeightKg: 55.5);
    final data = s.backupData();
    expect(data['heightCm'], 160);
    expect(data['prePregnancyWeightKg'], 55.5);
  });

  testWidgets('kick pattern names the busiest logged block', (t) async {
    final now = DateTime.now();
    final day = DateTime(now.year, now.month, now.day);
    await pump(t, (s) {
      s.kickHistory = [
        KickSession(day.add(const Duration(hours: 21)),
            day.add(const Duration(hours: 21, minutes: 30)), [
          for (final m in [1, 5, 9, 20])
            day.add(Duration(hours: 21, minutes: m))
        ]),
      ];
      return Scaffold(body: ListView(children: [KickPatternCard(state: s)]));
    });
    expect(find.text('You logged the most between 21:00 and 00:00.'),
        findsOneWidget);
    expect(find.byKey(const ValueKey('reference-only-note')), findsOneWidget);
  });

  testWidgets('contraction trend summarises the last hour', (t) async {
    final now = DateTime.now();
    await pump(t, (s) {
      Contraction c(int minAgo, int sec) {
        final start = now.subtract(Duration(minutes: minAgo));
        return Contraction(start, start.add(Duration(seconds: sec)));
      }

      s.contractions = [c(2, 60), c(12, 40)];
      return Scaffold(
          body: ListView(children: [ContractionTrendCard(state: s, now: now)]));
    });
    expect(find.byKey(const ValueKey('trend-count')), findsOneWidget);
    expect(find.text('2'), findsWidgets);
    expect(find.text('0:50'), findsOneWidget);
    expect(find.text('10:00'), findsOneWidget);
    expect(find.byKey(const ValueKey('reference-only-note')), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  for (final palette in MamaPalette.all) {
    testWidgets('fetal weight screen renders in ${palette.id}', (t) async {
      MamaPalette.current = palette;
      addTearDown(() => MamaPalette.current = MamaPalette.all.first);
      await pump(t, (s) => FetalWeightScreen(state: s), english: false);
      expect(find.text('Cân nặng thai ước tính'), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  }
}
