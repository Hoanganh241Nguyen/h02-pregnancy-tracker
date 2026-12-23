import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mama_journey/app_language.dart';
import 'package:mama_journey/daily_engagement.dart';
import 'package:mama_journey/translation_catalog.dart';
import 'package:mama_journey/translations_extra.dart';

void main() {
  test('device languages come first, then the country, then global order',
      () {
    expect(AppLanguage.ordered(const [Locale('ar', 'EG')]).take(3),
        [AppLanguage.ar, AppLanguage.en, AppLanguage.hi]);
    expect(AppLanguage.ordered(const [Locale('vi', 'VN')]).take(2),
        [AppLanguage.vi, AppLanguage.en]);
    expect(AppLanguage.ordered(const [Locale('en', 'US')]).take(2),
        [AppLanguage.en, AppLanguage.es]);
    expect(
        AppLanguage.ordered(const [Locale('en', 'IN')]).take(4),
        [AppLanguage.en, AppLanguage.hi, AppLanguage.bn, AppLanguage.ur]);
    // Two device languages keep the device's own order.
    expect(
        AppLanguage.ordered(const [Locale('de', 'DE'), Locale('tr', 'TR')])
            .take(3),
        [AppLanguage.de, AppLanguage.tr, AppLanguage.en]);
    // Unsupported device language: global order.
    final none = AppLanguage.ordered(const [Locale('sw', 'TZ')]);
    expect(none.first, AppLanguage.en);
    expect(none.toSet().length, AppLanguage.values.length);
    expect(none.length, AppLanguage.values.length);
  });

  test('legacy Android codes map to current languages', () {
    expect(AppLanguage.fromCode('in'), AppLanguage.id);
    expect(AppLanguage.fromCode('tl'), AppLanguage.fil);
    expect(AppLanguage.ar.rtl, isTrue);
    expect(AppLanguage.en.rtl, isFalse);
  });

  test('every extra language translates every catalog string and template',
      () {
    final extras = AppLanguage.values
        .where((l) => !l.hasOriginalContent)
        .where((l) => !['es', 'pt', 'fr', 'de', 'id', 'hi'].contains(l.code));
    for (final l in extras) {
      final m = extraMessages[l.code];
      expect(m, isNotNull, reason: l.code);
      final missing = translationKeys.where((k) => (m![k] ?? '').isEmpty);
      expect(missing, isEmpty, reason: '${l.code} missing ${missing.take(3)}');
      expect(extraTemplates[l.code]!.length, translationTemplateCount);
      expect(extraTemplates[l.code]!.where((t) => t.isEmpty), isEmpty,
          reason: l.code);
      expect(l.translate('Tuần 12', 'Week 12'), isNot('Week 12'),
          reason: l.code);
      expect(l.translate('', 'Week 12'), contains('12'));
      expect(dailyJourneyMessages(l, postpartum: false),
          isNot(dailyJourneyMessages(AppLanguage.en, postpartum: false)),
          reason: l.code);
    }
  });
}
