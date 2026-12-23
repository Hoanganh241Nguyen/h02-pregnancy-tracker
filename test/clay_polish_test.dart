import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mama_journey/state.dart';
import 'package:mama_journey/theme.dart';
import 'package:mama_journey/main.dart';
import 'package:mama_journey/screens/tools.dart';
import 'package:mama_journey/screens/postpartum.dart';
import 'qa_fixture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadQAFonts);

  test('three new distinct transparent clay artworks decode correctly',
      () async {
    final arts = [Clay.feedingBottle, Clay.diaper, Clay.babyScale];
    expect(arts.map((a) => a.assetPath).toSet().length, 3);
    for (final a in arts) {
      final data = await rootBundle.load(a.assetPath);
      final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
      final frame = await codec.getNextFrame();
      expect(frame.image.width, 240);
      expect(frame.image.height, 240);
      frame.image.dispose();
      codec.dispose();
    }
    expect(careArt(CareLogKind.feeding), Clay.feedingBottle);
    expect(careArt(CareLogKind.diaper), Clay.diaper);
    expect(careArt(CareLogKind.growth), Clay.babyScale);
  });

  void configure(WidgetTester t, Size size) {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = size;
    addTearDown(() {
      t.view.resetPhysicalSize();
      t.view.resetDevicePixelRatio();
    });
  }

  testWidgets('paired tool tiles retain identical bounds in all 8 languages',
      (t) async {
    configure(t, const Size(390, 844));
    final s = await qaState(populated: false);
    for (final language in AppLanguage.values) {
      s.language = language;
      await t.pumpWidget(
          qaApp(Scaffold(body: ToolsScreen(state: s)), english: s.english));
      await t.pumpAndSettle();
      final a = t.getRect(find.byKey(const ValueKey('tool-tile-healthCheck')));
      final b = t.getRect(find.byKey(const ValueKey('tool-tile-healthReport')));
      expect(a.width, closeTo(b.width, .01), reason: language.code);
      expect(a.height, closeTo(b.height, .01), reason: language.code);
      expect(a.top, closeTo(b.top, .01), reason: language.code);
      expect(t.takeException(), isNull, reason: language.code);
    }
  });

  testWidgets('compact tool tiles stack without truncation at large text scale',
      (t) async {
    configure(t, const Size(320, 740));
    final s = await qaState(populated: false);
    await t.pumpWidget(qaApp(Scaffold(body: ToolsScreen(state: s)),
        english: false, scale: 1.6));
    await t.pumpAndSettle();
    // The weekly picks card sits above the grid at this text scale.
    await t.scrollUntilVisible(
        find.byKey(const ValueKey('tool-tile-healthReport')), 200);
    final a = t.getRect(find.byKey(const ValueKey('tool-tile-healthCheck')));
    final b = t.getRect(find.byKey(const ValueKey('tool-tile-healthReport')));
    expect(b.top, greaterThanOrEqualTo(a.bottom));
    expect(t.takeException(), isNull);
  });

  testWidgets(
      'postpartum metrics and quick actions align; selected nav remains usable',
      (t) async {
    configure(t, const Size(390, 844));
    final s = await qaState(populated: false);
    await s.confirmBirth(
        BabyProfile(birthday: dayOnly(DateTime.now()), name: 'Mai'));
    await t.pumpWidget(qaApp(Shell(state: s), english: false));
    await t.pumpAndSettle();
    final a =
        t.getRect(find.byKey(const ValueKey('baby-metric-feedingBottle')));
    for (final art in ['diaper', 'crib']) {
      final b = t.getRect(find.byKey(ValueKey('baby-metric-$art')));
      expect(a.height, closeTo(b.height, .01));
      expect(a.top, closeTo(b.top, .01));
    }
    final c = t.getRect(find.byKey(const ValueKey('baby-quick-feeding')));
    final d = t.getRect(find.byKey(const ValueKey('baby-quick-diaper')));
    expect(c.size, d.size);
    expect(c.top, d.top);
    await t.tap(find.byType(NavigationDestination).at(2));
    await t.pumpAndSettle();
    expect(find.byType(PostpartumTools), findsOneWidget);
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox.shrink());
  });
}
