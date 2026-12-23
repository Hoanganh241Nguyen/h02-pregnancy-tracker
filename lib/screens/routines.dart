import 'package:flutter/material.dart';
import '../date_pickers.dart';
import '../sheets.dart';
import '../mama_dialogs.dart';
import '../state.dart';
import '../theme.dart';
import 'care.dart' show emptyCard, infoCard, section;

const _categories = ['medication', 'activity', 'rest', 'personal'];
String _category(MamaState s, String c) => switch (c) {
      'medication' => s.t('Thuốc / bổ sung', 'Medication / supplements'),
      'activity' => s.t('Vận động', 'Activity'),
      'rest' => s.t('Nghỉ ngơi', 'Rest'),
      _ => s.t('Cá nhân', 'Personal'),
    };
IconData _categoryIcon(String c) => switch (c) {
      'medication' => MamaIcons.medication,
      'activity' => MamaIcons.footprints,
      'rest' => MamaIcons.clock,
      _ => MamaIcons.heart,
    };
const _daysVi = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];
const _daysEn = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
String routineTime(int minute) =>
    '${(minute ~/ 60).toString().padLeft(2, '0')}:${(minute % 60).toString().padLeft(2, '0')}';

class RoutinesScreen extends StatefulWidget {
  final MamaState state;
  final DateTime? initialDate;
  const RoutinesScreen({super.key, required this.state, this.initialDate});
  @override
  State<RoutinesScreen> createState() => _RoutinesScreenState();
}

class _RoutinesScreenState extends State<RoutinesScreen> {
  MamaState get s => widget.state;
  late DateTime day = dayOnly(widget.initialDate ?? DateTime.now());
  void choose(DateTime d) => setState(() => day = dayOnly(d));
  void move(int n) => choose(DateTime(day.year, day.month, day.day + n));
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
      animation: s,
      builder: (c, _) {
        final list = s.routinesOn(day);
        final done = s.completedRoutinesOn(day);
        final future = day.isAfter(dayOnly(DateTime.now()));
        final monday = DateTime(day.year, day.month, day.day - day.weekday + 1);
        final week = List.generate(
            7, (i) => DateTime(monday.year, monday.month, monday.day + i));
        return Scaffold(
          appBar: MamaAppBar(
              title: Text(s.t('Lịch chăm sóc', 'My routines')),
              actions: [
                IconButton(
                    tooltip: s.t('Chọn ngày', 'Choose date'),
                    icon: Icon(MamaIcons.calendar),
                    onPressed: () async {
                      final picked = await showMamaDatePicker(
                          context: c,
                          initialDate: day,
                          firstDate: DateTime(2010),
                          lastDate: DateTime(DateTime.now().year + 2, 12, 31),
                          english: s.english,
                          title: s.t('Lịch chăm sóc', 'Routine calendar'));
                      if (picked != null && mounted) choose(picked);
                    })
              ]),
          body: ListView(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 92),
              children: [
                SoftCard(
                    color: lavender,
                    child: Row(children: [
                      const ClayArt(Clay.activity, size: 68),
                      const SizedBox(width: 12),
                      Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                            Text(s.t('Kế hoạch của mẹ', 'Your care plan'),
                                style: const TextStyle(
                                    fontWeight: FontWeight.w900, fontSize: 19)),
                            const SizedBox(height: 4),
                            Text(
                                s.t('$done/${list.length} mục đã hoàn thành',
                                    '$done/${list.length} items completed'),
                                style: TextStyle(
                                    color: purple,
                                    fontWeight: FontWeight.w700)),
                            const SizedBox(height: 8),
                            ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: LinearProgressIndicator(
                                    value:
                                        list.isEmpty ? 0 : done / list.length,
                                    minHeight: 8,
                                    color: violet,
                                    backgroundColor: Colors.white)),
                          ])),
                    ])),
                const SizedBox(height: 14),
                SoftCard(
                    padding: const EdgeInsets.fromLTRB(7, 6, 7, 10),
                    child: Column(children: [
                      Row(children: [
                        IconButton(
                            tooltip: s.t('Ngày trước', 'Previous day'),
                            onPressed: () => move(-1),
                            icon: Icon(MamaIcons.chevronLeft)),
                        Expanded(
                            child: Text(fmtDate(day),
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w900,
                                    fontSize: 17))),
                        IconButton(
                            tooltip: s.t('Ngày sau', 'Next day'),
                            onPressed: () => move(1),
                            icon: Icon(MamaIcons.chevronRight)),
                      ]),
                      Row(
                          children: week.map((d) {
                        final active = d == day;
                        final total = s.routinesOn(d).length;
                        final n = s.completedRoutinesOn(d);
                        return Expanded(
                            child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 2),
                                child: Semantics(
                                    selected: active,
                                    label: fmtDate(d),
                                    button: true,
                                    child: Material(
                                        color:
                                            active ? rose : Colors.transparent,
                                        borderRadius: BorderRadius.circular(13),
                                        child: InkWell(
                                            onTap: () => choose(d),
                                            borderRadius:
                                                BorderRadius.circular(13),
                                            child: Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        vertical: 8),
                                                child: Column(children: [
                                                  Text(
                                                      (s.english
                                                              ? _daysEn
                                                              : _daysVi)[
                                                          d.weekday - 1],
                                                      style: TextStyle(
                                                          fontSize: 11,
                                                          color: muted)),
                                                  const SizedBox(height: 3),
                                                  Text('${d.day}',
                                                      style: TextStyle(
                                                          fontWeight:
                                                              FontWeight.w900,
                                                          color: active
                                                              ? coral
                                                              : ink)),
                                                  const SizedBox(height: 5),
                                                  Container(
                                                      width: 6,
                                                      height: 6,
                                                      decoration: BoxDecoration(
                                                          shape:
                                                              BoxShape.circle,
                                                          color: total > 0 &&
                                                                  n == total
                                                              ? const Color(
                                                                  0xFF65A47B)
                                                              : n > 0
                                                                  ? violet
                                                                  : total > 0
                                                                      ? const Color(
                                                                          0xFFDDD0E6)
                                                                      : Colors
                                                                          .transparent)),
                                                ])))))));
                      }).toList()),
                      if (day != dayOnly(DateTime.now()))
                        TextButton(
                            onPressed: () => choose(DateTime.now()),
                            child: Text(s.t('Về hôm nay', 'Back to today'))),
                    ])),
                section(s.t('Lịch trong ngày', 'Daily schedule')),
                if (list.isEmpty)
                  emptyCard(s.t(
                      'Chưa có mục nào cho ngày này. Tạo lịch cá nhân bằng nút Thêm.',
                      'No items for this day. Create a personal plan using Add.')),
                if (future)
                  Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: infoCard(s.t(
                          'Đây là kế hoạch ngày tới. Chỉ đánh dấu khi thực hiện vào ngày đó.',
                          'This is a future plan. Mark it only when that day arrives.'))),
                ...list.map((r) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: SoftCard(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 11),
                        child: Row(children: [
                          IconButton(
                              tooltip: s.t(
                                  'Đánh dấu hoàn thành', 'Toggle completion'),
                              onPressed: future
                                  ? null
                                  : () => s.toggleRoutine(r.id, day),
                              icon: Icon(
                                  r.completedDays.contains(dayKey(day))
                                      ? MamaIcons.checkCircle
                                      : MamaIcons.emptyCircle,
                                  size: 26,
                                  color: r.completedDays.contains(dayKey(day))
                                      ? coral
                                      : purple)),
                          const SizedBox(width: 4),
                          Icon(_categoryIcon(r.category),
                              color: purple, size: 21),
                          const SizedBox(width: 9),
                          Expanded(
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                Text(routineTime(r.minuteOfDay),
                                    style: TextStyle(
                                        color: purple,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 12)),
                                Text(r.title,
                                    style: TextStyle(
                                        fontWeight: FontWeight.w800,
                                        decoration: r.completedDays
                                                .contains(dayKey(day))
                                            ? TextDecoration.lineThrough
                                            : null)),
                                Text(_category(s, r.category),
                                    style: TextStyle(
                                        color: muted, fontSize: 12)),
                                if (r.note.isNotEmpty)
                                  Text(r.note,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(fontSize: 12)),
                              ])),
                          IconButton(
                              tooltip: s.t('Sửa lịch', 'Edit routine'),
                              onPressed: () =>
                                  showRoutineEditor(c, s, record: r),
                              icon: Icon(MamaIcons.edit, size: 20)),
                        ])))),
                section(s.t('Quản lý kế hoạch', 'Manage plans')),
                if (s.routines.isEmpty)
                  infoCard(s.t(
                      'Thêm việc của mẹ và chọn các ngày lặp lại. Thời gian là lịch cá nhân, không phải thông báo tự động.',
                      'Add your own tasks and select repeat days. Times are a personal schedule, not automatic alarms.')),
                ...s.routines.map((r) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: SoftCard(
                        padding: const EdgeInsets.all(12),
                        onTap: () => showRoutineEditor(c, s, record: r),
                        child: Row(children: [
                          Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                  color: rose,
                                  borderRadius: BorderRadius.circular(14)),
                              child: Icon(_categoryIcon(r.category),
                                  color: coral)),
                          const SizedBox(width: 10),
                          Expanded(
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                Text(r.title,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w800)),
                                Text(
                                    '${routineTime(r.minuteOfDay)} · ${r.weekdays.length == 7 ? s.t('Mỗi ngày', 'Every day') : (r.weekdays.toList()..sort()).map((i) => (s.english ? _daysEn : _daysVi)[i - 1]).join(' · ')}',
                                    style: TextStyle(
                                        color: muted, fontSize: 12)),
                                Text(
                                    s.t('${r.completedDays.length} ngày đã đánh dấu',
                                        '${r.completedDays.length} days marked'),
                                    style: TextStyle(
                                        color: purple,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700)),
                              ])),
                          IconButton(
                              tooltip: s.t('Xóa lịch', 'Delete routine'),
                              onPressed: () async {
                                final confirm = await showMamaConfirm(c,
                                    title: s.t('Xóa kế hoạch này?',
                                        'Delete this plan?'),
                                    message: s.t(
                                        'Lịch và lịch sử đánh dấu của mục này sẽ bị xóa.',
                                        'The plan and all its checkmarks will be deleted.'),
                                    subject: r.title,
                                    art: Clay.checklist,
                                    cancel: s.t('Hủy', 'Cancel'),
                                    confirm: s.t('Xóa', 'Delete'));
                                if (confirm == true)
                                  await s.removeRoutine(r.id);
                              },
                              icon: Icon(MamaIcons.delete,
                                  color: coral, size: 20))
                        ])))),
              ]),
          bottomNavigationBar: SafeArea(
              child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 8, 18, 14),
                  child: PrimaryAction(
                      onPressed: () => showRoutineEditor(c, s, initial: day),
                      icon: MamaIcons.add,
                      label: s.t('Thêm lịch', 'Add plan')))),
        );
      });
}

Future<void> showRoutineEditor(BuildContext c, MamaState s,
    {RoutineRecord? record, DateTime? initial}) async {
  final title = TextEditingController(text: record?.title ?? '');
  final note = TextEditingController(text: record?.note ?? '');
  final form = GlobalKey<FormState>();
  String category = record?.category ?? 'personal';
  Set<int> days = Set.of(record?.weekdays ?? [1, 2, 3, 4, 5, 6, 7]);
  final start = DateTime.tryParse(record?.startDay ?? '') ??
      dayOnly(initial ?? DateTime.now());
  int minute = record?.minuteOfDay ?? 480;
  bool busy = false;
  await showMamaSheet<void>(c,
      builder: (ctx) => StatefulBuilder(
          builder: (ctx, set) => MamaSheet(
              title: record == null
                  ? s.t('Tạo lịch cá nhân', 'Create a plan')
                  : s.t('Sửa lịch cá nhân', 'Edit plan'),
              subtitle: s.t(
                  'Chọn giờ và ngày lặp lại', 'Choose a time and repeat days'),
              art: Clay.activity,
              action: s.t('Lưu lịch', 'Save plan'),
              busy: busy,
              onSubmit: () async {
                if (!form.currentState!.validate() || days.isEmpty) return;
                set(() => busy = true);
                await s.putRoutine(RoutineRecord(
                    id: record?.id ?? s.newId(),
                    title: title.text.trim(),
                    category: category,
                    startDay: dayKey(start),
                    minuteOfDay: minute,
                    weekdays: days.toList()..sort(),
                    note: note.text.trim(),
                    completedDays: record?.completedDays ?? const {}));
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: Form(
                  key: form,
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextFormField(
                            controller: title,
                            maxLength: 100,
                            decoration: sheetInput(
                                s.t('Tên việc', 'Task name'), MamaIcons.edit),
                            validator: (v) => (v ?? '').trim().isEmpty
                                ? s.t('Nhập tên việc', 'Enter a task name')
                                : null),
                        SheetLabel(s.t('Loại lịch', 'Category')),
                        Wrap(
                            spacing: 7,
                            runSpacing: 7,
                            children: _categories
                                .map((v) => SheetChoice(
                                    label: _category(s, v),
                                    icon: _categoryIcon(v),
                                    selected: category == v,
                                    onTap: () => set(() => category = v)))
                                .toList()),
                        const SizedBox(height: 14),
                        SheetPicker(
                            label: s.t('Giờ dự kiến', 'Planned time'),
                            value: routineTime(minute),
                            icon: MamaIcons.clock,
                            onTap: () async {
                              final t = await showMamaTimePicker(
                                  context: ctx,
                                  initialTime: TimeOfDay(
                                      hour: minute ~/ 60, minute: minute % 60),
                                  english: s.english);
                              if (t != null && ctx.mounted)
                                set(() => minute = t.hour * 60 + t.minute);
                            }),
                        const SizedBox(height: 14),
                        SheetLabel(s.t('Lặp lại vào', 'Repeat on')),
                        Wrap(
                            spacing: 5,
                            runSpacing: 5,
                            children: List.generate(
                                7,
                                (i) => FilterChip(
                                    label: Text(
                                        (s.english ? _daysEn : _daysVi)[i]),
                                    selected: days.contains(i + 1),
                                    onSelected: (v) => set(() {
                                          if (v) {
                                            days.add(i + 1);
                                          } else if (days.length > 1) {
                                            days.remove(i + 1);
                                          }
                                        })))),
                        const SizedBox(height: 8),
                        Text(
                            s.t('Bắt đầu: ${fmtDate(start)}',
                                'Starts: ${fmtDate(start)}'),
                            style: TextStyle(color: muted, fontSize: 12)),
                        const SizedBox(height: 14),
                        TextFormField(
                            controller: note,
                            maxLength: 300,
                            maxLines: 2,
                            decoration: sheetInput(
                                s.t('Ghi chú của mẹ', 'Your note'),
                                MamaIcons.note)),
                        if (category == 'medication')
                          infoCard(s.t(
                              'Chỉ ghi lịch theo hướng dẫn đã có của nhân viên y tế. App không tư vấn thuốc hoặc liều dùng.',
                              'Record only the schedule already given by your healthcare team. The app does not advise medicines or doses.')),
                        const SizedBox(height: 6),
                        Text(
                            s.t('Sẽ nhắc theo giờ đã đặt nếu bật Nhắc nhở trong Cài đặt thông báo.',
                                'Alerts follow your planned time when Reminders are enabled in Notification settings.'),
                            style: TextStyle(color: muted, fontSize: 12)),
                      ])))));
  title.dispose();
  note.dispose();
}
