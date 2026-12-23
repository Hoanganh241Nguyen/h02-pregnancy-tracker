// Render actual Flutter screens using synthetic images and readings, not mockups.
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mama_journey/main.dart';
import 'package:mama_journey/photo_store.dart';
import 'package:mama_journey/state.dart';
import 'package:mama_journey/screens/care.dart';
import 'package:mama_journey/screens/insights.dart';
import 'package:mama_journey/screens/photos.dart';
import 'package:mama_journey/screens/tools.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'qa_fixture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadQAFonts);
  testWidgets('render upgraded views', (t) async {
    const size = Size(390, 844);
    await t.binding.setSurfaceSize(size);
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = size;
    addTearDown(() {
      t.view.resetPhysicalSize();
      t.view.resetDevicePixelRatio();
      return t.binding.setSurfaceSize(null);
    });
    final baseline = await qaState();
    final sampleDir = Directory.systemTemp.createTempSync('mama-preview');
    addTearDown(() => sampleDir.deleteSync(recursive: true));
    for (final name in ['qa_bump1', 'qa_bump2', 'qa_memory', 'qa_scan']) {
      File('test/fixtures/$name.jpg').copySync('${sampleDir.path}/$name.jpg');
    }
    final s = MamaState(await SharedPreferences.getInstance(),
        photoStore: PhotoStore(directoryOverride: () async => sampleDir));
    final now = dayOnly(DateTime.now());
    final frames = [
      ('qa_bump2', 'bump', 0, 'Bé lớn thêm mỗi ngày'),
      ('qa_scan', 'scan', 21, 'Lần đầu thấy bé cử động'),
      ('qa_memory', 'memory', 42, 'Đôi tất nhỏ đầu tiên'),
      ('qa_bump1', 'bump', 56, 'Những ngày đầu bụng bầu')
    ];
    s.photos = [
      for (final f in frames)
        MemoryPhoto(
            id: f.$1,
            fileName: '${f.$1}.jpg',
            category: f.$2,
            note: f.$4,
            date: datingOffset(now, -f.$3),
            week: s.photoWeek(datingOffset(now, -f.$3)))
    ];
    s.logs = baseline.logs.where((l) => l.type != 'weight').toList();
    for (final (i, weight)
        in [54.4, 54.8, 55.1, 55.0, 55.6, 56.1, 56.8].indexed) {
      s.logs.add(LogEntry(
          id: 'qa-w-$i',
          type: 'weight',
          title: '$weight kg',
          date: datingOffset(now, -(6 - i) * 7),
          note: ''));
    }
    s.vitals = [
      for (int i = 0; i < 7; i++)
        VitalRecord(
            id: 'qa-v-$i',
            time: datingOffset(now, -(6 - i) * 3),
            systolic: [111, 113, 108, 116, 112, 114, 112][i],
            diastolic: [72, 74, 70, 75, 71, 73, 72][i],
            pulse: [77, 78, 81, 77, 81, 80, 78][i])
    ];
    s.daily = baseline.daily;
    final dir = Directory('../../upgrade_previews')
      ..createSync(recursive: true);
    final key = GlobalKey();
    Future<void> mount(Widget page, {bool detail = true}) async {
      await t.pumpWidget(const SizedBox.shrink());
      await t.pumpWidget(RepaintBoundary(
          key: key, child: qaApp(page, english: false, detail: detail)));
      await t.pump(const Duration(milliseconds: 500));
      await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 160)));
      await t.pumpAndSettle();
    }

    Future<void> shot(String name) async {
      for (int i = 0; i < 5; i++) {
        await t.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 180)));
        await t.pump(const Duration(milliseconds: 100));
      }
      if (['album', 'compare', 'detail', 'editor'].contains(name)) {
        final rendered = t.widgetList<RawImage>(find.byType(RawImage));
        expect(rendered.where((r) => r.image != null).length,
            greaterThanOrEqualTo(name == 'album' || name == 'compare' ? 2 : 1),
            reason: 'image bytes decoded: $name');
      }
      expect(t.takeException(), isNull, reason: name);
      await t.runAsync(() async {
        final r =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final img = await r.toImage(pixelRatio: 1.5);
        final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
        File('${dir.path}/$name.png')
            .writeAsBytesSync(bytes!.buffer.asUint8List());
        img.dispose();
      });
    }

    await mount(Shell(state: s), detail: false);
    await shot('home');
    for (final w in [8, 20, 32]) {
      await mount(WeekScreen(state: s, initial: w));
      await shot('week-$w');
    }
    await mount(BabySizeScreen(state: s));
    await shot('size');
    await mount(PhotoAlbumScreen(state: s));
    await shot('album');
    await mount(PhotoCompareScreen(state: s));
    await shot('compare');
    await mount(PhotoDetailScreen(state: s, id: 'qa_scan'));
    await shot('detail');
    late BuildContext opener;
    await mount(Builder(builder: (c) {
      opener = c;
      return PhotoAlbumScreen(state: s);
    }));
    showPhotoEditor(opener, s, entry: s.photos.first);
    await t.pump(const Duration(milliseconds: 500));
    await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 160)));
    await t.pumpAndSettle();
    await shot('editor');
    await mount(WeightScreen(state: s));
    await shot('weight');
    await mount(VitalsScreen(state: s));
    await shot('vitals');
    await mount(HealthHistoryScreen(state: s));
    await shot('report');
    await t.drag(find.byType(ListView).first, const Offset(0, -520));
    await t.pumpAndSettle();
    await shot('report-chart');
    await t.pumpWidget(const SizedBox.shrink());
  });
}
