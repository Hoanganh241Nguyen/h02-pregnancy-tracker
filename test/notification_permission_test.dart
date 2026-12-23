import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mama_journey/notification_permission.dart';
import 'package:mama_journey/reminders.dart';
import 'package:mama_journey/state.dart';
import 'package:mama_journey/theme.dart';
import 'qa_fixture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadQAFonts);
  final calls = <String>[];
  Object? nativeState;
  var statusValue = false;
  var grantOnRequest = true;

  setUp(() {
    calls.clear();
    nativeState = {'state': 'canAsk', 'rationale': false};
    statusValue = false;
    grantOnRequest = true;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(ReminderBridge.channel, (call) async {
      calls.add(call.method);
      switch (call.method) {
        case 'permissionState':
          if (nativeState == 'missing') throw MissingPluginException();
          return nativeState;
        case 'status':
          return statusValue;
        case 'permission':
          if (grantOnRequest) statusValue = true;
          return statusValue;
        case 'openSettings':
          return true;
      }
      return null;
    });
  });
  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
    MamaPalette.current = MamaPalette.lavenderDream;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(ReminderBridge.channel, null);
  });

  test('permissionState maps native answers and falls back to status',
      () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    nativeState = {'state': 'granted', 'rationale': false};
    expect(await ReminderBridge.permissionState(),
        NotificationPermission.granted);
    nativeState = {'state': 'canAsk', 'rationale': false};
    expect(await ReminderBridge.permissionState(),
        NotificationPermission.canAsk);
    nativeState = {'state': 'canAsk', 'rationale': true};
    expect(await ReminderBridge.permissionState(),
        NotificationPermission.askAgain);
    nativeState = {'state': 'blocked', 'rationale': false};
    expect(await ReminderBridge.permissionState(),
        NotificationPermission.blocked);
    // Older native builds without the method keep the previous behaviour.
    nativeState = 'missing';
    statusValue = false;
    expect(await ReminderBridge.permissionState(),
        NotificationPermission.canAsk);
    statusValue = true;
    expect(await ReminderBridge.permissionState(),
        NotificationPermission.granted);
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    expect(await ReminderBridge.permissionState(),
        NotificationPermission.unsupported);
    debugDefaultTargetPlatformOverride = null;
  });

  final android = TargetPlatformVariant.only(TargetPlatform.android);

  Future<bool?> Function() harness(WidgetTester t, MamaState s,
      {NotificationReason reason = NotificationReason.appointment}) {
    bool? result;
    return () async {
      await t.pumpWidget(qaApp(
          Scaffold(
              body: Builder(
                  builder: (c) => Center(
                      child: FilledButton(
                          onPressed: () async {
                            result = await ensureNotificationPermission(c, s,
                                reason: reason);
                          },
                          child: const Text('Need reminders'))))),
          english: s.english));
      await t.tap(find.text('Need reminders'));
      await t.pumpAndSettle();
      return result;
    };
  }

  testWidgets('granted: no dialog and no system request', (t) async {
    final s = await qaState(english: true, populated: false);
    nativeState = {'state': 'granted', 'rationale': false};
    final run = harness(t, s);
    expect(await run(), isTrue);
    expect(find.byType(NotificationPermissionDialog), findsNothing);
    expect(calls, isNot(contains('permission')));
  }, variant: android);

  testWidgets('first time: the system dialog is requested directly',
      (t) async {
    final s = await qaState(english: true, populated: false);
    final run = harness(t, s);
    await run();
    expect(find.byType(NotificationPermissionDialog), findsNothing);
    expect(calls, contains('permission'));
  }, variant: android);

  testWidgets('refused once: rationale first, then the system request',
      (t) async {
    final s = await qaState(english: true, populated: false);
    nativeState = {'state': 'canAsk', 'rationale': true};
    final run = harness(t, s);
    await run();
    expect(find.byType(NotificationPermissionDialog), findsOneWidget);
    expect(find.text('Allow notifications?'), findsOneWidget);
    expect(calls, isNot(contains('permission')));
    await t.tap(find.byKey(const ValueKey('notification-permission-primary')));
    await t.pumpAndSettle();
    expect(find.byType(NotificationPermissionDialog), findsNothing);
    expect(calls, contains('permission'));
    expect(calls, isNot(contains('openSettings')));
  }, variant: android);

  testWidgets('refused once: "Not now" and the barrier never request',
      (t) async {
    final s = await qaState(english: true, populated: false);
    nativeState = {'state': 'canAsk', 'rationale': true};
    await t.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => t.binding.setSurfaceSize(null));
    final run = harness(t, s);
    await run();
    await t.tap(find.byKey(const ValueKey('notification-permission-later')));
    await t.pumpAndSettle();
    await t.tap(find.text('Need reminders'));
    await t.pumpAndSettle();
    await t.tapAt(const Offset(4, 6));
    await t.pumpAndSettle();
    expect(find.byType(NotificationPermissionDialog), findsNothing);
    expect(calls, isNot(contains('permission')));
  }, variant: android);

  testWidgets('blocked: own dialog opens app notification settings',
      (t) async {
    final s = await qaState(english: true, populated: false);
    nativeState = {'state': 'blocked', 'rationale': false};
    final run = harness(t, s);
    await run();
    expect(find.text('Turn on notifications in Settings'), findsOneWidget);
    expect(find.text('Open settings'), findsOneWidget);
    expect(find.text('Not now'), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('notification-permission-primary')));
    await t.pumpAndSettle();
    expect(calls, contains('openSettings'));
    // The system dialog cannot appear any more, so it is never requested.
    expect(calls, isNot(contains('permission')));
  }, variant: android);

  testWidgets('blocked: "Not now" leaves settings closed', (t) async {
    final s = await qaState(populated: false);
    nativeState = {'state': 'blocked', 'rationale': false};
    final run = harness(t, s);
    await run();
    expect(find.text('Bật thông báo trong Cài đặt'), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('notification-permission-later')));
    await t.pumpAndSettle();
    expect(calls, isNot(contains('openSettings')));
  }, variant: android);

  for (final palette in MamaPalette.all) {
    for (final english in [false, true]) {
      for (final blocked in [false, true]) {
        testWidgets(
            'dialog fits and follows ${palette.id} '
            '(${english ? 'en' : 'vi'}, ${blocked ? 'blocked' : 'rationale'})',
            (t) async {
          await t.binding.setSurfaceSize(const Size(320, 568));
          addTearDown(() => t.binding.setSurfaceSize(null));
          final s = await qaState(english: english, populated: false);
          MamaPalette.current = palette;
          await t.pumpWidget(qaApp(
              Scaffold(
                  body: NotificationPermissionDialog(
                      state: s,
                      blocked: blocked,
                      reason: NotificationReason.daily)),
              english: english));
          await t.pumpAndSettle();
          expect(t.takeException(), isNull);
          final box = t.widget<DecoratedBox>(
              find.byKey(const ValueKey('notification-permission-dialog')));
          final gradient =
              (box.decoration as BoxDecoration).gradient as LinearGradient;
          expect(gradient.colors.first, palette.surface);
          final title = t.widget<Text>(find.text(blocked
              ? s.t('Bật thông báo trong Cài đặt',
                  'Turn on notifications in Settings')
              : s.t('Cho phép thông báo nhé?', 'Allow notifications?')));
          expect(title.style?.color, palette.ink);
          // No Material icons: every icon comes from the MamaIcons font.
          for (final icon in t.widgetList<Icon>(find.byType(Icon))) {
            expect(icon.icon?.fontFamily, isNot('MaterialIcons'));
          }
          final asset = t.widget<Image>(find.byType(Image)).image
              as AssetImage;
          expect(asset.assetName, Clay.mother.assetPath);
        });
      }
    }
  }

  // Visual check: PERMISSION_PREVIEW_DIR=/some/dir flutter test <this file>
  final previewDir = Platform.environment['PERMISSION_PREVIEW_DIR'];
  if (previewDir != null) {
    testWidgets('render previews for every palette', (t) async {
      await t.runAsync(() async {
        for (final id in ['forest', 'terracotta', 'tide', 'washi']) {
          final f = FontLoader('MamaJourneyIcons_$id');
          f.addFont(File('assets/fonts/MamaJourneyIcons_$id.ttf')
              .readAsBytes()
              .then(ByteData.sublistView));
          await f.load();
        }
      });
      await t.binding.setSurfaceSize(const Size(390, 760));
      addTearDown(() => t.binding.setSurfaceSize(null));
      for (final palette in MamaPalette.all) {
        for (final blocked in [false, true]) {
          final s = await qaState(english: blocked, populated: false);
          MamaPalette.current = palette;
          final key = GlobalKey();
          await t.pumpWidget(RepaintBoundary(
              key: key,
              child: qaApp(
                  Scaffold(
                      backgroundColor: palette.cream,
                      body: ColoredBox(
                          color: palette.ink.withAlpha(0x80),
                          child: NotificationPermissionDialog(
                              state: s,
                              blocked: blocked,
                              reason: NotificationReason.appointment))),
                  english: s.english)));
          await t.runAsync(() async {
            for (final e in find.byType(Image).evaluate()) {
              await precacheImage((e.widget as Image).image, e);
            }
          });
          await t.pumpAndSettle();
          await t.runAsync(() async {
            final boundary = key.currentContext!.findRenderObject()
                as RenderRepaintBoundary;
            final image = await boundary.toImage();
            final bytes =
                await image.toByteData(format: ui.ImageByteFormat.png);
            await File(
                    '$previewDir/${palette.id}_${blocked ? 'blocked' : 'rationale'}.png')
                .writeAsBytes(bytes!.buffer.asUint8List());
          });
        }
      }
    });
  }
}
