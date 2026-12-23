import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mama_journey/main.dart';
import 'package:mama_journey/screens/care.dart';
import 'qa_fixture.dart';

void main() {
  setUpAll(loadQAFonts);

  testWidgets('home groups today care in one card without tool duplicates',
      (t) async {
    await t.binding.setSurfaceSize(const Size(390, 2400));
    addTearDown(() => t.binding.setSurfaceSize(null));
    final s = await qaState();
    await t.pumpWidget(qaApp(Shell(state: s), english: false));
    await t.pumpAndSettle();
    final card = find.byKey(const ValueKey('home-today-card'));
    expect(card, findsOneWidget);
    for (final text in ['Nước uống', 'Lịch chăm sóc', 'Khám thai định kỳ']) {
      expect(find.descendant(of: card, matching: find.text(text)),
          findsOneWidget,
          reason: text);
    }
    // These now live only in the Tools tab.
    for (final text in [
      'Chuẩn bị cho hành trình',
      'Công cụ cho mẹ',
      'Album thai kỳ',
      'Bé tuần này',
    ]) {
      expect(find.text(text), findsNothing, reason: text);
    }
    await t.tap(find.byKey(const ValueKey('home-next-visit')));
    await t.pumpAndSettle();
    expect(find.byType(AppointmentsScreen), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
