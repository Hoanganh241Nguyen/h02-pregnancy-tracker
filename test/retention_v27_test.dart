import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:mama_journey/daily_engagement.dart';
import 'package:mama_journey/engagement.dart';
import 'package:mama_journey/engagement_bridge.dart';
import 'package:mama_journey/main.dart';
import 'package:mama_journey/screens/care.dart';
import 'package:mama_journey/screens/engagement_card.dart';
import 'package:mama_journey/screens/insights.dart';
import 'package:mama_journey/state.dart';
import 'package:mama_journey/theme.dart';
import 'qa_fixture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('recent history counts only actual entries on civil dates', () async {
    final s = await qaState(populated: false);
    final today = dayOnly(DateTime.now());
    final yesterday = engagementDay(today, -1);
    final tomorrow = engagementDay(today, 1);
    await s.upsertLog(LogEntry(
        id: 'planned',
        type: 'appointment',
        title: 'Future visit',
        note: '',
        date: today));
    await s.putDaily(DailyRecord(day: dayKey(yesterday), mood: 2));
    await s.putDaily(DailyRecord(day: dayKey(tomorrow), mood: 1));
    expect(hasJourneyEntry(s, today), isFalse);
    expect(
        recentJourneyDays(s, today).where((d) => d.recorded).map((d) => d.day),
        [yesterday]);
    expect(todayJourneyDestination(s, today), JourneyDestination.checkIn);
    await s.putDaily(DailyRecord(day: dayKey(today), mood: 2));
    expect(
        todayJourneyDestination(s, today), isNot(JourneyDestination.checkIn));
    expect(recentJourneyDays(s, today).last.recorded, isTrue);
    expect(engagementDay(DateTime(2026, 1, 1), -1), DateTime(2025, 12, 31));
  });

  test(
      'reminder invitation respects existing settings and dismiss survives restore',
      () async {
    final s = await qaState(populated: false);
    final today = DateTime.now();
    expect(shouldInviteDailyReminder(s, today), isFalse);
    await s.putDaily(DailyRecord(day: dayKey(today), mood: 2));
    expect(shouldInviteDailyReminder(s, today), isTrue);
    s.notificationPrefs = const NotificationPrefs(configured: true);
    expect(shouldInviteDailyReminder(s, today), isFalse);
    s.notificationPrefs = const NotificationPrefs();
    await s.dismissDailyInvite();
    final restored = MamaState(s.prefs);
    expect(restored.dailyInviteDismissed, isTrue);
    expect(shouldInviteDailyReminder(restored, today), isFalse);
  });

  test(
      'postpartum recap ignores prenatal entries, recommends stage-appropriate articles',
      () async {
    final s = await qaState(populated: false);
    final today = dayOnly(DateTime.now());
    await s.putDaily(DailyRecord(day: dayKey(today), mood: 2));
    expect(await s.confirmBirth(BabyProfile(birthday: today)), isTrue);
    expect(hasJourneyEntry(s, today), isFalse);
    expect(todayJourneyDestination(s, today), JourneyDestination.checkIn);
    expect(todayJourneyArticle(s, today)!.stages, contains(4));
    final recorded = BabyCareLog(
        id: 'f', kind: CareLogKind.feeding, time: today, choice: 'breast');
    expect(await s.putBabyLog(recorded), isTrue);
    expect(hasJourneyEntry(s, today), isTrue);
    expect(recentJourneyDays(s, today).where((d) => d.recorded).length, 1);
  });

  test('daily templates and allowlisted destinations align in each language',
      () async {
    final s = await qaState(populated: false);
    for (final postpartum in [false, true]) {
      if (postpartum)
        await s.confirmBirth(BabyProfile(birthday: dayOnly(DateTime.now())));
      for (final locale in AppLanguage.values) {
        s.language = locale;
        s.notificationPrefs =
            const NotificationPrefs(daily: true, configured: true);
        final rule = s.recurringAlerts().single;
        expect(rule.destinations.length, rule.messages.length);
        for (final value in rule.destinations) {
          expect(journeyDestinationFromId(value), isNotNull);
        }
      }
    }
    expect(journeyDestinationFromId('http://example.com'), isNull);
    expect(journeyDestinationFromId(null), isNull);
  });

  test('quick mood saves a real record and keeps other fields', () async {
    final s = await qaState(populated: false);
    final today = DateTime.now();
    await s.putDaily(
        DailyRecord(day: dayKey(today), note: 'private note', waterMl: 250));
    expect(await s.putQuickMood(today, 3), isTrue);
    final restored = MamaState(s.prefs);
    expect(restored.dailyOn(today).mood, 3);
    expect(restored.dailyOn(today).note, 'private note');
    expect(restored.dailyOn(today).waterMl, 250);
    expect(await s.putQuickMood(engagementDay(today, -1), 1), isFalse);
  });

  testWidgets('one tap mood saves directly without a form', (t) async {
    final s = await qaState(populated: false);
    await t.pumpWidget(MaterialApp(
      theme: mamaTheme(),
      home: AnimatedBuilder(
          animation: s,
          builder: (_, __) => Scaffold(
              body: SingleChildScrollView(child: DailyJourneyCard(state: s)))),
    ));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('journey-mood-3')));
    await t.pumpAndSettle();
    expect(s.dailyOn(DateTime.now()).mood, 3);
    expect(find.byType(DailyHealthScreen), findsNothing);
    expect(find.byKey(const ValueKey('journey-mood-3')), findsNothing);
  });

  testWidgets('daily action opens actual check-in at accessible compact sizes',
      (t) async {
    final s = await qaState(populated: false);
    t.view.physicalSize = const Size(320, 640);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    for (final l in AppLanguage.values) {
      s.language = l;
      await t.pumpWidget(MaterialApp(
        theme: mamaTheme(),
        locale: l.locale,
        supportedLocales: AppLanguage.values.map((e) => e.locale),
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(1.5)),
            child: child!),
        home: Scaffold(
            body: SingleChildScrollView(child: DailyJourneyCard(state: s))),
      ));
      await t.pumpAndSettle();
      expect(t.takeException(), isNull, reason: l.code);
      expect(
          find.byKey(const ValueKey('daily-journey-action')), findsOneWidget);
    }
    await t.tap(find.byKey(const ValueKey('daily-journey-action')));
    await t.pumpAndSettle();
    expect(find.byType(DailyHealthScreen), findsOneWidget);
  });

  testWidgets('notification destination is consumed once on shell startup',
      (t) async {
    final s = await qaState(populated: false);
    var calls = 0;
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(EngagementBridge.channel, (call) async {
      expect(call.method, 'takeDestination');
      calls++;
      return calls == 1 ? 'week' : null;
    });
    addTearDown(() =>
        messenger.setMockMethodCallHandler(EngagementBridge.channel, null));
    await t.pumpWidget(MaterialApp(theme: mamaTheme(), home: Shell(state: s)));
    await t.pumpAndSettle();
    expect(find.byType(WeekScreen), findsOneWidget);
    expect(calls, 1);
    await t.pumpWidget(const SizedBox.shrink());
  });
}
