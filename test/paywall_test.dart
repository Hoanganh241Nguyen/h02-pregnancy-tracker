import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mama_journey/premium.dart';
import 'package:mama_journey/screens/paywall.dart';
import 'package:mama_journey/state.dart';
import 'package:mama_journey/theme.dart';
import 'qa_fixture.dart';

/// Test double only; never a real store.
class _Store implements PremiumStore {
  final purchased = <PremiumPeriod>[];
  int restores = 0;
  @override
  Future<List<PremiumOffer>> loadOffers() async => const [
        PremiumOffer(
            period: PremiumPeriod.monthly,
            productId: 't.month',
            formattedPrice: 'T 60',
            billingSummary: 'Test monthly',
            priceAmountMicros: 60000000,
            currencyCode: 'USD'),
        PremiumOffer(
            period: PremiumPeriod.yearly,
            productId: 't.year',
            formattedPrice: 'T 480',
            billingSummary: 'Test yearly',
            priceAmountMicros: 480000000,
            currencyCode: 'USD',
            freeTrialDays: 7),
        PremiumOffer(
            period: PremiumPeriod.lifetime,
            productId: 't.life',
            formattedPrice: 'T 900',
            billingSummary: 'Test lifetime'),
      ];
  @override
  Future<PremiumResult> purchase(PremiumOffer offer) async {
    purchased.add(offer.period);
    return PremiumResult.cancelled;
  }

  @override
  Future<PremiumResult> restore() async {
    restores++;
    return PremiumResult.unavailable;
  }
}

Set<int> _tokens(MamaPalette p) => {
      for (final c in [
        p.cream, p.surface, p.ink, p.muted, p.primary, p.primaryTop, //
        p.primaryBottom, p.accent, p.accentSoft, p.rose, p.lavender,
        p.mint, p.peach, p.border, p.heroTop, p.heroBottom,
      ])
        c.toARGB32() & 0xFFFFFF,
      0xFFFFFF,
    };

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadQAFonts);
  tearDown(() => MamaPalette.current = MamaPalette.lavenderDream);

  Future<MamaState> show(WidgetTester t, PremiumStore? store,
      {Size size = const Size(390, 1700), double scale = 1}) async {
    final s = await qaState(english: true, populated: false);
    await t.binding.setSurfaceSize(size);
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = size;
    addTearDown(() {
      t.view.resetPhysicalSize();
      t.view.resetDevicePixelRatio();
      return t.binding.setSurfaceSize(null);
    });
    await t.pumpWidget(qaApp(PaywallScreen(state: s, store: store),
        english: true, scale: scale));
    await t.pumpAndSettle();
    return s;
  }

  Future<void> tap(WidgetTester t, Finder f) async {
    await t.ensureVisible(f.first);
    await t.pumpAndSettle();
    await t.tap(f.first);
    await t.pumpAndSettle();
  }

  for (final palette in MamaPalette.all) {
    testWidgets('paywall follows the ${palette.id} theme', (t) async {
      MamaPalette.current = palette;
      await show(t, _Store());
      expect(t.takeException(), isNull);

      // Custom icon font only, no Material icons.
      for (final icon in t.widgetList<Icon>(find.byType(Icon))) {
        expect(icon.icon?.fontFamily, isNot('MaterialIcons'));
      }

      // Every explicitly coloured text uses a palette token (or white).
      final allowed = _tokens(palette);
      for (final text in t.widgetList<Text>(find.byType(Text))) {
        final c = text.style?.color;
        if (c == null) continue;
        expect(allowed, contains(c.toARGB32() & 0xFFFFFF),
            reason: '"${text.data}" uses an off-palette colour');
      }

      // The selected (yearly) card is outlined in the palette's primary.
      final card = t.widget<AnimatedContainer>(find
          .descendant(
              of: find.byKey(const ValueKey('paywall-yearly')),
              matching: find.byType(AnimatedContainer))
          .first);
      final border = (card.decoration as BoxDecoration).border as Border;
      expect(border.top.color, palette.primary);

      // The CTA paints the palette's own button gradient.
      final ink = t.widget<Ink>(find.descendant(
          of: find.byKey(const ValueKey('paywall-cta')),
          matching: find.byType(Ink)));
      expect((ink.decoration as BoxDecoration).gradient, buttonGradient);
    });
  }

  testWidgets('without a store nothing can be bought and it says so',
      (t) async {
    await show(t, null);
    expect(find.byKey(const ValueKey('paywall-coming-soon')), findsOneWidget);
    expect(find.text('Coming soon'), findsWidgets);
    final cta = t.widget<PrimaryAction>(find.byType(PrimaryAction));
    expect(cta.onPressed, isNull);
    // Tapping the disabled button explains why instead of charging.
    await tap(t, find.byKey(const ValueKey('paywall-cta')));
    expect(find.textContaining('you will not be charged'), findsOneWidget);
    await t.pump(const Duration(seconds: 5));
    await t.pumpAndSettle();
    await tap(t, find.byKey(const ValueKey('paywall-restore')));
    expect(find.textContaining('Nothing to restore yet'), findsOneWidget);
    // All three plans, with no price, and the safety reassurance.
    for (final p in PremiumPeriod.values) {
      expect(find.byKey(ValueKey('paywall-${p.name}')), findsOneWidget);
    }
    expect(find.text('Soon'), findsNWidgets(3));
    expect(find.byKey(const ValueKey('paywall-safety-free')), findsOneWidget);
    expect(find.text('Most popular'), findsOneWidget);
    expect(find.byKey(const ValueKey('paywall-terms')), findsOneWidget);
    expect(find.byKey(const ValueKey('paywall-privacy')), findsOneWidget);
  });

  testWidgets('store prices, saving badge, trial, lifetime purchase',
      (t) async {
    final store = _Store();
    await show(t, store);
    expect(find.text('Save 33%'), findsOneWidget);
    expect(find.text('7-day free trial'), findsOneWidget);
    expect(find.text(r'$40.00/month'), findsOneWidget);
    expect(find.text('Test yearly'), findsOneWidget);
    await tap(t, find.byKey(const ValueKey('paywall-lifetime')));
    expect(find.text('Test lifetime'), findsOneWidget);
    expect(find.text('One-time payment, no renewal.'), findsOneWidget);
    await tap(t, find.text('Continue with Mamá Plus'));
    expect(store.purchased, [PremiumPeriod.lifetime]);
    await tap(t, find.byKey(const ValueKey('paywall-restore')));
    expect(store.restores, 1);
  });

  test('yearly saving needs comparable store prices', () {
    const m = PremiumOffer(
        period: PremiumPeriod.monthly,
        productId: 'm',
        formattedPrice: 'x',
        billingSummary: 'x',
        priceAmountMicros: 59000000000,
        currencyCode: 'VND');
    const y = PremiumOffer(
        period: PremiumPeriod.yearly,
        productId: 'y',
        formattedPrice: 'x',
        billingSummary: 'x',
        priceAmountMicros: 349000000000,
        currencyCode: 'VND');
    expect(yearlySavingPercent(m, y), 50);
    expect(yearlySavingPercent(null, y), isNull);
    expect(
        yearlySavingPercent(
            m,
            const PremiumOffer(
                period: PremiumPeriod.yearly,
                productId: 'y',
                formattedPrice: 'x',
                billingSummary: 'x',
                priceAmountMicros: 4000000,
                currencyCode: 'USD')),
        isNull);
  });

  testWidgets('fits a compact phone with large text in every theme', (t) async {
    for (final palette in MamaPalette.all) {
      MamaPalette.current = palette;
      await show(t, null, size: const Size(320, 640), scale: 1.3);
      expect(t.takeException(), isNull, reason: palette.id);
      await t.pumpWidget(const SizedBox());
    }
  });

  testWidgets('reduced motion shows everything at once', (t) async {
    final s = await qaState(english: true, populated: false);
    await t.pumpWidget(MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: qaApp(PaywallScreen(state: s), english: true)));
    await t.pump();
    final fades = t.widgetList<FadeTransition>(find.descendant(
        of: find.byType(SingleChildScrollView),
        matching: find.byType(FadeTransition)));
    expect(fades.every((f) => f.opacity.value == 1), isTrue);
  });

  testWidgets('settings entry uses the theme gradient', (t) async {
    MamaPalette.current = MamaPalette.tide;
    final s = await qaState(english: true, populated: false);
    await t.pumpWidget(qaApp(
        Scaffold(body: Center(child: PremiumEntry(state: s))),
        english: true));
    await t.pumpAndSettle();
    final box = t.widget<Container>(find
        .descendant(
            of: find.byType(PremiumEntry), matching: find.byType(Container))
        .first);
    expect((box.decoration as BoxDecoration).gradient, buttonGradient);
    await t.tap(find.text('mamá. plus'));
    await t.pumpAndSettle();
    expect(find.byType(PaywallScreen), findsOneWidget);
  });
}
