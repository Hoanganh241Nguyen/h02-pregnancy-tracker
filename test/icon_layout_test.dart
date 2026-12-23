import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mama_journey/state.dart';
import 'package:mama_journey/theme.dart';
import 'package:mama_journey/guide_data.dart';
import 'package:mama_journey/screens/extras.dart';
import 'package:mama_journey/screens/insights.dart';
import 'package:mama_journey/screens/tools.dart';
import 'package:mama_journey/screens/calendar.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('78 original line icon glyphs are distinct and bundled', () async {
    expect(MamaIcons.all.length, 78);
    expect(MamaIcons.all.values.map((e) => e.codePoint).toSet().length, 78);
    expect(
        MamaIcons.all.values.every((e) => e.fontFamily == MamaIcons.fontFamily),
        isTrue);
    final bytes = await rootBundle.load('assets/fonts/MamaJourneyIcons.ttf');
    expect(bytes.lengthInBytes, greaterThan(10000));
  });
  test('all clay art has a unique bundled asset', () async {
    expect(Clay.values.length, 65);
    final paths = Clay.values.map((e) => e.assetPath).toSet();
    expect(paths.length, Clay.values.length);
    for (final path in paths) {
      final bytes = await rootBundle.load(path);
      expect(bytes.lengthInBytes, greaterThan(1000), reason: path);
    }
  });
  test('all 48 guide articles have distinct topic art', () {
    expect(guideArticles.map(articleArt).toSet().length, guideArticles.length);
    expect(clayForIcon(MamaIcons.ultrasound), Clay.ultrasound);
    expect(clayForIcon(MamaIcons.footprints), Clay.kicks);
    expect(clayForIcon(MamaIcons.pulse), Clay.bloodPressure);
    expect(clayForIcon(MamaIcons.expenses), Clay.expenses);
  });
  testWidgets('quick capture has 10 unique actions and unique art',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final s = MamaState(await SharedPreferences.getInstance());
    await s.setProfile('Linh', DateTime.now().add(const Duration(days: 120)));
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await tester.pumpWidget(MaterialApp(
        theme: mamaTheme(),
        home: Scaffold(
            body: Builder(
                builder: (c) => TextButton(
                    onPressed: () => showQuickCapture(c, s),
                    child: const Text('Open'))))));
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    final icons = tester
        .widgetList<ClayArt>(find.byType(ClayArt))
        .map((e) => e.art)
        .toList();
    expect(icons.length, 11); // header + ten actions
    expect(icons.toSet().length, 11);
    expect(tester.takeException(), isNull);
    await tester.binding.setSurfaceSize(null);
  });
  testWidgets('tools grid is readable and navigable at narrow size',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final s = MamaState(await SharedPreferences.getInstance());
    await s.setProfile('Linh', DateTime.now().add(const Duration(days: 120)));
    await tester.binding.setSurfaceSize(const Size(320, 740));
    await tester.pumpWidget(MaterialApp(
        theme: mamaTheme(), home: Scaffold(body: ToolsScreen(state: s))));
    await tester.pumpAndSettle();
    expect(find.text('Theo dõi sức khỏe'), findsOneWidget);
    expect(find.text('Nhật ký sức khỏe'), findsOneWidget);
    expect(tester.takeException(), isNull);
    // The weekly picks card sits above the grid, so bring the tile in view.
    await tester.ensureVisible(find.text('Nhật ký sức khỏe'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nhật ký sức khỏe'));
    await tester.pumpAndSettle();
    expect(find.text('Mẹ hôm nay thế nào?'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.binding.setSurfaceSize(null);
  });
  testWidgets('calendar search accessible from top-level header',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final s = MamaState(await SharedPreferences.getInstance());
    await s.setProfile('Linh', DateTime.now().add(const Duration(days: 120)));
    await tester.binding.setSurfaceSize(const Size(320, 740));
    await tester.pumpWidget(MaterialApp(
        theme: mamaTheme(), home: Scaffold(body: CalendarScreen(state: s))));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Tìm trong nhật ký'), findsOneWidget);
    await tester.tap(find.byTooltip('Tìm trong nhật ký'));
    await tester.pumpAndSettle();
    expect(find.text('Tìm trong nhật ký'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.binding.setSurfaceSize(null);
  });
}
