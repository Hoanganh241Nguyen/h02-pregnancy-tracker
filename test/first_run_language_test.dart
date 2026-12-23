import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mama_journey/screens/first_run.dart';
import 'package:mama_journey/state.dart';
import 'package:mama_journey/theme.dart';
import 'package:mama_journey/onboarding_ads.dart';
import 'package:mama_journey/screens/pregnancy_dating_sheet.dart';
import 'package:mama_journey/main.dart';
import 'qa_fixture.dart';

Future<MamaState> fresh() async {
  SharedPreferences.setMockInitialValues({});
  return MamaState(await SharedPreferences.getInstance());
}

Widget host(MamaState s, Widget home, {double scale = 1}) => AnimatedBuilder(
      animation: s,
      builder: (_, __) => MaterialApp(
        theme: mamaTheme(),
        locale: s.language.locale,
        supportedLocales: AppLanguage.values.map((l) => l.locale).toList(),
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: home,
      ),
    );

final confirm = find.byKey(const ValueKey('language-confirm'));
final welcome = find.byKey(const ValueKey('welcome-start'));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadQAFonts);

  test('all language codes unique, catalog coverage and legacy migration',
      () async {
    final s = await fresh();
    expect(AppLanguage.values.length, 20);
    for (final l in AppLanguage.values.where((l) => !l.hasOriginalContent)) {
      expect(l.translate('Chọn ngôn ngữ', 'Choose your language'),
          isNot('Choose your language'));
      expect(l.translate('Ngày dự sinh', 'Estimated due date'),
          isNot('Estimated due date'));
      expect(l.translate('Tuần 20', 'Week 20'), isNot('Week 20'));
    }
    await s.setLanguage(AppLanguage.id);
    await s.markWelcomeSeen();
    final restored = MamaState(s.prefs);
    expect(restored.language, AppLanguage.id);
    expect(restored.languageConfirmed, isTrue);
    expect(restored.welcomeSeen, isTrue);
    SharedPreferences.setMockInitialValues({
      MamaState.storageKey:
          '{"english":true,"dueDate":"2026-12-31T00:00:00.000"}'
    });
    final legacy = MamaState(await SharedPreferences.getInstance());
    expect(legacy.language, AppLanguage.en);
    expect(legacy.languageConfirmed && legacy.welcomeSeen, true);
    expect(legacy.ready, true);
  });

  testWidgets(
      'search, preview separately, save, welcome back, resume and intro',
      (t) async {
    await t.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => t.binding.setSurfaceSize(null));
    final s = await fresh();
    await t.pumpWidget(host(s, FirstRunFlow(state: s)));
    await t.pumpAndSettle();
    expect(confirm, findsOneWidget);
    await t.enterText(find.byKey(const ValueKey('language-search')), 'German');
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('language-de')), findsOneWidget);
    expect(find.byKey(const ValueKey('language-en')), findsNothing);
    await t.tap(find.byKey(const ValueKey('language-de')));
    await t.pumpAndSettle();
    expect(s.language, AppLanguage.vi);
    expect(find.text('Wähle deine Sprache'), findsOneWidget);
    expect(
        find.byKey(const ValueKey('language-fallback-notice')), findsOneWidget);
    await t.tap(confirm);
    await t.pumpAndSettle();
    expect(s.language, AppLanguage.de);
    expect(welcome, findsOneWidget);
    expect(find.text('Willkommen bei Mamá Journey'), findsOneWidget);
    await t.tap(find.byTooltip('Zurück'));
    await t.pumpAndSettle();
    expect(confirm, findsOneWidget);
    await t.tap(confirm);
    await t.pumpAndSettle();
    expect(welcome, findsOneWidget);
    await t.tap(welcome);
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('intro-next')), findsOneWidget);
    expect(s.welcomeSeen, true);
    final restored = MamaState(s.prefs);
    await t.pumpWidget(const SizedBox.shrink());
    await t.pumpWidget(host(restored, FirstRunFlow(state: restored)));
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('intro-next')), findsOneWidget);
    expect(confirm, findsNothing);
    expect(t.takeException(), isNull);
  });

  testWidgets('narrow language and welcome layouts in all eight locales',
      (t) async {
    await t.binding.setSurfaceSize(const Size(320, 568));
    addTearDown(() => t.binding.setSurfaceSize(null));
    for (final l in AppLanguage.values) {
      final s = await fresh();
      s.language = l;
      await t.pumpWidget(host(s, FirstRunFlow(state: s), scale: 1.3));
      await t.pumpAndSettle();
      expect(confirm.hitTestable(), findsOneWidget, reason: l.code);
      expect(t.takeException(), isNull, reason: l.code);
      await t.tap(confirm);
      await t.pumpAndSettle();
      expect(welcome.hitTestable(), findsOneWidget, reason: l.code);
      expect(t.takeException(), isNull, reason: l.code);
      await t.pumpWidget(const SizedBox.shrink());
    }
  });

  testWidgets('welcome benefit cards share width, height and aligned art',
      (t) async {
    addTearDown(() => t.binding.setSurfaceSize(null));
    for (final size in [
      const Size(320, 568),
      const Size(390, 844),
      const Size(460, 932)
    ]) {
      await t.binding.setSurfaceSize(size);
      for (final scale in [1.0, 1.3, 2.0]) {
        for (final locale in AppLanguage.values) {
          final s = await fresh();
          s.language = locale;
          await t.pumpWidget(host(
              s, WelcomeScreen(state: s, onBack: () {}, onStart: () {}),
              scale: scale));
          await t.pumpAndSettle();
          final cards = [Clay.baby, Clay.healthCheck, Clay.photoAlbum]
              .map((art) => find.byKey(ValueKey('welcome-benefit-${art.name}')))
              .toList();
          final reason = '${size.width}dp scale=$scale ${locale.code}';
          final first = t.getRect(cards.first);
          expect(first.height, greaterThanOrEqualTo(91.99), reason: reason);
          final firstIcon = t.getRect(
              find.descendant(of: cards.first, matching: find.byType(ClayArt)));
          for (final card in cards) {
            final rect = t.getRect(card);
            expect(rect.width, closeTo(first.width, 0.01), reason: reason);
            expect(rect.height, closeTo(first.height, 0.01), reason: reason);
            expect(rect.top, closeTo(first.top, 0.01), reason: reason);
            final icon = t.getRect(
                find.descendant(of: card, matching: find.byType(ClayArt)));
            expect(icon.top, closeTo(firstIcon.top, 0.01), reason: reason);
            expect(icon.width, closeTo(firstIcon.width, 0.01), reason: reason);
            expect(icon.height, closeTo(firstIcon.height, 0.01),
                reason: reason);
            final label = t.getRect(
                find.descendant(of: card, matching: find.byType(Text)));
            expect(label.bottom, lessThanOrEqualTo(rect.bottom),
                reason: reason);
          }
          expect(welcome.hitTestable(), findsOneWidget, reason: reason);
          expect(t.takeException(), isNull, reason: reason);
          await t.pumpWidget(const SizedBox.shrink());
        }
      }
    }
  });

  testWidgets('ad slots appear only after load, keep footer stable', (t) async {
    await t.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => t.binding.setSurfaceSize(null));
    final s = await fresh();
    final ads = OnboardingAdSlots();
    addTearDown(ads.dispose);
    await t.pumpWidget(host(s, FirstRunFlow(state: s, ads: ads)));
    await t.pumpAndSettle();
    final before = t.getBottomRight(confirm).dy;
    ads.setReady(OnboardingNativePlacement.language,
        (_) => const Text('QA native language'));
    await t.pumpAndSettle();
    expect(t.getBottomRight(confirm).dy, before);
    await t.scrollUntilVisible(
        find.byKey(const ValueKey('native_language')), 200,
        scrollable: find.byType(Scrollable).first);
    await t.pumpAndSettle();
    expect(find.text('QA native language'), findsOneWidget);
    ads.clear(OnboardingNativePlacement.language);
    await t.pumpAndSettle();
    expect(find.text('QA native language'), findsNothing);
    await t.tap(confirm);
    await t.pumpAndSettle();
    final welcomeY = t.getBottomRight(welcome).dy;
    ads.setReady(OnboardingNativePlacement.welcome,
        (_) => const Text('QA native welcome'));
    await t.pumpAndSettle();
    expect(t.getBottomRight(welcome).dy, welcomeY);
    expect(find.byKey(const ValueKey('native_welcome')), findsOneWidget);
    expect(find.byKey(const ValueKey('native_language')), findsNothing);
    await t.tap(welcome);
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('native_welcome')), findsNothing);
    expect(t.takeException(), isNull);
  });

  testWidgets('Spanish due-date method and custom calendar localized',
      (t) async {
    await t.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => t.binding.setSurfaceSize(null));
    final s = await fresh();
    await s.setLanguage(AppLanguage.es);
    await t.pumpWidget(host(
        s,
        Scaffold(
            body: Builder(
                builder: (c) => TextButton(
                      onPressed: () => showPregnancyDatingSheet(c, s),
                      child: const Text('Open'),
                    )))));
    await t.tap(find.text('Open'));
    await t.pumpAndSettle();
    expect(find.text('Establece tu fecha de parto'), findsOneWidget);
    final ref = find.byKey(const ValueKey('dating-reference'));
    await t.ensureVisible(ref);
    await t.tap(ref);
    await t.pumpAndSettle();
    expect(find.text('Confirmar fecha'), findsOneWidget);
    await t.tap(find.text('Confirmar fecha'));
    await t.pumpAndSettle();
    expect(find.text('Aplicar fecha de parto'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('existing profile bypasses new pages', (t) async {
    final s = await fresh();
    await s.setProfile('Linh', DateTime.now().add(const Duration(days: 100)));
    await t.pumpWidget(host(s, LaunchGate(state: s)));
    await t.pump(const Duration(seconds: 5));
    await t.pumpAndSettle();
    expect(find.byType(Shell), findsOneWidget);
    expect(confirm, findsNothing);
    expect(welcome, findsNothing);
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox.shrink());
  });
  testWidgets('all languages open the real dashboard and navigation',
      (t) async {
    await t.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => t.binding.setSurfaceSize(null));
    for (final l in AppLanguage.values) {
      final s = await fresh();
      await s.setProfile('QA', DateTime.now().add(const Duration(days: 140)));
      await s.setLanguage(l);
      await t.pumpWidget(host(s, Shell(state: s)));
      await t.pumpAndSettle();
      expect(find.byType(NavigationBar), findsOneWidget, reason: l.code);
      for (final nav in ['Calendar', 'Tools', 'Learn', 'Profile']) {
        final vi = {
          'Calendar': 'Lịch',
          'Tools': 'Công cụ',
          'Learn': 'Kiến thức',
          'Profile': 'Cá nhân'
        }[nav]!;
        final target = find.descendant(
            of: find.byType(NavigationBar),
            matching: find.text(l.translate(vi, nav)));
        expect(target, findsOneWidget, reason: l.code);
        await t.tap(target);
        await t.pumpAndSettle();
        expect(t.takeException(), isNull, reason: '${l.code}: $nav');
      }
      await t.pumpWidget(const SizedBox.shrink());
    }
  });
}
