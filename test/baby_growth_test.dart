import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mama_journey/state.dart';
import 'package:mama_journey/screens/postpartum.dart';
import 'qa_fixture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadQAFonts);

  BabyCareLog g(String id, String choice, double v, DateTime at) => BabyCareLog(
      id: id, kind: CareLogKind.growth, time: at, choice: choice, value: v);

  test('growth accepts length and head in cm with sane limits', () {
    final now = DateTime.now();
    expect(g('a', 'length', 52.5, now).valid, true);
    expect(g('b', 'length', 131, now).valid, false);
    expect(g('c', 'head', 35, now).valid, true);
    expect(g('d', 'head', 71, now).valid, false);
    expect(g('e', 'weight', 3.4, now).valid, true);
    expect(g('f', 'height', 50, now).valid, false);
    final round = BabyCareLog.tryFromJson(g('x', 'head', 34.5, now).toJson());
    expect(round!.choice, 'head');
    expect(round.value, 34.5);
  });

  Future<MamaState> born() async {
    final s = await qaState(populated: false);
    final now = DateTime.now().subtract(const Duration(minutes: 1));
    await s.confirmBirth(
        BabyProfile(birthday: dayOnly(now.subtract(const Duration(days: 20)))));
    expect(
        await s.putBabyLog(
            g('l1', 'length', 50, now.subtract(const Duration(days: 19)))),
        true);
    expect(await s.putBabyLog(g('l2', 'length', 53.5, now)), true);
    expect(await s.putBabyLog(g('w1', 'weight', 3.6, now)), true);
    return s;
  }

  Future<void> mount(WidgetTester t, MamaState s, Widget child) async {
    await t.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(AnimatedBuilder(
        animation: s, builder: (_, __) => qaApp(child, english: s.english)));
    await t.pumpAndSettle();
  }

  testWidgets('home card shows latest weight, length and empty head',
      (t) async {
    final s = await born();
    await mount(t, s, Scaffold(body: BabyGrowthCard(state: s)));
    expect(
        find.descendant(
            of: find.byKey(const ValueKey('growth-latest-length')),
            matching: find.text('53.5 cm')),
        findsOneWidget);
    expect(
        find.descendant(
            of: find.byKey(const ValueKey('growth-latest-head')),
            matching: find.text('—')),
        findsOneWidget);
    expect(find.textContaining('3.6'), findsOneWidget);
  });

  testWidgets('growth screen charts length and opens editor in cm', (t) async {
    final s = await born();
    await mount(t, s, BabyGrowthScreen(state: s));
    await t.tap(find.text('Chiều dài'));
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('growth-row-l1')), findsOneWidget);
    expect(find.byKey(const ValueKey('growth-row-l2')), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('growth-add')));
    await t.pumpAndSettle();
    expect(find.text('Chiều dài (cm)'), findsOneWidget);
    expect(find.text('kg'), findsNothing);
    await t.enterText(find.byKey(const ValueKey('baby-care-number')), '55,2');
    await t.tap(find.text('Lưu ghi chép'));
    await t.pumpAndSettle();
    final lengths = s.babyCareLogs.where((e) => e.choice == 'length');
    expect(lengths.map((e) => e.value), contains(55.2));
  });
}
