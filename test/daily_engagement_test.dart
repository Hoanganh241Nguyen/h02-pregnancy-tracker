import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mama_journey/daily_engagement.dart';
import 'package:mama_journey/state.dart';
import 'qa_fixture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('new daily prompts opt in at 20:00; existing schedule is preserved', () {
    expect(const NotificationPrefs().daily, isFalse);
    expect(const NotificationPrefs().dailyMinute, 1200);
    expect(NotificationPrefs.fromJson(null).dailyMinute, 1200);
    expect(
        NotificationPrefs.fromJson({'daily': true, 'configured': true})
            .dailyMinute,
        540);
    expect(
        NotificationPrefs.fromJson({'dailyMinute': 505, 'daily': true})
            .dailyMinute,
        505);
    expect(NotificationPrefs.fromJson({'dailyMinute': 1500}).dailyMinute, 1439);
    expect(NotificationPrefs.fromJson({'dailyMinute': -5}).dailyMinute, 0);
  });

  test('every locale has two balanced 14-message libraries', () {
    for (final locale in AppLanguage.values) {
      final prenatal = dailyJourneyMessages(locale, postpartum: false);
      final postnatal = dailyJourneyMessages(locale, postpartum: true);
      for (final group in [prenatal, postnatal]) {
        expect(group.length, 14, reason: locale.code);
        expect(group.toSet().length, 14, reason: locale.code);
        expect(
            group.every((s) => s.trim().isNotEmpty && s.length <= 300), isTrue);
      }
      expect(prenatal.toSet().intersection(postnatal.toSet()), isEmpty);
      if (locale != AppLanguage.en) {
        expect(
            prenatal.first,
            isNot(
                dailyJourneyMessages(AppLanguage.en, postpartum: false).first));
      }
    }
  });

  test(
      'daily is one recurring rule, not 14 alarms; care rules stay independent',
      () async {
    final s = await qaState(populated: false);
    s.notificationPrefs =
        const NotificationPrefs(daily: true, configured: true);
    final daily = s.recurringAlerts().single;
    expect(daily.id, 'daily-journey');
    expect(daily.minute, 1200);
    expect(daily.weekdays, [1, 2, 3, 4, 5, 6, 7]);
    expect(daily.messages,
        dailyJourneyMessages(AppLanguage.vi, postpartum: false));
    expect(daily.toJson()['messages'], hasLength(14));
    await s.confirmBirth(
        BabyProfile(birthday: dayOnly(DateTime.now()), name: 'PrivateName'));
    final local = s.recurringAlerts().single;
    expect(
        local.messages, dailyJourneyMessages(AppLanguage.vi, postpartum: true));
    expect(jsonEncode(local.toJson()), isNot(contains('PrivateName')));
    for (final locale in AppLanguage.values) {
      await s.setLanguage(locale);
      expect(s.recurringAlerts().single.messages,
          dailyJourneyMessages(locale, postpartum: true));
    }
    s.notificationPrefs = s.notificationPrefs.copyWith(daily: false);
    expect(s.recurringAlerts(), isEmpty);
  });
}
