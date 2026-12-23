import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mama_journey/main.dart';
import 'package:mama_journey/state.dart';
import 'qa_fixture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadQAFonts);
  testWidgets(
      'render actual Flutter due milestone, birth dialog and postpartum screens',
      (t) async {
    const size = Size(390, 844);
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = size;
    await t.binding.setSurfaceSize(size);
    addTearDown(() {
      t.view.resetPhysicalSize();
      t.view.resetDevicePixelRatio();
      return t.binding.setSurfaceSize(null);
    });
    final s = await qaState(populated: false);
    await s.setProfile('Linh', dayOnly(DateTime.now()));
    final key = GlobalKey();
    final dir = Directory('../../postpartum_previews')
      ..createSync(recursive: true);
    Future<void> snap(String name, {bool settle = true}) async {
      if (settle) await t.pumpAndSettle();
      await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 200)));
      await t.pumpAndSettle();
      await t.runAsync(() async {
        final boundary =
            key.currentContext!.findRenderObject() as RenderRepaintBoundary;
        final im = await boundary.toImage(pixelRatio: 2);
        final bytes = await im.toByteData(format: ui.ImageByteFormat.png);
        await File('${dir.path}/$name.png')
            .writeAsBytes(bytes!.buffer.asUint8List());
        im.dispose();
      });
      expect(t.takeException(), isNull);
    }

    await t.pumpWidget(RepaintBoundary(
        key: key,
        child: AnimatedBuilder(
            animation: s,
            builder: (_, __) => qaApp(Shell(state: s), english: false))));
    await t.pump();
    await t.pump(const Duration(milliseconds: 350));
    await t.pump(const Duration(milliseconds: 650));
    await snap('01-due-milestone');
    await t.pumpAndSettle();
    // Action transitions only after the first sheet has fully closed.
    await t.tap(find.text('Bé đã chào đời'));
    await t.pumpAndSettle();
    await snap('02-birth-confirmation');
    await t.enterText(find.byType(TextField).last, 'Mia');
    await t.tap(find.text('Bắt đầu sau sinh'));
    await t.pumpAndSettle();
    final now = DateTime.now();
    for (final e in [
      BabyCareLog(
          id: 'f1', kind: CareLogKind.feeding, time: now, choice: 'breast'),
      BabyCareLog(
          id: 'f2',
          kind: CareLogKind.feeding,
          time: now,
          choice: 'bottle',
          value: 60),
      BabyCareLog(id: 'd1', kind: CareLogKind.diaper, time: now, choice: 'wet'),
      BabyCareLog(
          id: 'd2', kind: CareLogKind.diaper, time: now, choice: 'both'),
      BabyCareLog(
          id: 's1',
          kind: CareLogKind.sleep,
          time: now,
          choice: 'sleep',
          value: 130),
    ]) {
      await s.putBabyLog(e);
    }
    await snap('03-postpartum-home');
    final quick = find.byKey(const ValueKey('baby-quick-feeding'));
    await t.scrollUntilVisible(quick, 100,
        scrollable: find.byType(Scrollable).first);
    await t.pumpAndSettle();
    await t.ensureVisible(quick);
    await t.pumpAndSettle();
    expect(quick.hitTestable(), findsOneWidget);
    await t.tap(quick);
    await t.pumpAndSettle();
    await t.tap(find.text('Bú bình'));
    await t.pumpAndSettle();
    await snap('04-feeding-editor');
    await t.tap(find.byTooltip('Đóng').last);
    await t.pumpAndSettle();
    await t.tap(find.text('Công cụ').last);
    await t.pumpAndSettle();
    await snap('05-postpartum-tools');
    await t.tap(find.text('Kiến thức').last);
    await t.pumpAndSettle();
    await snap('06-postpartum-learn');
    await t.tap(find.text('Cá nhân').last);
    await t.pumpAndSettle();
    await snap('07-companion-card');
    await t.tap(find.text('Hôm nay').last);
    await t.pumpAndSettle();
    final all = find.text('Xem tất cả');
    await t.scrollUntilVisible(all, 160,
        scrollable: find.byType(Scrollable).first);
    await t.tap(all);
    await t.pumpAndSettle();
    await snap('08-care-journal');
    await t.pumpWidget(const SizedBox.shrink());
    await t.pumpAndSettle();
  });
}
