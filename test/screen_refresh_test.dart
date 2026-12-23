import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mama_journey/screens/care.dart';
import 'package:mama_journey/screens/insights.dart';
import 'package:mama_journey/screens/pregnancy_extras.dart';
import 'qa_fixture.dart';

void main() {
  setUpAll(loadQAFonts);

  Future<void> mount(WidgetTester t, Widget page) async {
    await t.binding.setSurfaceSize(const Size(390, 1400));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(qaApp(page, english: false));
    await t.pumpAndSettle();
  }

  testWidgets('insights: weekly reads, colored topics and read progress',
      (t) async {
    final s = await qaState(populated: false);
    await s.markArticleRead('bag');
    await mount(t, Scaffold(body: InsightsScreen(state: s)));
    expect(find.text('Đọc trong tuần 20'), findsOneWidget);
    expect(find.byKey(const ValueKey('guide-featured')), findsOneWidget);
    expect(find.text('Đã đọc 1/48'), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('topic-nutrition')));
    await t.pumpAndSettle();
    // Filtering hides the weekly carousel and narrows the list.
    expect(find.byKey(const ValueKey('guide-featured')), findsNothing);
    expect(find.text('Dinh dưỡng'), findsWidgets);
    expect(t.takeException(), isNull);
  });

  testWidgets('birth plan ideas append and update the filled counter',
      (t) async {
    final s = await qaState(populated: false);
    await mount(t, BirthPlanScreen(state: s));
    expect(find.text('Đã điền 0/6 mục'), findsOneWidget);
    final idea = find.widgetWithText(ActionChip, 'Da kề da ngay sau sinh');
    await t.ensureVisible(idea);
    await t.tap(idea);
    await t.tap(idea); // a second tap must not duplicate the line
    await t.pumpAndSettle();
    expect(find.text('Đã điền 1/6 mục'), findsOneWidget);
    final field = t.widget<TextField>(
        find.widgetWithText(TextField, 'Mong muốn chăm sóc bé sau sinh'));
    expect(field.controller!.text, 'Da kề da ngay sau sinh');
  });

  testWidgets('to-dos group by trimester and mark the current one', (t) async {
    final s = await qaState(populated: false);
    await mount(t, PreparationScreen(state: s));
    expect(find.text('Tam cá nguyệt 1'), findsOneWidget);
    expect(find.text('Tam cá nguyệt 2'), findsOneWidget);
    expect(find.byKey(const ValueKey('plan-current-group')), findsOneWidget);
    expect(find.textContaining('đến lúc làm'), findsWidgets);
  });

  testWidgets('baby names show meanings and A–Z letter headers', (t) async {
    final s = await qaState(populated: false);
    await mount(t, BabyNamesScreen(state: s));
    expect(find.byKey(const ValueKey('name-letter-A')), findsOneWidget);
    expect(find.byKey(const ValueKey('name-meaning-An Nhiên')), findsOneWidget);
    expect(find.text('Bình yên, tự tại'), findsOneWidget);
  });
}
