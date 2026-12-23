import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../state.dart';
import '../theme.dart';
import '../sheets.dart';
import '../mama_dialogs.dart';
import 'calendar.dart';
import 'photos.dart';
import 'care.dart';
import 'tools.dart' show showWeightEditor, KickScreen, ContractionsScreen;

class MedicalRecordsScreen extends StatefulWidget {
  final MamaState state;
  const MedicalRecordsScreen({super.key, required this.state});
  @override
  State<MedicalRecordsScreen> createState() => _MedicalRecordsState();
}

class _MedicalRecordsState extends State<MedicalRecordsScreen> {
  String filter = 'all';
  final search = TextEditingController();
  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
      animation: widget.state,
      builder: (c, _) {
        final s = widget.state;
        final records = s.logs
            .where((e) => e.type == 'scan' || e.type == 'test')
            .toList()
          ..sort((a, b) => b.date.compareTo(a.date));
        final q = search.text.toLowerCase().trim();
        final items = records
            .where((e) =>
                (filter == 'all' || filter == e.type) &&
                ('${e.title} ${e.note} ${e.location}')
                    .toLowerCase()
                    .contains(q))
            .toList();
        return Scaffold(
          appBar:
              MamaAppBar(title: Text(s.t('Hồ sơ thai kỳ', 'Medical records'))),
          body: ListView(
              padding: const EdgeInsets.fromLTRB(18, 6, 18, 24),
              children: [
                SoftCard(
                    color: rose,
                    child: Row(children: [
                      const ClayArt(Clay.medicalRecords, size: 90),
                      const SizedBox(width: 14),
                      Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                            Text(s.t('Kết quả khám thai', 'Scans & tests'),
                                style: const TextStyle(
                                    fontSize: 20, fontWeight: FontWeight.w900)),
                            const SizedBox(height: 4),
                            Text(
                                s.t('${records.length} hồ sơ đã lưu',
                                    '${records.length} saved records'),
                                style: TextStyle(color: muted)),
                          ]))
                    ])),
                const SizedBox(height: 15),
                PrimaryAction(
                    label: s.t('Thêm hồ sơ', 'Add record'),
                    icon: MamaIcons.add,
                    onPressed: () => showMedicalEditor(c, s)),
                const SizedBox(height: 14),
                TextField(
                    controller: search,
                    onChanged: (_) => setState(() {}),
                    decoration: sheetInput(
                        s.t('Tìm hồ sơ', 'Search records'), MamaIcons.search)),
                const SizedBox(height: 10),
                Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: {
                      'all': s.t('Tất cả', 'All'),
                      'scan': s.t('Siêu âm', 'Ultrasound'),
                      'test': s.t('Xét nghiệm', 'Lab tests')
                    }
                        .entries
                        .map((e) => SheetChoice(
                            label: e.value,
                            selected: filter == e.key,
                            onTap: () => setState(() => filter = e.key)))
                        .toList()),
                const SizedBox(height: 14),
                if (items.isEmpty)
                  emptyCard(
                      s.t('Chưa có hồ sơ phù hợp.', 'No matching records.')),
                ...items.map((e) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: SoftCard(
                      onTap: () => showMedicalEditor(c, s, entry: e),
                      child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            IconTile(typeIcon(e.type), typeTint(e.type),
                                size: 48),
                            const SizedBox(width: 12),
                            Expanded(
                                child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                  Text(e.title,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 16)),
                                  Text(
                                      '${typeLabel(s, e.type)} · ${fmtDate(e.date)}',
                                      style: TextStyle(
                                          fontSize: 12, color: muted)),
                                  if (e.location.isNotEmpty)
                                    Text(e.location,
                                        style: const TextStyle(fontSize: 13)),
                                  if (e.note.isNotEmpty)
                                    Padding(
                                        padding: const EdgeInsets.only(top: 6),
                                        child: Text(e.note,
                                            maxLines: 3,
                                            overflow: TextOverflow.ellipsis)),
                                ])),
                            MamaMoreButton<String>(
                                title: s.t('Tùy chọn hồ sơ', 'Record options'),
                                subject: e.title,
                                close: s.t('Đóng', 'Close'),
                                art: Clay.medicalRecords,
                                actions: [
                                  MamaAction('edit', s.t('Sửa', 'Edit'),
                                      MamaIcons.edit),
                                  MamaAction('copy', s.t('Sao chép', 'Copy'),
                                      MamaIcons.copy),
                                  MamaAction('delete', s.t('Xóa', 'Delete'),
                                      MamaIcons.delete,
                                      destructive: true),
                                ],
                                onSelected: (v) async {
                                  if (v == 'edit') {
                                    await showMedicalEditor(c, s, entry: e);
                                  }
                                  if (v == 'copy') {
                                    await Clipboard.setData(ClipboardData(
                                        text:
                                            '${e.title}\n${fmtDate(e.date)}\n${e.location}\n${e.note}'));
                                    if (c.mounted)
                                      toast(c, s.t('Đã sao chép', 'Copied'));
                                  }
                                  if (v == 'delete' &&
                                      await confirmDelete(c, s,
                                          subject: e.title,
                                          art: Clay.medicalRecords)) {
                                    await s.removeLog(e.id);
                                  }
                                }),
                          ]),
                    ))),
                const SizedBox(height: 8),
                infoCard(s.t(
                    'Ghi lại kết quả do cơ sở y tế cung cấp. Ứng dụng không đọc hay diễn giải kết quả xét nghiệm.',
                    'Record results provided by your clinician. The app does not interpret tests.')),
              ]),
        );
      });
}

Future<void> showMedicalEditor(BuildContext c, MamaState s,
    {LogEntry? entry}) async {
  final title = TextEditingController(text: entry?.title ?? '');
  final location = TextEditingController(text: entry?.location ?? '');
  final note = TextEditingController(text: entry?.note ?? '');
  final form = GlobalKey<FormState>();
  DateTime date = entry?.date ?? DateTime.now();
  String type = entry?.type ?? 'scan';
  bool busy = false;
  await showMamaSheet<void>(c,
      builder: (ctx) => StatefulBuilder(
          builder: (ctx, set) => MamaSheet(
                title: entry == null
                    ? s.t('Thêm hồ sơ', 'Add record')
                    : s.t('Sửa hồ sơ', 'Edit record'),
                subtitle: s.t('Lưu kết quả khám và thông tin của bé',
                    'Save visit results and notes'),
                action: s.t('Lưu hồ sơ', 'Save record'),
                art: type == 'scan' ? Clay.ultrasound : Clay.labTest,
                busy: busy,
                onSubmit: () async {
                  if (!form.currentState!.validate()) return;
                  set(() => busy = true);
                  await s.upsertLog(LogEntry(
                      id: entry?.id ?? s.newId(),
                      type: type,
                      title: title.text.trim(),
                      note: note.text.trim(),
                      location: location.text.trim(),
                      date: date));
                  if (ctx.mounted) Navigator.pop(ctx);
                },
                child: Form(
                    key: form,
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SheetLabel(s.t('Loại hồ sơ', 'Record type')),
                          Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: ['scan', 'test']
                                  .map((v) => SheetChoice(
                                      label: typeLabel(s, v),
                                      icon: typeIcon(v),
                                      selected: type == v,
                                      onTap: () => set(() => type = v)))
                                  .toList()),
                          const SizedBox(height: 14),
                          SheetPicker(
                              label: s.t('Ngày khám', 'Visit date'),
                              value: fmtDate(date),
                              icon: MamaIcons.calendar,
                              onTap: () async {
                                final d = await pickDay(ctx, dayOnly(date),
                                    english: s.english);
                                if (d != null && ctx.mounted)
                                  set(() => date = d);
                              }),
                          const SizedBox(height: 14),
                          TextFormField(
                              controller: title,
                              maxLength: 120,
                              decoration: sheetInput(
                                  s.t('Tên hồ sơ', 'Record title'),
                                  MamaIcons.edit,
                                  hint: type == 'scan'
                                      ? s.t('Ví dụ: Siêu âm lần 2',
                                          'e.g. Second ultrasound')
                                      : s.t('Ví dụ: Kết quả xét nghiệm',
                                          'e.g. Lab result')),
                              validator: (v) => (v ?? '').trim().isEmpty
                                  ? s.t(
                                      'Nhập tên hồ sơ', 'Enter a record title')
                                  : null),
                          TextField(
                              controller: location,
                              maxLength: 160,
                              decoration: sheetInput(
                                  s.t('Cơ sở y tế', 'Clinic'), MamaIcons.pin)),
                          TextField(
                              controller: note,
                              maxLength: 2000,
                              minLines: 3,
                              maxLines: 6,
                              decoration: sheetInput(
                                  s.t('Kết quả / ghi chú bác sĩ',
                                      'Results / clinician notes'),
                                  MamaIcons.note)),
                        ])),
              )));
  title.dispose();
  location.dispose();
  note.dispose();
}

const expenseCurrencies = ['VND', 'USD', 'EUR', 'GBP', 'INR', 'JPY'];
String currencyName(MamaState s, String code) => switch (code) {
      'VND' => s.t('Đồng Việt Nam', 'Vietnamese dong'),
      'USD' => s.t('Đô la Mỹ', 'US dollar'),
      'EUR' => s.t('Euro', 'Euro'),
      'GBP' => s.t('Bảng Anh', 'British pound'),
      'INR' => s.t('Rupee Ấn Độ', 'Indian rupee'),
      'JPY' => s.t('Yên Nhật', 'Japanese yen'),
      _ => code,
    };

Future<String?> showCurrencyPicker(
        BuildContext context, MamaState s, String initial) =>
    showMamaOptions<String>(
      context,
      title: s.t('Đơn vị tiền tệ', 'Currency'),
      subtitle: s.t('Chọn đơn vị hiển thị, không tự quy đổi số tiền.',
          'Choose the currency; amounts are not converted.'),
      art: Clay.expenses,
      apply: s.t('Áp dụng', 'Apply'),
      initial: initial,
      options: [
        for (final code in expenseCurrencies)
          MamaOption(code, code,
              detail: currencyName(s, code), icon: MamaIcons.expenses)
      ],
    );

bool wholeCurrency(String currency) => currency == 'VND' || currency == 'JPY';
int? parseExpenseAmount(String text, String currency) {
  final t = text.trim().replaceAll(',', '.');
  if (!RegExp(r'^\d+(\.\d{1,2})?$').hasMatch(t)) return null;
  final parts = t.split('.');
  if (wholeCurrency(currency) && parts.length != 1) return null;
  final major = int.tryParse(parts.first);
  if (major == null || major > 999999999999) return null;
  final minor = wholeCurrency(currency)
      ? major
      : major * 100 +
          (parts.length == 2 ? int.parse(parts[1].padRight(2, '0')) : 0);
  return minor > 0 ? minor : null;
}

String expenseAmount(int amount, String currency) {
  final major = wholeCurrency(currency) ? amount : amount ~/ 100;
  final grouped = major
      .toString()
      .replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');
  return wholeCurrency(currency)
      ? '$grouped $currency'
      : '$grouped.${(amount % 100).toString().padLeft(2, '0')} $currency';
}

Map<String, String> expenseCategories(MamaState s) => {
      'care': s.t('Khám thai', 'Prenatal care'),
      'baby': s.t('Đồ cho bé', 'Baby items'),
      'mom': s.t('Đồ cho mẹ', 'Mama items'),
      'travel': s.t('Đi lại', 'Travel'),
      'other': s.t('Khác', 'Other')
    };

class ExpensesScreen extends StatefulWidget {
  final MamaState state;
  const ExpensesScreen({super.key, required this.state});
  @override
  State<ExpensesScreen> createState() => _ExpensesState();
}

class _ExpensesState extends State<ExpensesScreen> {
  String currency = 'VND', filter = 'all';
  DateTime month = DateTime(DateTime.now().year, DateTime.now().month);
  bool allTime = false;
  @override
  void initState() {
    super.initState();
    currency = widget.state.expenses.isNotEmpty
        ? widget.state.expenses.last.currency
        : (widget.state.english ? 'USD' : 'VND');
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
      animation: widget.state,
      builder: (c, _) {
        final s = widget.state, cats = expenseCategories(s);
        final records = s.expenses
            .where((e) =>
                e.currency == currency &&
                (allTime ||
                    (e.date.year == month.year && e.date.month == month.month)))
            .toList()
          ..sort((a, b) => b.date.compareTo(a.date));
        final total = records.fold<int>(0, (sum, e) => sum + e.minorUnits);
        final shown = records
            .where((e) => filter == 'all' || e.category == filter)
            .toList();
        return Scaffold(
            appBar: MamaAppBar(
                title: Text(s.t('Chi phí thai kỳ', 'Pregnancy expenses'))),
            body: ListView(
                padding: const EdgeInsets.fromLTRB(18, 6, 18, 26),
                children: [
                  SoftCard(
                      color: lavender,
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(children: [
                              const ClayArt(Clay.expenses, size: 62),
                              const SizedBox(width: 12),
                              Expanded(
                                  child: Text(
                                      s.t('Tổng chi tiêu', 'Total spending'),
                                      style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w900))),
                              MamaSelectTrigger(
                                  label: s.t('Đơn vị tiền tệ', 'Currency'),
                                  value: currency,
                                  onTap: () async {
                                    final v = await showCurrencyPicker(
                                        c, s, currency);
                                    if (v != null && mounted)
                                      setState(() => currency = v);
                                  }),
                            ]),
                            Text(expenseAmount(total, currency),
                                style: TextStyle(
                                    fontSize: 29,
                                    fontWeight: FontWeight.w900,
                                    color: purple),
                                maxLines: 2),
                            const SizedBox(height: 4),
                            Text(
                                s.t('${records.length} khoản chi',
                                    '${records.length} expenses'),
                                style: TextStyle(color: muted)),
                            const SizedBox(height: 12),
                            Row(children: [
                              IconButton.filledTonal(
                                  onPressed: allTime
                                      ? null
                                      : () => setState(() => month = DateTime(
                                          month.year, month.month - 1)),
                                  icon: Icon(MamaIcons.chevronLeft)),
                              Expanded(
                                  child: Text(
                                      allTime
                                          ? s.t('Tất cả thời gian', 'All time')
                                          : '${month.month}/${month.year}',
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w800))),
                              IconButton.filledTonal(
                                  onPressed: allTime
                                      ? null
                                      : () => setState(() => month = DateTime(
                                          month.year, month.month + 1)),
                                  icon: Icon(MamaIcons.chevronRight)),
                            ]),
                            Row(children: [
                              Switch(
                                  value: allTime,
                                  onChanged: (v) =>
                                      setState(() => allTime = v)),
                              Text(s.t('Tất cả thời gian', 'All time'))
                            ])
                          ])),
                  const SizedBox(height: 12),
                  PrimaryAction(
                      label: s.t('Thêm khoản chi', 'Add expense'),
                      icon: MamaIcons.add,
                      onPressed: () =>
                          showExpenseEditor(c, s, currency: currency)),
                  section(s.t('Chi theo nhóm', 'By category')),
                  SoftCard(
                      child: Column(
                          children: cats.entries.map((cat) {
                    final n = records
                        .where((e) => e.category == cat.key)
                        .fold<int>(0, (sum, e) => sum + e.minorUnits);
                    return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Column(children: [
                          Row(children: [
                            Expanded(child: Text(cat.value)),
                            Text(expenseAmount(n, currency),
                                style: const TextStyle(
                                    fontSize: 12, fontWeight: FontWeight.w700))
                          ]),
                          const SizedBox(height: 6),
                          LinearProgressIndicator(
                              value: total == 0 ? 0 : n / total,
                              backgroundColor: lavender,
                              color: violet,
                              minHeight: 7,
                              borderRadius: BorderRadius.circular(8))
                        ]));
                  }).toList())),
                  section(s.t('Lịch sử chi tiêu', 'Expense history')),
                  Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: {'all': s.t('Tất cả', 'All'), ...cats}
                          .entries
                          .map((e) => SheetChoice(
                              label: e.value,
                              selected: filter == e.key,
                              onTap: () => setState(() => filter = e.key)))
                          .toList()),
                  const SizedBox(height: 10),
                  if (shown.isEmpty)
                    emptyCard(s.t('Chưa có khoản chi trong bộ lọc.',
                        'No expenses in this filter.')),
                  ...shown.map((e) => Padding(
                      padding: const EdgeInsets.only(bottom: 9),
                      child: SoftCard(
                          onTap: () => showExpenseEditor(c, s, entry: e),
                          child: Row(children: [
                            IconTile(MamaIcons.expenses, rose, size: 46),
                            const SizedBox(width: 10),
                            Expanded(
                                child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                  Text(e.title,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w800)),
                                  Text(
                                      '${cats[e.category] ?? e.category} · ${fmtDate(e.date)}',
                                      style: TextStyle(
                                          color: muted, fontSize: 12)),
                                  Text(expenseAmount(e.minorUnits, e.currency),
                                      style: TextStyle(
                                          fontWeight: FontWeight.w900,
                                          color: purple)),
                                  if (e.note.isNotEmpty)
                                    Text(e.note,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis)
                                ])),
                            IconButton(
                                tooltip: s.t('Xóa', 'Delete'),
                                onPressed: () async {
                                  if (await confirmDelete(c, s,
                                      subject: e.title, art: Clay.expenses))
                                    await s.removeExpense(e.id);
                                },
                                icon: Icon(MamaIcons.delete)),
                          ])))),
                  const SizedBox(height: 5),
                  Text(
                      s.t('Mỗi loại tiền được thống kê riêng, không tự quy đổi.',
                          'Currencies are totaled separately, without conversion.'),
                      style: TextStyle(color: muted, fontSize: 12))
                ]));
      });
}

Future<void> showExpenseEditor(BuildContext c, MamaState s,
    {ExpenseRecord? entry, String? currency}) async {
  final cur = entry?.currency ?? currency ?? (s.english ? 'USD' : 'VND');
  String selected = cur, category = entry?.category ?? 'care';
  final initial = entry == null
      ? ''
      : (wholeCurrency(cur)
          ? entry.minorUnits.toString()
          : (entry.minorUnits / 100).toStringAsFixed(2));
  final title = TextEditingController(text: entry?.title ?? ''),
      amount = TextEditingController(text: initial),
      note = TextEditingController(text: entry?.note ?? '');
  DateTime date = entry?.date ?? DateTime.now();
  final form = GlobalKey<FormState>();
  bool busy = false;
  await showMamaSheet<void>(c,
      builder: (ctx) => StatefulBuilder(
          builder: (ctx, set) => MamaSheet(
                title: entry == null
                    ? s.t('Thêm khoản chi', 'Add expense')
                    : s.t('Sửa khoản chi', 'Edit expense'),
                subtitle: s.t('Quản lý chi phí của mẹ và bé',
                    'Track mama and baby spending'),
                art: Clay.expenses,
                action: s.t('Lưu khoản chi', 'Save expense'),
                busy: busy,
                onSubmit: () async {
                  if (!form.currentState!.validate()) return;
                  set(() => busy = true);
                  await s.putExpense(ExpenseRecord(
                      id: entry?.id ?? s.newId(),
                      title: title.text.trim(),
                      category: category,
                      currency: selected,
                      minorUnits: parseExpenseAmount(amount.text, selected)!,
                      date: date,
                      note: note.text.trim()));
                  if (ctx.mounted) Navigator.pop(ctx);
                },
                child: Form(
                    key: form,
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SoftCard(
                              color: lavender,
                              child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    SheetLabel(s.t('Số tiền', 'Amount')),
                                    Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Expanded(
                                              child: TextFormField(
                                                  controller: amount,
                                                  keyboardType:
                                                      const TextInputType
                                                          .numberWithOptions(
                                                          decimal: true),
                                                  style: TextStyle(
                                                      fontSize: 24,
                                                      fontWeight:
                                                          FontWeight.w900,
                                                      color: purple),
                                                  decoration:
                                                      const InputDecoration(
                                                          hintText: '0'),
                                                  validator: (v) =>
                                                      parseExpenseAmount(
                                                                  v ?? '',
                                                                  selected) ==
                                                              null
                                                          ? s.t(
                                                              'Số tiền không hợp lệ',
                                                              'Invalid amount')
                                                          : null)),
                                          const SizedBox(width: 8),
                                          MamaSelectTrigger(
                                              label: s.t(
                                                  'Đơn vị tiền tệ', 'Currency'),
                                              value: selected,
                                              onTap: () async {
                                                final v =
                                                    await showCurrencyPicker(
                                                        ctx, s, selected);
                                                if (v != null && ctx.mounted)
                                                  set(() => selected = v);
                                              }),
                                        ]),
                                  ])),
                          const SizedBox(height: 14),
                          SheetLabel(s.t('Nhóm chi phí', 'Category')),
                          Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: expenseCategories(s)
                                  .entries
                                  .map((e) => SheetChoice(
                                      label: e.value,
                                      selected: category == e.key,
                                      onTap: () => set(() => category = e.key)))
                                  .toList()),
                          const SizedBox(height: 14),
                          TextFormField(
                              controller: title,
                              maxLength: 120,
                              decoration: sheetInput(
                                  s.t('Tên khoản chi', 'Expense name'),
                                  MamaIcons.edit),
                              validator: (v) => (v ?? '').trim().isEmpty
                                  ? s.t('Nhập tên khoản chi',
                                      'Enter an expense name')
                                  : null),
                          SheetPicker(
                              label: s.t('Ngày chi', 'Date'),
                              value: fmtDate(date),
                              icon: MamaIcons.calendar,
                              onTap: () async {
                                final d = await pickDay(ctx, dayOnly(date),
                                    english: s.english);
                                if (d != null && ctx.mounted)
                                  set(() => date = d);
                              }),
                          const SizedBox(height: 14),
                          TextField(
                              controller: note,
                              maxLines: 2,
                              maxLength: 300,
                              decoration: sheetInput(
                                  s.t('Ghi chú', 'Note'), MamaIcons.note)),
                        ])),
              )));
  title.dispose();
  amount.dispose();
  note.dispose();
}

/// Quick capture from Home, with the matching editor opening directly.
Future<void> showQuickCapture(BuildContext c, MamaState s) async {
  final actions = <({String label, Clay art, VoidCallback run})>[
    (
      label: s.t('Nhật ký sức khỏe', 'Health check-in'),
      art: Clay.healthCheck,
      run: () => openPage(c, DailyHealthScreen(state: s))
    ),
    (
      label: s.t('Ghi chép', 'Diary'),
      art: Clay.diary,
      run: () => showLogEditor(c, s, DateTime.now())
    ),
    (
      label: s.t('Lịch khám', 'Appointment'),
      art: Clay.calendar,
      run: () => showAppointmentEditor(c, s)
    ),
    (
      label: s.t('Cân nặng', 'Weight'),
      art: Clay.weight,
      run: () => showWeightEditor(c, s)
    ),
    (
      label: s.t('Huyết áp & mạch', 'Blood pressure'),
      art: Clay.bloodPressure,
      run: () => editVital(c, s)
    ),
    (
      label: s.t('Hồ sơ khám', 'Medical record'),
      art: Clay.medicalRecords,
      run: () => showMedicalEditor(c, s)
    ),
    (
      label: s.t('Chi phí', 'Expense'),
      art: Clay.expenses,
      run: () => showExpenseEditor(c, s)
    ),
    (
      label: s.t('Đếm cú đạp', 'Kick counter'),
      art: Clay.kicks,
      run: () => openPage(c, KickScreen(state: s))
    ),
    (
      label: s.t('Cơn gò', 'Contractions'),
      art: Clay.timer,
      run: () => openPage(c, ContractionsScreen(state: s))
    ),
    (
      label: s.t('Ảnh kỷ niệm', 'Photo memory'),
      art: Clay.photoCamera,
      run: () => showPhotoEditor(c, s)
    ),
  ];
  final i = await showMamaSheet<int>(c,
      builder: (ctx) => MamaSheet(
            title: s.t('Ghi nhanh', 'Quick capture'),
            subtitle: s.t(
                'Mẹ muốn ghi gì hôm nay?', 'What would you like to record?'),
            art: Clay.quickAdd,
            action: s.t('Đóng', 'Close'),
            secondaryAction: true,
            showActionIcon: false,
            onSubmit: () => Navigator.pop(ctx),
            child: LayoutBuilder(
                builder: (context, constraints) => Wrap(
                    spacing: 9,
                    runSpacing: 10,
                    children: List.generate(actions.length, (i) {
                      final a = actions[i];
                      final columns = constraints.maxWidth < 300 ||
                              MediaQuery.textScalerOf(context).scale(12) > 15
                          ? 2
                          : 3;
                      final w =
                          (constraints.maxWidth - 9 * (columns - 1)) / columns;
                      return SizedBox(
                          width: w,
                          child: SoftCard(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 4, vertical: 10),
                              onTap: () => Navigator.pop(ctx, i),
                              child: Column(children: [
                                ClayArt(a.art, size: 52),
                                const SizedBox(height: 5),
                                ConstrainedBox(
                                    constraints:
                                        const BoxConstraints(minHeight: 35),
                                    child: Center(
                                        child: Text(a.label,
                                            textAlign: TextAlign.center,
                                            style: const TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w700),
                                            maxLines: 3,
                                            overflow: TextOverflow.ellipsis)))
                              ])));
                    }))),
          ));
  if (i != null && c.mounted) actions[i].run();
}
