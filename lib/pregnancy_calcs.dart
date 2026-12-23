import 'dart:math' as math;

/// Reference calculations from published formulas. Every result is an
/// estimate for the user's own journal: no percentile, no "normal/abnormal"
/// label, no advice. Sources are listed in docs/pregnancy-calcs.md.

// ---------------------------------------------------------------------------
// Hadlock 1985 estimated fetal weight (EFW)
// Hadlock FP, Harrist RB, Sharman RS, Deter RL, Park SK. Estimation of fetal
// weight with the use of head, body, and femur measurements — a prospective
// study. Am J Obstet Gynecol 1985;151:333–337.
// Measurements in centimetres, result in grams.
// ---------------------------------------------------------------------------

/// Input sanity bounds (cm) so obvious typos (mm instead of cm, missing
/// decimal point) are rejected. They are not clinical ranges.
class FetalMeasureBounds {
  final double min, max;
  const FetalMeasureBounds(this.min, this.max);
  bool contains(double v) => v.isFinite && v >= min && v <= max;
}

const bpdBounds = FetalMeasureBounds(2, 11);
const hcBounds = FetalMeasureBounds(8, 40);
const acBounds = FetalMeasureBounds(8, 45);
const flBounds = FetalMeasureBounds(1, 9);

enum HadlockModel {
  /// log10(EFW) = 1.326 − 0.00326·AC·FL + 0.0107·HC + 0.0438·AC + 0.158·FL
  hcAcFl,

  /// log10(EFW) = 1.3596 − 0.00386·AC·FL + 0.0064·HC + 0.00061·BPD·AC
  ///              + 0.0424·AC + 0.174·FL
  bpdHcAcFl,
}

class FetalWeightEstimate {
  final HadlockModel model;
  final double grams;
  const FetalWeightEstimate(this.model, this.grams);
}

double hadlockHcAcFl({
  required double hc,
  required double ac,
  required double fl,
}) =>
    math
        .pow(10,
            1.326 - 0.00326 * ac * fl + 0.0107 * hc + 0.0438 * ac + 0.158 * fl)
        .toDouble();

double hadlockBpdHcAcFl({
  required double bpd,
  required double hc,
  required double ac,
  required double fl,
}) =>
    math
        .pow(
            10,
            1.3596 -
                0.00386 * ac * fl +
                0.0064 * hc +
                0.00061 * bpd * ac +
                0.0424 * ac +
                0.174 * fl)
        .toDouble();

/// HC, AC and FL are required; with BPD the four-parameter model is used.
/// Returns null when a value is missing or outside the sanity bounds.
FetalWeightEstimate? estimateFetalWeight({
  double? bpd,
  double? hc,
  double? ac,
  double? fl,
}) {
  if (hc == null || ac == null || fl == null) return null;
  if (!hcBounds.contains(hc) ||
      !acBounds.contains(ac) ||
      !flBounds.contains(fl)) {
    return null;
  }
  if (bpd != null) {
    if (!bpdBounds.contains(bpd)) return null;
    return FetalWeightEstimate(HadlockModel.bpdHcAcFl,
        hadlockBpdHcAcFl(bpd: bpd, hc: hc, ac: ac, fl: fl));
  }
  return FetalWeightEstimate(
      HadlockModel.hcAcFl, hadlockHcAcFl(hc: hc, ac: ac, fl: fl));
}

/// Parses "3.5" or "3,5"; also accepts a value typed in millimetres when the
/// caller converts it. Returns null for empty or non-numeric input.
double? parseMeasure(String text) {
  final t = text.trim().replaceAll(',', '.');
  if (t.isEmpty) return null;
  final v = double.tryParse(t);
  return v != null && v.isFinite ? v : null;
}

// ---------------------------------------------------------------------------
// IOM 2009 total gestational weight gain, singleton pregnancy
// Institute of Medicine & National Research Council. Weight Gain During
// Pregnancy: Reexamining the Guidelines. Washington, DC: National Academies
// Press; 2009. Table S-1 (BMI in WHO categories).
// ---------------------------------------------------------------------------

enum BmiCategory { underweight, normal, overweight, obese }

class GainRange {
  final double minKg, maxKg;
  const GainRange(this.minKg, this.maxKg);
}

/// Exactly the values of IOM 2009 Table S-1 (total gain, singleton).
const iomTotalGain = <BmiCategory, GainRange>{
  BmiCategory.underweight: GainRange(12.5, 18),
  BmiCategory.normal: GainRange(11.5, 16),
  BmiCategory.overweight: GainRange(7, 11.5),
  BmiCategory.obese: GainRange(5, 9),
};

double? bodyMassIndex({required double weightKg, required double heightCm}) {
  if (!(weightKg > 0) || !(heightCm > 0)) return null;
  final m = heightCm / 100;
  return weightKg / (m * m);
}

/// WHO categories as used by IOM 2009: <18.5, 18.5–24.9, 25.0–29.9, ≥30.
BmiCategory bmiCategory(double bmi) {
  if (bmi < 18.5) return BmiCategory.underweight;
  if (bmi < 25) return BmiCategory.normal;
  if (bmi < 30) return BmiCategory.overweight;
  return BmiCategory.obese;
}

/// Plausible adult inputs only, to catch typos (e.g. metres for cm).
const heightCmBounds = (min: 120.0, max: 220.0);
const prePregnancyKgBounds = (min: 30.0, max: 250.0);

class WeightGainReference {
  final double bmi;
  final BmiCategory category;
  final GainRange range;
  const WeightGainReference(this.bmi, this.category, this.range);

  static WeightGainReference? from({double? prePregnancyKg, double? heightCm}) {
    if (prePregnancyKg == null || heightCm == null) return null;
    if (heightCm < heightCmBounds.min ||
        heightCm > heightCmBounds.max ||
        prePregnancyKg < prePregnancyKgBounds.min ||
        prePregnancyKg > prePregnancyKgBounds.max) {
      return null;
    }
    final bmi = bodyMassIndex(weightKg: prePregnancyKg, heightCm: heightCm)!;
    final category = bmiCategory(bmi);
    return WeightGainReference(bmi, category, iomTotalGain[category]!);
  }
}

// ---------------------------------------------------------------------------
// Descriptive patterns of the user's own logs (no prediction, no thresholds)
// ---------------------------------------------------------------------------

/// Number of logged movements per hour of day (index 0–23), counting only
/// movements on or after [since].
List<int> movementsByHour(Iterable<DateTime> movements, {DateTime? since}) {
  final counts = List<int>.filled(24, 0);
  for (final m in movements) {
    if (since != null && m.isBefore(since)) continue;
    counts[m.hour]++;
  }
  return counts;
}

/// The 3-hour block (start hour 0, 3, …, 21) with the most logged movements,
/// or null when nothing was logged. Ties go to the earliest block.
int? busiestThreeHourBlock(List<int> byHour) {
  assert(byHour.length == 24);
  int? best;
  var bestCount = 0;
  for (var start = 0; start < 24; start += 3) {
    final n = byHour[start] + byHour[start + 1] + byHour[start + 2];
    if (n > bestCount) {
      bestCount = n;
      best = start;
    }
  }
  return best;
}

/// A timed contraction: start and end of one contraction.
typedef TimedSpan = ({DateTime start, DateTime end});

class ContractionSummary {
  /// Contractions whose start is within the window.
  final int count;
  final Duration? averageDuration;

  /// Mean start-to-start interval between consecutive contractions in the
  /// window (needs at least two).
  final Duration? averageInterval;
  const ContractionSummary(
      this.count, this.averageDuration, this.averageInterval);
}

/// Summary of contractions that started within [window] before [now].
ContractionSummary summarizeContractions(
  Iterable<TimedSpan> spans, {
  required DateTime now,
  Duration window = const Duration(hours: 1),
}) {
  final from = now.subtract(window);
  final inWindow = spans
      .where((c) => !c.start.isBefore(from) && !c.start.isAfter(now))
      .toList()
    ..sort((a, b) => a.start.compareTo(b.start));
  if (inWindow.isEmpty) return const ContractionSummary(0, null, null);
  final totalMs = inWindow.fold<int>(
      0, (sum, c) => sum + c.end.difference(c.start).inMilliseconds);
  final avgDuration =
      Duration(milliseconds: (totalMs / inWindow.length).round());
  Duration? avgInterval;
  if (inWindow.length >= 2) {
    final span = inWindow.last.start.difference(inWindow.first.start);
    avgInterval = Duration(
        milliseconds: (span.inMilliseconds / (inWindow.length - 1)).round());
  }
  return ContractionSummary(inWindow.length, avgDuration, avgInterval);
}
