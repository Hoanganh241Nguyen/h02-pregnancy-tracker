import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mama_journey/app_language.dart';
import 'package:mama_journey/notification_prefs.dart';
import 'package:mama_journey/state.dart';
import 'package:flutter/material.dart';
import 'package:mama_journey/screens/reminder_shortcut.dart';
import 'qa_fixture.dart';

void main() {
  test('legacy prefs keep routines tied to the old reminders switch', () {
    expect(NotificationPrefs.fromJson({'reminders': false}).routines, isFalse);
    expect(NotificationPrefs.fromJson({'reminders': true}).routines, isTrue);
    final p = NotificationPrefs.fromJson({
      'reminders': true,
      'routines': false,
      'water': true,
      'waterEvery': 7,
    });
    expect(p.routines, isFalse);
    expect(p.waterEvery, 2, reason: 'unknown interval falls back');
    final round = NotificationPrefs.fromJson(
      jsonDecode(jsonEncode(p.copyWith(kick: true, kickMinute: 600).toJson())),
    );
    expect(round.kick, isTrue);
    expect(round.kickMinute, 600);
    expect(round.water, isTrue);
  });

  test('water times stay inside the window', () {
    const p = NotificationPrefs(
      water: true,
      waterStart: 9 * 60,
      waterEnd: 21 * 60,
      waterEvery: 3,
    );
    expect(p.waterMinutes, [540, 720, 900, 1080, 1260]);
    expect(
      p.copyWith(waterEnd: 8 * 60).waterMinutes,
      [540],
      reason: 'an inverted window falls back to one reminder',
    );
    expect(p.copyWith(waterEvery: 1, waterStart: 0, waterEnd: 1439)
        .waterMinutes, hasLength(16));
  });

  test('weekly, kick and water rules are generic and well formed', () async {
    final s = await qaState(populated: false);
    await s.setLanguage(AppLanguage.en);
    s.notificationPrefs = const NotificationPrefs(
      configured: true,
      reminders: false,
      routines: false,
      weekly: true,
      kick: true,
      water: true,
      waterEvery: 4,
    );
    final now = DateTime.now();
    final rules = s.recurringAlerts(now: now);
    final weekly = rules.firstWhere((r) => r.kind == 'weekly');
    final lmp = dayOnly(s.dueDate!).subtract(const Duration(days: 280));
    expect(weekly.weekdays, [lmp.weekday]);
    expect(weekly.toJson()['destination'], 'week');
    final kick = rules.firstWhere((r) => r.kind == 'kick');
    final week28 = lmp.add(const Duration(days: 196));
    final expectStart = week28.isAfter(dayOnly(now)) ? week28 : dayOnly(now);
    expect(kick.startDay, dayKey(expectStart));
    expect(kick.toJson()['destination'], 'kicks');
    expect(rules.where((r) => r.kind == 'water'), hasLength(4));
    for (final r in rules) {
      expect(r.message, isNotEmpty);
      expect(r.id.length, lessThan(100));
    }
    expect(rules.map((r) => r.id).toSet(), hasLength(rules.length));

    await s.confirmBirth(BabyProfile(birthday: dayOnly(now), name: 'Kid'));
    final after = s.recurringAlerts(now: now);
    expect(after.where((r) => r.kind == 'kick'), isEmpty,
        reason: 'no kick prompts after birth');
    expect(after.firstWhere((r) => r.kind == 'weekly').weekdays,
        [dayOnly(now).weekday]);
    expect(jsonEncode(after.map((r) => r.toJson()).toList()),
        isNot(contains('Kid')));
  });

  testWidgets('reminder shortcut toggles its own preference', (t) async {
    final s = await qaState(populated: false);
    s.notificationPrefs = const NotificationPrefs(configured: true);
    for (final kind in ReminderShortcutKind.values) {
      await t.pumpWidget(qaApp(
          Scaffold(body: ReminderShortcut(state: s, kind: kind)),
          english: true));
      await t.tap(find.byKey(ValueKey('reminder-shortcut-${kind.name}')));
      // Platform-channel and storage futures need real time to settle.
      for (var i = 0; i < 5; i++) {
        await t.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 20)));
        await t.pump();
      }
      await t.pumpAndSettle();
    }
    expect(s.notificationPrefs.kick, isTrue);
    expect(s.notificationPrefs.water, isTrue);
    expect(s.notificationPrefs.weekly, isTrue);
    expect(s.notificationPrefs.daily, isFalse);
  });
}
