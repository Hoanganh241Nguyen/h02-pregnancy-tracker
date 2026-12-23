// Manual screenshot generation: flutter test test/preview_pregnancy_dating.dart
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mama_journey/screens/pregnancy_dating_sheet.dart';
import 'package:mama_journey/screens/profile.dart';
import 'package:mama_journey/state.dart';
import 'package:mama_journey/theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('render the four real dating flows and saved profile', (t) async {
    await t.binding.setSurfaceSize(const Size(390, 844));
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(390, 844);
    await t.runAsync(() async {
      final sdk =
          Platform.environment['FLUTTER_ROOT'] ?? '../../toolchain/flutter';
      final dir = '$sdk/bin/cache/artifacts/material_fonts';
      final families = FontLoader('PreviewRoboto');
      for (final weight in ['Regular', 'Medium', 'Bold', 'Black']) {
        families.addFont(File('$dir/Roboto-$weight.ttf')
            .readAsBytes()
            .then(ByteData.sublistView));
      }
      await families.load();
      final icons = FontLoader(MamaIcons.fontFamily);
      icons.addFont(File('assets/fonts/MamaJourneyIcons.ttf')
          .readAsBytes()
          .then(ByteData.sublistView));
      await icons.load();
      final material = FontLoader('MaterialIcons');
      material.addFont(File('$dir/MaterialIcons-Regular.otf')
          .readAsBytes()
          .then(ByteData.sublistView));
      await material.load();
      await Directory('../../dating_previews').create(recursive: true);
    });
    SharedPreferences.setMockInitialValues({});
    final s = MamaState(await SharedPreferences.getInstance());
    final now = dayOnly(DateTime.now());
    final lmp = PregnancyDating(
        method: PregnancyDatingMethod.lastPeriod,
        referenceDate: datingOffset(now, -87),
        cycleLength: 30);
    await s.setDatingProfile('Linh', lmp);
    final key = GlobalKey();
    final base = mamaTheme();
    final theme = base.copyWith(
        textTheme: base.textTheme.apply(fontFamily: 'PreviewRoboto'),
        appBarTheme: base.appBarTheme.copyWith(
            titleTextStyle: TextStyle(
                fontFamily: 'PreviewRoboto',
                fontWeight: FontWeight.w800,
                color: ink,
                fontSize: 21)));
    Future<void> render(String file) async {
      await t.pumpAndSettle();
      await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 100)));
      await t.pump();
      expect(t.takeException(), isNull, reason: file);
      await t.runAsync(() async {
        final boundary =
            key.currentContext!.findRenderObject() as RenderRepaintBoundary;
        final image = await boundary.toImage(pixelRatio: 1.65);
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        await File('../../dating_previews/$file.png')
            .writeAsBytes(data!.buffer.asUint8List());
        image.dispose();
      });
    }

    Widget frame(Widget child) => RepaintBoundary(
        key: key,
        child: MaterialApp(
            theme: theme, debugShowCheckedModeBanner: false, home: child));

    for (final input in [
      lmp,
      PregnancyDating(
          method: PregnancyDatingMethod.dueDate, referenceDate: lmp.dueDate),
      PregnancyDating(
          method: PregnancyDatingMethod.conception,
          referenceDate: datingOffset(lmp.dueDate, -266)),
      PregnancyDating(
          method: PregnancyDatingMethod.knownAge,
          referenceDate: datingOffset(now, -4),
          weeks: 11,
          days: 4)
    ]) {
      await t.pumpWidget(frame(Scaffold(
          body: Builder(
              builder: (c) => Center(
                  child: FilledButton(
                      onPressed: () => showPregnancyDatingSheet(c, s,
                          initial: input, today: now),
                      child: const Text('Ngày dự sinh')))))));
      await t.pumpAndSettle();
      await t.tap(find.text('Ngày dự sinh'));
      await t.pumpAndSettle();
      await render(input.method.name);
      await t.tap(find.byTooltip('Close'));
      await t.pumpAndSettle();
    }
    await t.pumpWidget(frame(ProfileScreen(state: s)));
    await render('profile');
    await t.pumpWidget(const SizedBox.shrink());
    t.view.resetPhysicalSize();
    t.view.resetDevicePixelRatio();
    await t.binding.setSurfaceSize(null);
  }, timeout: const Timeout(Duration(minutes: 2)));
}
