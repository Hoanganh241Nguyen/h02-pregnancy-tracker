import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mama_journey/state.dart';
import 'package:mama_journey/screens/home.dart';
import 'package:mama_journey/screens/profile.dart';
import 'package:mama_journey/screens/notification_settings.dart';
import 'package:mama_journey/reminders.dart';
import 'package:mama_journey/onboarding_ads.dart';
import 'qa_fixture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadQAFonts);
  final calls = <MethodCall>[];
  var permitted = true;
  var grantOnRequest = true;

  setUp(() {
    calls.clear();
    permitted = true;
    grantOnRequest = true;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(ReminderBridge.channel, (call) async {
      calls.add(call);
      switch (call.method) {
        case 'status':
          return permitted;
        case 'permission':
          if (grantOnRequest) permitted = true;
          return permitted;
        case 'schedule':
          return permitted;
        case 'setAppointmentGate':
        case 'replaceRecurring':
        case 'openSettings':
          return true;
        default:
          return null;
      }
    });
  });
  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(ReminderBridge.channel, null);
  });

  test(
      'legacy defaults preserve appointment alerts but never opt into recurring alerts',
      () async {
    SharedPreferences.setMockInitialValues({
      MamaState.storageKey:
          jsonEncode({'name': 'Legacy', 'dueDate': '2027-05-01'})
    });
    final s = MamaState(await SharedPreferences.getInstance());
    expect(s.notificationPrefs.reminders, isTrue);
    expect(s.notificationPrefs.daily, isFalse);
    expect(s.notificationPrefs.configured, isFalse);
    expect(s.recurringAlerts(), isEmpty);
    await s.syncNotifications(appointmentsToo: true);
    expect(calls, isEmpty);
  });

  test(
      'daily and care rules persist, exclude completed days and clear when disabled',
      () async {
    final s = await qaState(populated: false);
    final today = dayKey(DateTime.now());
    final routine = RoutineRecord(
        id: 'r',
        title: 'Private medication information',
        category: 'medication',
        startDay: today,
        minuteOfDay: 9 * 60,
        weekdays: const [1, 2, 3, 4, 5, 6, 7]);
    await s.putRoutine(routine);
    expect(s.recurringAlerts(), isEmpty);
    expect(
        await s.setNotificationPrefs(
            const NotificationPrefs(daily: true, dailyMinute: 600)),
        isTrue);
    expect(
        s.recurringAlerts().map((v) => v.kind).toSet(), {'daily', 'routine'});
    expect(s.recurringAlerts().first.minute, 600);
    final payload =
        calls.lastWhere((c) => c.method == 'replaceRecurring').arguments;
    expect(
        jsonEncode(payload), isNot(contains('Private medication information')));
    expect(MamaState(s.prefs).notificationPrefs.dailyMinute, 600);
    await s.toggleRoutine('r', DateTime.now());
    expect(s.recurringAlerts().last.skipDays, contains(today));
    await s.removeRoutine('r');
    expect(s.recurringAlerts().single.kind, 'daily');
    await s.setNotificationPrefs(
        s.notificationPrefs.copyWith(daily: false, reminders: false));
    expect(s.recurringAlerts(), isEmpty);
    expect(
        calls
            .lastWhere((c) => c.method == 'setAppointmentGate')
            .arguments['enabled'],
        isFalse);
    expect(
        calls
            .lastWhere((c) => c.method == 'replaceRecurring')
            .arguments['alerts'],
        isEmpty);
  });

  test(
      'turning off master reminder cancels scheduling without losing chosen appointment offset',
      () async {
    final s = await qaState(populated: false);
    final log = LogEntry(
        id: 'ap',
        type: 'appointment',
        title: 'Visit',
        note: '',
        date: DateTime.now().add(const Duration(days: 2)),
        reminderMinutes: 30);
    expect(await s.putAppointment(log), isTrue);
    await s.setNotificationPrefs(const NotificationPrefs(reminders: false));
    calls.clear();
    await s.putAppointment(log);
    expect(calls.where((c) => c.method == 'schedule'), isEmpty);
    expect(s.appointments.single.reminderMinutes, 30);
    expect(s.appointments.single.title, 'Visit');
    await s.setNotificationPrefs(const NotificationPrefs(reminders: true));
    expect(calls.where((c) => c.method == 'schedule'), isNotEmpty);
    expect(s.appointments.single.reminderMinutes, 30);
    await s.reset();
    expect(s.notificationPrefs.configured, isFalse);
    expect(
        calls
            .lastWhere((c) => c.method == 'replaceRecurring')
            .arguments['alerts'],
        isEmpty);
  });

  Future<MamaState> show(WidgetTester t, Widget Function(MamaState) page,
      {Size size = const Size(390, 844), double scale = 1}) async {
    final s = await qaState(populated: false);
    await t.binding.setSurfaceSize(size);
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = size;
    addTearDown(() {
      t.view.resetPhysicalSize();
      t.view.resetDevicePixelRatio();
      return t.binding.setSurfaceSize(null);
    });
    await t.pumpWidget(qaApp(page(s), english: false, scale: scale));
    await t.pumpAndSettle();
    return s;
  }

  Future<void> tap(WidgetTester t, Finder f) async {
    await t.ensureVisible(f.first);
    await t.pumpAndSettle();
    await t.tap(f.first);
    await t.pumpAndSettle();
  }

  testWidgets(
      'home bell opens two preferences, save persists without prompting when granted',
      (t) async {
    final s = await show(
        t,
        (s) => Scaffold(
            body: HomeScreen(
                state: s,
                onCalendar: () {},
                onTools: () {},
                onInsights: () {})));
    await tap(t, find.byKey(const ValueKey('home-notification-settings')));
    expect(find.byType(NotificationSettingsSheet), findsOneWidget);
    expect(
        t
            .widget<Switch>(find.byKey(const ValueKey('notification-daily')))
            .value,
        isFalse);
    expect(
        t
            .widget<Switch>(
                find.byKey(const ValueKey('notification-reminders')))
            .value,
        isTrue);
    await tap(t, find.byKey(const ValueKey('notification-daily')));
    expect(find.text('Giờ thông báo'), findsOneWidget);
    await tap(t, find.text('Lưu cài đặt'));
    expect(s.notificationPrefs.daily, isTrue);
    expect(s.notificationPrefs.configured, isTrue);
    expect(calls.where((c) => c.method == 'permission'), isEmpty);
    expect(find.byType(NotificationSettingsSheet), findsNothing);
    expect(t.takeException(), isNull);
  });
  testWidgets(
      'denied permission does not prompt on open; explicit save requests once and keeps preference',
      (t) async {
    permitted = false;
    grantOnRequest = false;
    final s = await show(t, (s) => Scaffold(body: SettingsScreen(state: s)));
    await tap(t, find.byKey(const ValueKey('profile-notification-settings')));
    expect(find.text('Thông báo đang bị chặn trên thiết bị.'), findsOneWidget);
    expect(calls.where((c) => c.method == 'permission'), isEmpty);
    await tap(t, find.byKey(const ValueKey('notification-system-settings')));
    expect(calls.where((c) => c.method == 'openSettings'), hasLength(1));
    await tap(t, find.byKey(const ValueKey('notification-daily')));
    await tap(t, find.text('Lưu cài đặt'));
    expect(calls.where((c) => c.method == 'permission'), hasLength(1));
    expect(s.notificationPrefs.daily, isTrue);
    expect(find.text('Đã lưu lựa chọn. Kiểm tra quyền thông báo của thiết bị.'),
        findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets(
      'optional native ad appears only when loaded; compact sheet keeps save visible',
      (t) async {
    final ads = OnboardingAdSlots();
    addTearDown(ads.dispose);
    await show(t,
        (s) => Scaffold(body: SettingsScreen(state: s, notificationAds: ads)),
        size: const Size(320, 568), scale: 1.2);
    // On a small, scaled screen the row can start outside the lazy list.
    await t.scrollUntilVisible(
        find.byKey(const ValueKey('profile-notification-settings')), 120);
    await tap(t, find.byKey(const ValueKey('profile-notification-settings')));
    expect(
        find.byKey(const ValueKey('notification-native-slot')), findsNothing);
    ads.setReady(OnboardingNativePlacement.notificationSettings,
        (_) => const Center(child: Text('QA test ad')));
    await t.pumpAndSettle();
    expect(
        find.byKey(const ValueKey('notification-native-slot')), findsOneWidget);
    expect(find.text('Lưu cài đặt').hitTestable(), findsOneWidget);
    await t.ensureVisible(find.text('QA test ad'));
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    ads.clear(OnboardingNativePlacement.notificationSettings);
    await t.pumpAndSettle();
    expect(
        find.byKey(const ValueKey('notification-native-slot')), findsNothing);
  });

  testWidgets('closing the sheet discards unsaved switches', (t) async {
    final s = await show(t, (s) => Scaffold(body: SettingsScreen(state: s)));
    await tap(t, find.byKey(const ValueKey('profile-notification-settings')));
    await tap(t, find.byKey(const ValueKey('notification-reminders')));
    await tap(t, find.byTooltip('Đóng'));
    expect(s.notificationPrefs.reminders, isTrue);
    expect(s.notificationPrefs.configured, isFalse);
    expect(calls.where((c) => c.method == 'permission'), isEmpty);
  });
}
