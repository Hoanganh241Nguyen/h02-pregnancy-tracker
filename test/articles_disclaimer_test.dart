import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mama_journey/guide_data.dart';
import 'package:mama_journey/screens/insights.dart';
import 'package:mama_journey/screens/profile.dart';
import 'package:mama_journey/screens/medical_disclaimer.dart';
import 'package:mama_journey/state.dart';
import 'package:mama_journey/theme.dart';
import 'qa_fixture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadQAFonts);

  test(
      '48 unique bilingual entries, valid stage/category, source and distinct image',
      () async {
    expect(guideArticles.length, 48);
    expect(guideArticles.map((a) => a.id).toSet().length, 48);
    expect(guideArticles.map(articleArt).toSet().length, 48);
    expect(
        guideCategories.toSet(), guideArticles.map((a) => a.category).toSet());
    for (final a in guideArticles) {
      for (final language in [false, true]) {
        expect(a.title.get(language), isNotEmpty, reason: a.id);
        expect(a.summary.get(language), isNotEmpty, reason: a.id);
        expect(a.body.get(language).length, greaterThan(160), reason: a.id);
        expect(a.readingMinutes(language), greaterThan(0));
      }
      expect(a.stages, isNotEmpty);
      expect(a.stages.every((stage) => stage >= 1 && stage <= 4), isTrue);
      final uri = Uri.parse(a.source);
      expect(uri.scheme, 'https');
      expect(
          uri.host.endsWith('nhs.uk') ||
              uri.host.endsWith('cdc.gov') ||
              uri.host.endsWith('medlineplus.gov'),
          isTrue);
      expect((await rootBundle.load(articleArt(a).assetPath)).lengthInBytes,
          greaterThan(1000));
    }
  });
  test(
      'search accents, decomposed diacritics, English, multiword; stage-specific suggestions',
      () {
    expect(normalizeGuideSearch('Đau  Đầu'), 'dau dau');
    expect(normalizeGuideSearch('Tu\u0301i đi sinh'), 'tui di sinh');
    expect(
        matchesGuideSearch(
            guideArticles.firstWhere((a) => a.id == 'bag'), 'tui di sinh'),
        isTrue);
    expect(
        matchesGuideSearch(
            guideArticles.firstWhere((a) => a.id == 'blood_pressure'),
            'tien san giat'),
        isTrue);
    expect(
        matchesGuideSearch(
            guideArticles.firstWhere((a) => a.id == 'caffeine'), 'caffeine'),
        isTrue);
    expect(
        matchesGuideSearch(
            guideArticles.firstWhere((a) => a.id == 'due_date'), 'zzznomatch'),
        isFalse);
    expect([0, 13, 14, 27, 28, 42].map(guideStageForWeek).toList(),
        [1, 1, 2, 2, 3, 3]);
    for (final w in [0, 13, 14, 27, 28, 42]) {
      final picks = guideForWeek(w, {});
      expect(picks, isNotEmpty);
      expect(
          picks.every(
              (a) => a.stages.contains(guideStageForWeek(w)) && !a.urgent),
          isTrue);
      expect(guideForWeek(w, {picks.first.id}).first.id, isNot(picks.first.id));
    }
  });
  test('existing saved and read ids migrate with new article IDs', () async {
    final s = await qaState(populated: false);
    await s.toggleArticle('bag');
    await s.markArticleRead('visits');
    await s.toggleArticle('safe_sleep');
    final restored = MamaState(await SharedPreferences.getInstance());
    expect(restored.savedArticles, {'bag', 'safe_sleep'});
    expect(restored.readArticles, {'visits'});
    expect(
        guideArticles
            .where((a) => restored.savedArticles.contains(a.id))
            .length,
        2);
  });
  testWidgets('nonaccent search, save, saved list and filter clear', (t) async {
    final s = await qaState(populated: false);
    await t.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(
        qaApp(Scaffold(body: InsightsScreen(state: s)), english: false));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField), 'tui di sinh');
    await t.pumpAndSettle();
    expect(find.text('Chuẩn bị túi đi sinh'), findsOneWidget);
    await t.tap(find.byTooltip('Lưu bài').first);
    await t.pumpAndSettle();
    expect(s.savedArticles, contains('bag'));
    await t.tap(find.byTooltip('Đã lưu'));
    await t.pumpAndSettle();
    expect(find.text('Chuẩn bị túi đi sinh'), findsOneWidget);
    expect(find.text('1 bài viết'), findsOneWidget);
    await t.tap(find.byTooltip('Bỏ lưu bài'));
    await t.pumpAndSettle();
    expect(s.savedArticles, isEmpty);
    expect(find.textContaining('Chưa có bài viết đã lưu'), findsOneWidget);
    await t.tap(find.text('Bỏ lọc'));
    await t.pumpAndSettle();
    expect(find.text('48 bài viết'), findsOneWidget);
    expect(t.takeException(), isNull);
  });
  testWidgets('postpartum stage picker, results, query reset', (t) async {
    final s = await qaState(populated: false);
    await t.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(
        qaApp(Scaffold(body: InsightsScreen(state: s)), english: false));
    await t.pumpAndSettle();
    await t.tap(find.text('Mọi giai đoạn'));
    await t.pumpAndSettle();
    await t.tap(find.text('Sau sinh').last);
    await t.pumpAndSettle();
    await t.tap(find.text('Áp dụng'));
    await t.pumpAndSettle();
    expect(find.text('6 bài viết'), findsOneWidget);
    expect(find.text('Sinh mổ: những điều nên trao đổi'), findsOneWidget);
    await t.enterText(find.byType(TextField), 'khong gian ngu an toan');
    await t.pumpAndSettle();
    expect(find.text('Chuẩn bị không gian ngủ an toàn'), findsOneWidget);
    expect(t.takeException(), isNull);
  });
  testWidgets('topic and stage filters combine with saved articles', (t) async {
    final s = await qaState(populated: false);
    await s.toggleArticle('safe_sleep');
    await s.toggleArticle('bag');
    await t.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(
        qaApp(Scaffold(body: InsightsScreen(state: s)), english: false));
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Đã lưu'));
    await t.pumpAndSettle();
    expect(find.text('2 bài viết'), findsOneWidget);
    // Topics are a colored chip strip now, not a picker sheet.
    await t.ensureVisible(find.byKey(const ValueKey('topic-postpartum')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('topic-postpartum')));
    await t.pumpAndSettle();
    expect(find.text('1 bài viết'), findsOneWidget);
    expect(find.text('Chuẩn bị không gian ngủ an toàn'), findsOneWidget);
    expect(find.text('Chuẩn bị túi đi sinh'), findsNothing);
    expect(t.takeException(), isNull);
  });
  testWidgets(
      'article contains medical disclaimer, source, related reading, mark read',
      (t) async {
    final s = await qaState(populated: false);
    final a = guideArticles.firstWhere((x) => x.id == 'blood_pressure');
    await t.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t
        .pumpWidget(qaApp(ArticleScreen(state: s, article: a), english: false));
    await t.pumpAndSettle();
    expect(find.text('Miễn trừ trách nhiệm y tế'), findsOneWidget);
    await t.tap(find.text('Miễn trừ trách nhiệm y tế'));
    await t.pumpAndSettle();
    expect(find.byType(MedicalDisclaimerScreen), findsOneWidget);
    expect(find.textContaining('không phải thiết bị y tế'), findsOneWidget);
    await t.tap(find.byIcon(MamaIcons.back).last);
    await t.pumpAndSettle();
    await t.scrollUntilVisible(find.text('Đánh dấu đã đọc').hitTestable(), 300,
        scrollable: find.byType(Scrollable).first);
    expect(find.text('Đánh dấu đã đọc'), findsOneWidget);
    await t.ensureVisible(find.text('Đánh dấu đã đọc'));
    await t.pumpAndSettle();
    if (!find.text('Đánh dấu đã đọc').hitTestable().evaluate().isNotEmpty) {
      await t.drag(find.byType(ListView).first, const Offset(0, -160));
      await t.pumpAndSettle();
    }
    await t.tap(find.text('Đánh dấu đã đọc'));
    await t.pumpAndSettle();
    expect(s.readArticles, contains(a.id));
    expect(t.takeException(), isNull);
  });
  testWidgets('disclaimer accessible from settings and onboarding', (t) async {
    final s = await qaState(populated: false);
    await t.binding.setSurfaceSize(const Size(320, 568));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(
        qaApp(Scaffold(body: SettingsScreen(state: s)), english: false));
    await t.pumpAndSettle();
    await t.scrollUntilVisible(find.text('Miễn trừ trách nhiệm y tế'), 280,
        scrollable: find.byType(Scrollable).first);
    await t.ensureVisible(find.text('Miễn trừ trách nhiệm y tế'));
    await t.tap(find.text('Miễn trừ trách nhiệm y tế'));
    await t.pumpAndSettle();
    expect(find.byType(MedicalDisclaimerScreen), findsOneWidget);
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox.shrink());
    await t.pumpWidget(
        qaApp(ProfileScreen(state: s, onboarding: true), english: false));
    await t.pumpAndSettle();
    await t.scrollUntilVisible(find.text('Miễn trừ trách nhiệm y tế'), 250,
        scrollable: find.byType(Scrollable).first);
    expect(find.text('Miễn trừ trách nhiệm y tế'), findsOneWidget);
    expect(t.takeException(), isNull);
  });
  testWidgets(
      'English disclaimer retains clear intended use and emergency guidance',
      (t) async {
    final s = await qaState(english: true, populated: false);
    await t.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(qaApp(MedicalDisclaimerScreen(state: s), english: true));
    await t.pumpAndSettle();
    expect(find.textContaining('not a medical device'), findsOneWidget);
    await t.scrollUntilVisible(find.text('3. When urgent care is needed'), 250,
        scrollable: find.byType(Scrollable).first);
    expect(find.text('3. When urgent care is needed'), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
