import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mama_journey/state.dart';
import 'package:mama_journey/screens/tools.dart';
import 'package:mama_journey/app_language.dart';
import 'package:mama_journey/trend_chart.dart';
import 'package:mama_journey/theme.dart';
import 'qa_fixture.dart';

void main() {
  setUpAll(loadQAFonts);

  Future<MamaState> show(WidgetTester t,
      {bool populated = true, int? daysPregnant}) async {
    await t.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => t.binding.setSurfaceSize(null));
    final s = await qaState(populated: populated);
    if (daysPregnant != null) {
      await s.setDatingProfile(
          'Linh',
          PregnancyDating(
              method: PregnancyDatingMethod.lastPeriod,
              referenceDate:
                  datingOffset(dayOnly(DateTime.now()), -daysPregnant)));
    }
    await t.pumpWidget(qaApp(wrapTab(ToolsScreen(state: s)), english: false));
    await t.pumpAndSettle();
    return s;
  }

  Finder pick(String art) => find.byKey(ValueKey('tool-pick-$art'));

  testWidgets('week 20 with a visit in 3 days puts the visit first', (t) async {
    await show(t);
    expect(find.text('Gợi ý cho tuần 20'), findsOneWidget);
    expect(find.text('Tuần 20 · Tam cá nguyệt 2'), findsOneWidget);
    final order = ['calendar', 'weight', 'babyBooties']
        .map((a) => t.getTopLeft(pick(a)).dy)
        .toList();
    expect(order, orderedEquals([...order]..sort()));
    expect(
        find.descendant(
            of: pick('calendar'), matching: find.text('Còn 3 ngày nữa')),
        findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('late third trimester suggests labour tools', (t) async {
    await show(t, populated: false, daysPregnant: 37 * 7);
    expect(find.text('Gợi ý cho tuần 37'), findsOneWidget);
    for (final a in ['timer', 'kicks', 'bag']) {
      expect(pick(a), findsOneWidget, reason: a);
    }
    expect(pick('weight'), findsNothing);
  });

  testWidgets('empty journal shows plain hints, not stale numbers', (t) async {
    await show(t, populated: false);
    expect(find.text('Chưa có lịch hẹn'), findsOneWidget);
    expect(find.text('Chưa ghi hôm nay'), findsOneWidget);
    // Weight appears twice: in the picks card and in its grid tile.
    expect(find.text('Chưa có số đo'), findsNWidgets(2));
  });

  testWidgets('birth prep tiles show progress and picks open the tool',
      (t) async {
    final s = await show(t);
    for (final a in ['bag', 'checklist', 'shopping']) {
      final bar = find.byKey(ValueKey('tool-progress-$a'));
      await t.scrollUntilVisible(bar, 200);
      expect(bar, findsOneWidget, reason: a);
    }
    final bag = t.widget<LinearProgressIndicator>(
        find.byKey(const ValueKey('tool-progress-bag')));
    expect(bag.value, s.bag.where((e) => e.done).length / s.bag.length);
    await t.scrollUntilVisible(pick('weight'), -300);
    await t.tap(pick('weight'));
    await t.pumpAndSettle();
    expect(find.byType(WeightScreen), findsOneWidget);
  });

  testWidgets('new tool summaries are translated, not left in English',
      (t) async {
    final s = await show(t);
    await s.setLanguage(AppLanguage.es);
    await t.pumpWidget(qaApp(wrapTab(ToolsScreen(state: s)), english: true));
    await t.pumpAndSettle();
    expect(find.text('Para tu semana 20'), findsOneWidget);
    expect(find.text('Semana 20 · Trimestre 2'), findsOneWidget);
    expect(find.text('En 3 días'), findsWidgets);
    expect(find.textContaining('Picked for'), findsNothing);
  });

  test('chart axis uses round 1/2/5 steps', () {
    final a = niceAxis(0, 1375);
    expect([a.low, a.high, a.step], [0, 1500, 500]);
    final b = niceAxis(56.2, 57.0);
    expect(b.step, closeTo(.5, 1e-9));
    expect(b.low, closeTo(56.0, 1e-9));
    expect(b.high, closeTo(57.0, 1e-9));
  });

  testWidgets('a single reading asks for one more instead of a zoomed plot',
      (t) async {
    await t.pumpWidget(qaApp(
        Scaffold(
            body: MamaTrendChart(
                values: [112], labels: ['22/12'], color: purple, unit: 'mmHg')),
        english: false));
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('trend-single')), findsOneWidget);
    expect(find.byKey(const ValueKey('trend-plot')), findsNothing);
    expect(find.text('112 mmHg'), findsOneWidget);
  });
}
