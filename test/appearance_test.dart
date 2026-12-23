import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mama_journey/state.dart';
import 'package:mama_journey/theme.dart';
import 'package:mama_journey/screens/appearance.dart';
import 'qa_fixture.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  return (math.max(la, lb) + .05) / (math.min(la, lb) + .05);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadQAFonts);
  tearDown(() => MamaPalette.current = MamaPalette.lavenderDream);

  test('every palette keeps WCAG AA contrast', () {
    for (final p in MamaPalette.all) {
      expect(_contrast(p.ink, p.cream), greaterThanOrEqualTo(7), reason: p.id);
      for (final bg in [p.cream, p.lavender, p.heroBottom]) {
        expect(_contrast(p.muted, bg), greaterThanOrEqualTo(4.5),
            reason: '${p.id} muted');
      }
      for (final bg in [p.primary, p.primaryTop, p.primaryBottom]) {
        expect(_contrast(Colors.white, bg), greaterThanOrEqualTo(4.5),
            reason: '${p.id} button');
      }
      expect(_contrast(p.accent, p.cream), greaterThanOrEqualTo(4.5),
          reason: '${p.id} accent');
      expect(_contrast(p.primary, p.heroBottom), greaterThanOrEqualTo(4.5),
          reason: '${p.id} primary on hero');
    }
  });

  test('each theme has its own art and icon pen, with every file present', () {
    for (final p in MamaPalette.all) {
      MamaPalette.current = p;
      expect(MamaIcons.check.fontFamily,
          p.id == 'lavender' ? 'MamaJourneyIcons' : 'MamaJourneyIcons_${p.id}');
      for (final c in Clay.values) {
        expect(File(c.assetPath).existsSync(), true, reason: c.assetPath);
      }
      if (p.id != 'lavender') {
        expect(Clay.mother.assetPath, contains('themes/${p.id}/'));
        expect(File('assets/fonts/MamaJourneyIcons_${p.id}.ttf').existsSync(),
            true);
      }
    }
  });

  test('palette choice persists and unknown ids fall back', () async {
    final s = await qaState();
    expect(await s.setPalette(MamaPalette.tide), true);
    expect(purple, MamaPalette.tide.primary);
    MamaPalette.current = MamaPalette.lavenderDream;
    final restored = MamaState(s.prefs);
    expect(restored.palette.id, 'tide');
    expect(MamaPalette.byId('nope').id, 'lavender');
  });

  testWidgets('appearance screen switches theme', (t) async {
    final s = await qaState();
    await t.binding.setSurfaceSize(const Size(390, 1400));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(AnimatedBuilder(
        animation: s,
        builder: (_, __) => qaApp(AppearanceScreen(state: s), english: false)));
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('palette-selected-lavender')),
        findsOneWidget);
    await t.tap(find.byKey(const ValueKey('palette-forest')));
    await t.pumpAndSettle();
    expect(s.palette.id, 'forest');
    expect(find.byKey(const ValueKey('palette-selected-forest')),
        findsOneWidget);
    expect(find.text('Rừng An Yên'), findsOneWidget);
  });
}
