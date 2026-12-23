import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mama_journey/screens/calendar.dart';
import 'package:mama_journey/screens/care.dart';
import 'package:mama_journey/screens/extras.dart';
import 'package:mama_journey/screens/routines.dart';
import 'package:mama_journey/screens/tools.dart';
import 'package:mama_journey/sheets.dart';
import 'package:mama_journey/state.dart';
import 'package:mama_journey/theme.dart';
import 'qa_fixture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadQAFonts);
  final editors = <String, Future<dynamic> Function(BuildContext, MamaState)>{
    'diary': (c, s) => showLogEditor(c, s, DateTime.now()),
    'appointment': (c, s) => showAppointmentEditor(c, s),
    'weight': (c, s) => showWeightEditor(c, s),
    'vitals': (c, s) => editVital(c, s),
    'medical': (c, s) => showMedicalEditor(c, s),
    'expense': (c, s) => showExpenseEditor(c, s),
    'routine': (c, s) => showRoutineEditor(c, s),
  };
  for (final entry in editors.entries) {
    for (final english in [false, true]) {
      testWidgets(
          'responsive ${entry.key} / ${english ? 'EN' : 'VI'} compact + keyboard',
          (t) async {
        const size = Size(320, 568);
        await t.binding.setSurfaceSize(size);
        t.view.devicePixelRatio = 1;
        t.view.physicalSize = size;
        addTearDown(() {
          t.view.resetPhysicalSize();
          t.view.resetDevicePixelRatio();
          t.view.resetViewInsets();
          return t.binding.setSurfaceSize(null);
        });
        final s = await qaState(english: english);
        late BuildContext opener;
        await t.pumpWidget(qaApp(Builder(builder: (c) {
          opener = c;
          return const Scaffold();
        }), english: english, scale: 1.2));
        entry.value(opener, s);
        await t.pumpAndSettle();
        expect(t.takeException(), isNull, reason: 'opening');
        final field = find.byType(TextField).first;
        await t.ensureVisible(field);
        await t.pumpAndSettle();
        await t.tap(field);
        t.view.viewInsets = const FakeViewPadding(bottom: 240);
        await t.pumpAndSettle();
        expect(t.takeException(), isNull, reason: 'keyboard');
        final footer = find.descendant(
            of: find.byType(MamaSheet), matching: find.byType(PrimaryAction));
        final rect = t.getRect(footer);
        expect(rect.bottom, lessThanOrEqualTo(328.1),
            reason: 'save above keyboard');
        expect(rect.top, greaterThan(0));
        t.view.resetViewInsets();
        await t.pumpAndSettle();
        t.state<NavigatorState>(find.byType(Navigator)).pop();
        await t.pumpAndSettle();
        expect(t.takeException(), isNull, reason: 'dismissal');
      });
    }
  }
}
