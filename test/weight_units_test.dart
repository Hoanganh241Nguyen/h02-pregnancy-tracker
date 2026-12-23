import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mama_journey/state.dart';
import 'package:mama_journey/screens/tools.dart';
import 'package:mama_journey/screens/calendar.dart';
import 'package:mama_journey/screens/care.dart';
import 'package:mama_journey/sheets.dart';
import 'qa_fixture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadQAFonts);
  test('exact kilogram pound conversion and input validation', () {
    expect(WeightUnit.lbs.toKilograms(1), 0.45359237);
    expect(WeightUnit.lbs.fromKilograms(60), closeTo(132.277357, 0.000001));
    expect(WeightUnit.kg.parseInput('54,5'), 54.5);
    expect(WeightUnit.lbs.parseInput('132.3'), closeTo(60.010270551, 0.0001));
    for (final value in [
      '0',
      '-1',
      'NaN',
      'Infinity',
      '1e2',
      'abc',
      '',
      '1,2,3'
    ]) {
      expect(WeightUnit.kg.parseInput(value), isNull);
      expect(WeightUnit.lbs.parseInput(value), isNull);
    }
    expect(WeightUnit.kg.parseInput('1000'), isNull);
    expect(WeightUnit.lbs.parseInput('1000'), isNotNull);
  });
  test('legacy data is always read in its stored unit', () {
    expect(WeightUnit.legacyKilograms('54.0 kg'), 54.0);
    expect(WeightUnit.legacyKilograms(' 54,5 '), 54.5);
    expect(
        WeightUnit.legacyKilograms('132.3 lbs'), closeTo(60.010270551, 0.0001));
    expect(WeightUnit.legacyKilograms('hello'), isNull);
    expect(WeightUnit.legacyKilograms('0 kg'), isNull);
  });
  test('preference, migration, full precision and reset', () async {
    SharedPreferences.setMockInitialValues({
      MamaState.storageKey: jsonEncode({
        'logs': [
          {
            'id': 'old',
            'type': 'weight',
            'title': '60.0 kg',
            'date': '2026-12-20T00:00:00'
          },
          {
            'id': 'unknown',
            'type': 'weight',
            'title': 'Unknown',
            'date': '2026-12-19T00:00:00'
          },
        ]
      }),
    });
    final prefs = await SharedPreferences.getInstance();
    final s = MamaState(prefs);
    expect(s.weightUnit, WeightUnit.kg);
    expect(s.logs.first.weightKg, 60);
    expect(s.logs.last.weightKg, isNull);
    await s.setWeightUnit(WeightUnit.lbs);
    expect(s.logTitle(s.logs.first), '132.3 lbs');
    expect(s.logTitle(s.logs.last), 'Unknown');
    final original = WeightUnit.lbs.toKilograms(137.7);
    expect(
        await s.putWeight(
            id: 'new',
            kilograms: original,
            unit: WeightUnit.lbs,
            date: DateTime(2026, 12, 20),
            note: 'sample'),
        isTrue);
    var restored = MamaState(prefs);
    expect(restored.weightUnit, WeightUnit.lbs);
    expect(restored.logs.last.weightKg, original);
    expect(restored.logTitle(restored.logs.last), '137.7 lbs');
    await restored.setWeightUnit(WeightUnit.kg);
    await restored.setWeightUnit(WeightUnit.lbs);
    restored = MamaState(prefs);
    expect(restored.logs.last.weightKg, original);
    expect(restored.logs.first.title, '60.0 kg');
    expect(restored.logs.last.note, 'sample');
    await restored.reset();
    expect(MamaState(prefs).weightUnit, WeightUnit.kg);
    expect(MamaState(prefs).logs, isEmpty);
  });
  test('draft toggling preserves underlying precision', () {
    final draft = WeightDraft(WeightUnit.lbs)..input('137.7');
    final original = draft.kilograms;
    for (int i = 0; i < 20; i++) {
      draft.select(WeightUnit.kg);
      expect(draft.text, '62.5');
      draft.select(WeightUnit.lbs);
      expect(draft.text, '137.7');
    }
    expect(draft.kilograms, original);
  });

  Future<MamaState> show(WidgetTester t, {bool populated = false}) async {
    const size = Size(390, 844);
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = size;
    await t.binding.setSurfaceSize(size);
    addTearDown(() {
      t.view.resetPhysicalSize();
      t.view.resetDevicePixelRatio();
      return t.binding.setSurfaceSize(null);
    });
    final s = await qaState(populated: populated);
    await t.pumpWidget(qaApp(WeightScreen(state: s), english: false));
    await t.pumpAndSettle();
    return s;
  }

  Future<void> tap(WidgetTester t, Finder f) async {
    await t.ensureVisible(f.first);
    await t.tap(f.first);
    await t.pumpAndSettle();
  }

  Finder getInput() => find.byKey(const ValueKey('weight-input'));
  String input(WidgetTester t) =>
      t.widget<TextFormField>(getInput()).controller!.text;

  testWidgets('enter pounds, switch both ways, save and show history',
      (t) async {
    final s = await show(t);
    await tap(t, find.text('Ghi cân nặng'));
    await tap(t, find.byKey(const ValueKey('weight-editor-lbs')));
    expect(input(t), '');
    await t.enterText(getInput(), '137.7');
    await tap(t, find.byKey(const ValueKey('weight-editor-kg')));
    expect(input(t), '62.5');
    await tap(t, find.byKey(const ValueKey('weight-editor-lbs')));
    expect(input(t), '137.7');
    await tap(t, find.text('Lưu cân nặng'));
    expect(s.weightUnit, WeightUnit.lbs);
    expect(s.logs.single.weightKg, WeightUnit.lbs.toKilograms(137.7));
    expect(find.text('137.7 lbs'), findsWidgets);
    expect(t.widget<HistoryChart>(find.byType(HistoryChart)).unit, 'lbs');
    await tap(t, find.byKey(const ValueKey('weight-screen-kg')));
    expect(s.weightUnit, WeightUnit.kg);
    expect(find.text('62.5 kg'), findsWidgets);
    expect(t.widget<HistoryChart>(find.byType(HistoryChart)).unit, 'kg');
    expect(t.takeException(), isNull);
  });

  testWidgets(
      'last measurement button converts correctly and cancelling does not change preference',
      (t) async {
    final s = await show(t, populated: true);
    final last = s.logs.where((e) => e.type == 'weight').toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    await tap(t, find.text('Ghi cân nặng'));
    await tap(t, find.byKey(const ValueKey('weight-editor-lbs')));
    await tap(t, find.text('Dùng số đo gần nhất'));
    expect(input(t), WeightUnit.lbs.format(last.first.weightKg!));
    t.state<NavigatorState>(find.byType(Navigator)).pop();
    await t.pumpAndSettle();
    expect(s.weightUnit, WeightUnit.kg);
    expect(s.logs.where((e) => e.type == 'weight').length, 2);
    expect(t.takeException(), isNull);
  });

  testWidgets(
      'calendar displays same unit and editing existing entry preserves id and value',
      (t) async {
    final s = await show(t, populated: true);
    final old = s.logs.where((e) => e.type == 'weight').first;
    await s.setWeightUnit(WeightUnit.lbs);
    await t.pumpWidget(
        qaApp(Scaffold(body: LogCard(state: s, entry: old)), english: false));
    await t.pumpAndSettle();
    expect(find.text(s.logTitle(old)), findsOneWidget);
    await t.pumpWidget(qaApp(
        Scaffold(
            body: Builder(
                builder: (c) => TextButton(
                    onPressed: () => showWeightEditor(c, s, entry: old),
                    child: const Text('Open')))),
        english: false));
    await t.pumpAndSettle();
    await tap(t, find.text('Open'));
    expect(input(t), WeightUnit.lbs.format(old.weightKg!));
    await tap(t, find.byKey(const ValueKey('weight-editor-kg')));
    await tap(t, find.text('Lưu cân nặng'));
    expect(s.logs.singleWhere((e) => e.id == old.id).weightKg, old.weightKg);
    expect(s.weightUnit, WeightUnit.kg);
    expect(t.takeException(), isNull);
  });

  testWidgets('invalid negative or zero weight cannot submit', (t) async {
    final s = await show(t);
    await tap(t, find.text('Ghi cân nặng'));
    await t.enterText(getInput(), '0');
    await tap(t, find.text('Lưu cân nặng'));
    expect(s.logs, isEmpty);
    expect(find.byType(MamaSheet), findsOneWidget);
    expect(find.text('Nhập số hợp lệ'), findsOneWidget);
    t.state<NavigatorState>(find.byType(Navigator)).pop();
    await t.pumpAndSettle();
  });
}
