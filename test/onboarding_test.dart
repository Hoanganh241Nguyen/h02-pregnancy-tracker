import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mama_journey/main.dart';
import 'package:mama_journey/onboarding_ads.dart';
import 'package:mama_journey/screens/onboarding.dart';
import 'package:mama_journey/state.dart';
import 'package:mama_journey/theme.dart';
import 'package:mama_journey/screens/splash.dart';
import 'package:lottie/lottie.dart';
import 'qa_fixture.dart';

Future<MamaState> _fresh() async {
  SharedPreferences.setMockInitialValues({});
  return MamaState(await SharedPreferences.getInstance());
}

Widget _app(MamaState s, {OnboardingAdSlots? ads, double scale = 1}) =>
    AnimatedBuilder(
      animation: s,
      builder: (context, _) => MaterialApp(
        theme: mamaTheme(),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: OnboardingFlow(state: s, ads: ads),
      ),
    );

final _next = find.byKey(const ValueKey('intro-next'));
final _skip = find.byKey(const ValueKey('intro-skip'));
final _ad2 = find.byKey(const ValueKey('native_onboarding_2'));
final _ad3 = find.byKey(const ValueKey('native_onboarding_3'));

Future<void> _surface(WidgetTester t,
    [Size size = const Size(390, 844)]) async {
  await t.binding.setSurfaceSize(size);
  addTearDown(() => t.binding.setSurfaceSize(null));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadQAFonts);

  testWidgets('new profile goes through all 3 intros without ads', (t) async {
    await _surface(t);
    final s = await _fresh();
    await t.pumpWidget(_app(s));
    await t.pumpAndSettle();
    expect(find.text('Cùng mẹ đón bé\nlớn lên mỗi tuần'), findsOneWidget);
    for (final title in [
      'Chăm sóc mẹ\nmỗi ngày',
      'Giữ lại những\nkhoảnh khắc yêu thương'
    ]) {
      await t.tap(_next);
      await t.pumpAndSettle();
      expect(find.text(title), findsOneWidget);
      expect(_ad2, findsNothing);
      expect(_ad3, findsNothing);
    }
    await t.tap(_next);
    await t.pumpAndSettle();
    expect(find.text('Ngày dự sinh'), findsOneWidget);
    expect(find.text('Miễn trừ trách nhiệm y tế'), findsOneWidget);
    expect(s.onboardingIntroSeen, isTrue);
    expect(s.ready, isFalse);
    expect(t.takeException(), isNull);
  });

  testWidgets(
      'preview adapter renders only the currently visible placement; no-fill never moves CTA',
      (t) async {
    await _surface(t);
    final s = await _fresh();
    final ads = OnboardingAdSlots();
    addTearDown(ads.dispose);
    final requested = <String>[];
    WidgetBuilder creative(String id) => (_) {
          requested.add(id);
          return Center(child: Text('QA creative: $id'));
        };
    ads.setReady(OnboardingNativePlacement.tracking, creative('tracking'));
    ads.setReady(OnboardingNativePlacement.memories, creative('memories'));
    await t.pumpWidget(_app(s, ads: ads));
    await t.pumpAndSettle();
    expect(requested, isEmpty);
    await t.tap(_next);
    await t.pumpAndSettle();
    expect(_ad2, findsOneWidget);
    expect(_ad3, findsNothing);
    expect(requested.toSet(), {'tracking'});
    final ctaBottom = t.getBottomRight(_next).dy;
    ads.clear(OnboardingNativePlacement.tracking);
    await t.pumpAndSettle();
    expect(_ad2, findsNothing);
    expect(t.getBottomRight(_next).dy, ctaBottom);
    ads.setReady(OnboardingNativePlacement.tracking, creative('tracking'));
    await t.pumpAndSettle();
    expect(_ad2, findsOneWidget);
    expect(t.getBottomRight(_next).dy, ctaBottom);
    await t.tap(_next);
    await t.pumpAndSettle();
    expect(_ad2, findsNothing);
    expect(_ad3, findsOneWidget);
    expect(find.text('QA creative: tracking'), findsNothing);
    await t.tap(_skip);
    await t.pumpAndSettle();
    expect(_ad2, findsNothing);
    expect(_ad3, findsNothing);
    expect(find.text('Ngày dự sinh'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('skip, return, and retain profile draft', (t) async {
    await _surface(t);
    final s = await _fresh();
    await t.pumpWidget(_app(s));
    await t.pumpAndSettle();
    await t.tap(_skip);
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField), 'Linh');
    await t.tap(find.byTooltip('Quay lại'));
    await t.pumpAndSettle();
    expect(_next, findsOneWidget);
    expect(find.text('Cùng mẹ đón bé\nlớn lên mỗi tuần'), findsOneWidget);
    await t.tap(_skip);
    await t.pumpAndSettle();
    expect(find.text('Linh'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('resume form after skip, preserve locale and reset intro flag',
      (t) async {
    await _surface(t);
    final s = await _fresh();
    await t.pumpWidget(_app(s));
    await t.pumpAndSettle();
    await t.tap(find.text('VI'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('language-en')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('language-confirm')));
    await t.pumpAndSettle();
    expect(find.text('Watch your baby\ngrow week by week'), findsOneWidget);
    await t.tap(_skip);
    await t.pumpAndSettle();
    final saved = MamaState(s.prefs);
    expect(saved.english, isTrue);
    expect(saved.onboardingIntroSeen, isTrue);
    expect(saved.ready, isFalse);
    await t.pumpWidget(const SizedBox.shrink());
    await t.pumpWidget(_app(saved));
    await t.pumpAndSettle();
    expect(find.text('Estimated due date'), findsOneWidget);
    expect(_next, findsNothing);
    await saved.reset();
    expect(saved.onboardingIntroSeen, isFalse);
    expect(MamaState(saved.prefs).onboardingIntroSeen, isFalse);
  });

  for (final english in [false, true]) {
    testWidgets('320x568 at 1.3 scale, with two loaded slots, english=$english',
        (t) async {
      await _surface(t, const Size(320, 568));
      final s = await _fresh();
      s.english = english;
      final ads = OnboardingAdSlots();
      addTearDown(ads.dispose);
      for (final p in OnboardingNativePlacement.values) {
        ads.setReady(p, (_) => const ColoredBox(color: Colors.white));
      }
      await t.pumpWidget(_app(s, ads: ads, scale: 1.3));
      await t.pumpAndSettle();
      for (int i = 0; i < 3; i++) {
        expect(_next.hitTestable(), findsOneWidget, reason: 'intro $i');
        expect(_skip.hitTestable(), findsOneWidget);
        expect(t.takeException(), isNull);
        await t.tap(_next);
        await t.pumpAndSettle();
      }
      expect(find.byType(TextField), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('existing profile skips intros and any native slots', (t) async {
    await _surface(t);
    final s = await _fresh();
    await s.setProfile('Linh', DateTime.now().add(const Duration(days: 140)));
    final ads = OnboardingAdSlots();
    addTearDown(ads.dispose);
    bool built = false;
    for (final placement in OnboardingNativePlacement.values) {
      ads.setReady(placement, (_) {
        built = true;
        return const Text('QA ad');
      });
    }
    await t.runAsync(() => AssetLottie(AnimatedSplash.animationAsset).load());
    await t.pumpWidget(MamaApp(state: s, onboardingAds: ads));
    await t.pump();
    await t.pump(const Duration(milliseconds: 100));
    await t.pump(const Duration(seconds: 4));
    await t.pumpAndSettle();
    expect(find.byType(Shell), findsOneWidget);
    expect(find.byType(OnboardingFlow), findsNothing);
    expect(built, isFalse);
    await t.pumpWidget(const SizedBox.shrink());
  });
}
