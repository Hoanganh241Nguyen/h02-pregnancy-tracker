import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mama_journey/screens/due_date_fireworks.dart';
import 'package:mama_journey/screens/postpartum.dart';
import 'package:mama_journey/state.dart';
import 'qa_fixture.dart';

double progress(WidgetTester t) => (t
        .widget<CustomPaint>(
            find.byKey(const ValueKey('due-date-fireworks-paint')))
        .painter! as DueDateFireworksPainter)
    .progress
    .value;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('fireworks advance then settle without repeating', (t) async {
    await t.pumpWidget(const MaterialApp(
      home: Center(
          child: SizedBox(width: 280, height: 190, child: DueDateFireworks())),
    ));
    await t.pump();
    expect(progress(t), lessThan(.1));
    await t.pump(const Duration(milliseconds: 850));
    expect(progress(t), greaterThan(.1));
    expect(progress(t), lessThan(1));
    await t.pump(const Duration(seconds: 4));
    expect(progress(t), 1);
    await t.pump(const Duration(seconds: 2));
    expect(progress(t), 1);
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
      'reduced motion displays static decoration and can stop in flight',
      (t) async {
    Widget scene(bool reduced) => MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: reduced),
            child: child!,
          ),
          home: const Center(
              child:
                  SizedBox(width: 275, height: 190, child: DueDateFireworks())),
        );
    await t.pumpWidget(scene(false));
    await t.pump(const Duration(milliseconds: 600));
    expect(progress(t), lessThan(1));
    await t.pumpWidget(scene(true));
    await t.pump();
    expect(progress(t), 1);
    await t.pumpWidget(scene(false));
    await t.pump(const Duration(seconds: 1));
    expect(progress(t), 1);
    await t.pumpWidget(const SizedBox.shrink());
    await t.pumpWidget(scene(true));
    expect(progress(t), 1);
  });

  testWidgets('due-date sheet can be closed while fireworks still play',
      (t) async {
    final state = await qaState(populated: false);
    await state.setProfile('Linh', dayOnly(DateTime.now()));
    await t.pumpWidget(qaApp(
        Scaffold(
          body: Builder(
              builder: (c) => TextButton(
                    onPressed: () => showDueMilestone(c, state),
                    child: const Text('Open milestone'),
                  )),
        ),
        english: false));
    await t.tap(find.text('Open milestone'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 420));
    expect(progress(t), lessThan(1));
    expect(find.text('Ngày dự sinh đã đến!'), findsOneWidget);
    expect(find.text('Bé đã chào đời'), findsOneWidget);
    final wait = find.text('Mẹ vẫn đang chờ bé');
    await t.ensureVisible(wait);
    await t.tap(wait);
    await t.pumpAndSettle();
    expect(find.byType(DueDateFireworks), findsNothing);
    expect(state.isPostpartum, isFalse);
    expect(t.takeException(), isNull);
  });
}
