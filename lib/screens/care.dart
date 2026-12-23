import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../state.dart';
import '../trend_chart.dart';
import '../theme.dart';
import '../sheets.dart';
import '../mama_dialogs.dart';
import '../date_pickers.dart';
import '../guide_data.dart';
import '../notification_permission.dart';
import 'calendar.dart';

void openPage(BuildContext c, Widget page) =>
    Navigator.of(c).push(MaterialPageRoute(builder: (_) => page));
Widget section(String text, {Clay? art}) => Padding(
    padding: const EdgeInsets.only(top: 18, bottom: 9),
    child: art == null
        ? SectionTitle(text)
        : Row(children: [
            ClayArt(art, size: 34),
            const SizedBox(width: 8),
            Expanded(child: SectionTitle(text)),
          ]));
Widget emptyCard(String text) => SoftCard(
        child: Row(children: [
      Icon(MamaIcons.inbox, color: purple, size: 28),
      const SizedBox(width: 12),
      Expanded(child: Text(text, style: TextStyle(color: muted)))
    ]));
Widget infoCard(String message,
        {Color? color, IconData? icon}) =>
    SoftCard(
        color: color ?? lavender,
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon ?? MamaIcons.info, color: purple, size: 21),
          const SizedBox(width: 10),
          Expanded(
              child: Text(message,
                  style: const TextStyle(fontSize: 13, height: 1.4)))
        ]));
Widget metric(String label, String value, IconData icon, Color shade) =>
    Expanded(
        child: SoftCard(
            color: shade,
            padding: const EdgeInsets.all(12),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(icon, color: purple, size: 21),
              const SizedBox(height: 7),
              Text(value,
                  style: const TextStyle(
                      fontSize: 19, fontWeight: FontWeight.w900)),
              Text(label, style: TextStyle(color: muted, fontSize: 11))
            ])));
Future<DateTime?> pickDay(BuildContext c, DateTime initial,
        {bool future = false, bool? english, String? title}) =>
    showMamaDatePicker(
        context: c,
        english: english ?? Localizations.localeOf(c).languageCode != 'vi',
        title: title,
        initialDate: initial,
        firstDate: DateTime(2010),
        lastDate: future
            ? DateTime.now().add(const Duration(days: 730))
            : DateTime.now());
const moods = ['😢', '😟', '😐', '🙂', '🥰'];
const moodLabels = [
  Bilingual('Rất thấp', 'Very low'),
  Bilingual('Thấp', 'Low'),
  Bilingual('Bình thường', 'Okay'),
  Bilingual('Tốt', 'Good'),
  Bilingual('Rất tốt', 'Great')
];
const symptomsMap = <String, Bilingual>{
  'nausea': Bilingual('Buồn nôn', 'Nausea'),
  'fatigue': Bilingual('Mệt mỏi', 'Fatigue'),
  'back': Bilingual('Đau lưng', 'Backache'),
  'heartburn': Bilingual('Ợ nóng', 'Heartburn'),
  'headache': Bilingual('Đau đầu', 'Headache'),
  'swelling': Bilingual('Sưng phù', 'Swelling'),
  'cramps': Bilingual('Đau bụng', 'Cramps'),
  'constipation': Bilingual('Táo bón', 'Constipation'),
  'sleep': Bilingual('Khó ngủ', 'Poor sleep'),
  'dizzy': Bilingual('Chóng mặt', 'Dizziness'),
  'breast': Bilingual('Căng ngực', 'Breast tenderness'),
  'other': Bilingual('Khác', 'Other')
};

class DailyHealthScreen extends StatefulWidget {
  final MamaState state;
  final DateTime? date;
  const DailyHealthScreen({super.key, required this.state, this.date});
  @override
  State<DailyHealthScreen> createState() => _DailyHealthState();
}

class _DailyHealthState extends State<DailyHealthScreen> {
  late DateTime date;
  final note = TextEditingController(),
      sleep = TextEditingController(),
      activity = TextEditingController(),
      water = TextEditingController();
  int? mood;
  Map<String, int> symptoms = {};
  MamaState get s => widget.state;
  @override
  void initState() {
    super.initState();
    date = dayOnly(widget.date ?? DateTime.now());
    load();
  }

  void load() {
    final r = s.dailyOn(date);
    mood = r.mood;
    symptoms = Map.of(r.symptoms);
    note.text = r.note;
    sleep.text = r.sleepHours?.toString() ?? '';
    activity.text = r.activityMinutes?.toString() ?? '';
    water.text = r.waterMl?.toString() ?? '';
  }

  bool get hasUnsavedChanges {
    final saved = s.dailyOn(date);
    return mood != saved.mood ||
        note.text.trim() != saved.note ||
        sleep.text != (saved.sleepHours?.toString() ?? '') ||
        activity.text != (saved.activityMinutes?.toString() ?? '') ||
        water.text != (saved.waterMl?.toString() ?? '') ||
        symptoms.length != saved.symptoms.length ||
        symptoms.entries.any((e) => saved.symptoms[e.key] != e.value);
  }

  @override
  void dispose() {
    note.dispose();
    sleep.dispose();
    activity.dispose();
    water.dispose();
    super.dispose();
  }

  Future<void> save() async {
    final sl = double.tryParse(sleep.text.replaceAll(',', '.'));
    final ac = int.tryParse(activity.text);
    final wa = int.tryParse(water.text);
    if ((sleep.text.isNotEmpty &&
            (sl == null || !sl.isFinite || sl < 0 || sl > 24)) ||
        (activity.text.isNotEmpty && (ac == null || ac < 0 || ac > 1440)) ||
        (water.text.isNotEmpty && (wa == null || wa < 0 || wa > 20000))) {
      toast(context, s.t('Kiểm tra số liệu đã nhập.', 'Check entered values.'));
      return;
    }
    await s.putDaily(DailyRecord(
        day: dayKey(date),
        mood: mood,
        waterMl: wa,
        sleepHours: sl,
        activityMinutes: ac,
        symptoms: Map.of(symptoms),
        note: note.text.trim()));
    if (mounted)
      toast(context, s.t('Đã lưu nhật ký sức khỏe', 'Health journal saved'));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: MamaAppBar(
          title: Text(s.t('Nhật ký sức khỏe', 'Health check-in')),
          actions: [
            IconButton(
                tooltip: s.t('Lịch sử', 'History'),
                onPressed: () =>
                    openPage(context, HealthHistoryScreen(state: s)),
                icon: Icon(MamaIcons.report))
          ]),
      body: ListView(
          padding: const EdgeInsets.fromLTRB(18, 4, 18, 90),
          children: [
            SoftCard(
                color: lavender,
                child: Row(children: [
                  const ClayArt(Clay.healthCheck, size: 62),
                  const SizedBox(width: 10),
                  Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                        Text(s.t('Mẹ hôm nay thế nào?', 'How are you today?'),
                            style: const TextStyle(
                                fontSize: 19, fontWeight: FontWeight.w900)),
                        Text(fmtDate(date),
                            style: TextStyle(color: muted))
                      ])),
                  IconButton(
                      icon: Icon(MamaIcons.calendar),
                      tooltip: s.t('Chọn ngày', 'Choose date'),
                      onPressed: () async {
                        final d =
                            await pickDay(context, date, english: s.english);
                        if (d == null || !mounted || dayKey(d) == dayKey(date))
                          return;
                        final ok = !hasUnsavedChanges ||
                            await showMamaConfirm(context,
                                title: s.t('Đổi ngày ghi chép?',
                                    'Change journal date?'),
                                message: s.t(
                                    'Những chỉnh sửa chưa lưu của ngày hiện tại sẽ bị bỏ.',
                                    'Unsaved edits for the current day will be discarded.'),
                                subject: s.t('Ngày mới: ${fmtDate(d)}',
                                    'New date: ${fmtDate(d)}'),
                                art: Clay.calendar,
                                destructive: false,
                                icon: MamaIcons.calendar,
                                cancel: s.t('Ở lại', 'Stay'),
                                confirm: s.t('Đổi ngày', 'Change date'));
                        if (ok && mounted) {
                          setState(() {
                            date = dayOnly(d);
                            load();
                          });
                        }
                      })
                ])),
            section(s.t('Tâm trạng', 'Mood'), art: Clay.mood),
            SoftCard(
                child: Row(
                    children: List.generate(
                        5,
                        (i) => Expanded(
                            child: InkWell(
                                onTap: () =>
                                    setState(() => mood = mood == i ? null : i),
                                child: Container(
                                    margin: const EdgeInsets.symmetric(
                                        horizontal: 2),
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 10, horizontal: 2),
                                    decoration: BoxDecoration(
                                        color: mood == i
                                            ? rose
                                            : Colors.transparent,
                                        border: Border.all(
                                            color: mood == i
                                                ? pink
                                                : Colors.transparent),
                                        borderRadius:
                                            BorderRadius.circular(13)),
                                    child: Column(children: [
                                      Text(moods[i],
                                          style: const TextStyle(fontSize: 26)),
                                      Text(
                                          s.t(moodLabels[i].vi,
                                              moodLabels[i].en),
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(fontSize: 10))
                                    ]))))))),
            section(s.t('Triệu chứng', 'Symptoms'), art: Clay.symptoms),
            Wrap(
                spacing: 7,
                runSpacing: 5,
                children: symptomsMap.entries
                    .map((e) => FilterChip(
                        label: Text(s.t(e.value.vi, e.value.en)),
                        selected: symptoms.containsKey(e.key),
                        onSelected: (v) => setState(() {
                              if (v) {
                                symptoms[e.key] = 1;
                              } else {
                                symptoms.remove(e.key);
                              }
                            })))
                    .toList()),
            ...symptoms.entries.map((e) => Padding(
                padding: const EdgeInsets.only(top: 7),
                child: SoftCard(
                    padding: const EdgeInsets.all(9),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                              symptomsMap[e.key] == null
                                  ? e.key
                                  : s.t(symptomsMap[e.key]!.vi,
                                      symptomsMap[e.key]!.en),
                              style:
                                  const TextStyle(fontWeight: FontWeight.w700)),
                          const SizedBox(height: 6),
                          SegmentedButton<int>(
                              showSelectedIcon: false,
                              segments: [
                                ButtonSegment(
                                    value: 1, label: Text(s.t('Nhẹ', 'Mild'))),
                                ButtonSegment(
                                    value: 2,
                                    label: Text(s.t('Vừa', 'Medium'))),
                                ButtonSegment(
                                    value: 3,
                                    label: Text(s.t('Nặng', 'Severe')))
                              ],
                              selected: {e.value},
                              onSelectionChanged: (v) =>
                                  setState(() => symptoms[e.key] = v.first))
                        ])))),
            const SizedBox(height: 10),
            infoCard(
                s.t('Nếu có triệu chứng nghiêm trọng hoặc lo lắng, liên hệ đội ngũ chăm sóc. Nhật ký không xác định mức độ an toàn.',
                    'Seek care for concerning or severe symptoms. The log cannot establish safety.'),
                color: peach),
            section(s.t('Thói quen sinh hoạt', 'Daily habits')),
            SoftCard(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(s.t('Nước uống đã ghi (ml)', 'Water recorded (ml)'),
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  Row(children: [
                    IconButton.filledTonal(
                        onPressed: () => setState(() => water.text = math
                            .max(0, (int.tryParse(water.text) ?? 0) - 250)
                            .toString()),
                        icon: Icon(MamaIcons.remove)),
                    const SizedBox(width: 7),
                    Expanded(
                        child: TextField(
                            controller: water,
                            keyboardType: TextInputType.number,
                            textAlign: TextAlign.center,
                            decoration: const InputDecoration(hintText: 'ml'))),
                    const SizedBox(width: 7),
                    IconButton.filledTonal(
                        onPressed: () => setState(() => water.text =
                            ((int.tryParse(water.text) ?? 0) + 250).toString()),
                        icon: Icon(MamaIcons.add))
                  ]),
                  const SizedBox(height: 12),
                  Row(children: [
                    Expanded(
                        child: TextField(
                            controller: sleep,
                            keyboardType: const TextInputType.numberWithOptions(
                                decimal: true),
                            decoration: InputDecoration(
                                labelText: s.t('Ngủ (giờ)', 'Sleep (h)')))),
                    const SizedBox(width: 9),
                    Expanded(
                        child: TextField(
                            controller: activity,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                                labelText:
                                    s.t('Vận động (phút)', 'Activity (min)'))))
                  ])
                ])),
            section(s.t('Ghi chú cho mẹ', 'Personal note')),
            TextField(
                controller: note,
                minLines: 3,
                maxLines: 5,
                decoration: InputDecoration(
                    hintText: s.t('Điều mẹ muốn nhớ hôm nay…',
                        'Anything to remember today…'))),
          ]),
      bottomNavigationBar: SafeArea(
          child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 10),
              child: FilledButton.icon(
                  onPressed: save,
                  icon: Icon(MamaIcons.check),
                  label: Text(s.t('Lưu nhật ký', 'Save check-in'))))));
}

void toast(BuildContext c, String message) {
  final messenger = ScaffoldMessenger.of(c);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(SnackBar(
      content: Row(children: [
        Icon(MamaIcons.info, color: Colors.white, size: 20),
        const SizedBox(width: 10),
        Expanded(child: Text(message)),
      ]),
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 14)));
}

class HistoryChart extends StatelessWidget {
  final List<double?> values;
  final List<String> labels;
  final Color color;
  final String unit;
  final bool zeroBaseline, english;
  const HistoryChart(
      {super.key,
      required this.values,
      required this.labels,
      required this.color,
      required this.unit,
      this.zeroBaseline = true,
      this.english = false});
  @override
  Widget build(BuildContext context) => MamaTrendChart(
      values: values,
      labels: labels,
      color: color,
      unit: unit,
      zeroBaseline: zeroBaseline,
      english: english);
}

/// Average over recorded values only. Missing entries remain missing, never 0.
double? recordedMean(Iterable<double?> values) {
  final present = values.whereType<double>().toList();
  if (present.isEmpty) return null;
  return present.reduce((a, b) => a + b) / present.length;
}

class HealthHistoryScreen extends StatefulWidget {
  final MamaState state;
  const HealthHistoryScreen({super.key, required this.state});
  @override
  State<HealthHistoryScreen> createState() => _HealthHistoryState();
}

class _HealthHistoryState extends State<HealthHistoryScreen> {
  int range = 7;
  DateTime end = dayOnly(DateTime.now());
  DateTime get start => DateTime(end.year, end.month, end.day - range + 1);
  MamaState get s => widget.state;
  bool get isCurrent => end == dayOnly(DateTime.now());
  void move(int by) {
    final date = DateTime(end.year, end.month, end.day + by * range);
    final today = dayOnly(DateTime.now());
    setState(() => end = date.isAfter(today) ? today : date);
  }

  String pretty(double? value, {int digits = 1}) =>
      value == null ? '—' : value.toStringAsFixed(digits);

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: s,
        builder: (c, _) {
          final days = List.generate(
              range, (i) => DateTime(start.year, start.month, start.day + i));
          final records = days.map(s.dailyOn).toList();
          final history = records.where((e) => e.hasData).toList().reversed;
          final logged = records.where((e) => e.hasData).length;
          final bucketSize = range == 7 ? 1 : (range == 30 ? 5 : 15);
          final groups = <List<DailyRecord>>[];
          final labels = <String>[];
          for (int i = 0; i < range; i += bucketSize) {
            final next = math.min(i + bucketSize, range);
            final d = days[i];
            labels.add('${d.day}/${d.month}');
            groups.add(records.sublist(i, next));
          }
          final symptomCounts = <String, int>{};
          final symptomSeverity = <String, List<int>>{};
          for (final r in records) {
            for (final entry in r.symptoms.entries) {
              symptomCounts.update(entry.key, (v) => v + 1, ifAbsent: () => 1);
              symptomSeverity
                  .putIfAbsent(entry.key, () => [])
                  .add(entry.value.clamp(1, 3));
            }
          }
          final sortedSymptoms = symptomCounts.entries.toList()
            ..sort((a, b) => b.value.compareTo(a.value));
          final moodCounts =
              List.generate(5, (i) => records.where((r) => r.mood == i).length);
          final moodLogged = moodCounts.fold<int>(0, (a, b) => a + b);
          final vitalCount = s.vitals
              .where((v) =>
                  !dayOnly(v.time).isBefore(start) &&
                  !dayOnly(v.time).isAfter(end))
              .length;
          final weightCount = s.logs
              .where((v) =>
                  v.type == 'weight' &&
                  !dayOnly(v.date).isBefore(start) &&
                  !dayOnly(v.date).isAfter(end))
              .length;
          final routineCount =
              days.fold<int>(0, (total, d) => total + s.completedRoutinesOn(d));

          Widget trend(String label, Clay art, Color color, String unit,
              double? Function(DailyRecord) value,
              {int digits = 1}) {
            final average = recordedMean(records.map(value));
            return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  section(label, art: art),
                  SoftCard(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                        Row(children: [
                          Expanded(
                              child: Text(
                                  s.t('Trung bình ngày có ghi',
                                      'Mean of recorded days'),
                                  style: TextStyle(
                                      color: muted, fontSize: 12))),
                          Text(
                              '${pretty(average, digits: digits)} ${average == null ? '' : unit}',
                              style: TextStyle(
                                  color: purple,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 19)),
                        ]),
                        const SizedBox(height: 10),
                        HistoryChart(
                            values: groups
                                .map((g) => recordedMean(g.map(value)))
                                .toList(),
                            labels: labels,
                            color: color,
                            unit: unit,
                            english: s.english),
                      ])),
                ]);
          }

          return Scaffold(
            appBar: MamaAppBar(
                title: Text(s.t('Báo cáo sức khỏe', 'Health reports')),
                actions: [
                  IconButton(
                      tooltip: s.t('Chọn ngày kết thúc', 'Choose end date'),
                      icon: Icon(MamaIcons.calendar),
                      onPressed: () async {
                        final d = await showMamaDatePicker(
                            context: c,
                            initialDate: end,
                            firstDate: DateTime(2010),
                            lastDate: DateTime.now(),
                            english: s.english,
                            title: s.t(
                                'Ngày kết thúc báo cáo', 'Report end date'));
                        if (d != null && mounted) setState(() => end = d);
                      }),
                ]),
            body: ListView(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
                children: [
                  SoftCard(
                      color: lavender,
                      child: Row(children: [
                        Expanded(
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                              Text(
                                  s.t('Sức khỏe của mẹ', 'Your health journal'),
                                  style: const TextStyle(
                                      fontSize: 21,
                                      fontWeight: FontWeight.w900)),
                              const SizedBox(height: 4),
                              Text('${fmtDate(start)} – ${fmtDate(end)}',
                                  style: TextStyle(
                                      color: purple,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700)),
                            ])),
                        const SizedBox(width: 12),
                        SizedBox.square(
                            dimension: 76,
                            child:
                                Stack(alignment: Alignment.center, children: [
                              Positioned.fill(
                                  child: CircularProgressIndicator(
                                      value: logged / range,
                                      strokeWidth: 7,
                                      strokeCap: StrokeCap.round,
                                      backgroundColor:
                                          Colors.white.withValues(alpha: .8),
                                      color: purple)),
                              FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                            '${(logged / range * 100).round()}%',
                                            style: TextStyle(
                                                fontSize: 20,
                                                fontWeight: FontWeight.w900,
                                                color: purple)),
                                        Text(s.t('Đã ghi', 'Logged'),
                                            style: TextStyle(
                                                fontSize: 10, color: muted)),
                                      ])),
                            ])),
                      ])),
                  const SizedBox(height: 12),
                  SoftCard(
                      padding: const EdgeInsets.all(10),
                      child: Column(children: [
                        SegmentedButton<int>(
                            showSelectedIcon: false,
                            segments: [7, 30, 90]
                                .map((n) => ButtonSegment(
                                    value: n,
                                    label: Text(s.t('$n ngày', '$n days'))))
                                .toList(),
                            selected: {range},
                            onSelectionChanged: (v) =>
                                setState(() => range = v.first)),
                        const SizedBox(height: 8),
                        Row(children: [
                          IconButton(
                              tooltip:
                                  s.t('Giai đoạn trước', 'Previous period'),
                              onPressed: () => move(-1),
                              icon: Icon(MamaIcons.chevronLeft)),
                          Expanded(
                              child: Text(
                                  isCurrent
                                      ? s.t('Giai đoạn hiện tại',
                                          'Current period')
                                      : s.t('Giai đoạn trước đó',
                                          'Earlier period'),
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                      color: muted,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 12))),
                          IconButton(
                              tooltip: s.t('Giai đoạn sau', 'Next period'),
                              onPressed: isCurrent ? null : () => move(1),
                              icon: Icon(MamaIcons.chevronRight)),
                        ]),
                        if (!isCurrent)
                          TextButton(
                              onPressed: () =>
                                  setState(() => end = dayOnly(DateTime.now())),
                              child: Text(s.t('Về hiện tại', 'Back to today'))),
                      ])),
                  const SizedBox(height: 10),
                  Row(children: [
                    metric(s.t('Ngày đã ghi', 'Logged days'), '$logged/$range',
                        MamaIcons.calendarNote, rose),
                    const SizedBox(width: 8),
                    metric(s.t('Việc đã đánh dấu', 'Routine checkmarks'),
                        '$routineCount', MamaIcons.checklist, lavender),
                  ]),
                  const SizedBox(height: 8),
                  Row(children: [
                    metric(s.t('Lần ghi cân nặng', 'Weight entries'),
                        '$weightCount', MamaIcons.weight, lavender),
                    const SizedBox(width: 8),
                    metric(s.t('Lần ghi huyết áp/mạch', 'Vital entries'),
                        '$vitalCount', MamaIcons.pulse, peach)
                  ]),
                  if (logged == 0) ...[
                    const SizedBox(height: 12),
                    emptyCard(s.t(
                        'Chưa có ghi chép sức khỏe trong giai đoạn này.',
                        'No health entries in this period.')),
                  ],
                  section(s.t('Tâm trạng', 'Mood'), art: Clay.mood),
                  SoftCard(
                      child: Column(children: [
                    Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                            s.t('$moodLogged ngày ghi tâm trạng',
                                '$moodLogged days with mood entries'),
                            style: TextStyle(
                                color: muted,
                                fontSize: 12,
                                fontWeight: FontWeight.w600))),
                    const SizedBox(height: 8),
                    for (int i = 4; i >= 0; i--)
                      Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(children: [
                            Text(moods[i],
                                style: const TextStyle(fontSize: 21)),
                            const SizedBox(width: 8),
                            Expanded(
                                flex: 3,
                                child: Text(
                                    s.t(moodLabels[i].vi, moodLabels[i].en),
                                    style: const TextStyle(fontSize: 13))),
                            Expanded(
                                flex: 2,
                                child: ClipRRect(
                                    borderRadius: BorderRadius.circular(6),
                                    child: LinearProgressIndicator(
                                        minHeight: 7,
                                        value: moodCounts.fold<int>(
                                                    0, (a, b) => a + b) ==
                                                0
                                            ? 0
                                            : moodCounts[i] /
                                                moodCounts.fold<int>(
                                                    0, (a, b) => a + b),
                                        color: coral,
                                        backgroundColor: rose))),
                            const SizedBox(width: 8),
                            Text('${moodCounts[i]}',
                                style: const TextStyle(
                                    fontWeight: FontWeight.w800)),
                          ])),
                  ])),
                  if (bucketSize > 1)
                    Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: Text(
                            s.t('Biểu đồ gộp trung bình theo từng $bucketSize ngày có ghi; ngày trống không được tính là 0.',
                                'Charts group recorded values into $bucketSize-day blocks; missing days are not zero.'),
                            style: TextStyle(
                                color: muted, fontSize: 12, height: 1.4))),
                  trend(s.t('Nước uống', 'Water'), Clay.water, violet, 'ml',
                      (r) => r.waterMl?.toDouble(),
                      digits: 0),
                  trend(s.t('Giấc ngủ', 'Sleep'), Clay.sleep, pink,
                      s.t('giờ', 'h'), (r) => r.sleepHours),
                  trend(s.t('Vận động', 'Activity'), Clay.activity, purple,
                      s.t('phút', 'min'), (r) => r.activityMinutes?.toDouble(),
                      digits: 0),
                  section(s.t('Triệu chứng đã ghi', 'Symptoms recorded'),
                      art: Clay.symptoms),
                  if (sortedSymptoms.isEmpty)
                    emptyCard(s.t('Chưa có triệu chứng được ghi.',
                        'No symptoms recorded.'))
                  else
                    SoftCard(
                        child: Column(
                            children: sortedSymptoms.map((e) {
                      final severity = symptomSeverity[e.key]!;
                      final severe = severity.where((v) => v == 3).length;
                      return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Column(children: [
                            Row(children: [
                              Expanded(
                                  child: Text(
                                      symptomsMap[e.key] == null
                                          ? e.key
                                          : s.t(symptomsMap[e.key]!.vi,
                                              symptomsMap[e.key]!.en),
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w800))),
                              Text(s.t('${e.value} ngày', '${e.value} days'),
                                  style: TextStyle(
                                      color: purple,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 12)),
                            ]),
                            const SizedBox(height: 5),
                            LinearProgressIndicator(
                                value: e.value / range,
                                backgroundColor: lavender,
                                color: violet),
                            if (severe > 0)
                              Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                      s.t('Mẹ tự ghi mức nặng: $severe ngày',
                                          'Self-rated severe: $severe days'),
                                      style: TextStyle(
                                          color: muted, fontSize: 11))),
                          ]));
                    }).toList())),
                  section(
                      s.t('Bản ghi trong giai đoạn', 'Entries in this period')),
                  if (history.isEmpty)
                    emptyCard(s.t('Chưa có nhật ký.', 'No check-ins yet.')),
                  ...history.map((r) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: SoftCard(
                          onTap: () => openPage(
                              context,
                              DailyHealthScreen(
                                  state: s, date: DateTime.parse(r.day))),
                          child: Row(children: [
                            Text(
                                r.mood == null
                                    ? '📝'
                                    : moods[r.mood!.clamp(0, 4)],
                                style: const TextStyle(fontSize: 24)),
                            const SizedBox(width: 10),
                            Expanded(
                                child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                  Text(fmtDate(DateTime.parse(r.day)),
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w800)),
                                  Text(
                                      s.t('${r.symptoms.length} triệu chứng',
                                          '${r.symptoms.length} symptoms'),
                                      style: TextStyle(
                                          color: muted, fontSize: 12)),
                                  if (r.note.isNotEmpty)
                                    Text(r.note,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis),
                                ])),
                            IconButton(
                                tooltip: s.t('Xóa bản ghi', 'Delete entry'),
                                onPressed: () async {
                                  if (await confirmDelete(c, s,
                                      subject: fmtDate(DateTime.parse(r.day)),
                                      art: Clay.healthReport))
                                    await s.removeDaily(r.day);
                                },
                                icon: Icon(MamaIcons.delete)),
                            Icon(MamaIcons.chevronRight, color: purple),
                          ])))),
                ]),
          );
        },
      );
}

class VitalsScreen extends StatelessWidget {
  final MamaState state;
  const VitalsScreen({super.key, required this.state});
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
      animation: state,
      builder: (c, _) {
        final s = state;
        final entries = s.vitals.toList()
          ..sort((a, b) => b.time.compareTo(a.time));
        final latest = entries.isEmpty ? null : entries.first;
        final recent = entries.take(7).toList().reversed.toList();
        final labels =
            recent.map((v) => '${v.time.day}/${v.time.month}').toList();
        Widget readingTrend(
                String label, List<double?> values, Color color, String unit) =>
            SoftCard(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                  Text(label,
                      style: const TextStyle(fontWeight: FontWeight.w900)),
                  const SizedBox(height: 10),
                  HistoryChart(
                      values: values,
                      labels: labels,
                      color: color,
                      unit: unit,
                      english: s.english,
                      zeroBaseline: false),
                ]));

        return Scaffold(
            appBar: MamaAppBar(
                title: Text(s.t('Huyết áp & mạch', 'Blood pressure & pulse'))),
            bottomNavigationBar: SafeArea(
                child: Padding(
                    padding: const EdgeInsets.fromLTRB(18, 8, 18, 12),
                    child: PrimaryAction(
                        onPressed: () => editVital(c, s),
                        icon: MamaIcons.add,
                        label: s.t('Ghi số đo', 'Add reading')))),
            body: ListView(
                padding: const EdgeInsets.fromLTRB(18, 10, 18, 24),
                children: [
                  Row(children: [
                    metric(
                        s.t('Huyết áp (mmHg)', 'BP (mmHg)'),
                        latest?.systolic != null
                            ? latest!.systolic.toString() +
                                '/' +
                                latest.diastolic.toString()
                            : '—',
                        MamaIcons.pulse,
                        rose),
                    const SizedBox(width: 8),
                    metric(
                        s.t('Mạch (lần/phút)', 'Pulse (bpm)'),
                        latest?.pulse?.toString() ?? '—',
                        MamaIcons.health,
                        lavender)
                  ]),
                  const SizedBox(height: 12),
                  infoCard(s.t(
                      'Chỉ ghi số đo thực tế; ứng dụng không phân loại bình thường hay bất thường. Trao đổi với bác sĩ cách đo và theo dõi.',
                      'Record actual measurements only. This app does not classify readings. Discuss measurement and follow-up with your clinician.')),
                  if (recent.isNotEmpty) ...[
                    section(
                        s.t('Xu hướng 7 lần ghi gần nhất',
                            'Last 7 reading trends'),
                        art: Clay.healthReport),
                    readingTrend(
                        s.t('Huyết áp tâm thu', 'Systolic'),
                        recent.map((v) => v.systolic?.toDouble()).toList(),
                        violet,
                        'mmHg'),
                    const SizedBox(height: 10),
                    readingTrend(
                        s.t('Huyết áp tâm trương', 'Diastolic'),
                        recent.map((v) => v.diastolic?.toDouble()).toList(),
                        pink,
                        'mmHg'),
                    const SizedBox(height: 10),
                    readingTrend(
                        s.t('Mạch', 'Pulse'),
                        recent.map((v) => v.pulse?.toDouble()).toList(),
                        purple,
                        'bpm'),
                  ],
                  section(s.t('Lịch sử số đo', 'Reading history')),
                  if (entries.isEmpty)
                    emptyCard(s.t('Chưa có số đo.', 'No readings yet.')),
                  ...entries.map((e) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: SoftCard(
                          onTap: () => editVital(c, s, entry: e),
                          child: Row(children: [
                            IconTile(MamaIcons.pulse, rose),
                            const SizedBox(width: 12),
                            Expanded(
                                child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                  Text(
                                      e.systolic != null
                                          ? e.systolic.toString() +
                                              '/' +
                                              e.diastolic.toString() +
                                              ' mmHg'
                                          : '—',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w900,
                                          fontSize: 18)),
                                  if (e.pulse != null)
                                    Text(e.pulse.toString() + ' bpm'),
                                  Text(
                                      fmtDate(e.time) +
                                          ' · ' +
                                          fmtClock(e.time),
                                      style: TextStyle(
                                          color: muted, fontSize: 12)),
                                  if (e.note.isNotEmpty) Text(e.note)
                                ])),
                            IconButton(
                                icon: Icon(MamaIcons.delete),
                                onPressed: () async {
                                  if (await confirmDelete(c, s,
                                      subject: fmtDate(e.time),
                                      art: Clay.bloodPressure))
                                    await s.removeVital(e.id);
                                })
                          ])))),
                ]));
      });
}

Future<void> editVital(BuildContext c, MamaState s,
    {VitalRecord? entry}) async {
  final sys = TextEditingController(text: entry?.systolic?.toString() ?? ''),
      dia = TextEditingController(text: entry?.diastolic?.toString() ?? ''),
      pulse = TextEditingController(text: entry?.pulse?.toString() ?? ''),
      note = TextEditingController(text: entry?.note ?? '');
  DateTime date = entry?.time ?? DateTime.now();
  final form = GlobalKey<FormState>();
  bool busy = false;
  String? error;
  await showMamaSheet<void>(c,
      builder: (context) => StatefulBuilder(
            builder: (context, set) => MamaSheet(
              title: s.t('Ghi chỉ số', 'Record reading'),
              subtitle: s.t('Lưu lại số đo, không tự chẩn đoán',
                  'Save readings, not a diagnosis'),
              art: Clay.bloodPressure,
              action: s.t('Lưu chỉ số', 'Save reading'),
              busy: busy,
              onSubmit: () async {
                if (!form.currentState!.validate()) return;
                final a = int.tryParse(sys.text),
                    b = int.tryParse(dia.text),
                    p = int.tryParse(pulse.text);
                if ((a == null) != (b == null) ||
                    a == null && p == null ||
                    a != null && b != null && a <= b) {
                  set(() => error = s.t(
                      'Nhập đủ cặp huyết áp hợp lệ hoặc số mạch.',
                      'Enter a valid pressure pair or pulse.'));
                  return;
                }
                set(() {
                  error = null;
                  busy = true;
                });
                await s.putVital(VitalRecord(
                    id: entry?.id ?? s.newId(),
                    time: date,
                    systolic: a,
                    diastolic: b,
                    pulse: p,
                    note: note.text.trim()));
                if (context.mounted) Navigator.pop(context);
              },
              child: Form(
                  key: form,
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SoftCard(
                            color: rose,
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  SheetLabel(s.t('Huyết áp (mmHg)',
                                      'Blood pressure (mmHg)')),
                                  Row(children: [
                                    Expanded(
                                        child: TextFormField(
                                            controller: sys,
                                            keyboardType: TextInputType.number,
                                            style: const TextStyle(
                                                fontSize: 23,
                                                fontWeight: FontWeight.w800),
                                            decoration: InputDecoration(
                                                labelText:
                                                    s.t('Tâm thu', 'Systolic')),
                                            validator: (v) =>
                                                validatePositive(v, s))),
                                    Padding(
                                        padding:
                                            EdgeInsets.symmetric(horizontal: 8),
                                        child: Text('/',
                                            style: TextStyle(
                                                fontSize: 25, color: muted))),
                                    Expanded(
                                        child: TextFormField(
                                            controller: dia,
                                            keyboardType: TextInputType.number,
                                            style: const TextStyle(
                                                fontSize: 23,
                                                fontWeight: FontWeight.w800),
                                            decoration: InputDecoration(
                                                labelText: s.t(
                                                    'Tâm trương', 'Diastolic')),
                                            validator: (v) =>
                                                validatePositive(v, s))),
                                  ]),
                                ])),
                        const SizedBox(height: 12),
                        TextFormField(
                            controller: pulse,
                            keyboardType: TextInputType.number,
                            decoration: sheetInput(
                                s.t('Mạch (lần/phút)', 'Pulse (bpm)'),
                                MamaIcons.pulse,
                                suffix: 'bpm'),
                            validator: (v) => validatePositive(v, s)),
                        if (error != null)
                          Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Text(error!,
                                  style: TextStyle(color: coral))),
                        const SizedBox(height: 12),
                        Row(children: [
                          Expanded(
                              child: SheetPicker(
                                  label: s.t('Ngày', 'Date'),
                                  value: fmtDate(date),
                                  icon: MamaIcons.calendar,
                                  onTap: () async {
                                    final d = await pickDay(
                                        context, dayOnly(date),
                                        english: s.english);
                                    if (d != null && context.mounted)
                                      set(() => date = DateTime(d.year, d.month,
                                          d.day, date.hour, date.minute));
                                  })),
                          const SizedBox(width: 8),
                          Expanded(
                              child: SheetPicker(
                                  label: s.t('Giờ', 'Time'),
                                  value: fmtClock(date),
                                  icon: MamaIcons.clock,
                                  onTap: () async {
                                    final t = await showMamaTimePicker(
                                        context: context,
                                        english: s.english,
                                        initialTime:
                                            TimeOfDay.fromDateTime(date));
                                    if (t != null && context.mounted)
                                      set(() => date = DateTime(
                                          date.year,
                                          date.month,
                                          date.day,
                                          t.hour,
                                          t.minute));
                                  })),
                        ]),
                        const SizedBox(height: 12),
                        TextField(
                            controller: note,
                            maxLines: 2,
                            maxLength: 300,
                            decoration: sheetInput(
                                s.t('Ghi chú', 'Note'), MamaIcons.note)),
                      ])),
            ),
          ));
  sys.dispose();
  dia.dispose();
  pulse.dispose();
  note.dispose();
}

String? validatePositive(String? v, MamaState s) {
  if ((v ?? '').isEmpty) return null;
  final n = int.tryParse(v ?? '');
  return n == null || n <= 0 || n > 999
      ? s.t('Nhập số hợp lệ', 'Enter a valid value')
      : null;
}

class AppointmentsScreen extends StatelessWidget {
  final MamaState state;
  const AppointmentsScreen({super.key, required this.state});
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
      animation: state,
      builder: (c, _) {
        final s = state;
        final future = s.appointments.where((e) => !e.completed).toList(),
            past = s.appointments
                .where((e) => e.completed)
                .toList()
                .reversed
                .toList();
        Widget row(LogEntry e) => Padding(
            padding: const EdgeInsets.only(bottom: 9),
            child: SoftCard(
                onTap: () => showAppointmentEditor(c, s, entry: e),
                child: Row(children: [
                  Container(
                      width: 49,
                      padding: const EdgeInsets.symmetric(vertical: 7),
                      decoration: BoxDecoration(
                          color: lavender,
                          borderRadius: BorderRadius.circular(12)),
                      child: Column(children: [
                        Text(e.date.day.toString(),
                            style: const TextStyle(
                                fontSize: 23, fontWeight: FontWeight.w900)),
                        Text(
                            e.date.month.toString() +
                                '/' +
                                e.date.year.toString(),
                            style: const TextStyle(fontSize: 9))
                      ])),
                  const SizedBox(width: 12),
                  Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                        Text(e.title,
                            style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                decoration: e.completed
                                    ? TextDecoration.lineThrough
                                    : null)),
                        Text(
                            fmtClock(e.date) +
                                (e.location.isEmpty ? '' : ' · ' + e.location),
                            style: TextStyle(color: muted, fontSize: 12)),
                        if (e.reminderMinutes >= 0 && !e.completed)
                          Text(
                              s.notificationPrefs.reminders
                                  ? s.t('Đã chọn nhắc lịch', 'Reminder planned')
                                  : s.t(
                                      'Nhắc nhở đang tắt', 'Reminders are off'),
                              style:
                                  TextStyle(color: purple, fontSize: 11)),
                        if (e.note.isNotEmpty)
                          Text(e.note,
                              maxLines: 2, overflow: TextOverflow.ellipsis)
                      ])),
                  IconButton(
                      tooltip: s.t('Đánh dấu hoàn thành', 'Mark complete'),
                      onPressed: () => s.toggleAppointment(e),
                      icon: Icon(
                          e.completed
                              ? MamaIcons.checkCircle
                              : MamaIcons.emptyCircle,
                          color: purple)),
                  MamaMoreButton<String>(
                      title: s.t('Tùy chọn lịch hẹn', 'Appointment options'),
                      subject: e.title,
                      close: s.t('Đóng', 'Close'),
                      art: Clay.calendar,
                      actions: [
                        MamaAction('edit', s.t('Sửa', 'Edit'), MamaIcons.edit),
                        MamaAction(
                            'delete', s.t('Xóa', 'Delete'), MamaIcons.delete,
                            destructive: true),
                      ],
                      onSelected: (action) async {
                        if (action == 'edit') {
                          await showAppointmentEditor(c, s, entry: e);
                        } else if (await confirmDelete(c, s,
                            subject: e.title, art: Clay.calendar)) {
                          await s.removeLog(e.id);
                        }
                      }),
                ])));
        return Scaffold(
            appBar:
                MamaAppBar(title: Text(s.t('Lịch khám & hẹn', 'Appointments'))),
            bottomNavigationBar: SafeArea(
                child: Padding(
                    padding: const EdgeInsets.fromLTRB(18, 8, 18, 12),
                    child: PrimaryAction(
                        onPressed: () => showAppointmentEditor(c, s),
                        icon: MamaIcons.add,
                        label: s.t('Thêm lịch hẹn', 'Add appointment')))),
            body: ListView(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
                children: [
                  SoftCard(
                      color: lavender,
                      child: Row(children: [
                        const ClayArt(Clay.calendar, size: 66),
                        const SizedBox(width: 12),
                        Expanded(
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                              Text(
                                  s.t('${future.length} lịch chưa hoàn thành',
                                      '${future.length} pending appointments'),
                                  style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w900)),
                              Text(
                                  s.t('Đồng bộ với lịch trong app',
                                      'Included in your calendar'),
                                  style: TextStyle(
                                      color: muted, fontSize: 12))
                            ]))
                      ])),
                  section(s.t('Chưa hoàn thành', 'Pending')),
                  if (future.isEmpty)
                    emptyCard(s.t('Chưa có lịch hẹn.', 'No appointments yet.')),
                  ...future.map(row),
                  section(s.t('Hoàn thành', 'Completed')),
                  if (past.isEmpty)
                    emptyCard(s.t('Chưa có lịch sử.', 'No completed visits.')),
                  ...past.map(row),
                  const SizedBox(height: 10),
                  infoCard(s.t(
                      'Nhắc lịch Android có thể đến muộn do chế độ pin hoặc quyền thông báo. Không dùng cho tình huống khẩn cấp.',
                      'Android reminders may be delayed by battery or notification settings. Do not use them for emergencies.'))
                ]));
      });
}

Future<void> showAppointmentEditor(BuildContext c, MamaState s,
    {LogEntry? entry, DateTime? initialDate}) async {
  final title = TextEditingController(text: entry?.title ?? ''),
      location = TextEditingController(text: entry?.location ?? ''),
      note = TextEditingController(text: entry?.note ?? '');
  final form = GlobalKey<FormState>();
  DateTime date = entry?.date ??
      initialDate ??
      DateTime.now().add(const Duration(hours: 1));
  int reminder = entry?.reminderMinutes ?? -1;
  bool busy = false;
  final options = {
    -1: s.t('Không nhắc', 'None'),
    0: s.t('Đúng giờ', 'At time'),
    30: s.t('30 phút', '30 min'),
    60: s.t('1 giờ', '1 hour'),
    1440: s.t('1 ngày', '1 day')
  };
  await showMamaSheet<void>(c,
      builder: (context) => StatefulBuilder(
            builder: (context, set) => MamaSheet(
              title: entry == null
                  ? s.t('Thêm lịch khám', 'New appointment')
                  : s.t('Sửa lịch khám', 'Edit appointment'),
              subtitle: s.t(
                  'Đặt lịch và nhắc trước giờ hẹn', 'Plan and set a reminder'),
              art: Clay.calendar,
              action: busy
                  ? s.t('Đang lưu…', 'Saving…')
                  : s.t('Lưu lịch hẹn', 'Save appointment'),
              busy: busy,
              onSubmit: () async {
                if (!form.currentState!.validate()) return;
                FocusScope.of(context).unfocus();
                set(() => busy = true);
                final wanted = reminder >= 0;
                if (wanted &&
                    s.notificationPrefs.reminders &&
                    date
                        .subtract(Duration(minutes: reminder))
                        .isAfter(DateTime.now()))
                  await ensureNotificationPermission(context, s,
                      reason: NotificationReason.appointment);
                final scheduled = await s.putAppointment(LogEntry(
                    id: entry?.id ?? s.newId(),
                    type: 'appointment',
                    title: title.text.trim(),
                    note: note.text.trim(),
                    date: date,
                    location: location.text.trim(),
                    completed: entry?.completed ?? false,
                    reminderMinutes: reminder));
                if (context.mounted) Navigator.pop(context);
                if (wanted && !scheduled && c.mounted)
                  toast(
                      c,
                      s.t('Đã lưu lịch, không đặt được nhắc: kiểm tra quyền và giờ.',
                          'Appointment saved; reminder unavailable. Check permission and time.'));
              },
              child: Form(
                  key: form,
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SheetLabel(s.t('Chọn nhanh', 'Quick select')),
                        Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              s.t('Khám thai', 'Prenatal visit'),
                              s.t('Siêu âm', 'Ultrasound'),
                              s.t('Xét nghiệm', 'Lab test')
                            ]
                                .map((v) => SheetChoice(
                                    label: v,
                                    selected: title.text == v,
                                    onTap: () => set(() => title.text = v)))
                                .toList()),
                        const SizedBox(height: 14),
                        TextFormField(
                            controller: title,
                            maxLength: 120,
                            textCapitalization: TextCapitalization.sentences,
                            decoration: sheetInput(
                                s.t('Tên lịch khám', 'Appointment name'),
                                MamaIcons.calendarNote),
                            onChanged: (_) => set(() {}),
                            validator: (v) => (v ?? '').trim().isEmpty
                                ? s.t('Nhập tên lịch hẹn', 'Enter a name')
                                : null),
                        Row(children: [
                          Expanded(
                              child: SheetPicker(
                                  label: s.t('Ngày khám', 'Date'),
                                  value: fmtDate(date),
                                  icon: MamaIcons.calendar,
                                  onTap: () async {
                                    final d = await pickDay(
                                        context, dayOnly(date),
                                        future: true,
                                        english: s.english,
                                        title: s.t(
                                            'Ngày khám', 'Appointment date'));
                                    if (d != null && context.mounted)
                                      set(() => date = DateTime(d.year, d.month,
                                          d.day, date.hour, date.minute));
                                  })),
                          const SizedBox(width: 8),
                          Expanded(
                              child: SheetPicker(
                                  label: s.t('Giờ khám', 'Time'),
                                  value: fmtClock(date),
                                  icon: MamaIcons.clock,
                                  onTap: () async {
                                    final t = await showMamaTimePicker(
                                        context: context,
                                        english: s.english,
                                        initialTime:
                                            TimeOfDay.fromDateTime(date));
                                    if (t != null && context.mounted)
                                      set(() => date = DateTime(
                                          date.year,
                                          date.month,
                                          date.day,
                                          t.hour,
                                          t.minute));
                                  })),
                        ]),
                        const SizedBox(height: 14),
                        TextField(
                            controller: location,
                            maxLength: 160,
                            decoration: sheetInput(
                                s.t('Nơi khám hoặc bác sĩ',
                                    'Location or clinician'),
                                MamaIcons.pin)),
                        TextField(
                            controller: note,
                            maxLength: 1000,
                            minLines: 2,
                            maxLines: 3,
                            decoration: sheetInput(
                                s.t('Câu hỏi / ghi chú', 'Questions / notes'),
                                MamaIcons.note)),
                        SheetLabel(s.t('Nhắc trước lịch hẹn', 'Remind before')),
                        if (!s.notificationPrefs.reminders)
                          Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Text(
                                  s.t('Nhắc nhở đang tắt', 'Reminders are off'),
                                  style: TextStyle(
                                      color: muted, fontSize: 12))),
                        Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: options.entries
                                .map((e) => SheetChoice(
                                    label: e.value,
                                    icon: e.key == -1
                                        ? MamaIcons.notificationOff
                                        : MamaIcons.notification,
                                    selected: reminder == e.key,
                                    onTap: () => set(() => reminder = e.key)))
                                .toList()),
                      ])),
            ),
          ));
  title.dispose();
  location.dispose();
  note.dispose();
}

class PreparationScreen extends StatefulWidget {
  final MamaState state;
  final bool shopping;
  const PreparationScreen(
      {super.key, required this.state, this.shopping = false});
  @override
  State<PreparationScreen> createState() => _PreparationState();
}

class _PreparationState extends State<PreparationScreen> {
  int tab = 0;
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
      animation: widget.state,
      builder: (c, _) {
        final s = widget.state, shopping = widget.shopping;
        final all = shopping ? s.shopping : s.tasks;
        final filtered = all
            .where((e) => tab == 0
                ? true
                : tab == 1
                    ? !e.done
                    : e.done)
            .toList()
          ..sort((a, b) {
            if (a.done != b.done) return a.done ? 1 : -1;
            return (a.week ?? 99).compareTo(b.week ?? 99);
          });
        final done = all.where((e) => e.done).length;
        final ratio = all.isEmpty ? 0.0 : done / all.length;
        // To-dos group by trimester of their suggested week; shopping by who
        // the item is for. Order inside each group is kept from above.
        String keyOf(PlanTask e) => shopping
            ? (const ['baby', 'mom'].contains(e.group) ? e.group : 'other')
            : e.week == null
                ? 'none'
                : e.week! < 14
                    ? 't1'
                    : e.week! < 28
                        ? 't2'
                        : 't3';
        final groups = <String, List<PlanTask>>{
          for (final k in shopping
              ? const ['baby', 'mom', 'other']
              : const ['t1', 't2', 't3', 'none'])
            k: filtered.where((e) => keyOf(e) == k).toList(),
        };
        final week = s.currentWeek;
        final currentGroup = shopping
            ? null
            : week < 14
                ? 't1'
                : week < 28
                    ? 't2'
                    : 't3';
        String groupLabel(String k) => switch (k) {
              't1' => s.t('Tam cá nguyệt 1', 'First trimester'),
              't2' => s.t('Tam cá nguyệt 2', 'Second trimester'),
              't3' => s.t('Tam cá nguyệt 3', 'Third trimester'),
              'baby' => s.t('Cho bé', 'Baby'),
              'mom' => s.t('Cho mẹ', 'Mama'),
              'other' => s.t('Khác', 'Other'),
              _ => s.t('Việc khác', 'Other tasks'),
            };
        return Scaffold(
            appBar: MamaAppBar(
                title: Text(shopping
                    ? s.t('Mua sắm cho bé', 'Baby shopping')
                    : s.t('Việc cần làm', 'To-do list'))),
            bottomNavigationBar: SafeArea(
                child: Padding(
                    padding: const EdgeInsets.fromLTRB(18, 8, 18, 12),
                    child: PrimaryAction(
                        onPressed: () => add(c, s, shopping),
                        icon: MamaIcons.add,
                        label: s.t('Thêm mục', 'Add item')))),
            body: ListView(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
                children: [
                  SoftCard(
                      color: lavender,
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(children: [
                              ClayArt(shopping ? Clay.shopping : Clay.checklist,
                                  size: 68),
                              const SizedBox(width: 10),
                              Expanded(
                                  child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                    Text(
                                        done.toString() +
                                            '/' +
                                            all.length.toString(),
                                        style: const TextStyle(
                                            fontSize: 30,
                                            fontWeight: FontWeight.w900)),
                                    Text(s.t('Đã hoàn thành', 'Completed'))
                                  ]))
                            ]),
                            const SizedBox(height: 9),
                            LinearProgressIndicator(
                                value: ratio,
                                borderRadius: BorderRadius.circular(10),
                                minHeight: 9,
                                color: purple)
                          ])),
                  const SizedBox(height: 13),
                  SegmentedButton<int>(
                      showSelectedIcon: false,
                      segments: [
                        ButtonSegment(
                            value: 0, label: Text(s.t('Tất cả', 'All'))),
                        ButtonSegment(
                            value: 1, label: Text(s.t('Cần làm', 'Pending'))),
                        ButtonSegment(
                            value: 2, label: Text(s.t('Đã xong', 'Done')))
                      ],
                      selected: {tab},
                      onSelectionChanged: (v) => setState(() => tab = v.first)),
                  const SizedBox(height: 12),
                  if (!shopping)
                    Text(
                        s.t('Mốc tuần là gợi ý chuẩn bị cá nhân, không phải lịch khám bắt buộc.',
                            'Week tags are planning suggestions, not medical requirements.'),
                        style: TextStyle(fontSize: 12, color: muted)),
                  if (filtered.isEmpty)
                    emptyCard(s.t('Không có mục trong bộ lọc này.',
                        'No items in this filter.')),
                  for (final g in groups.entries)
                    if (g.value.isNotEmpty) ...[
                      Padding(
                        padding: const EdgeInsets.fromLTRB(2, 8, 2, 8),
                        child: Row(children: [
                          Expanded(
                            child: Text(groupLabel(g.key),
                                style: const TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.w900)),
                          ),
                          if (g.key == currentGroup)
                            Container(
                              key: const ValueKey('plan-current-group'),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 9, vertical: 3),
                              decoration: BoxDecoration(
                                  color: rose,
                                  borderRadius: BorderRadius.circular(10)),
                              child: Text(s.t('Hiện tại', 'Now'),
                                  style: TextStyle(
                                      color: coral,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800)),
                            ),
                          const SizedBox(width: 6),
                          Text(
                              '${g.value.where((e) => e.done).length}/${g.value.length}',
                              style: TextStyle(
                                  color: muted,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700)),
                        ]),
                      ),
                      ...g.value.map((e) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: SoftCard(
                              padding: const EdgeInsets.all(6),
                              child: Row(children: [
                                Checkbox(
                                    value: e.done,
                                    onChanged: (_) => s.toggleTask(e.id,
                                        isShopping: shopping)),
                                Expanded(
                                    child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                      Text(s.t(e.vi, e.en),
                                          style: TextStyle(
                                              fontWeight: FontWeight.w600,
                                              decoration: e.done
                                                  ? TextDecoration.lineThrough
                                                  : null)),
                                      if (e.week != null)
                                        Text(
                                            s.t('Gợi ý tuần ${e.week}',
                                                    'Suggested week ${e.week}') +
                                                (!e.done && e.week! <= week
                                                    ? ' · ${s.t('đến lúc làm', 'due now')}'
                                                    : ''),
                                            style: TextStyle(
                                                color:
                                                    !e.done && e.week! <= week
                                                        ? coral
                                                        : muted,
                                                fontSize: 11,
                                                fontWeight:
                                                    !e.done && e.week! <= week
                                                        ? FontWeight.w700
                                                        : null)),
                                      if (e.completedAt != null)
                                        Text(
                                            s.t('Xong ${fmtDate(e.completedAt!)}',
                                                'Done ${fmtDate(e.completedAt!)}'),
                                            style: TextStyle(
                                                color: muted, fontSize: 10))
                                    ])),
                                IconButton(
                                    tooltip: s.t('Xóa', 'Delete'),
                                    visualDensity: VisualDensity.compact,
                                    icon: Icon(MamaIcons.delete,
                                        size: 18, color: muted),
                                    onPressed: () async {
                                      if (await confirmDelete(c, s,
                                          subject: s.t(e.vi, e.en),
                                          art: shopping
                                              ? Clay.shopping
                                              : Clay.checklist))
                                        await s.removeTask(e.id,
                                            isShopping: shopping);
                                    })
                              ])))),
                    ],
                ]));
      });
  Future<void> add(BuildContext c, MamaState s, bool shopping) async {
    final ctl = TextEditingController();
    String group = shopping ? 'baby' : 'journey';
    int week = s.currentWeek;
    bool busy = false;
    await showMamaSheet<void>(c,
        builder: (ctx) => StatefulBuilder(
            builder: (ctx, set) => MamaSheet(
                  title: shopping
                      ? s.t('Thêm đồ cần mua', 'Add shopping item')
                      : s.t('Thêm việc cần làm', 'Add task'),
                  subtitle: s.t(
                      'Danh sách cá nhân của mẹ', 'Your personal checklist'),
                  art: shopping ? Clay.shopping : Clay.checklist,
                  action: s.t('Thêm', 'Add'),
                  busy: busy,
                  onSubmit: ctl.text.trim().isEmpty
                      ? null
                      : () async {
                          set(() => busy = true);
                          await s.addTask(ctl.text, group,
                              isShopping: shopping,
                              week: shopping ? null : week);
                          if (ctx.mounted) Navigator.pop(ctx);
                        },
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextField(
                            controller: ctl,
                            maxLength: 120,
                            textCapitalization: TextCapitalization.sentences,
                            onChanged: (_) => set(() {}),
                            decoration: sheetInput(
                                s.t('Tên mục', 'Item name'), MamaIcons.note)),
                        if (shopping) ...[
                          SheetLabel(s.t('Danh mục', 'Category')),
                          Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: {
                                'baby': s.t('Cho bé', 'Baby'),
                                'mom': s.t('Cho mẹ', 'Mama'),
                                'other': s.t('Khác', 'Other')
                              }
                                  .entries
                                  .map((e) => SheetChoice(
                                      label: e.value,
                                      selected: group == e.key,
                                      onTap: () => set(() => group = e.key)))
                                  .toList()),
                        ] else ...[
                          SheetLabel(s.t('Tuần dự kiến', 'Planned week')),
                          SoftCard(
                              color: lavender,
                              child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    IconButton.filledTonal(
                                        onPressed: week > 0
                                            ? () => set(() => week--)
                                            : null,
                                        icon: Icon(MamaIcons.remove)),
                                    Text(s.t('Tuần $week', 'Week $week'),
                                        style: TextStyle(
                                            fontSize: 20,
                                            fontWeight: FontWeight.w900,
                                            color: purple)),
                                    IconButton.filledTonal(
                                        onPressed: week < 42
                                            ? () => set(() => week++)
                                            : null,
                                        icon: Icon(MamaIcons.add)),
                                  ])),
                          Slider(
                              value: week.toDouble(),
                              min: 0,
                              max: 42,
                              divisions: 42,
                              onChanged: (v) => set(() => week = v.round())),
                        ],
                      ]),
                )));
    ctl.dispose();
  }
}

class BirthPlanScreen extends StatefulWidget {
  final MamaState state;
  const BirthPlanScreen({super.key, required this.state});
  @override
  State<BirthPlanScreen> createState() => _BirthPlanState();
}

class _BirthPlanState extends State<BirthPlanScreen> {
  late List<TextEditingController> fields;
  MamaState get s => widget.state;
  @override
  void initState() {
    super.initState();
    final b = s.birthPlan;
    fields = [
      b.hospital,
      b.contact,
      b.companion,
      b.painPreferences,
      b.newbornPreferences,
      b.notes
    ].map((e) => TextEditingController(text: e)).toList();
    // Rebuild so the "filled" counter follows typing.
    for (final f in fields) {
      f.addListener(_changed);
    }
  }

  void _changed() => setState(() {});

  /// Adds a suggested line to a field without overwriting what mom wrote.
  void _append(TextEditingController f, String line) {
    if (f.text.split('\n').map((e) => e.trim()).contains(line)) return;
    f.text = f.text.trim().isEmpty ? line : '${f.text.trimRight()}\n$line';
  }

  @override
  void dispose() {
    for (final c in fields) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final labels = [
      s.t('Nơi dự kiến sinh', 'Planned birth location'),
      s.t('Liên hệ khoa sản', 'Maternity contact'),
      s.t('Người đồng hành', 'Support person'),
      s.t('Mong muốn / câu hỏi về giảm đau',
          'Pain relief preferences / questions'),
      s.t('Mong muốn chăm sóc bé sau sinh', 'Newborn care preferences'),
      s.t('Ghi chú để thảo luận', 'Other discussion notes')
    ];
    BirthPlan plan() => BirthPlan(
        hospital: fields[0].text,
        contact: fields[1].text,
        companion: fields[2].text,
        painPreferences: fields[3].text,
        newbornPreferences: fields[4].text,
        notes: fields[5].text);
    return Scaffold(
        appBar: MamaAppBar(
            title: Text(s.t('Kế hoạch sinh', 'Birth plan')),
            actions: [
              IconButton(
                  tooltip: s.t('Sao chép bản kế hoạch', 'Copy plan'),
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(
                        text: List.generate(labels.length,
                                (i) => labels[i] + ': ' + fields[i].text)
                            .join('\n')));
                    if (mounted) toast(context, s.t('Đã sao chép', 'Copied'));
                  },
                  icon: Icon(MamaIcons.copy))
            ]),
        body: ListView(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 100),
            children: [
              SoftCard(
                  color: rose,
                  child: Row(children: [
                    const ClayArt(Clay.birthPlan, size: 65),
                    const SizedBox(width: 12),
                    Expanded(
                        child: Text(
                            s.t('Mong muốn của mẹ để trao đổi cùng đội ngũ chăm sóc. Kế hoạch có thể thay đổi khi cần.',
                                'Preferences to discuss with your maternity team. Plans may need to adapt.'),
                            style:
                                const TextStyle(fontWeight: FontWeight.w600)))
                  ])),
              const SizedBox(height: 12),
              Builder(builder: (_) {
                final filled =
                    fields.where((f) => f.text.trim().isNotEmpty).length;
                return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                          s.t('Đã điền $filled/${fields.length} mục',
                              '$filled/${fields.length} sections filled'),
                          key: const ValueKey('birth-plan-filled'),
                          style: TextStyle(
                              fontWeight: FontWeight.w800, color: purple)),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                            value: filled / fields.length,
                            minHeight: 6,
                            color: purple,
                            backgroundColor: lavender),
                      ),
                    ]);
              }),
              const SizedBox(height: 14),
              ...List.generate(fields.length, (i) {
                const arts = [
                  Clay.travel,
                  Clay.support,
                  Clay.mother,
                  Clay.medication,
                  Clay.skinContact,
                  Clay.note,
                ];
                final ideas = switch (i) {
                  3 => [
                      s.t('Hỏi về gây tê ngoài màng cứng',
                          'Ask about an epidural'),
                      s.t('Hỏi về cách giảm đau không dùng thuốc',
                          'Ask about drug-free pain relief'),
                      s.t('Muốn được đi lại khi chuyển dạ',
                          'Stay mobile during labour'),
                    ],
                  4 => [
                      s.t('Da kề da ngay sau sinh',
                          'Skin-to-skin right after birth'),
                      s.t('Cho bé bú sớm', 'Early first feed'),
                      s.t('Hỏi về kẹp dây rốn muộn',
                          'Ask about delayed cord clamping'),
                    ],
                  _ => const <String>[],
                };
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: SoftCard(
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: ClayArt(arts[i], size: 44),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: TextField(
                                      controller: fields[i],
                                      minLines: i >= 3 ? 2 : 1,
                                      maxLines: i >= 3 ? 5 : 1,
                                      decoration: InputDecoration(
                                          labelText: labels[i],
                                          filled: false,
                                          border: InputBorder.none,
                                          enabledBorder: InputBorder.none,
                                          focusedBorder: InputBorder.none,
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                                  vertical: 8))),
                                ),
                                if (fields[i].text.trim().isNotEmpty)
                                  Padding(
                                    padding: EdgeInsets.only(top: 12),
                                    child: Icon(MamaIcons.checkCircle,
                                        color: purple, size: 20),
                                  ),
                              ]),
                          if (ideas.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Wrap(spacing: 6, runSpacing: 6, children: [
                              for (final idea in ideas)
                                ActionChip(
                                  avatar: Icon(MamaIcons.add,
                                      size: 16, color: purple),
                                  label: Text(idea,
                                      style: const TextStyle(fontSize: 12)),
                                  onPressed: () => _append(fields[i], idea),
                                ),
                            ]),
                          ],
                        ]),
                  ),
                );
              }),
              Text(
                  s.t('Tham khảo: NHS – kế hoạch sinh.',
                      'Reference: NHS birth preferences.'),
                  style: TextStyle(color: muted, fontSize: 12))
            ]),
        bottomNavigationBar: SafeArea(
            child: Padding(
                padding: const EdgeInsets.all(16),
                child: FilledButton.icon(
                    onPressed: () async {
                      await s.putBirthPlan(plan());
                      if (mounted)
                        toast(context, s.t('Đã lưu kế hoạch', 'Plan saved'));
                    },
                    icon: Icon(MamaIcons.save),
                    label: Text(s.t('Lưu kế hoạch', 'Save plan'))))));
  }
}
