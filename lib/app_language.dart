import 'package:flutter/material.dart';
import 'translation_catalog.dart';

/// Stable persisted language codes; never persist enum indices.
enum AppLanguage {
  vi('vi', 'Tiếng Việt', 'Vietnamese'),
  en('en', 'English', 'English'),
  es('es', 'Español', 'Spanish'),
  pt('pt', 'Português', 'Portuguese'),
  fr('fr', 'Français', 'French'),
  de('de', 'Deutsch', 'German'),
  id('id', 'Bahasa Indonesia', 'Indonesian'),
  hi('hi', 'हिन्दी', 'Hindi'),
  ar('ar', 'العربية', 'Arabic'),
  bn('bn', 'বাংলা', 'Bengali'),
  ur('ur', 'اردو', 'Urdu'),
  fil('fil', 'Filipino', 'Filipino'),
  ru('ru', 'Русский', 'Russian'),
  tr('tr', 'Türkçe', 'Turkish'),
  ja('ja', '日本語', 'Japanese'),
  th('th', 'ไทย', 'Thai'),
  it('it', 'Italiano', 'Italian'),
  pl('pl', 'Polski', 'Polish'),
  ko('ko', '한국어', 'Korean'),
  ms('ms', 'Bahasa Melayu', 'Malay');

  const AppLanguage(this.code, this.nativeName, this.englishName);
  final String code, nativeName, englishName;
  Locale get locale => Locale(code);
  bool get hasOriginalContent => this == vi || this == en;
  static AppLanguage? fromCode(String? code) {
    // Android still reports some legacy ISO codes.
    final c = switch (code) { 'in' => 'id', 'tl' => 'fil', _ => code };
    for (final l in values) {
      if (l.code == c) return l;
    }
    return null;
  }

  bool get rtl => this == ar || this == ur;

  /// Global order after the device's own languages: expected mothers who can
  /// reach the app (births x Android/Play reach), then ad value.
  static const _global = [
    en, hi, es, ar, pt, id, bn, ur, fil, vi, ru, tr, fr, de, ja, th, it, pl,
    ko, ms,
  ];

  /// Other languages widely read in a country, after the device language.
  static const _regional = <String, List<AppLanguage>>{
    'VN': [vi, en],
    'IN': [hi, en, bn, ur],
    'PK': [ur, en],
    'BD': [bn, en],
    'ID': [id, en],
    'MY': [ms, en],
    'SG': [en, ms],
    'PH': [fil, en],
    'TH': [th, en],
    'JP': [ja, en],
    'KR': [ko, en],
    'TR': [tr, en],
    'RU': [ru, en],
    'KZ': [ru, en],
    'BY': [ru, en],
    'UA': [ru, en],
    'US': [en, es],
    'CA': [en, fr],
    'GB': [en],
    'AU': [en],
    'NG': [en],
    'KE': [en],
    'ZA': [en],
    'MX': [es, en],
    'ES': [es, en],
    'AR': [es, en],
    'CO': [es, en],
    'PE': [es, en],
    'CL': [es, en],
    'BR': [pt, es, en],
    'PT': [pt, en],
    'FR': [fr, en],
    'BE': [fr, en, de],
    'CH': [de, fr, it, en],
    'DE': [de, en],
    'AT': [de, en],
    'IT': [it, en],
    'PL': [pl, en],
    'EG': [ar, en],
    'SA': [ar, en],
    'AE': [ar, en, hi, ur],
    'IQ': [ar, en],
    'JO': [ar, en],
    'KW': [ar, en],
    'QA': [ar, en],
    'DZ': [ar, fr],
    'MA': [ar, fr],
    'TN': [ar, fr],
  };

  /// Picker order: the device's preferred languages first (in the device's
  /// order), then languages common in the device's country, then the
  /// current choice, then everything else by [_global].
  static List<AppLanguage> ordered(List<Locale> device,
      {AppLanguage? current}) {
    final out = <AppLanguage>[];
    void add(AppLanguage? l) {
      if (l != null && !out.contains(l)) out.add(l);
    }

    for (final d in device) {
      add(fromCode(d.languageCode));
    }
    for (final d in device) {
      for (final l in _regional[d.countryCode?.toUpperCase()] ?? const []) {
        add(l);
      }
    }
    add(current);
    for (final l in _global) {
      add(l);
    }
    for (final l in values) {
      add(l);
    }
    return out;
  }

  /// Languages that come from the device settings, for a "device" badge.
  static Set<AppLanguage> deviceLanguages(List<Locale> device) =>
      {for (final d in device) fromCode(d.languageCode)}.whereType<AppLanguage>().toSet();

  String translate(String viText, String enText) {
    if (this == vi) return viText;
    if (this == en) return enText;
    return translatedText(code, enText);
  }
}
