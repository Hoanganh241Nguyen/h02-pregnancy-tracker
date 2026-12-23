import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'sheets.dart';
import 'state.dart';
import 'theme.dart';

AppLanguage _pickerLanguage(BuildContext context, bool english) {
  final l = AppLanguage.fromCode(Localizations.localeOf(context).languageCode);
  if (l != null && !l.hasOriginalContent) return l;
  return english ? AppLanguage.en : AppLanguage.vi;
}

/// Calendar and time sheets share the same visual vocabulary as Mamá editors.
/// Day limits are local calendar dates (midnight); no UTC/DST arithmetic.
Future<DateTime?> showMamaDatePicker({
  required BuildContext context,
  required DateTime initialDate,
  required DateTime firstDate,
  required DateTime lastDate,
  required bool english,
  String? title,
  Clay art = Clay.calendar,
  DateTime? today,
}) {
  final first = dayOnly(firstDate);
  final last = dayOnly(lastDate);
  assert(!last.isBefore(first));
  final initial = dayOnly(initialDate);
  final safe = initial.isBefore(first)
      ? first
      : (initial.isAfter(last) ? last : initial);
  FocusManager.instance.primaryFocus?.unfocus();
  return showMamaSheet<DateTime>(context,
      builder: (_) => MamaDateSheet(
          initial: safe,
          first: first,
          last: last,
          today: dayOnly(today ?? DateTime.now()),
          english: english,
          title: title ??
              _pickerLanguage(context, english)
                  .translate('Chọn ngày', 'Choose a date'),
          art: art));
}

enum _DateMode { days, months, years }

class MamaDateSheet extends StatefulWidget {
  final DateTime initial, first, last, today;
  final bool english;
  final String title;
  final Clay art;
  final ValueChanged<DateTime>? onSelected;
  final VoidCallback? onCancel;
  const MamaDateSheet({
    super.key,
    required this.initial,
    required this.first,
    required this.last,
    required this.today,
    required this.english,
    required this.title,
    required this.art,
    this.onSelected,
    this.onCancel,
  });
  @override
  State<MamaDateSheet> createState() => _MamaDateSheetState();
}

class _MamaDateSheetState extends State<MamaDateSheet> {
  static const _months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December'
  ];
  static const _weekdaysEn = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  static const _weekdaysVi = [
    'Thứ Hai',
    'Thứ Ba',
    'Thứ Tư',
    'Thứ Năm',
    'Thứ Sáu',
    'Thứ Bảy',
    'Chủ Nhật'
  ];
  late DateTime selected = widget.initial;
  late DateTime month = DateTime(widget.initial.year, widget.initial.month);
  _DateMode mode = _DateMode.days;
  ScrollController? _years;

  bool get en => widget.english;
  AppLanguage get language => _pickerLanguage(context, en);
  String tr(String vi, String english) => language.translate(vi, english);
  String monthText(int m, {bool compact = false}) {
    if (!language.hasOriginalContent) {
      final date = DateTime(2020, m);
      return (compact
              ? DateFormat.MMM(language.code)
              : DateFormat.MMMM(language.code))
          .format(date);
    }
    return en
        ? (compact ? _months[m - 1].substring(0, 3) : _months[m - 1])
        : 'Tháng $m';
  }

  String weekday(DateTime d) => !language.hasOriginalContent
      ? DateFormat.EEEE(language.code).format(d)
      : (en ? _weekdaysEn[d.weekday - 1] : _weekdaysVi[d.weekday - 1]);
  bool allowed(DateTime d) =>
      !d.isBefore(widget.first) && !d.isAfter(widget.last);
  bool availableMonth(int y, int m) {
    final start = DateTime(y, m);
    final end = DateTime(y, m + 1, 0);
    return !end.isBefore(widget.first) && !start.isAfter(widget.last);
  }

  void select(DateTime d) {
    if (!allowed(d)) return;
    setState(() {
      selected = d;
      month = DateTime(d.year, d.month);
      mode = _DateMode.days;
    });
  }

  void step(int n) {
    final next = DateTime(month.year, month.month + n);
    if (availableMonth(next.year, next.month)) setState(() => month = next);
  }

  void openYears() {
    // Fixed 4-column year grid with initial year in view even for long ranges.
    if (mode == _DateMode.years) {
      setState(() => mode = _DateMode.days);
      return;
    }
    _years?.dispose();
    final index = month.year - widget.first.year;
    _years = ScrollController(
        initialScrollOffset: math.max(0, (index ~/ 4 - 2) * 53.0));
    setState(() => mode = _DateMode.years);
  }

  void chooseYear(int year) {
    final firstMonth = year == widget.first.year ? widget.first.month : 1;
    final lastMonth = year == widget.last.year ? widget.last.month : 12;
    setState(() {
      month = DateTime(year, month.month.clamp(firstMonth, lastMonth));
      mode = _DateMode.months;
    });
  }

  @override
  void dispose() {
    _years?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final selectedText = !language.hasOriginalContent
        ? DateFormat.yMMMd(language.code).format(selected)
        : en
            ? '${monthText(selected.month)} ${selected.day}, ${selected.year}'
            : '${selected.day} tháng ${selected.month}, ${selected.year}';
    final yesterday =
        DateTime(widget.today.year, widget.today.month, widget.today.day - 1);
    final tomorrow =
        DateTime(widget.today.year, widget.today.month, widget.today.day + 1);
    return _PickerFrame(
      title: widget.title,
      value: selectedText,
      caption: weekday(selected),
      art: widget.art,
      confirm: tr('Xác nhận ngày', 'Confirm date'),
      closeLabel: widget.onCancel == null
          ? tr('Hủy', 'Cancel')
          : tr('Quay lại', 'Back'),
      onCancel: widget.onCancel,
      onConfirm: () {
        final onSelected = widget.onSelected;
        if (onSelected == null) {
          Navigator.pop(context, selected);
        } else {
          onSelected(selected);
        }
      },
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Container(
          padding: const EdgeInsets.fromLTRB(9, 8, 9, 12),
          decoration: BoxDecoration(
            color: surface,
            borderRadius: BorderRadius.circular(23),
            border: Border.all(color: Colors.white, width: 1.3),
            boxShadow: const [
              BoxShadow(
                  color: lightShadow, blurRadius: 14, offset: Offset(0, 4))
            ],
          ),
          child: Column(children: [
            Row(children: [
              _Arrow(
                icon: MamaIcons.chevronLeft,
                label: tr('Tháng trước', 'Previous month'),
                onTap: mode == _DateMode.days &&
                        availableMonth(
                            DateTime(month.year, month.month - 1).year,
                            DateTime(month.year, month.month - 1).month)
                    ? () => step(-1)
                    : null,
              ),
              const SizedBox(width: 4),
              Expanded(
                  child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                    Flexible(
                        child: _Selector(
                      key: const ValueKey('date-month-selector'),
                      text: monthText(month.month),
                      selected: mode == _DateMode.months,
                      onTap: () => setState(() => mode =
                          mode == _DateMode.months
                              ? _DateMode.days
                              : _DateMode.months),
                    )),
                    const SizedBox(width: 4),
                    _Selector(
                        key: const ValueKey('date-year-selector'),
                        text: '${month.year}',
                        selected: mode == _DateMode.years,
                        onTap: openYears),
                  ])),
              const SizedBox(width: 4),
              _Arrow(
                icon: MamaIcons.chevronRight,
                label: tr('Tháng sau', 'Next month'),
                onTap: mode == _DateMode.days &&
                        availableMonth(
                            DateTime(month.year, month.month + 1).year,
                            DateTime(month.year, month.month + 1).month)
                    ? () => step(1)
                    : null,
              ),
            ]),
            const SizedBox(height: 8),
            if (mode == _DateMode.days)
              _days()
            else if (mode == _DateMode.months)
              _monthGrid()
            else
              _yearGrid(),
          ]),
        ),
        const SizedBox(height: 12),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 7,
          runSpacing: 6,
          children: [
            if (allowed(yesterday))
              _QuickDate(
                  label: tr('Hôm qua', 'Yesterday'),
                  selected: selected == yesterday,
                  onTap: () => select(yesterday)),
            if (allowed(widget.today))
              _QuickDate(
                  label: tr('Hôm nay', 'Today'),
                  selected: selected == widget.today,
                  onTap: () => select(widget.today)),
            if (allowed(tomorrow))
              _QuickDate(
                  label: tr('Ngày mai', 'Tomorrow'),
                  selected: selected == tomorrow,
                  onTap: () => select(tomorrow)),
          ],
        ),
        if (mode != _DateMode.days)
          Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                  tr('Chọn tháng hoặc năm để trở lại lịch.',
                      'Choose a month or year to go back to the calendar.'),
                  textAlign: TextAlign.center,
                  style: TextStyle(color: muted, fontSize: 12))),
      ]),
    );
  }

  Widget _days() {
    final first = DateTime(month.year, month.month);
    final offset = first.weekday - 1;
    final headers = !language.hasOriginalContent
        ? List.generate(7,
            (i) => DateFormat.E(language.code).format(DateTime(2024, 1, 1 + i)))
        : en
            ? _weekdaysEn
            : const ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onHorizontalDragEnd: (details) {
        final v = details.primaryVelocity ?? 0;
        if (v.abs() > 100) step(v < 0 ? 1 : -1);
      },
      child: Column(children: [
        Row(
            children: headers
                .asMap()
                .entries
                .map((e) => Expanded(
                    child: Padding(
                        padding: const EdgeInsets.only(top: 4, bottom: 9),
                        child: Text(e.value,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                color: e.key == 6 ? coral : muted,
                                fontSize: 12,
                                fontWeight: FontWeight.w700)))))
                .toList()),
        for (int i = 0; i < 6; i++)
          Row(children: [
            for (int j = 0; j < 7; j++)
              Expanded(
                  child: _dayCell(DateTime(
                      first.year, first.month, 1 - offset + i * 7 + j))),
          ]),
      ]),
    );
  }

  Widget _dayCell(DateTime d) {
    final visible = d.month == month.month;
    final enabled = visible && allowed(d);
    final active = enabled && d == selected;
    final today = visible && d == widget.today;
    return Padding(
      padding: const EdgeInsets.all(2),
      child: Semantics(
        selected: active,
        enabled: enabled,
        button: true,
        label: fmtDate(d),
        child: ExcludeSemantics(
          child: AnimatedContainer(
            key: ValueKey('date-${dayKey(d)}'),
            duration: const Duration(milliseconds: 140),
            height: 41,
            decoration: BoxDecoration(
              gradient: active ? pinkGradient : null,
              color: active
                  ? null
                  : (today && enabled ? rose : Colors.transparent),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                  color: today && enabled && !active
                      ? coral.withValues(alpha: .5)
                      : Colors.transparent),
              boxShadow: active
                  ? const [
                      BoxShadow(
                          color: Color(0x36D33D82),
                          blurRadius: 8,
                          offset: Offset(0, 3))
                    ]
                  : [],
            ),
            child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: enabled ? () => select(d) : null,
                  child: Center(
                      child: Text('${d.day}',
                          style: TextStyle(
                            color: active
                                ? Colors.white
                                : !enabled
                                    ? const Color(0xFFBDAFC5)
                                    : today
                                        ? coral
                                        : ink,
                            fontSize: 15,
                            fontWeight: active || today
                                ? FontWeight.w900
                                : FontWeight.w600,
                          ))),
                )),
          ),
        ),
      ),
    );
  }

  Widget _monthGrid() => GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 6,
      mainAxisSpacing: 6,
      childAspectRatio: 1.7,
      children: List.generate(12, (i) {
        final m = i + 1;
        final enabled = availableMonth(month.year, m);
        return _DateOption(
          text: monthText(m, compact: true),
          active: m == month.month,
          key: ValueKey('month-$m'),
          onTap: enabled
              ? () => setState(() {
                    month = DateTime(month.year, m);
                    mode = _DateMode.days;
                  })
              : null,
        );
      }));

  Widget _yearGrid() => SizedBox(
        height: 286,
        child: Scrollbar(
          controller: _years,
          thumbVisibility: true,
          child: GridView.builder(
            controller: _years,
            padding: const EdgeInsets.only(right: 8),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                mainAxisExtent: 47,
                mainAxisSpacing: 6,
                crossAxisSpacing: 6),
            itemCount: widget.last.year - widget.first.year + 1,
            itemBuilder: (context, i) {
              final year = widget.first.year + i;
              return _DateOption(
                  key: ValueKey('year-$year'),
                  text: '$year',
                  active: year == month.year,
                  onTap: () => chooseYear(year));
            },
          ),
        ),
      );
}

class _PickerFrame extends StatelessWidget {
  final String title, value, caption, confirm, closeLabel;
  final Clay art;
  final Widget child;
  final VoidCallback onConfirm;
  final VoidCallback? onCancel;
  const _PickerFrame(
      {required this.title,
      required this.value,
      required this.caption,
      required this.confirm,
      required this.closeLabel,
      required this.art,
      required this.child,
      required this.onConfirm,
      this.onCancel});
  @override
  Widget build(BuildContext context) => Padding(
        padding:
            EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: Material(
          color: cream,
          clipBehavior: Clip.antiAlias,
          shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
              side: BorderSide(color: Colors.white, width: 1.2)),
          child: SafeArea(
              top: false,
              child: LayoutBuilder(builder: (context, constraints) {
                return ConstrainedBox(
                  constraints:
                      BoxConstraints(maxHeight: constraints.maxHeight * .98),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    const SizedBox(height: 10),
                    Container(
                        width: 36,
                        height: 4,
                        decoration: BoxDecoration(
                            color: const Color(0xFFD4BDE0),
                            borderRadius: BorderRadius.circular(8))),
                    Flexible(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                        child: Column(children: [
                          Container(
                            padding: const EdgeInsets.fromLTRB(16, 10, 8, 14),
                            decoration: BoxDecoration(
                                gradient: heroGradient,
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(color: Colors.white)),
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(children: [
                                    Expanded(
                                        child: Text(title,
                                            style: TextStyle(
                                                fontWeight: FontWeight.w800,
                                                color: purple,
                                                fontSize: 14))),
                                    IconButton(
                                        tooltip: closeLabel,
                                        onPressed: onCancel ??
                                            () => Navigator.pop(context),
                                        icon: Icon(
                                            onCancel == null
                                                ? MamaIcons.close
                                                : MamaIcons.back,
                                            color: muted)),
                                  ]),
                                  Row(children: [
                                    Expanded(
                                        child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                          Text(value,
                                              key: const ValueKey(
                                                  'picker-current-value'),
                                              style: const TextStyle(
                                                  fontSize: 25,
                                                  fontWeight: FontWeight.w900,
                                                  height: 1.13,
                                                  letterSpacing: -.5)),
                                          const SizedBox(height: 6),
                                          Text(caption,
                                              style: TextStyle(
                                                  color: purple,
                                                  fontWeight: FontWeight.w600,
                                                  fontSize: 13)),
                                        ])),
                                    const SizedBox(width: 10),
                                    ClayArt(art, size: 68),
                                  ]),
                                ]),
                          ),
                          const SizedBox(height: 13),
                          child,
                        ]),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(18, 8, 18, 14),
                      child: PrimaryAction(
                          label: confirm,
                          icon: MamaIcons.check,
                          onPressed: onConfirm),
                    ),
                  ]),
                );
              })),
        ),
      );
}

class _Arrow extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  const _Arrow({required this.icon, required this.label, this.onTap});
  @override
  Widget build(BuildContext context) => IconButton(
      tooltip: label,
      onPressed: onTap,
      style: IconButton.styleFrom(
          minimumSize: const Size(38, 42),
          padding: const EdgeInsets.all(7),
          backgroundColor: lavender.withValues(alpha: .55),
          disabledBackgroundColor: Colors.transparent),
      icon: Icon(icon,
          size: 21, color: onTap == null ? const Color(0xFFC9BCD1) : purple));
}

class _Selector extends StatelessWidget {
  final String text;
  final bool selected;
  final VoidCallback onTap;
  const _Selector(
      {super.key,
      required this.text,
      required this.selected,
      required this.onTap});
  @override
  Widget build(BuildContext context) => Material(
      color: selected ? lavender : const Color(0xFFF9F1FC),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 12),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Flexible(
                    child: Text(text,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                            color: ink))),
                const SizedBox(width: 2),
                Icon(selected ? MamaIcons.chevronUp : MamaIcons.chevronDown,
                    size: 15, color: purple),
              ]))));
}

class _DateOption extends StatelessWidget {
  final String text;
  final bool active;
  final VoidCallback? onTap;
  const _DateOption(
      {super.key, required this.text, required this.active, this.onTap});
  @override
  Widget build(BuildContext context) => Semantics(
      selected: active,
      button: true,
      enabled: onTap != null,
      child: Material(
          color: active ? rose : lavender.withValues(alpha: .42),
          borderRadius: BorderRadius.circular(13),
          child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(13),
              child: Center(
                  child: Text(text,
                      style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: onTap == null
                              ? const Color(0xFFBDAFC5)
                              : active
                                  ? coral
                                  : ink))))));
}

class _QuickDate extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _QuickDate(
      {required this.label, required this.selected, required this.onTap});
  @override
  Widget build(BuildContext context) => ChoiceChip(
        label: Text(label,
            style: TextStyle(
                fontFamily:
                    Theme.of(context).textTheme.labelLarge?.fontFamily)),
        selected: selected,
        selectedColor: rose,
        onSelected: (_) => onTap(),
        showCheckmark: true,
        checkmarkColor: coral,
        labelStyle: TextStyle(
            fontWeight: FontWeight.w700, color: selected ? coral : purple),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
                color: selected ? coral.withValues(alpha: .5) : lilacBorder)),
      );
}

Future<TimeOfDay?> showMamaTimePicker({
  required BuildContext context,
  required TimeOfDay initialTime,
  required bool english,
  String? title,
}) {
  FocusManager.instance.primaryFocus?.unfocus();
  return showMamaSheet<TimeOfDay>(context,
      builder: (_) => _MamaTimeSheet(
          initial: initialTime,
          english: english,
          title: title ??
              _pickerLanguage(context, english)
                  .translate('Chọn giờ', 'Choose a time')));
}

class _MamaTimeSheet extends StatefulWidget {
  final TimeOfDay initial;
  final bool english;
  final String title;
  const _MamaTimeSheet(
      {required this.initial, required this.english, required this.title});
  @override
  State<_MamaTimeSheet> createState() => _MamaTimeSheetState();
}

class _MamaTimeSheetState extends State<_MamaTimeSheet> {
  late int hour = widget.initial.hour, minute = widget.initial.minute;
  late final hours = FixedExtentScrollController(initialItem: hour);
  late final minutes = FixedExtentScrollController(initialItem: minute);
  String tr(String vi, String en) =>
      _pickerLanguage(context, widget.english).translate(vi, en);
  String two(int i) => i.toString().padLeft(2, '0');
  @override
  void dispose() {
    hours.dispose();
    minutes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _PickerFrame(
        title: widget.title,
        value: '${two(hour)}:${two(minute)}',
        caption: tr('Giờ địa phương · 24 giờ', 'Local time · 24-hour'),
        art: Clay.timer,
        confirm: tr('Xác nhận giờ', 'Confirm time'),
        closeLabel: tr('Hủy', 'Cancel'),
        onConfirm: () =>
            Navigator.pop(context, TimeOfDay(hour: hour, minute: minute)),
        child: SoftCard(
            child: Column(children: [
          Row(children: [
            Expanded(
                child: Center(
                    child: Text(tr('Giờ', 'Hour'),
                        style: TextStyle(
                            color: muted, fontWeight: FontWeight.w700)))),
            const SizedBox(width: 20),
            Expanded(
                child: Center(
                    child: Text(tr('Phút', 'Minute'),
                        style: TextStyle(
                            color: muted, fontWeight: FontWeight.w700)))),
          ]),
          const SizedBox(height: 8),
          SizedBox(
              height: 190,
              child: Row(children: [
                Expanded(
                    child: _wheel(
                        hours, 24, hour, (v) => setState(() => hour = v))),
                Text(':',
                    style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w900,
                        color: purple)),
                Expanded(
                    child: _wheel(minutes, 60, minute,
                        (v) => setState(() => minute = v))),
              ])),
          const SizedBox(height: 10),
          Text(
              tr('Cuộn để chọn giờ và phút',
                  'Scroll to choose hour and minute'),
              style: TextStyle(color: muted, fontSize: 12)),
        ])),
      );
  Widget _wheel(FixedExtentScrollController controller, int count, int active,
          ValueChanged<int> changed) =>
      MamaNumberWheel(
          controller: controller,
          count: count,
          selected: active,
          onChanged: changed,
          format: two,
          label: count == 24 ? tr('Giờ', 'Hour') : tr('Phút', 'Minute'));
}
