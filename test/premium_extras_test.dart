import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mama_journey/state.dart';
import 'package:mama_journey/theme.dart';
import 'package:mama_journey/premium.dart';
import 'package:mama_journey/screens/paywall.dart';
import 'package:mama_journey/screens/pregnancy_extras.dart';
import 'package:mama_journey/screens/profile.dart';
import 'qa_fixture.dart';

class TestStore implements PremiumStore {
  int purchases = 0, restores = 0;
  PremiumPeriod? lastPeriod;
  bool unavailable = false;
  @override
  Future<List<PremiumOffer>> loadOffers() async {
    if (unavailable) throw StateError('offline');
    return const [
      PremiumOffer(
          period: PremiumPeriod.monthly,
          productId: 'test.month',
          formattedPrice: 'TEST 5',
          billingSummary: 'Test monthly renewal'),
      PremiumOffer(
          period: PremiumPeriod.yearly,
          productId: 'test.year',
          formattedPrice: 'TEST 40',
          billingSummary: 'Test annual renewal'),
    ];
  }

  @override
  Future<PremiumResult> purchase(PremiumOffer offer) async {
    purchases++;
    lastPeriod = offer.period;
    return PremiumResult.cancelled;
  }

  @override
  Future<PremiumResult> restore() async {
    restores++;
    return PremiumResult.unavailable;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadQAFonts);
  test('extras persist, edit by id, delete and privacy reset', () async {
    final s = await qaState(populated: false);
    await s.upsertExtra(
        s.customBabyNames, const BabyNameIdea('n', 'Mila', 'Note'));
    await s.toggleBabyName('n');
    await s.upsertExtra(s.visitQuestions, const VisitQuestion('q', 'Question'));
    await s.upsertExtra(s.visitQuestions,
        const VisitQuestion('q', 'Question', answer: 'Answer', answered: true));
    await s.upsertExtra(
        s.glucoseReadings,
        GlucoseReading('g', 5.4, GlucoseUnit.mmolL, GlucoseContext.fasting,
            DateTime(2026, 12, 20, 7, 30), 'Note'));
    await s.upsertExtra(
        s.careContacts, const CareContact('c', 'Contact', 'Doctor', '000'));
    final restored = MamaState(s.prefs);
    expect(restored.customBabyNames.single.name, 'Mila');
    expect(restored.favoriteBabyNames, contains('n'));
    expect(restored.visitQuestions.single.answered, isTrue);
    expect(restored.visitQuestions.single.answer, 'Answer');
    expect(restored.glucoseReadings.single.unit, GlucoseUnit.mmolL);
    expect(restored.glucoseReadings.single.time, DateTime(2026, 12, 20, 7, 30));
    expect(restored.careContacts.single.phone, '000');
    await restored.deleteExtra(restored.customBabyNames, 'n');
    expect(MamaState(s.prefs).favoriteBabyNames, isEmpty);
    await restored.reset();
    final reset = MamaState(s.prefs);
    expect(reset.visitQuestions, isEmpty);
    expect(reset.glucoseReadings, isEmpty);
    expect(reset.careContacts, isEmpty);
  });
  test('legacy and corrupt optional record migration', () async {
    SharedPreferences.setMockInitialValues({
      MamaState.storageKey: jsonEncode({
        'name': 'Legacy',
        'dueDate': '2027-05-20',
        'customBabyNames': [
          {'id': 'bad', 'name': ''},
          {'id': 'good', 'name': 'An'}
        ],
        'glucoseReadings': [
          {'value': -1}
        ],
        'visitQuestions': null
      })
    });
    final s = MamaState(await SharedPreferences.getInstance());
    expect(s.ready, isTrue);
    expect(s.name, 'Legacy');
    expect(s.customBabyNames.single.name, 'An');
    expect(s.glucoseReadings, isEmpty);
    expect(s.careContacts, isEmpty);
  });
  test('glucose validates decimals without diagnosis or mixing units', () {
    expect(GlucoseReading.parseValue('5,4'), 5.4);
    expect(GlucoseReading.parseValue(' 103 '), 103);
    for (final invalid in [
      '',
      '0',
      '-3',
      'NaN',
      'Infinity',
      '1e10',
      '1,2,3',
      'abc'
    ]) {
      expect(GlucoseReading.parseValue(invalid), isNull);
    }
  });
  Future<MamaState> show(
      WidgetTester t, Widget Function(MamaState) page) async {
    final s = await qaState(english: true, populated: false);
    const size = Size(390, 844);
    await t.binding.setSurfaceSize(size);
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = size;
    addTearDown(() {
      t.view.resetPhysicalSize();
      t.view.resetDevicePixelRatio();
      return t.binding.setSurfaceSize(null);
    });
    await t.pumpWidget(qaApp(page(s), english: true));
    await t.pumpAndSettle();
    return s;
  }

  Future<void> tap(WidgetTester t, Finder f) async {
    await t.ensureVisible(f.first);
    await t.tap(f.first);
    await t.pumpAndSettle();
  }

  testWidgets('baby names search, favorite, custom name, edit and delete',
      (t) async {
    final s = await show(t, (s) => BabyNamesScreen(state: s));
    await t.enterText(find.byType(TextField), 'Emma');
    await t.pumpAndSettle();
    expect(find.text('Emma'), findsWidgets);
    await tap(t, find.byTooltip('Save favorite'));
    expect(s.favoriteBabyNames, contains('suggested:Emma'));
    await tap(t, find.text('Add your own name'));
    await t.enterText(find.byType(TextFormField).first, 'Mila');
    await t.enterText(find.byType(TextFormField).last, 'Our favorite');
    await tap(t, find.text('Save'));
    expect(s.customBabyNames.single.name, 'Mila');
    expect(find.text('Mila'), findsOneWidget);
    await tap(t, find.byTooltip('Options'));
    await tap(t, find.text('Edit'));
    await t.enterText(find.byType(TextFormField).first, 'Mia');
    await tap(t, find.text('Save'));
    expect(s.customBabyNames.single.name, 'Mia');
    await tap(t, find.byTooltip('Options'));
    await tap(t, find.text('Delete'));
    await tap(t, find.text('Delete'));
    expect(s.customBabyNames, isEmpty);
    expect(t.takeException(), isNull);
  });
  testWidgets('visit notebook required question and checkoff/filter',
      (t) async {
    final s = await show(t, (s) => VisitQuestionsScreen(state: s));
    await tap(t, find.text('Add a question'));
    await tap(t, find.text('Save'));
    expect(find.text('Required'), findsOneWidget);
    await t.enterText(find.byType(TextFormField).first, 'Next visit?');
    await t.enterText(find.byType(TextFormField).last, 'Monday');
    await tap(t, find.text('Save'));
    expect(s.visitQuestions.single.answer, 'Monday');
    await tap(t, find.byType(Checkbox));
    expect(s.visitQuestions.single.answered, isTrue);
    await tap(t, find.text('Open'));
    expect(find.text('Next visit?'), findsNothing);
    expect(t.takeException(), isNull);
  });
  testWidgets('glucose invalid value, unit, context, persistence and filter',
      (t) async {
    final s = await show(t, (s) => GlucoseScreen(state: s));
    await tap(t, find.text('Log reading'));
    await tap(t, find.text('Save'));
    expect(s.glucoseReadings, isEmpty);
    await tap(t, find.text('mmol/L').last);
    await tap(t, find.text('After meal'));
    await t.enterText(find.byType(TextFormField).first, '5,4');
    await tap(t, find.text('Save'));
    expect(s.glucoseReadings.single.value, 5.4);
    expect(s.glucoseReadings.single.context, GlucoseContext.afterMeal);
    expect(s.glucoseReadings.single.unit, GlucoseUnit.mmolL);
    await tap(t, find.text('mg/dL'));
    expect(find.text('5.4 mmol/L'), findsNothing);
    expect(t.takeException(), isNull);
  });
  testWidgets('care contacts add and edit', (t) async {
    final s = await show(t, (s) => CareContactsScreen(state: s));
    await tap(t, find.text('Add contact'));
    await t.enterText(find.byType(TextFormField).at(0), 'Doctor');
    await t.enterText(find.byType(TextFormField).at(1), 'Clinic');
    await t.enterText(find.byType(TextFormField).at(2), '000 000');
    await tap(t, find.text('Save'));
    expect(s.careContacts.single.phone, '000 000');
    await tap(t, find.byTooltip('Options'));
    await tap(t, find.text('Edit'));
    await t.enterText(find.byType(TextFormField).at(2), '111 111');
    await tap(t, find.text('Save'));
    expect(MamaState(s.prefs).careContacts.single.phone, '111 111');
    expect(t.takeException(), isNull);
  });
  testWidgets(
      'production paywall no price or purchase, selected plan and free exit',
      (t) async {
    await show(t, (s) => Scaffold(body: SettingsScreen(state: s)));
    await tap(t, find.text('mamá. plus'));
    expect(find.byType(PaywallScreen), findsOneWidget);
    final action = t.widget<PrimaryAction>(find.byType(PrimaryAction));
    expect(action.onPressed, isNull);
    await tap(t, find.byKey(const ValueKey('paywall-monthly')));
    expect(
        t.widget<PrimaryAction>(find.byType(PrimaryAction)).onPressed, isNull);
    await tap(t, find.byKey(const ValueKey('paywall-continue-free')));
    expect(find.byType(PaywallScreen), findsNothing);
    expect(find.byType(SettingsScreen), findsOneWidget);
  });
  testWidgets('injected store uses supplied prices and selected plan only',
      (t) async {
    final store = TestStore();
    await show(t, (s) => PaywallScreen(state: s, store: store));
    expect(find.text('Test annual renewal'), findsOneWidget);
    await tap(t, find.byKey(const ValueKey('paywall-monthly')));
    expect(find.text('Test monthly renewal'), findsOneWidget);
    await tap(t, find.text('Continue with Mamá Plus'));
    expect(store.purchases, 1);
    expect(store.lastPeriod, PremiumPeriod.monthly);
    await tap(t, find.text('Restore purchases'));
    expect(store.restores, 1);
    expect(t.takeException(), isNull);
  });
  testWidgets('store failure remains disabled', (t) async {
    final store = TestStore()..unavailable = true;
    await show(t, (s) => PaywallScreen(state: s, store: store));
    expect(
        t.widget<PrimaryAction>(find.byType(PrimaryAction)).onPressed, isNull);
    expect(store.purchases, 0);
  });
  testWidgets(
      'Vietnamese name search ignores accents; favorites survive language changes',
      (t) async {
    final s = await qaState(populated: false);
    await t.pumpWidget(qaApp(BabyNamesScreen(state: s), english: false));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField), 'An Nhien');
    await t.pumpAndSettle();
    expect(find.text('An Nhiên'), findsOneWidget);
    await tap(t, find.byTooltip('Lưu yêu thích'));
    expect(s.favoriteBabyNames, contains('suggested:An Nhiên'));
    s.english = true;
    await s.save();
    await t.pumpWidget(qaApp(BabyNamesScreen(state: s), english: true));
    await t.pumpAndSettle();
    await tap(t, find.text('Favorites'));
    expect(find.text('An Nhiên'), findsOneWidget);
  });

  testWidgets(
      'new screens and paywall fit all eight languages at compact width',
      (t) async {
    const size = Size(320, 640);
    await t.binding.setSurfaceSize(size);
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = size;
    addTearDown(() {
      t.view.resetPhysicalSize();
      t.view.resetDevicePixelRatio();
      return t.binding.setSurfaceSize(null);
    });
    final s = await qaState();
    for (final lang in AppLanguage.values) {
      s.language = lang;
      for (final page in <Widget>[
        BabyNamesScreen(state: s),
        VisitQuestionsScreen(state: s),
        GlucoseScreen(state: s),
        CareContactsScreen(state: s),
        PaywallScreen(state: s)
      ]) {
        await t.pumpWidget(MaterialApp(
            theme: qaTheme(),
            locale: lang.locale,
            supportedLocales: AppLanguage.values.map((l) => l.locale).toList(),
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            builder: (c, child) => MediaQuery(
                data: MediaQuery.of(c)
                    .copyWith(textScaler: TextScaler.linear(1.2)),
                child: child!),
            home: page));
        await t.pumpAndSettle();
        expect(t.takeException(), isNull,
            reason: '${lang.code} ${page.runtimeType}');
        final lists = find.byType(ListView);
        if (lists.evaluate().isNotEmpty) {
          final scroll = t.state<ScrollableState>(find
              .descendant(of: lists.first, matching: find.byType(Scrollable))
              .first);
          scroll.position.jumpTo(scroll.position.maxScrollExtent);
          await t.pumpAndSettle();
          expect(t.takeException(), isNull,
              reason: 'scroll ${lang.code} ${page.runtimeType}');
        }
        await t.pumpWidget(const SizedBox.shrink());
      }
    }
  });
}
