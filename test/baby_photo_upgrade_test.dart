import 'dart:io';
import 'package:flutter/material.dart' hide MemoryImage;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mama_journey/baby_size.dart';
import 'package:mama_journey/photo_store.dart';
import 'package:mama_journey/state.dart';
import 'package:mama_journey/screens/photos.dart';
import 'package:mama_journey/screens/insights.dart';
import 'package:mama_journey/theme.dart';
import 'package:mama_journey/trend_chart.dart';
import 'qa_fixture.dart';

Future<MamaState> photoState(Directory dir,
    {Future<String?> Function()? pick}) async {
  SharedPreferences.setMockInitialValues({});
  final s = MamaState(await SharedPreferences.getInstance(),
      photoStore:
          PhotoStore(directoryOverride: () async => dir, pickerOverride: pick));
  await s.setDatingProfile(
      'Linh',
      PregnancyDating(
          method: PregnancyDatingMethod.lastPeriod,
          referenceDate: datingOffset(dayOnly(DateTime.now()), -140)));
  return s;
}

MemoryPhoto photo(MamaState s, String id, String name,
    {int daysAgo = 0, String type = 'bump', String note = 'Kỷ niệm'}) {
  final date = datingOffset(dayOnly(DateTime.now()), -daysAgo);
  return MemoryPhoto(
      id: id,
      fileName: name,
      category: type,
      note: note,
      date: date,
      week: s.photoWeek(date));
}

void copyDemo(Directory dir, String name, [String fixture = 'qa_bump1']) =>
    File('test/fixtures/$fixture.jpg').copySync('${dir.path}/$name');
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadQAFonts);
  test(
      '37 distinct weekly illustrations plus four stage assets; verified reference lengths',
      () async {
    expect(babySizes.length, 38);
    expect(babySizes[4]!.length(false), '2 mm');
    expect(babySizes[20]!.weight(false), '331 g');
    expect(babySizes[28]!.weight(false), '1,2 kg');
    expect(babySizes[40]!.weight(true), '3.6 kg');
    expect(babySizes[19]!.comparesWeight, false);
    // Every comparison matches the produce's natural size: length for weeks
    // 4–19, whole weight for weeks 20–40.
    for (final v in babySizes.values.where((v) => v.lengthCm != null)) {
      if (v.week < 20) {
        expect(v.weightG, isNull, reason: 'week ${v.week}');
        final range = produceLengthCm[v.imageKey];
        expect(range, isNotNull, reason: 'week ${v.week} ${v.imageKey}');
        expect(range!.contains(v.lengthCm!), isTrue,
            reason: 'week ${v.week}: ${v.lengthCm} cm vs ${v.imageKey} '
                '${range.min}–${range.max} cm');
      } else {
        final range = produceWeightG[v.imageKey];
        expect(range, isNotNull, reason: 'week ${v.week} ${v.imageKey}');
        expect(range!.contains(v.weightG!), isTrue,
            reason: 'week ${v.week}: ${v.weightG} g vs ${v.imageKey} '
                '${range.min}–${range.max} g');
      }
    }
    // Estimated weight grows every week.
    for (var w = 21; w <= 40; w++) {
      expect(babySizes[w]!.weightG!, greaterThan(babySizes[w - 1]!.weightG!));
    }
    expect(babySizes[12]!.lengthCm, 5.4);
    expect(babySizes[20]!.lengthCm, 25.6);
    expect(babySizes[40]!.lengthCm, 51.2);
    expect(babySizes[41]!.lengthCm, isNull);
    expect(babySizes[42], isNull);
    expect(babySizes[3], isNull);
    expect(babySizes[19]!.headToHeel, false);
    expect(babySizes[20]!.headToHeel, true);
    for (final asset in {
      ...babySizes.values.map((s) => s.asset),
      for (final stage in ['early', 'first', 'second', 'third'])
        'assets/images/baby_sizes/stage_$stage.webp'
    }) {
      expect((await rootBundle.load(asset)).lengthInBytes, greaterThan(1000),
          reason: asset);
    }
  });
  test(
      'photo import, persist, metadata update, replace bytes, remove, orphan collection and reset',
      () async {
    final d = Directory.systemTemp.createTempSync('mama-photo-test');
    addTearDown(() {
      if (d.existsSync()) d.deleteSync(recursive: true);
    });
    final s = await photoState(d, pick: () async => 'a.jpg');
    copyDemo(d, 'a.jpg');
    expect(await s.photoStore.pick(), 'a.jpg');
    expect(s.photoWeek(DateTime.now()), 20);
    expect(s.photoWeek(datingOffset(DateTime.now(), -141)), isNull);
    expect(s.photoWeek(datingOffset(DateTime.now(), 161)), isNull);
    expect(await s.putPhoto(photo(s, 'one', 'a.jpg')), true);
    final restored = MamaState(s.prefs, photoStore: s.photoStore);
    expect(restored.photos.single.fileName, 'a.jpg');
    expect(restored.photos.single.week, 20);
    expect(
        await restored.putPhoto(
            photo(restored, 'one', 'a.jpg', daysAgo: 14, note: 'Đã sửa')),
        true);
    expect(restored.photos.single.week, 18);
    expect(await restored.putPhoto(photo(restored, 'two', 'a.jpg')), false);
    expect(await restored.putPhoto(photo(restored, 'missing', 'missing.jpg')),
        false);
    copyDemo(d, 'b.jpg', 'qa_bump2');
    expect(await restored.putPhoto(photo(restored, 'one', 'b.jpg')), true);
    expect(File('${d.path}/a.jpg').existsSync(), false);
    copyDemo(d, 'orphan.jpg');
    await restored.photoStore.collectOrphans({'b.jpg'});
    expect(File('${d.path}/orphan.jpg').existsSync(), false);
    expect(File('${d.path}/b.jpg').existsSync(), true);
    expect(await restored.removePhoto('one'), true);
    expect(File('${d.path}/b.jpg').existsSync(), false);
    expect(MamaState(s.prefs, photoStore: s.photoStore).photos, isEmpty);
    copyDemo(d, 'reset.jpg');
    expect(
        await restored.putPhoto(photo(restored, 'reset', 'reset.jpg')), true);
    await restored.reset();
    expect(d.existsSync(), false);
    expect(restored.photos, isEmpty);
  });
  test('invalid filenames and invalid metadata are rejected', () async {
    expect(PhotoStore.validFileName('../a.jpg'), false);
    expect(PhotoStore.validFileName('/a.jpg'), false);
    expect(PhotoStore.validFileName('a.png'), false);
    expect(PhotoStore.validFileName('sample-01.jpg'), true);
    expect(
        MemoryPhoto.tryFromJson({
          'id': 'a',
          'fileName': 'a.jpg',
          'category': 'bump',
          'date': '2026-01-01',
          'week': 43
        }),
        isNull);
    expect(
        MemoryPhoto.tryFromJson({
          'id': 'a',
          'fileName': '../a.jpg',
          'category': 'bump',
          'date': '2026-01-01'
        }),
        isNull);
  });
  testWidgets('baby size catalog trimester navigation and weekly details',
      (t) async {
    final s = await qaState();
    await t.pumpWidget(qaApp(BabySizeScreen(state: s), english: false));
    await t.pumpAndSettle();
    expect(find.text('Khoai lang'), findsWidgets);
    await t.tap(find.text('Tam cá nguyệt 1'));
    await t.pumpAndSettle();
    expect(find.text('Hạt mè'), findsNWidgets(2));
    await t.ensureVisible(find.text('Hạt mè').first);
    await t.tap(find.text('Hạt mè').first);
    await t.pumpAndSettle();
    expect(find.byType(WeekScreen), findsOneWidget);
    expect(t.takeException(), isNull);
  });
  testWidgets('trend chart selection distinguishes null gaps from zero',
      (t) async {
    await t.pumpWidget(qaApp(
        Scaffold(
            body: MamaTrendChart(
                values: [0, null, 3],
                labels: ['A', 'B', 'C'],
                color: purple,
                unit: 'kg')),
        english: false));
    await t.pumpAndSettle();
    final selection = find.byKey(const ValueKey('trend-selected-value'));
    expect(t.widget<Text>(selection).data, '3 kg');
    final rect = t.getRect(find.byKey(const ValueKey('trend-plot')));
    await t
        .tapAt(Offset(rect.left + 39 + (rect.width - 48) / 2, rect.center.dy));
    await t.pump();
    expect(t.widget<Text>(selection).data, '—');
    await t.tapAt(Offset(rect.left + 39, rect.center.dy));
    await t.pump();
    expect(t.widget<Text>(selection).data, '0 kg');
    expect(t.takeException(), isNull);
  });
  testWidgets('album import via mocked picker, save and category filters',
      (t) async {
    final d = Directory.systemTemp.createTempSync('mama-photo-ui');
    addTearDown(() {
      if (d.existsSync()) d.deleteSync(recursive: true);
    });
    copyDemo(d, 'sample.jpg', 'qa_scan');
    final s = await photoState(d, pick: () async => 'sample.jpg');
    await t.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(qaApp(PhotoAlbumScreen(state: s), english: false));
    await t.pumpAndSettle();
    expect(find.text('Bắt đầu lưu kỷ niệm'), findsOneWidget);
    await t.tap(find.text('Thêm ảnh'));
    await t.pumpAndSettle();
    final submit = find.widgetWithText(PrimaryAction, 'Lưu ảnh');
    expect(t.widget<PrimaryAction>(submit).onPressed, isNull);
    await t.ensureVisible(find.text('Chọn ảnh từ thiết bị'));
    await t.tap(find.text('Chọn ảnh từ thiết bị'));
    await t.pump();
    await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 150)));
    await t.pump(const Duration(milliseconds: 350));
    await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)));
    await t.pumpAndSettle();
    expect(t.widget<PrimaryAction>(submit).onPressed, isNotNull);
    await t.ensureVisible(find.text('Siêu âm').last);
    await t.tap(find.text('Siêu âm').last);
    await t.pump();
    await t.ensureVisible(find.byType(TextField).last);
    await t.enterText(find.byType(TextField).last, 'Ảnh mẫu');
    await t.testTextInput.receiveAction(TextInputAction.done);
    await t.pump();
    await t.tap(submit);
    await t.pump();
    await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)));
    await t.pumpAndSettle();
    expect(s.photos.single.category, 'scan');
    expect(s.photos.single.note, 'Ảnh mẫu');
    await t.tap(find.text('Bụng bầu'));
    await t.pumpAndSettle();
    expect(find.text('Không có ảnh phù hợp'), findsOneWidget);
    await t.tap(find.text('Siêu âm'));
    await t.pumpAndSettle();
    expect(find.text('Ảnh mẫu'), findsOneWidget);
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('dismiss edited draft removes imported file without saving',
      (t) async {
    final d = Directory.systemTemp.createTempSync('mama-draft');
    addTearDown(() {
      if (d.existsSync()) d.deleteSync(recursive: true);
    });
    copyDemo(d, 'draft.jpg');
    final s = await photoState(d, pick: () async => 'draft.jpg');
    await t.binding.setSurfaceSize(const Size(320, 568));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(qaApp(PhotoAlbumScreen(state: s), english: false));
    await t.pumpAndSettle();
    await t.tap(find.text('Thêm ảnh'));
    await t.pumpAndSettle();
    await t.ensureVisible(find.text('Chọn ảnh từ thiết bị'));
    await t.tap(find.text('Chọn ảnh từ thiết bị'));
    await t.pump();
    await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 150)));
    await t.pump(const Duration(milliseconds: 350));
    await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)));
    await t.pumpAndSettle();
    expect(find.text('Đổi ảnh'), findsOneWidget);
    await t.tap(find.byIcon(MamaIcons.close).last);
    await t.pump();
    await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)));
    await t.pumpAndSettle();
    for (int i = 0; i < 5 && File('${d.path}/draft.jpg').existsSync(); i++) {
      await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 100)));
      await t.pump(const Duration(milliseconds: 100));
    }
    expect(s.photos, isEmpty);
    expect(File('${d.path}/draft.jpg').existsSync(), false);
    expect(t.takeException(), isNull);
  });
  testWidgets(
      'compare excludes duplicate selections and only displays bump entries',
      (t) async {
    final d = Directory.systemTemp.createTempSync('mama-compare');
    addTearDown(() {
      if (d.existsSync()) d.deleteSync(recursive: true);
    });
    final s = await photoState(d);
    for (final n in ['a', 'b', 'c', 'd']) {
      copyDemo(d, '$n.jpg');
    }
    s.photos = [
      photo(s, 'a', 'a.jpg', daysAgo: 56),
      photo(s, 'b', 'b.jpg', daysAgo: 28),
      photo(s, 'c', 'c.jpg'),
      photo(s, 'd', 'd.jpg', type: 'scan', daysAgo: 21)
    ];
    await t.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(qaApp(PhotoCompareScreen(state: s), english: false));
    for (int i = 0; i < 4; i++) {
      await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 100)));
      await t.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('Tuần 12'), findsOneWidget);
    expect(find.text('Tuần 20'), findsOneWidget);
    await t.tap(find.text('Đổi ảnh').first);
    await t.pumpAndSettle();
    expect(find.text('Tuần 16'), findsOneWidget);
    expect(find.text('Tuần 17'), findsNothing);
    // The opposite-side photo is not in the choice sheet.
    expect(find.text('Tuần 20'), findsOneWidget);
    await t.tap(find.text('Tuần 16'));
    await t.pumpAndSettle();
    await t.tap(find.text('Áp dụng'));
    await t.pumpAndSettle();
    expect(find.text('Tuần 16'), findsOneWidget);
    expect(find.text('Tuần 12'), findsNothing);
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox.shrink());
  });
}
