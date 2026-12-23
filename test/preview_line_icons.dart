import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mama_journey/state.dart';
import 'package:mama_journey/theme.dart';
import 'package:mama_journey/main.dart';

ThemeData previewTheme() {
  final t = mamaTheme();
  const family = 'PreviewRoboto';
  return t.copyWith(
      textTheme: t.textTheme.apply(fontFamily: family),
      primaryTextTheme: t.primaryTextTheme.apply(fontFamily: family),
      chipTheme: t.chipTheme.copyWith(
          labelStyle: t.chipTheme.labelStyle?.copyWith(fontFamily: family)),
      filledButtonTheme: FilledButtonThemeData(
          style: t.filledButtonTheme.style?.copyWith(
              textStyle: const WidgetStatePropertyAll(TextStyle(
                  fontFamily: family,
                  fontSize: 14,
                  fontWeight: FontWeight.w700)))),
      outlinedButtonTheme: OutlinedButtonThemeData(
          style: t.outlinedButtonTheme.style?.copyWith(
              textStyle: const WidgetStatePropertyAll(TextStyle(
                  fontFamily: family,
                  fontSize: 14,
                  fontWeight: FontWeight.w600)))),
      textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
              textStyle: const TextStyle(
                  fontFamily: family,
                  fontSize: 14,
                  fontWeight: FontWeight.w600))),
      appBarTheme: t.appBarTheme.copyWith(
          titleTextStyle:
              t.appBarTheme.titleTextStyle?.copyWith(fontFamily: family)));
}

void main() {
  testWidgets('render 5 tabs, tool groups and quick capture', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    await tester.runAsync(() async {
      final dir = '../../toolchain/flutter/bin/cache/artifacts/material_fonts';
      final loader = FontLoader('PreviewRoboto');
      for (final file in [
        'Roboto-Regular.ttf',
        'Roboto-Medium.ttf',
        'Roboto-Bold.ttf',
        'Roboto-Black.ttf'
      ]) {
        loader.addFont(
            File('$dir/$file').readAsBytes().then(ByteData.sublistView));
      }
      await loader.load();
      final icons = FontLoader('MaterialIcons');
      icons.addFont(File('$dir/MaterialIcons-Regular.otf')
          .readAsBytes()
          .then(ByteData.sublistView));
      await icons.load();
      final mamaIcons = FontLoader(MamaIcons.fontFamily);
      mamaIcons.addFont(File('assets/fonts/MamaJourneyIcons.ttf')
          .readAsBytes()
          .then(ByteData.sublistView));
      await mamaIcons.load();
      await Directory('../../line_icon_previews').create(recursive: true);
    });
    SharedPreferences.setMockInitialValues({});
    final s = MamaState(await SharedPreferences.getInstance());
    final now = DateTime.now();
    await s.setProfile('Linh', now.add(const Duration(days: 140)));
    await s.upsertLog(LogEntry(
        id: 'appt',
        type: 'appointment',
        title: 'Khám thai định kỳ',
        note: 'Mang hồ sơ khám',
        location: 'Phòng khám sản',
        date: now.add(const Duration(days: 3))));
    await s.upsertLog(LogEntry(
        id: 'diary',
        type: 'diary',
        title: 'Hôm nay bé đạp',
        note: 'Ghi chép mẫu',
        date: now));
    await s.addWater(now, 750);
    final key = GlobalKey();
    Future<void> shot(String name) async {
      await tester.pumpAndSettle();
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 180)));
      await tester.pump();
      expect(tester.takeException(), isNull, reason: name);
      await tester.runAsync(() async {
        final render =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final img = await render.toImage(pixelRatio: 1.7);
        final data = await img.toByteData(format: ui.ImageByteFormat.png);
        await File('../../line_icon_previews/$name.png')
            .writeAsBytes(data!.buffer.asUint8List());
        img.dispose();
      });
    }

    await tester.pumpWidget(RepaintBoundary(
        key: key,
        child: MaterialApp(
            theme: previewTheme(),
            debugShowCheckedModeBanner: false,
            locale: const Locale('vi'),
            supportedLocales: const [Locale('vi'), Locale('en')],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            home: Shell(state: s))));
    await shot('01-home');
    await tester.tap(find.text('Ghi nhanh hôm nay'));
    await shot('02-quick');
    await tester.state<NavigatorState>(find.byType(Navigator).first).maybePop();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lịch').last);
    await shot('03-calendar');
    await tester.tap(find.text('Công cụ').last);
    await shot('04-tools');
    final activeList = find.byType(ListView).hitTestable().first;
    await tester.drag(activeList, const Offset(0, -520));
    await tester.pumpAndSettle();
    await shot('05-tools-more');
    await tester.tap(find.text('Kiến thức').last);
    await shot('06-insights');
    await tester.tap(find.text('Cá nhân').last);
    await shot('07-profile');
    await tester.pumpWidget(const SizedBox.shrink());
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
    await tester.binding.setSurfaceSize(null);
  }, timeout: const Timeout(Duration(minutes: 2)));
}
