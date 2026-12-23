import '../ads.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../state.dart';
import '../theme.dart';
import '../sheets.dart';
import '../mama_dialogs.dart';
import '../date_pickers.dart';
import 'care.dart';
import 'routines.dart';
import 'postpartum.dart';
import 'tools.dart' show showWeightEditor;
import 'extras.dart' show showMedicalEditor;

const logTypes = ['diary', 'medication', 'note'];
String typeLabel(MamaState s, String type) => switch (type) {
      'appointment' => s.t('Lịch hẹn', 'Appointment'),
      'scan' => s.t('Siêu âm', 'Ultrasound'),
      'test' => s.t('Xét nghiệm', 'Test result'),
      'medication' => s.t('Thuốc', 'Medication'),
      'weight' => s.t('Cân nặng', 'Weight'),
      'note' => s.t('Ghi chú', 'Note'),
      _ => s.t('Nhật ký', 'Diary'),
    };
IconData typeIcon(String type) => switch (type) {
      'appointment' => MamaIcons.calendarCheck,
      'scan' => MamaIcons.ultrasound,
      'test' => MamaIcons.labTest,
      'medication' => MamaIcons.medication,
      'weight' => MamaIcons.weight,
      'note' => MamaIcons.note,
      _ => MamaIcons.diary,
    };
Color typeTint(String type) => switch (type) {
      'appointment' => lavender,
      'scan' => rose,
      'test' => mint,
      'medication' => mint,
      'weight' => peach,
      'note' => peach,
      _ => rose,
    };

class CalendarScreen extends StatefulWidget {
  final MamaState state;
  const CalendarScreen({super.key, required this.state});
  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime selected = dayOnly(DateTime.now());
  DateTime month = DateTime(DateTime.now().year, DateTime.now().month);
  void move(int step) =>
      setState(() => month = DateTime(month.year, month.month + step));
  void today() => setState(() {
        selected = dayOnly(DateTime.now());
        month = DateTime(selected.year, selected.month);
      });
  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final first = DateTime(month.year, month.month, 1);
    final start = DateTime(first.year, first.month, 1 - (first.weekday - 1));
    final days = List.generate(
      42,
      (i) => DateTime(start.year, start.month, start.day + i),
    );
    final entries = s.logsOn(selected);
    final weekdays = !s.language.hasOriginalContent
        ? List.generate(
            7,
            (i) =>
                DateFormat.E(s.language.code).format(DateTime(2024, 1, 1 + i)))
        : s.english
            ? ['M', 'T', 'W', 'T', 'F', 'S', 'S']
            : ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                s.isPostpartum
                    ? s.t('Lịch mẹ & bé', 'Mom & baby calendar')
                    : s.t('Lịch thai kỳ', 'Pregnancy calendar'),
                style: const TextStyle(
                  fontSize: 27,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -.8,
                ),
              ),
            ),
            TextButton(onPressed: today, child: Text(s.t('Hôm nay', 'Today'))),
            IconButton.filledTonal(
                tooltip: s.t('Tìm trong nhật ký', 'Search journal'),
                onPressed: () =>
                    openPage(context, JournalSearchScreen(state: s)),
                icon: Icon(MamaIcons.search)),
          ],
        ),
        const SizedBox(height: 12),
        SoftCard(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Row(
                children: [
                  IconButton(
                    tooltip: s.t('Tháng trước', 'Previous month'),
                    onPressed: () => move(-1),
                    icon: Icon(MamaIcons.chevronLeft),
                  ),
                  Expanded(
                    child: Text(
                      MaterialLocalizations.of(context).formatMonthYear(month),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 18,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: s.t('Tháng sau', 'Next month'),
                    onPressed: () => move(1),
                    icon: Icon(MamaIcons.chevronRight),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: weekdays
                    .map(
                      (d) => Expanded(
                        child: Center(
                          child: Text(
                            d,
                            style: TextStyle(
                              color: muted,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 6),
              GestureDetector(
                onHorizontalDragEnd: (e) {
                  final v = e.primaryVelocity ?? 0;
                  if (v.abs() > 200) move(v > 0 ? -1 : 1);
                },
                child: GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: 42,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 7,
                    childAspectRatio: .90,
                  ),
                  itemBuilder: (c, i) {
                    final d = days[i], key = dayKey(days[i]);
                    final active = key == dayKey(selected);
                    final isDue = key ==
                        dayKey(s.isPostpartum
                            ? s.babyProfile!.birthday
                            : s.dueDate!);
                    final isToday = key == dayKey(DateTime.now());
                    final hasLog = s.logsOn(d).isNotEmpty ||
                        s.dailyOn(d).hasData ||
                        (s.isPostpartum &&
                            s.babyCareLogs.any((e) => dayKey(e.time) == key)) ||
                        s.completedRoutinesOn(d) > 0;
                    final outside = d.month != month.month;
                    return Semantics(
                      label:
                          '${fmtDate(d)}${isDue ? ', ${(s.isPostpartum ? s.t('ngày sinh', 'birth date') : s.t('dự sinh', 'due date'))}' : ''}',
                      selected: active,
                      button: true,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(15),
                        onTap: () => setState(() {
                          selected = d;
                          month = DateTime(d.year, d.month);
                        }),
                        child: Container(
                          margin: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            color: active
                                ? null
                                : isDue
                                    ? lavender
                                    : isToday
                                        ? rose
                                        : Colors.transparent,
                            gradient: active ? pinkGradient : null,
                            borderRadius: BorderRadius.circular(14),
                            border: isDue
                                ? Border.all(color: coral, width: 1.3)
                                : active
                                    ? Border.all(
                                        color: Colors.white.withAlpha(150))
                                    : null,
                            boxShadow: active
                                ? [
                                    BoxShadow(
                                        color: MamaPalette.current.accent.withAlpha(0x33),
                                        blurRadius: 5,
                                        offset: Offset(0, 2)),
                                  ]
                                : null,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                '${d.day}',
                                style: TextStyle(
                                  fontWeight: active || isToday || isDue
                                      ? FontWeight.w800
                                      : FontWeight.w500,
                                  color: active
                                      ? Colors.white
                                      : outside
                                          ? muted.withOpacity(.48)
                                          : ink,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Container(
                                width: 5,
                                height: 5,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: hasLog
                                      ? (active ? Colors.white : purple)
                                      : Colors.transparent,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 12,
                runSpacing: 8,
                children: [
                  _legend(coral, s.t('Đã chọn', 'Selected')),
                  _legend(
                      lavender,
                      s.isPostpartum
                          ? s.t('Ngày sinh', 'Birth date')
                          : s.t('Dự sinh', 'Due date')),
                  _legend(rose, s.t('Hôm nay', 'Today')),
                  _legend(purple, s.t('Có ghi chép', 'Recorded')),
                ],
              ),
              const SizedBox(height: 7),
            ],
          ),
        ),
        const SizedBox(height: 17),
        SectionTitle(
          fmtDate(selected),
          action: TextButton.icon(
            onPressed: () => showLogEditor(context, s, selected),
            icon: Icon(MamaIcons.add),
            label: Text(s.t('Thêm mục', 'Add entry')),
          ),
        ),
        const SizedBox(height: 9),
        Row(children: [
          Expanded(
              child: OutlinedButton.icon(
                  onPressed: () =>
                      showAppointmentEditor(context, s, initialDate: selected),
                  icon: Icon(MamaIcons.calendarCheck),
                  label: Text(s.t('Thêm lịch hẹn', 'Add appointment')))),
          const SizedBox(width: 8),
          Expanded(
              child: OutlinedButton.icon(
                  onPressed: () => s.isPostpartum &&
                          !dayOnly(selected).isBefore(s.babyProfile!.birthday)
                      ? showBabyCareEditor(context, s, CareLogKind.mood,
                          day: selected.isAfter(DateTime.now())
                              ? DateTime.now()
                              : selected)
                      : openPage(
                          context,
                          DailyHealthScreen(
                              state: s,
                              date: selected.isAfter(DateTime.now())
                                  ? DateTime.now()
                                  : selected)),
                  icon: Icon(MamaIcons.health),
                  label: Text(s.t('Sức khỏe', 'Health'))))
        ]),
        if (s.dailyOn(selected).hasData)
          Padding(
              padding: const EdgeInsets.only(top: 8, bottom: 8),
              child: SoftCard(
                  onTap: () => openPage(
                      context, DailyHealthScreen(state: s, date: selected)),
                  child: Row(children: [
                    Icon(MamaIcons.checkCircle, color: purple),
                    const SizedBox(width: 9),
                    Expanded(
                        child: Text(s.t('Đã ghi nhật ký sức khỏe',
                            'Health check-in recorded'))),
                    Icon(MamaIcons.chevronRight)
                  ]))),
        if (s.routinesOn(selected).isNotEmpty)
          Padding(
              padding: const EdgeInsets.only(top: 8),
              child: SoftCard(
                  onTap: () => openPage(
                      context, RoutinesScreen(state: s, initialDate: selected)),
                  child: Row(children: [
                    Icon(MamaIcons.checklist, color: purple),
                    const SizedBox(width: 9),
                    Expanded(
                        child: Text(s.t(
                            'Lịch chăm sóc: ${s.completedRoutinesOn(selected)}/${s.routinesOn(selected).length}',
                            'Routines: ${s.completedRoutinesOn(selected)}/${s.routinesOn(selected).length}'))),
                    Icon(MamaIcons.chevronRight, color: purple),
                  ]))),
        const SizedBox(height: 9),
        if (s.isPostpartum) BabyDayEntries(state: s, day: selected),
        if (entries.isEmpty)
          SoftCard(
            child: Column(
              children: [
                const ClayArt(Clay.diary, size: 64),
                const SizedBox(height: 12),
                Text(
                  s.t('Chưa có ghi chép', 'No entries yet'),
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 17,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  s.t(
                    'Lưu lịch hẹn hay những khoảnh khắc của mẹ ở đây.',
                    'Save appointments and little moments here.',
                  ),
                  textAlign: TextAlign.center,
                  style: TextStyle(color: muted),
                ),
              ],
            ),
          ),
        ...entries.map(
          (e) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: LogCard(state: s, entry: e),
          ),
        ),
        const SmallNativeAd(AdPlacement.calendar,
            padding: EdgeInsets.only(top: 4, bottom: 10)),
      ],
    );
  }

  Widget _legend(Color color, String label) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 9,
            height: 9,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(label, style: TextStyle(fontSize: 11, color: muted)),
        ],
      );
}

class LogCard extends StatelessWidget {
  final MamaState state;
  final LogEntry entry;
  const LogCard({super.key, required this.state, required this.entry});
  @override
  Widget build(BuildContext context) => SoftCard(
        padding: const EdgeInsets.all(13),
        child: Row(
          children: [
            IconTile(typeIcon(entry.type), typeTint(entry.type)),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    typeLabel(state, entry.type),
                    style: TextStyle(fontSize: 12, color: muted),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    state.logTitle(entry),
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                  if (entry.note.isNotEmpty)
                    Text(
                      entry.note,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: muted),
                    ),
                ],
              ),
            ),
            MamaMoreButton<String>(
              title: state.t('Tùy chọn ghi chép', 'Entry options'),
              subject: state.logTitle(entry),
              close: state.t('Đóng', 'Close'),
              art: clayForIcon(typeIcon(entry.type)) ?? Clay.diary,
              actions: [
                MamaAction('edit', state.t('Sửa', 'Edit'), MamaIcons.edit),
                MamaAction('delete', state.t('Xóa', 'Delete'), MamaIcons.delete,
                    destructive: true),
              ],
              onSelected: (v) async {
                if (v == 'edit') {
                  await showLogEditor(context, state, entry.date, entry: entry);
                } else if (v == 'delete' &&
                    await confirmDelete(context, state,
                        subject: state.logTitle(entry),
                        art: clayForIcon(typeIcon(entry.type)) ?? Clay.diary)) {
                  await state.removeLog(entry.id);
                }
              },
            ),
          ],
        ),
      );
}

Future<bool> confirmDelete(BuildContext context, MamaState s,
        {String? subject, Clay art = Clay.diary}) =>
    showMamaConfirm(context,
        title: s.t('Xóa mục này?', 'Delete this item?'),
        message: s.t('Thao tác này không thể hoàn tác.',
            'This action cannot be undone.'),
        cancel: s.t('Hủy', 'Cancel'),
        confirm: s.t('Xóa', 'Delete'),
        art: art,
        subject: subject);

Future<void> showLogEditor(BuildContext context, MamaState s, DateTime date,
    {LogEntry? entry}) async {
  if (entry?.type == 'appointment') {
    await showAppointmentEditor(context, s, entry: entry);
    return;
  }
  if (entry?.type == 'scan' || entry?.type == 'test') {
    await showMedicalEditor(context, s, entry: entry);
    return;
  }
  if (entry?.type == 'weight') {
    await showWeightEditor(context, s, entry: entry);
    return;
  }
  final title = TextEditingController(text: entry?.title ?? '');
  final note = TextEditingController(text: entry?.note ?? '');
  String type = entry?.type ?? 'diary';
  DateTime selected = dayOnly(date);
  final form = GlobalKey<FormState>();
  bool busy = false;
  await showMamaSheet<void>(context,
      builder: (c) => StatefulBuilder(
            builder: (c, set) => MamaSheet(
              title: entry == null
                  ? s.t('Ghi chép mới', 'New entry')
                  : s.t('Sửa ghi chép', 'Edit entry'),
              subtitle: s.t('Lưu lại một khoảnh khắc của mẹ',
                  'Keep a moment from your journey'),
              art: type == 'medication'
                  ? Clay.medication
                  : type == 'note'
                      ? Clay.note
                      : Clay.diary,
              action: s.t('Lưu ghi chép', 'Save entry'),
              busy: busy,
              onSubmit: () async {
                if (!form.currentState!.validate()) return;
                set(() => busy = true);
                await s.upsertLog(LogEntry(
                    id: entry?.id ?? s.newId(),
                    type: type,
                    title: title.text.trim(),
                    note: note.text.trim(),
                    date: selected));
                if (c.mounted) Navigator.pop(c);
              },
              child: Form(
                  key: form,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SheetLabel(s.t('Loại ghi chép', 'Entry type')),
                      Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: logTypes
                              .map((e) => SheetChoice(
                                  label: typeLabel(s, e),
                                  icon: typeIcon(e),
                                  selected: type == e,
                                  onTap: () => set(() => type = e)))
                              .toList()),
                      const SizedBox(height: 15),
                      SheetPicker(
                          label: s.t('Ngày ghi nhận', 'Date'),
                          value: fmtDate(selected),
                          icon: MamaIcons.calendar,
                          onTap: () async {
                            final result = await showMamaDatePicker(
                                context: c,
                                english: s.english,
                                title: s.t('Ngày ghi nhận', 'Entry date'),
                                initialDate: selected,
                                firstDate: DateTime(1900),
                                lastDate: DateTime(2100));
                            if (result != null && c.mounted)
                              set(() => selected = result);
                          }),
                      const SizedBox(height: 14),
                      TextFormField(
                          controller: title,
                          maxLength: 120,
                          textCapitalization: TextCapitalization.sentences,
                          decoration: sheetInput(
                              s.t('Tiêu đề', 'Title'), MamaIcons.edit,
                              hint: s.t('Hôm nay có gì đặc biệt?',
                                  'What was special today?')),
                          validator: (v) => v == null || v.trim().isEmpty
                              ? s.t('Nhập tiêu đề', 'Enter a title')
                              : null),
                      TextFormField(
                          controller: note,
                          maxLines: 4,
                          maxLength: 1000,
                          textCapitalization: TextCapitalization.sentences,
                          decoration: sheetInput(
                              s.t('Ghi chú', 'Notes'), MamaIcons.note)),
                    ],
                  )),
            ),
          ));
  title.dispose();
  note.dispose();
}

class JournalSearchScreen extends StatefulWidget {
  final MamaState state;
  const JournalSearchScreen({super.key, required this.state});
  @override
  State<JournalSearchScreen> createState() => _JournalSearchState();
}

class _JournalSearchState extends State<JournalSearchScreen> {
  String query = '', type = 'all';
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
      animation: widget.state,
      builder: (c, _) {
        final s = widget.state;
        final entries = s.logs
            .where((e) =>
                (type == 'all' || e.type == type) &&
                ('${s.logTitle(e)} ${e.title} ${e.note} ${e.location}')
                    .toLowerCase()
                    .contains(query))
            .toList()
          ..sort((a, b) => b.date.compareTo(a.date));
        return Scaffold(
            appBar: MamaAppBar(
                title: Text(s.t('Tìm trong nhật ký', 'Search journal'))),
            body: ListView(padding: const EdgeInsets.all(18), children: [
              TextField(
                  onChanged: (v) =>
                      setState(() => query = v.toLowerCase().trim()),
                  decoration: InputDecoration(
                      hintText: s.t('Tìm tên, ghi chú, nơi khám',
                          'Search title, note, location'),
                      prefixIcon: Icon(MamaIcons.search))),
              const SizedBox(height: 10),
              SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                      children: [
                    'all',
                    'diary',
                    'appointment',
                    'medication',
                    'scan',
                    'test',
                    'weight',
                    'note'
                  ]
                          .map((v) => Padding(
                              padding: const EdgeInsets.only(right: 5),
                              child: ChoiceChip(
                                  label: Text(v == 'all'
                                      ? s.t('Tất cả', 'All')
                                      : typeLabel(s, v)),
                                  selected: type == v,
                                  onSelected: (_) => setState(() => type = v))))
                          .toList())),
              const SizedBox(height: 10),
              Text(s.t('${entries.length} bản ghi', '${entries.length} entries'),
                  style: TextStyle(color: muted)),
              if (entries.isEmpty)
                emptyCard(
                    s.t('Không tìm thấy ghi chép.', 'No matching entries.')),
              ...entries.map((e) => Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(fmtDate(e.date),
                            style: TextStyle(color: muted, fontSize: 12)),
                        const SizedBox(height: 4),
                        LogCard(state: s, entry: e)
                      ]))),
            ]));
      });
}
