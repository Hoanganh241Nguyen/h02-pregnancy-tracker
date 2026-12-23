import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mama_journey/screens/onboarding.dart';
import 'package:mama_journey/screens/pregnancy_dating_sheet.dart';
import 'package:mama_journey/date_pickers.dart';
import 'package:mama_journey/sheets.dart';
import 'package:mama_journey/state.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'qa_fixture.dart';

class _ModalCounter extends NavigatorObserver {
  int active = 0;
  int maximum = 0;
  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (route is PopupRoute) {
      active++;
      if (active > maximum) maximum = active;
    }
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (route is PopupRoute) active--;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadQAFonts);
  for (final english in [false, true]) {
    testWidgets(
        'one modal during onboarding dating and child back/cancel; english=$english',
        (t) async {
      final size = english ? const Size(320, 568) : const Size(390, 844);
      await t.binding.setSurfaceSize(size);
      addTearDown(() => t.binding.setSurfaceSize(null));
      SharedPreferences.setMockInitialValues({});
      final s = MamaState(await SharedPreferences.getInstance());
      s.english = english;
      await s.markOnboardingIntroSeen();
      final observer = _ModalCounter();
      final bottomSheets = find.byType(BottomSheet, skipOffstage: false);
      await t.pumpWidget(MaterialApp(
        theme: qaTheme(),
        navigatorObservers: [observer],
        home: OnboardingFlow(state: s),
      ));
      await t.pumpAndSettle();
      final dateCard = find.text(
          s.t('Tính hoặc nhập ngày dự sinh', 'Calculate or enter due date'));
      await t.ensureVisible(dateCard);
      // A second tap in the same frame must not push another route.
      await t.tap(dateCard);
      await t.tap(dateCard, warnIfMissed: false);
      await t.pumpAndSettle();
      expect(observer.active, 1);
      expect(bottomSheets, findsOneWidget);

      final reference = find.byKey(const ValueKey('dating-reference'));
      await t.ensureVisible(reference);
      await t.tap(reference);
      await t.pump(const Duration(milliseconds: 80));
      expect(observer.active, 1);
      expect(bottomSheets, findsOneWidget);
      expect(find.byType(MamaDateSheet), findsOneWidget);
      expect(
          find.byKey(const ValueKey('dating-method-lastPeriod')), findsNothing);
      await t.pumpAndSettle();
      // Cancel the in-sheet calendar without closing the dating calculator.
      await t.ensureVisible(find.byTooltip(s.t('Quay lại', 'Back')).last);
      await t.tap(find.byTooltip(s.t('Quay lại', 'Back')).last);
      await t.pumpAndSettle();
      expect(observer.active, 1);
      expect(bottomSheets, findsOneWidget);
      expect(find.byType(MamaDateSheet), findsNothing);
      expect(find.byKey(const ValueKey('dating-reference')), findsOneWidget);

      final knownAge = find.byKey(const ValueKey('dating-method-knownAge'));
      await t.ensureVisible(knownAge);
      await t.tap(knownAge);
      await t.pumpAndSettle();
      final agePicker = find.byKey(const ValueKey('dating-age-picker'));
      await t.ensureVisible(agePicker);
      await t.tap(agePicker);
      await t.pumpAndSettle();
      expect(observer.active, 1);
      expect(bottomSheets, findsOneWidget);
      expect(find.byKey(const ValueKey('age-weeks-wheel')), findsOneWidget);
      expect(find.byKey(const ValueKey('dating-reference')), findsNothing);
      final wheel = t.widget<MamaNumberWheel>(
          find.byKey(const ValueKey('age-weeks-wheel')));
      wheel.controller.jumpToItem(10);
      await t.pumpAndSettle();
      // Android system back returns to the method panel; the canceled value
      // does not leak into the method draft.
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(observer.active, 1);
      expect(bottomSheets, findsOneWidget);
      expect(find.byKey(const ValueKey('age-weeks-wheel')), findsNothing);
      expect(
          find.byKey(const ValueKey('dating-method-knownAge')), findsOneWidget);
      expect(find.text(s.t('Chọn tuổi thai', 'Choose gestational age')),
          findsOneWidget);
      expect(s.ready, false);

      await t.ensureVisible(agePicker);
      await t.tap(agePicker);
      await t.pumpAndSettle();
      final newWheel = t.widget<MamaNumberWheel>(
          find.byKey(const ValueKey('age-weeks-wheel')));
      expect(newWheel.controller.selectedItem, 0);
      newWheel.controller.jumpToItem(10);
      await t.pumpAndSettle();
      await t.tap(find.text(s.t('Xác nhận tuổi thai', 'Confirm age')));
      await t.pumpAndSettle();
      expect(observer.active, 1);
      expect(bottomSheets, findsOneWidget);
      expect(find.byKey(const ValueKey('dating-result')), findsOneWidget);
      await t.tap(find.text(s.t('Áp dụng ngày dự sinh', 'Apply due date')));
      await t.pumpAndSettle();
      expect(observer.active, 0);
      expect(observer.maximum, 1);
      expect(bottomSheets, findsNothing);
      expect(find.byType(PregnancyDatingSheet), findsNothing);
      expect(s.ready, false); // draft, only persisted by profile CTA
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox.shrink());
    });
  }
}
