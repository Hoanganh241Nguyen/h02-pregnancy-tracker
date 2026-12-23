import 'package:flutter/material.dart';
import '../date_pickers.dart';
import '../sheets.dart';
import '../state.dart';
import '../theme.dart';

extension DatingLabels on PregnancyDatingMethod {
  Clay get art => switch (this) {
        PregnancyDatingMethod.lastPeriod => Clay.calendar,
        PregnancyDatingMethod.dueDate => Clay.dueDate,
        PregnancyDatingMethod.conception => Clay.earlyPregnancy,
        PregnancyDatingMethod.knownAge => Clay.ultrasound,
      };

  String label(MamaState s) => switch (this) {
        PregnancyDatingMethod.lastPeriod => s.t('Kỳ kinh cuối', 'Last period'),
        PregnancyDatingMethod.dueDate => s.t('Ngày dự sinh', 'Due date'),
        PregnancyDatingMethod.conception => s.t('Ngày thụ thai', 'Conception'),
        PregnancyDatingMethod.knownAge =>
          s.t('Tuổi thai đã biết', 'Known gestational age'),
      };

  String dateLabel(MamaState s) => switch (this) {
        PregnancyDatingMethod.lastPeriod =>
          s.t('Ngày đầu kỳ kinh cuối', 'First day of last period'),
        PregnancyDatingMethod.dueDate =>
          s.t('Ngày dự sinh đã biết', 'Known due date'),
        PregnancyDatingMethod.conception =>
          s.t('Ngày thụ thai ước tính', 'Estimated conception date'),
        PregnancyDatingMethod.knownAge =>
          s.t('Ngày xác định tuổi thai', 'Date age was assessed'),
      };

  String hint(MamaState s) => switch (this) {
        PregnancyDatingMethod.lastPeriod => s.t(
            'Tính từ ngày đầu ra kinh, không phải ngày hết kinh. Nếu kinh không đều, dùng dự sinh bác sĩ cung cấp.',
            'Use the first day of bleeding, not the last. If cycles are irregular, prefer your clinician’s due date.'),
        PregnancyDatingMethod.dueDate => s.t(
            'Nhập ngày dự sinh đã được bác sĩ hoặc cơ sở khám thai cung cấp.',
            'Enter the due date provided by your maternity care team.'),
        PregnancyDatingMethod.conception => s.t(
            'Chỉ sử dụng nếu biết hoặc có ước tính ngày thụ thai; ngày quan hệ không nhất thiết là ngày thụ thai. Nếu làm IVF, dùng ngày dự sinh bác sĩ cung cấp.',
            'Use only a known or estimated conception date; the date of intercourse is not necessarily conception. For IVF, use your clinician’s due date.'),
        PregnancyDatingMethod.knownAge => s.t(
            'Nhập tuổi thai theo tuần, ngày được ghi tại một lần khám và đúng ngày khám đó.',
            'Enter the gestational weeks and days recorded at an assessment, using that assessment date.'),
      };
}

Future<PregnancyDating?> showPregnancyDatingSheet(
    BuildContext context, MamaState state,
    {PregnancyDating? initial, DateTime? today}) {
  FocusManager.instance.primaryFocus?.unfocus();
  return showMamaSheet<PregnancyDating>(context,
      draggable: false,
      builder: (_) => PregnancyDatingSheet(
          state: state, initial: initial, today: today ?? DateTime.now()));
}

class PregnancyDatingSheet extends StatefulWidget {
  final MamaState state;
  final PregnancyDating? initial;
  final DateTime today;
  const PregnancyDatingSheet(
      {super.key, required this.state, this.initial, required this.today});

  @override
  State<PregnancyDatingSheet> createState() => _PregnancyDatingSheetState();
}

enum _DatingPanel { method, date, age }

class _PregnancyDatingSheetState extends State<PregnancyDatingSheet> {
  _DatingPanel panel = _DatingPanel.method;
  late final DateTime today = dayOnly(widget.today);
  late PregnancyDatingMethod method =
      widget.initial?.method ?? PregnancyDatingMethod.lastPeriod;
  late final Map<PregnancyDatingMethod, DateTime> references = {
    PregnancyDatingMethod.knownAge: today,
    if (widget.initial != null)
      widget.initial!.method: widget.initial!.referenceDate,
  };
  late int cycleLength = widget.initial?.cycleLength ?? 28;
  late int? weeks = widget.initial?.method == PregnancyDatingMethod.knownAge
      ? widget.initial!.weeks
      : null;
  late int days = widget.initial?.days ?? 0;

  MamaState get s => widget.state;
  DateTime? get date => references[method];

  PregnancyDating? get calculation {
    if (date == null ||
        (method == PregnancyDatingMethod.knownAge && weeks == null)) {
      return null;
    }
    return PregnancyDating(
        method: method,
        referenceDate: date!,
        cycleLength: cycleLength,
        weeks: weeks ?? 0,
        days: days);
  }

  bool isAllowed(PregnancyDating input) =>
      input.plausibleOn(today) ||
      (widget.initial != null &&
          input.method == widget.initial!.method &&
          input.referenceDate == widget.initial!.referenceDate &&
          input.dueDate == widget.initial!.dueDate);

  void selectDate() {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => panel = _DatingPanel.date);
  }

  void _returnToMethod() {
    setState(() => panel = _DatingPanel.method);
  }

  Widget _datePanel() {
    final isDue = method == PregnancyDatingMethod.dueDate;
    final selectedMethod = method;
    final suggested = switch (method) {
      PregnancyDatingMethod.lastPeriod => datingOffset(today, -56),
      PregnancyDatingMethod.dueDate => datingOffset(today, 140),
      PregnancyDatingMethod.conception => datingOffset(today, -42),
      PregnancyDatingMethod.knownAge => today,
    };
    var first = datingOffset(today, isDue ? -42 : -338);
    if (date != null && date!.isBefore(first)) first = date!;
    final last = isDue ? datingOffset(today, 280) : today;
    final requested = date ?? suggested;
    final safe = requested.isBefore(first)
        ? first
        : (requested.isAfter(last) ? last : requested);
    return MamaDateSheet(
      key: ValueKey('dating-date-panel-${method.name}'),
      initial: safe,
      first: first,
      last: last,
      today: today,
      english: s.english,
      title: method.dateLabel(s),
      art: method.art,
      onCancel: _returnToMethod,
      onSelected: (result) => setState(() {
        references[selectedMethod] = result;
        panel = _DatingPanel.method;
      }),
    );
  }

  /// Exactly one bottom-sheet route. Date/age selection replaces the content
  /// inside it; there is no second modal barrier or second visible editor.
  @override
  Widget build(BuildContext context) {
    final content = switch (panel) {
      _DatingPanel.method => _methodPanel(context),
      _DatingPanel.date => _datePanel(),
      _DatingPanel.age => _MamaAgeSheet(
          state: s,
          initialWeeks: weeks ?? 0,
          initialDays: days,
          onCancel: _returnToMethod,
          onSelected: (age) => setState(() {
            weeks = age.$1;
            days = age.$2;
            panel = _DatingPanel.method;
          }),
        ),
    };
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return PopScope(
      canPop: panel == _DatingPanel.method,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && panel != _DatingPanel.method) _returnToMethod();
      },
      // Bypass AnimatedSize entirely for reduced motion: a zero-duration
      // RenderAnimatedSize can synchronously dirty layout on Flutter 3.29.
      child: reduceMotion
          ? content
          : AnimatedSize(
              duration: const Duration(milliseconds: 160),
              alignment: Alignment.bottomCenter,
              clipBehavior: Clip.hardEdge,
              child: content,
            ),
    );
  }

  Widget _methodPanel(BuildContext context) {
    final input = calculation;
    final allowed = input != null && isAllowed(input);
    return MamaSheet(
      animateContentSize: true,
      title: s.t('Tính ngày dự sinh', 'Set your due date'),
      subtitle:
          s.t('Chọn mốc thời gian mẹ biết', 'Choose the information you know'),
      art: Clay.dueDate,
      action: s.t('Áp dụng ngày dự sinh', 'Apply due date'),
      onSubmit: allowed ? () => Navigator.pop(context, input) : null,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        SheetLabel(s.t('Cách tính', 'Dating method')),
        const SizedBox(height: 8),
        LayoutBuilder(builder: (context, constraints) {
          final two = constraints.maxWidth >= 295 &&
              MediaQuery.textScalerOf(context).scale(14) <= 18;
          final width =
              two ? (constraints.maxWidth - 8) / 2 : constraints.maxWidth;
          return Wrap(spacing: 8, runSpacing: 8, children: [
            for (final item in PregnancyDatingMethod.values)
              SizedBox(
                  width: width,
                  child: _MethodTile(
                      key: ValueKey('dating-method-${item.name}'),
                      method: item,
                      label: item.label(s),
                      selected: method == item,
                      onTap: () {
                        if (item != method) setState(() => method = item);
                      })),
          ]);
        }),
        const SizedBox(height: 12),
        SheetLabel(method.dateLabel(s)),
        const SizedBox(height: 7),
        SoftCard(
            key: const ValueKey('dating-reference'),
            onTap: selectDate,
            padding: const EdgeInsets.all(10),
            child: Row(children: [
              Icon(MamaIcons.calendar, color: purple, size: 24),
              const SizedBox(width: 10),
              Expanded(
                  child: Text(
                      date == null
                          ? s.t('Chọn ngày', 'Choose date')
                          : fmtDate(date!),
                      style: TextStyle(
                          color: date == null ? muted : ink,
                          fontWeight: FontWeight.w800,
                          fontSize: 16))),
              Icon(MamaIcons.chevronRight, size: 20, color: muted),
            ])),
        if (method == PregnancyDatingMethod.lastPeriod) ...[
          const SizedBox(height: 10),
          SoftCard(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(s.t('Độ dài chu kỳ kinh', 'Menstrual cycle length'),
                      style: const TextStyle(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 3),
                  Text(
                      s.t('Chu kỳ đều · mặc định 28 ngày',
                          'Regular cycles · default 28 days'),
                      style: TextStyle(color: muted, fontSize: 12)),
                  const SizedBox(height: 8),
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    _stepButton(
                        MamaIcons.remove,
                        s.t('Giảm độ dài chu kỳ', 'Decrease cycle length'),
                        cycleLength > PregnancyDating.minCycleLength
                            ? () => setState(() => cycleLength--)
                            : null),
                    Expanded(
                        child: Text(
                            s.t('$cycleLength ngày', '$cycleLength days'),
                            key: const ValueKey('dating-cycle-value'),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w900,
                                color: purple))),
                    _stepButton(
                        MamaIcons.add,
                        s.t('Tăng độ dài chu kỳ', 'Increase cycle length'),
                        cycleLength < PregnancyDating.maxCycleLength
                            ? () => setState(() => cycleLength++)
                            : null),
                  ]),
                ],
              )),
        ],
        if (method == PregnancyDatingMethod.knownAge) ...[
          const SizedBox(height: 13),
          SheetLabel(s.t('Tuổi thai tại ngày đã chọn',
              'Gestational age on selected date')),
          const SizedBox(height: 7),
          SheetPicker(
            key: const ValueKey('dating-age-picker'),
            label: s.t('Tuần và ngày', 'Weeks and days'),
            value: weeks == null
                ? s.t('Chọn tuổi thai', 'Choose gestational age')
                : s.t('$weeks tuần $days ngày', '$weeks weeks $days days'),
            icon: MamaIcons.ultrasound,
            onTap: () => setState(() => panel = _DatingPanel.age),
          ),
        ],
        const SizedBox(height: 10),
        Text(method.hint(s),
            style: TextStyle(color: muted, height: 1.4, fontSize: 12)),
        const SizedBox(height: 10),
        if (input != null && !allowed)
          SoftCard(
              color: peach,
              child:
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Icon(MamaIcons.info, color: coral),
                const SizedBox(width: 8),
                Expanded(
                    child: Text(
                        s.t('Mốc thời gian này nằm ngoài khoảng thai kỳ app hỗ trợ. Hãy kiểm tra lại ngày hoặc nhập ngày dự sinh được cung cấp.',
                            'This estimate is outside the app’s tracking range. Check the dates or enter the due date given to you.'),
                        style: const TextStyle(fontSize: 13))),
              ]))
        else if (allowed)
          _DatingResult(state: s, dating: input, today: today)
        else
          SoftCard(
              color: lavender,
              padding: const EdgeInsets.all(12),
              child: Row(children: [
                const ClayArt(Clay.dueDate, size: 44),
                const SizedBox(width: 9),
                Expanded(
                    child: Text(
                        s.t('Nhập thông tin để xem ngày dự sinh và tuần thai.',
                            'Enter the information to preview your due date and pregnancy week.'),
                        style: TextStyle(color: muted, fontSize: 13))),
              ])),
      ]),
    );
  }

  Widget _stepButton(IconData icon, String tooltip, VoidCallback? action) =>
      IconButton(
          tooltip: tooltip,
          onPressed: action,
          style: IconButton.styleFrom(
              backgroundColor: lavender, disabledBackgroundColor: lilacBorder),
          icon: Icon(icon, color: action == null ? muted : purple));
}

Future<(int, int)?> showMamaAgePicker(
  BuildContext context,
  MamaState s, {
  required int initialWeeks,
  required int initialDays,
}) =>
    showMamaSheet<(int, int)>(context,
        builder: (_) => _MamaAgeSheet(
            state: s, initialWeeks: initialWeeks, initialDays: initialDays));

class _MamaAgeSheet extends StatefulWidget {
  final MamaState state;
  final int initialWeeks, initialDays;
  final ValueChanged<(int, int)>? onSelected;
  final VoidCallback? onCancel;
  const _MamaAgeSheet(
      {required this.state,
      required this.initialWeeks,
      required this.initialDays,
      this.onSelected,
      this.onCancel});
  @override
  State<_MamaAgeSheet> createState() => _MamaAgeSheetState();
}

class _MamaAgeSheetState extends State<_MamaAgeSheet> {
  late int weeks = widget.initialWeeks;
  late int days = widget.initialDays;
  late final wc = FixedExtentScrollController(initialItem: weeks);
  late final dc = FixedExtentScrollController(initialItem: days);
  @override
  void dispose() {
    wc.dispose();
    dc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    return MamaSheet(
      title: s.t('Chọn tuổi thai', 'Gestational age'),
      subtitle: s.t('Tuổi thai tại ngày đánh giá đã chọn',
          'Age at the chosen assessment date'),
      art: Clay.ultrasound,
      action: s.t('Xác nhận tuổi thai', 'Confirm age'),
      onClose: widget.onCancel,
      closeTooltip: widget.onCancel == null ? null : s.t('Quay lại', 'Back'),
      onSubmit: () {
        final onSelected = widget.onSelected;
        if (onSelected == null) {
          Navigator.pop(context, (weeks, days));
        } else {
          onSelected((weeks, days));
        }
      },
      child: Column(children: [
        SoftCard(
          color: lavender,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            const ClayArt(Clay.earlyPregnancy, size: 48),
            const SizedBox(width: 8),
            Flexible(
                child: Text(
                    s.t('$weeks tuần $days ngày', '$weeks weeks $days days'),
                    key: const ValueKey('age-current-value'),
                    style: TextStyle(
                        color: purple,
                        fontSize: 24,
                        fontWeight: FontWeight.w900))),
          ]),
        ),
        const SizedBox(height: 12),
        SoftCard(
            child: Column(children: [
          Row(children: [
            Expanded(
                child: Center(
                    child: Text(s.t('Tuần', 'Weeks'),
                        style: TextStyle(
                            fontWeight: FontWeight.w800, color: muted)))),
            const SizedBox(width: 10),
            Expanded(
                child: Center(
                    child: Text(s.t('Ngày', 'Days'),
                        style: TextStyle(
                            fontWeight: FontWeight.w800, color: muted)))),
          ]),
          const SizedBox(height: 9),
          SizedBox(
              height: 192,
              child: Row(children: [
                Expanded(
                    child: MamaNumberWheel(
                        key: const ValueKey('age-weeks-wheel'),
                        controller: wc,
                        count: PregnancyDating.maxWeeks + 1,
                        selected: weeks,
                        label: s.t('Tuần thai', 'Gestational weeks'),
                        onChanged: (v) => setState(() => weeks = v))),
                const SizedBox(width: 10),
                Expanded(
                    child: MamaNumberWheel(
                        key: const ValueKey('age-days-wheel'),
                        controller: dc,
                        count: 7,
                        selected: days,
                        label: s.t('Ngày thai', 'Gestational days'),
                        onChanged: (v) => setState(() => days = v))),
              ])),
        ])),
        const SizedBox(height: 9),
        Text(
            s.t('Cuộn để chọn tuần và ngày theo kết quả khám.',
                'Scroll to choose weeks and days from the assessment.'),
            textAlign: TextAlign.center,
            style: TextStyle(color: muted, fontSize: 12)),
      ]),
    );
  }
}

class _MethodTile extends StatelessWidget {
  final PregnancyDatingMethod method;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _MethodTile({
    super.key,
    required this.method,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Semantics(
      selected: selected,
      button: true,
      child: Material(
          color: selected ? rose : surface,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: BorderSide(
                  color:
                      selected ? coral.withValues(alpha: .55) : lilacBorder)),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
              onTap: onTap,
              child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 68),
                  child: Padding(
                      padding: const EdgeInsets.all(9),
                      child: Row(children: [
                        ClayArt(method.art, size: 38),
                        const SizedBox(width: 6),
                        Expanded(
                            child: Text(label,
                                style: TextStyle(
                                    height: 1.2,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 13,
                                    color: selected ? coral : ink))),
                        const SizedBox(width: 4),
                        Icon(
                            selected
                                ? MamaIcons.checkCircle
                                : MamaIcons.emptyCircle,
                            size: 17,
                            color: selected ? coral : muted),
                      ]))))));
}

class _DatingResult extends StatelessWidget {
  final MamaState state;
  final PregnancyDating dating;
  final DateTime today;
  const _DatingResult(
      {required this.state, required this.dating, required this.today});

  @override
  Widget build(BuildContext context) {
    final p = PregnancyProgress(dating.dueDate, today);
    final s = state;
    return Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
            gradient: heroGradient,
            borderRadius: BorderRadius.circular(23),
            border: Border.all(color: Colors.white)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(s.t('Ngày dự sinh ước tính', 'Estimated due date'),
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: purple)),
                  const SizedBox(height: 3),
                  Text(fmtDate(dating.dueDate),
                      key: const ValueKey('dating-result'),
                      style: const TextStyle(
                          fontSize: 26, fontWeight: FontWeight.w900)),
                ])),
            const ClayArt(Clay.baby, size: 59),
          ]),
          const SizedBox(height: 8),
          ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                  value: p.fraction,
                  minHeight: 7,
                  color: coral,
                  backgroundColor: Colors.white)),
          const SizedBox(height: 9),
          Text(
              s.t('Tuổi thai hôm nay: ${p.week} tuần ${p.day} ngày',
                  'Today: ${p.week} weeks ${p.day} days'),
              style:
                  const TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
          const SizedBox(height: 6),
          Text(
              s.t('Chỉ là ước tính. Ưu tiên ngày dự sinh do bác sĩ xác định.',
                  'An estimate only. Use your clinician’s estimated due date when available.'),
              style: TextStyle(color: muted, fontSize: 12, height: 1.3)),
        ]));
  }
}
