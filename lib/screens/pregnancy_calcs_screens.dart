import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../pregnancy_calcs.dart';
import '../sheets.dart';
import '../state.dart';
import '../theme.dart';
import '../trend_chart.dart';
import 'care.dart' show infoCard, section, toast;

/// Short "reference only" line used on every calculation result.
class ReferenceOnlyNote extends StatelessWidget {
  final MamaState state;
  final String? extra;
  const ReferenceOnlyNote({super.key, required this.state, this.extra});
  @override
  Widget build(BuildContext context) {
    final s = state;
    final base = s.t('Chỉ để tham khảo, không phải lời khuyên y tế.',
        'For reference only, not medical advice.');
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(MamaIcons.shield, size: 16, color: muted),
      const SizedBox(width: 6),
      Expanded(
          child: Text(extra == null ? base : '$base $extra',
              key: const ValueKey('reference-only-note'),
              style: TextStyle(color: muted, fontSize: 12, height: 1.35))),
    ]);
  }
}

String _num(MamaState s, double v, int digits) {
  final t = v.toStringAsFixed(digits);
  return s.english ? t : t.replaceAll('.', ',');
}

// ---------------------------------------------------------------------------
// Hadlock estimated fetal weight
// ---------------------------------------------------------------------------

class FetalWeightScreen extends StatefulWidget {
  final MamaState state;
  const FetalWeightScreen({super.key, required this.state});
  @override
  State<FetalWeightScreen> createState() => _FetalWeightScreenState();
}

class _FetalWeightScreenState extends State<FetalWeightScreen> {
  final bpd = TextEditingController(),
      hc = TextEditingController(),
      ac = TextEditingController(),
      fl = TextEditingController();

  /// Scan reports print either mm or cm; the formula uses cm.
  bool millimetres = true;

  @override
  void dispose() {
    for (final c in [bpd, hc, ac, fl]) {
      c.dispose();
    }
    super.dispose();
  }

  double? _cm(TextEditingController c) {
    final v = parseMeasure(c.text);
    return v == null ? null : (millimetres ? v / 10 : v);
  }

  Widget _field(String key, TextEditingController c, String label,
          {bool optional = false}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: TextField(
          key: ValueKey('efw-$key'),
          controller: c,
          onChanged: (_) => setState(() {}),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
            LengthLimitingTextInputFormatter(6),
          ],
          decoration: InputDecoration(
            labelText: label,
            helperText:
                optional ? widget.state.t('Không bắt buộc', 'Optional') : null,
            suffixText: millimetres ? 'mm' : 'cm',
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final values = [bpd, hc, ac, fl].map(_cm).toList();
    final anyTyped = [hc, ac, fl].any((c) => c.text.trim().isNotEmpty);
    final estimate = estimateFetalWeight(
        bpd: values[0], hc: values[1], ac: values[2], fl: values[3]);
    return Scaffold(
      appBar: MamaAppBar(
          title: Text(s.t('Cân nặng thai ước tính', 'Estimated fetal weight'))),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: claySurface(gradient: heroGradient, radius: 23),
            child: Row(children: [
              const ClayArt(Clay.ultrasound, size: 56),
              const SizedBox(width: 12),
              Expanded(
                  child: Text(
                      s.t('Chép các số đo từ phiếu siêu âm để xem cân nặng ước tính theo công thức Hadlock (1985).',
                          'Copy the measurements from your scan report to see the Hadlock (1985) weight estimate.'),
                      style: const TextStyle(fontSize: 13, height: 1.4))),
            ]),
          ),
          section(s.t('Số đo trên phiếu', 'Report measurements'),
              art: Clay.medicalRecords),
          Wrap(spacing: 8, children: [
            SheetChoice(
                key: const ValueKey('efw-unit-mm'),
                label: 'mm',
                selected: millimetres,
                onTap: () => setState(() => millimetres = true)),
            SheetChoice(
                key: const ValueKey('efw-unit-cm'),
                label: 'cm',
                selected: !millimetres,
                onTap: () => setState(() => millimetres = false)),
          ]),
          const SizedBox(height: 12),
          SoftCard(
            child: Column(children: [
              _field(
                  'hc', hc, s.t('Chu vi đầu (HC)', 'Head circumference (HC)')),
              _field('ac', ac,
                  s.t('Chu vi bụng (AC)', 'Abdominal circumference (AC)')),
              _field('fl', fl,
                  s.t('Chiều dài xương đùi (FL)', 'Femur length (FL)')),
              _field(
                  'bpd',
                  bpd,
                  s.t('Đường kính lưỡng đỉnh (BPD)',
                      'Biparietal diameter (BPD)'),
                  optional: true),
            ]),
          ),
          const SizedBox(height: 14),
          if (estimate != null)
            _EfwResult(state: s, estimate: estimate)
          else if (anyTyped)
            infoCard(
                s.t('Cần đủ HC, AC, FL và mỗi số phải hợp lệ. Kiểm tra lại đơn vị mm hoặc cm.',
                    'HC, AC and FL are all needed and must be valid. Check the mm or cm unit.'),
                color: peach,
                icon: MamaIcons.info)
          else
            infoCard(s.t(
                'Nhập HC, AC và FL để xem kết quả. BPD giúp dùng công thức 4 chỉ số.',
                'Enter HC, AC and FL to see the estimate. BPD enables the four-measurement formula.')),
          const SizedBox(height: 12),
          ReferenceOnlyNote(
              state: s,
              extra: s.t(
                  'Ước tính siêu âm có sai số. Kết quả không cho biết bé lớn nhanh hay chậm; hãy hỏi bác sĩ về kết quả siêu âm.',
                  'Ultrasound estimates carry error. The result does not say whether growth is fast or slow; ask your clinician about your scan.')),
        ],
      ),
    );
  }
}

class _EfwResult extends StatelessWidget {
  final MamaState state;
  final FetalWeightEstimate estimate;
  const _EfwResult({required this.state, required this.estimate});
  @override
  Widget build(BuildContext context) {
    final s = state;
    final g = estimate.grams.round();
    final model = estimate.model == HadlockModel.bpdHcAcFl
        ? 'Hadlock 1985 · BPD, HC, AC, FL'
        : 'Hadlock 1985 · HC, AC, FL';
    return Container(
      key: const ValueKey('efw-result'),
      padding: const EdgeInsets.all(15),
      decoration: claySurface(color: lavender, radius: 23),
      child: Row(children: [
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(s.t('Cân nặng ước tính', 'Estimated weight'),
              style: TextStyle(
                  color: purple, fontSize: 13, fontWeight: FontWeight.w700)),
          const SizedBox(height: 3),
          Text(g >= 1000 ? '≈ ${_num(s, g / 1000, 2)} kg' : '≈ $g g',
              key: const ValueKey('efw-value'),
              style:
                  const TextStyle(fontSize: 30, fontWeight: FontWeight.w900)),
          const SizedBox(height: 4),
          Text(model, style: TextStyle(color: muted, fontSize: 12)),
        ])),
        const ClayArt(Clay.baby, size: 56),
      ]),
    );
  }
}

// ---------------------------------------------------------------------------
// IOM 2009 weight-gain reference (shown on the weight diary in pregnancy)
// ---------------------------------------------------------------------------

class WeightGainReferenceCard extends StatelessWidget {
  final MamaState state;

  /// Latest logged weight in kg, used only to show the gain so far.
  final double? latestKg;
  const WeightGainReferenceCard(
      {super.key, required this.state, required this.latestKg});

  String _category(MamaState s, BmiCategory c) => switch (c) {
        BmiCategory.underweight => s.t('BMI dưới 18,5', 'BMI under 18.5'),
        BmiCategory.normal => s.t('BMI 18,5–24,9', 'BMI 18.5–24.9'),
        BmiCategory.overweight => s.t('BMI 25,0–29,9', 'BMI 25.0–29.9'),
        BmiCategory.obese => s.t('BMI từ 30 trở lên', 'BMI 30 or more'),
      };

  @override
  Widget build(BuildContext context) {
    final s = state;
    final unit = s.weightUnit;
    final ref = WeightGainReference.from(
        prePregnancyKg: s.prePregnancyWeightKg, heightCm: s.heightCm);
    if (ref == null) {
      return SoftCard(
        key: const ValueKey('gain-reference-empty'),
        onTap: () => showWeightBaselineSheet(context, s),
        child: Row(children: [
          const ClayArt(Clay.weight, size: 44),
          const SizedBox(width: 12),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(
                    s.t('Mức tăng cân tham khảo (IOM 2009)',
                        'Reference weight gain (IOM 2009)'),
                    style: const TextStyle(fontWeight: FontWeight.w800)),
                const SizedBox(height: 3),
                Text(
                    s.t('Thêm chiều cao và cân nặng trước mang thai',
                        'Add your height and pre-pregnancy weight'),
                    style: TextStyle(color: muted, fontSize: 12)),
              ])),
          Icon(MamaIcons.chevronRight, color: purple),
        ]),
      );
    }
    final gain = latestKg == null ? null : latestKg! - s.prePregnancyWeightKg!;
    String w(double kg) => _num(s, unit.fromKilograms(kg), 1);
    return SoftCard(
      key: const ValueKey('gain-reference'),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Expanded(
              child: Text(
                  s.t('Mức tăng cân tham khảo (IOM 2009)',
                      'Reference weight gain (IOM 2009)'),
                  style: const TextStyle(fontWeight: FontWeight.w800))),
          IconButton(
              tooltip: s.t('Sửa', 'Edit'),
              onPressed: () => showWeightBaselineSheet(context, s),
              icon: Icon(MamaIcons.edit, color: purple, size: 20)),
        ]),
        Text(
            '${s.t('BMI trước mang thai', 'Pre-pregnancy BMI')}: ${_num(s, ref.bmi, 1)} · ${_category(s, ref.category)}',
            style: TextStyle(color: muted, fontSize: 12)),
        const SizedBox(height: 10),
        Text(
            s.t('Tổng mức tăng cả thai kỳ (đơn thai)',
                'Total gain over the pregnancy (singleton)'),
            style: TextStyle(color: muted, fontSize: 12)),
        Text('${w(ref.range.minKg)}–${w(ref.range.maxKg)} ${unit.name}',
            key: const ValueKey('gain-reference-range'),
            style: TextStyle(
                color: purple, fontSize: 24, fontWeight: FontWeight.w900)),
        if (gain != null) ...[
          const SizedBox(height: 6),
          Text(
              '${s.t('Đã thay đổi so với trước mang thai', 'Change since before pregnancy')}: ${gain >= 0 ? '+' : '−'}${w(gain.abs())} ${unit.name}',
              key: const ValueKey('gain-so-far'),
              style:
                  const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
        ],
        const SizedBox(height: 10),
        ReferenceOnlyNote(
            state: s,
            extra: s.t(
                'Khuyến nghị chung của IOM cho đơn thai; song thai, bệnh lý hoặc tuổi vị thành niên cần mục tiêu riêng do bác sĩ đặt.',
                'General IOM guidance for singleton pregnancies; twins, health conditions or teen pregnancy need a target set by your clinician.')),
      ]),
    );
  }
}

Future<void> showWeightBaselineSheet(BuildContext context, MamaState s) async {
  final unit = s.weightUnit;
  final height = TextEditingController(
      text: s.heightCm == null ? '' : s.heightCm!.toStringAsFixed(0));
  final weight = TextEditingController(
      text: s.prePregnancyWeightKg == null
          ? ''
          : unit.fromKilograms(s.prePregnancyWeightKg!).toStringAsFixed(1));
  final result = await showMamaSheet<(double, double)?>(context,
      builder: (ctx) => StatefulBuilder(builder: (ctx, set) {
            final h = parseMeasure(height.text);
            final wv = parseMeasure(weight.text);
            final kg = wv == null ? null : unit.toKilograms(wv);
            final ok =
                WeightGainReference.from(prePregnancyKg: kg, heightCm: h) !=
                    null;
            InputDecoration deco(String label, String suffix) =>
                InputDecoration(labelText: label, suffixText: suffix);
            final formatters = [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
              LengthLimitingTextInputFormatter(6),
            ];
            return MamaSheet(
              title: s.t('Thông tin trước mang thai', 'Before pregnancy'),
              subtitle: s.t('Dùng để tính BMI và mức tăng cân tham khảo',
                  'Used for BMI and the reference weight gain'),
              art: Clay.weight,
              action: s.t('Lưu', 'Save'),
              onSubmit: ok ? () => Navigator.pop(ctx, (h!, kg!)) : null,
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                        key: const ValueKey('baseline-height'),
                        controller: height,
                        onChanged: (_) => set(() {}),
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        inputFormatters: formatters,
                        decoration: deco(s.t('Chiều cao', 'Height'), 'cm')),
                    const SizedBox(height: 10),
                    TextField(
                        key: const ValueKey('baseline-weight'),
                        controller: weight,
                        onChanged: (_) => set(() {}),
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        inputFormatters: formatters,
                        decoration: deco(
                            s.t('Cân nặng trước mang thai',
                                'Pre-pregnancy weight'),
                            unit.name)),
                    const SizedBox(height: 12),
                    ReferenceOnlyNote(state: s),
                  ]),
            );
          }));
  height.dispose();
  weight.dispose();
  if (result != null) {
    await s.setWeightGainBaseline(
        heightCm: result.$1, prePregnancyWeightKg: result.$2);
    if (context.mounted) toast(context, s.t('Đã lưu', 'Saved'));
  }
}

// ---------------------------------------------------------------------------
// Kick time-of-day pattern
// ---------------------------------------------------------------------------

class KickPatternCard extends StatelessWidget {
  final MamaState state;
  final DateTime now;
  KickPatternCard({super.key, required this.state, DateTime? now})
      : now = now ?? DateTime.now();

  static const days = 30;

  @override
  Widget build(BuildContext context) {
    final s = state;
    final since = DateTime(now.year, now.month, now.day - days + 1);
    final byHour =
        movementsByHour(s.kickHistory.expand((k) => k.kicks), since: since);
    final total = byHour.fold<int>(0, (a, b) => a + b);
    final block = busiestThreeHourBlock(byHour);
    final top = byHour.fold<int>(0, (a, b) => a > b ? a : b);
    String hh(int h) => '${h.toString().padLeft(2, '0')}:00';
    return SoftCard(
      key: const ValueKey('kick-pattern'),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(s.t('Khung giờ mẹ ghi chuyển động', 'When you logged movements'),
            style: const TextStyle(fontWeight: FontWeight.w800)),
        Text(
            s.t('$days ngày gần nhất · $total lần ghi',
                'Last $days days · $total logged'),
            style: TextStyle(color: muted, fontSize: 12)),
        const SizedBox(height: 12),
        Semantics(
          label: block == null
              ? s.t('Chưa có dữ liệu', 'No data yet')
              : s.t('Nhiều nhất từ ${hh(block)} đến ${hh((block + 3) % 24)}',
                  'Most from ${hh(block)} to ${hh((block + 3) % 24)}'),
          child: ExcludeSemantics(
            child: SizedBox(
              height: 84,
              child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                for (var h = 0; h < 24; h++)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 1.2),
                      child: Container(
                        key: ValueKey('kick-hour-$h'),
                        height: top == 0 ? 4 : 4 + 80 * byHour[h] / top,
                        decoration: BoxDecoration(
                          color: byHour[h] == 0 ? lilacBorder : violet,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),
                  ),
              ]),
            ),
          ),
        ),
        const SizedBox(height: 4),
        ExcludeSemantics(
          child: Row(children: [
            for (final h in [0, 6, 12, 18])
              Expanded(
                  child: Text(hh(h),
                      style: TextStyle(color: muted, fontSize: 10))),
          ]),
        ),
        const SizedBox(height: 10),
        Text(
            block == null
                ? s.t('Lưu vài phiên đếm để thấy khung giờ.',
                    'Save a few sessions to see the time pattern.')
                : s.t(
                    'Mẹ ghi nhiều nhất trong khung ${hh(block)}–${hh((block + 3) % 24)}.',
                    'You logged the most between ${hh(block)} and ${hh((block + 3) % 24)}.'),
            key: const ValueKey('kick-pattern-summary'),
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
        const SizedBox(height: 8),
        ReferenceOnlyNote(
            state: s,
            extra: s.t(
                'Biểu đồ phản ánh lúc mẹ đếm, không đánh giá sức khỏe của bé.',
                'It shows when you counted and does not assess your baby’s wellbeing.')),
      ]),
    );
  }
}

// ---------------------------------------------------------------------------
// Contraction trend (descriptive)
// ---------------------------------------------------------------------------

String _mmss(Duration d) {
  final m = d.inMinutes;
  final sec = d.inSeconds % 60;
  return '$m:${sec.toString().padLeft(2, '0')}';
}

class ContractionTrendCard extends StatelessWidget {
  final MamaState state;
  final DateTime now;
  ContractionTrendCard({super.key, required this.state, DateTime? now})
      : now = now ?? DateTime.now();

  static const chartCount = 12;

  @override
  Widget build(BuildContext context) {
    final s = state;
    // State keeps newest first.
    final spans = [
      for (final c in s.contractions) (start: c.start, end: c.end)
    ];
    final hour = summarizeContractions(spans, now: now);
    final recent = spans.take(chartCount).toList().reversed.toList();
    final labels = [for (final c in recent) fmtClock(c.start)];
    final durations = [
      for (final c in recent) c.end.difference(c.start).inSeconds.toDouble()
    ];
    final intervals = <double?>[
      for (var i = 0; i < recent.length; i++)
        i == 0
            ? null
            : recent[i].start.difference(recent[i - 1].start).inSeconds / 60
    ];
    Widget stat(String label, String value, String key) => Expanded(
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: claySurface(color: lavender, radius: 16, lifted: false),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(value,
                  key: ValueKey(key),
                  style: const TextStyle(
                      fontWeight: FontWeight.w900, fontSize: 19)),
              Text(label, style: TextStyle(color: muted, fontSize: 11)),
            ]),
          ),
        );
    return SoftCard(
      key: const ValueKey('contraction-trend'),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(s.t('60 phút gần nhất', 'Last 60 minutes'),
            style: const TextStyle(fontWeight: FontWeight.w800)),
        const SizedBox(height: 10),
        Row(children: [
          stat(s.t('Số cơn', 'Count'), '${hour.count}', 'trend-count'),
          const SizedBox(width: 8),
          stat(
              s.t('Thời lượng TB', 'Avg duration'),
              hour.averageDuration == null ? '—' : _mmss(hour.averageDuration!),
              'trend-duration'),
          const SizedBox(width: 8),
          stat(
              s.t('Khoảng cách TB', 'Avg interval'),
              hour.averageInterval == null ? '—' : _mmss(hour.averageInterval!),
              'trend-interval'),
        ]),
        if (recent.length >= 2) ...[
          const SizedBox(height: 14),
          Text(
              s.t('Thời lượng $chartCount cơn gần nhất (giây)',
                  'Duration of the last $chartCount (seconds)'),
              style: TextStyle(color: muted, fontSize: 12)),
          const SizedBox(height: 6),
          MamaTrendChart(
              values: durations,
              labels: labels,
              color: violet,
              unit: s.t('giây', 's'),
              english: s.english),
          const SizedBox(height: 12),
          Text(
              s.t('Khoảng cách giữa các cơn (phút)',
                  'Start-to-start interval (minutes)'),
              style: TextStyle(color: muted, fontSize: 12)),
          const SizedBox(height: 6),
          MamaTrendChart(
              values: intervals,
              labels: labels,
              color: coral,
              unit: s.t('phút', 'min'),
              english: s.english),
        ],
        const SizedBox(height: 10),
        ReferenceOnlyNote(
            state: s,
            extra: s.t('Số liệu chỉ tổng hợp từ thời gian mẹ đã bấm.',
                'Figures only summarise the times you recorded.')),
      ]),
    );
  }
}
