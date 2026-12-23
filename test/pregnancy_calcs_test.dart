import 'dart:math' as math;
import 'package:flutter_test/flutter_test.dart';
import 'package:mama_journey/pregnancy_calcs.dart';

void main() {
  group('Hadlock 1985 EFW', () {
    test('HC/AC/FL model matches the published equation', () {
      // log10 EFW = 1.326 − 0.00326·AC·FL + 0.0107·HC + 0.0438·AC + 0.158·FL
      const hc = 33.5, ac = 34.0, fl = 7.2;
      const log =
          1.326 - 0.00326 * ac * fl + 0.0107 * hc + 0.0438 * ac + 0.158 * fl;
      expect(hadlockHcAcFl(hc: hc, ac: ac, fl: fl),
          closeTo(math.pow(10, log), 1e-9));
      expect(hadlockHcAcFl(hc: hc, ac: ac, fl: fl), closeTo(3259.9, 0.5));
    });

    test('BPD/HC/AC/FL model matches the published equation', () {
      // log10 EFW = 1.3596 − 0.00386·AC·FL + 0.0064·HC + 0.00061·BPD·AC
      //             + 0.0424·AC + 0.174·FL
      expect(hadlockBpdHcAcFl(bpd: 9.3, hc: 33.5, ac: 34, fl: 7.2),
          closeTo(3283.6, 0.5));
      expect(hadlockBpdHcAcFl(bpd: 5.0, hc: 18.0, ac: 15.5, fl: 3.3),
          closeTo(359.8, 0.5));
    });

    test('mid-pregnancy biometry gives a mid-pregnancy weight', () {
      // About week 20: Hadlock 1991 50th percentile is 331 g.
      final e = estimateFetalWeight(hc: 18.0, ac: 15.5, fl: 3.3)!;
      expect(e.model, HadlockModel.hcAcFl);
      expect(e.grams, inInclusiveRange(300, 420));
    });

    test('BPD selects the four-measurement model', () {
      final e = estimateFetalWeight(bpd: 9.3, hc: 33.5, ac: 34, fl: 7.2)!;
      expect(e.model, HadlockModel.bpdHcAcFl);
    });

    test('missing or implausible input gives no estimate', () {
      expect(estimateFetalWeight(hc: 33.5, ac: 34), isNull);
      // 335 typed as cm (should be mm) is rejected.
      expect(estimateFetalWeight(hc: 335, ac: 34, fl: 7.2), isNull);
      expect(estimateFetalWeight(bpd: 93, hc: 33.5, ac: 34, fl: 7.2), isNull);
    });

    test('parseMeasure accepts comma decimals', () {
      expect(parseMeasure('3,5'), 3.5);
      expect(parseMeasure(' 72 '), 72);
      expect(parseMeasure(''), isNull);
      expect(parseMeasure('abc'), isNull);
    });
  });

  group('IOM 2009 weight gain', () {
    test('table values are exactly IOM 2009 Table S-1', () {
      expect(iomTotalGain[BmiCategory.underweight]!.minKg, 12.5);
      expect(iomTotalGain[BmiCategory.underweight]!.maxKg, 18);
      expect(iomTotalGain[BmiCategory.normal]!.minKg, 11.5);
      expect(iomTotalGain[BmiCategory.normal]!.maxKg, 16);
      expect(iomTotalGain[BmiCategory.overweight]!.minKg, 7);
      expect(iomTotalGain[BmiCategory.overweight]!.maxKg, 11.5);
      expect(iomTotalGain[BmiCategory.obese]!.minKg, 5);
      expect(iomTotalGain[BmiCategory.obese]!.maxKg, 9);
    });

    test('BMI = kg / m²', () {
      expect(bodyMassIndex(weightKg: 64, heightCm: 160), closeTo(25.0, 1e-9));
      expect(bodyMassIndex(weightKg: 0, heightCm: 160), isNull);
    });

    test('WHO category boundaries', () {
      expect(bmiCategory(18.49), BmiCategory.underweight);
      expect(bmiCategory(18.5), BmiCategory.normal);
      expect(bmiCategory(24.99), BmiCategory.normal);
      expect(bmiCategory(25), BmiCategory.overweight);
      expect(bmiCategory(29.99), BmiCategory.overweight);
      expect(bmiCategory(30), BmiCategory.obese);
    });

    test('reference from height and weight', () {
      final r = WeightGainReference.from(prePregnancyKg: 52, heightCm: 158)!;
      expect(r.bmi, closeTo(20.83, 0.01));
      expect(r.category, BmiCategory.normal);
      expect(r.range.minKg, 11.5);
      expect(
          WeightGainReference.from(prePregnancyKg: 52, heightCm: 1.58), isNull);
      expect(WeightGainReference.from(prePregnancyKg: null, heightCm: 158),
          isNull);
    });
  });

  group('descriptive patterns', () {
    test('movements by hour and busiest 3-hour block', () {
      final day = DateTime(2026, 12, 20);
      final kicks = [
        for (final h in [9, 21, 21, 22, 23, 23]) day.add(Duration(hours: h)),
        DateTime(2026, 10, 1, 9), // before the window
      ];
      final byHour = movementsByHour(kicks, since: DateTime(2026, 12, 1));
      expect(byHour[21], 2);
      expect(byHour[9], 1);
      expect(byHour.reduce((a, b) => a + b), 6);
      expect(busiestThreeHourBlock(byHour), 21);
      expect(busiestThreeHourBlock(List.filled(24, 0)), isNull);
    });

    test('contraction summary over the last hour', () {
      final now = DateTime(2026, 12, 20, 10);
      TimedSpan c(int minAgo, int seconds) {
        final start = now.subtract(Duration(minutes: minAgo));
        return (start: start, end: start.add(Duration(seconds: seconds)));
      }

      final spans = [c(5, 60), c(15, 50), c(25, 40), c(90, 30)];
      final sum = summarizeContractions(spans, now: now);
      expect(sum.count, 3);
      expect(sum.averageDuration, const Duration(seconds: 50));
      expect(sum.averageInterval, const Duration(minutes: 10));

      final single = summarizeContractions([c(5, 45)], now: now);
      expect(single.count, 1);
      expect(single.averageInterval, isNull);
      expect(summarizeContractions([], now: now).count, 0);
    });
  });
}
