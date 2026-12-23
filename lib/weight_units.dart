/// Preferences affect display only. Measurements are stored in kilograms.
enum WeightUnit {
  kg,
  lbs;

  static const double kilogramsPerPound = 0.45359237;
  static const double maxKilograms = 999;

  static WeightUnit fromStorage(Object? value) =>
      value == 'lbs' ? WeightUnit.lbs : WeightUnit.kg;

  double toKilograms(double value) =>
      this == WeightUnit.kg ? value : value * kilogramsPerPound;

  double fromKilograms(double kg) =>
      this == WeightUnit.kg ? kg : kg / kilogramsPerPound;

  String format(double kg) => fromKilograms(kg).toStringAsFixed(1);
  String reading(double kg) => '${format(kg)} $name';

  /// Accept a decimal point or comma; no exponent, signs or unit suffixes.
  double? parseInput(String value) {
    final text = value.trim().replaceAll(',', '.');
    if (!RegExp(r'^(?:\d+(?:\.\d+)?|\.\d+)$').hasMatch(text)) {
      return null;
    }
    final number = double.tryParse(text);
    if (number == null || !number.isFinite || number <= 0) return null;
    final kg = toKilograms(number);
    return validKilograms(kg) ? kg : null;
  }

  static bool validKilograms(double? kg) =>
      kg != null && kg.isFinite && kg > 0 && kg <= maxKilograms;

  /// Old versions stored weight as a title, e.g. "54.0 kg".
  /// A numeric-only legacy title is interpreted as kg, never as the preference.
  static double? legacyKilograms(String title) {
    final match = RegExp(r'^\s*(\d+(?:[.,]\d+)?|[.,]\d+)\s*(kg|lbs?)?\s*$',
            caseSensitive: false)
        .firstMatch(title);
    if (match == null) return null;
    final unit = match.group(2)?.toLowerCase();
    return (unit == 'lb' || unit == 'lbs' ? WeightUnit.lbs : WeightUnit.kg)
        .parseInput(match.group(1)!);
  }
}

/// Retain the exact source measurement across changes to the input unit.
/// The formatted field is merely a view until the user actually edits it.
class WeightDraft {
  WeightDraft(this.unit, [this.kilograms]);
  WeightUnit unit;
  double? kilograms;

  String get text => kilograms == null ? '' : unit.format(kilograms!);

  void input(String value) => kilograms = unit.parseInput(value);

  void select(WeightUnit value) => unit = value;
}
