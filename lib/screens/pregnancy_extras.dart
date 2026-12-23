import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../state.dart';
import '../theme.dart';
import '../sheets.dart';
import '../mama_dialogs.dart';
import '../date_pickers.dart';
import '../guide_data.dart' show normalizeGuideSearch;

void _message(BuildContext c, String message) =>
    ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(message)));

Future<void> _saved(BuildContext c, MamaState s, Future<bool> action) async {
  final ok = await action;
  if (c.mounted && !ok) {
    _message(
        c,
        s.t('Không thể lưu dữ liệu. Hãy thử lại.',
            'Could not save data. Try again.'));
  }
}

Future<void> _delete<T extends ExtraRecord>(
    BuildContext c, MamaState s, List<T> list, T record, Clay art) async {
  final yes = await showMamaConfirm(c,
      title: s.t('Xóa mục này?', 'Delete this item?'),
      message:
          s.t('Thao tác này không thể hoàn tác.', 'This cannot be undone.'),
      cancel: s.t('Hủy', 'Cancel'),
      confirm: s.t('Xóa', 'Delete'),
      art: art);
  if (yes && c.mounted) await _saved(c, s, s.deleteExtra(list, record.id));
}

Widget _field(MamaState s, TextEditingController controller, String label,
        {bool required = false,
        int lines = 1,
        int max = 150,
        String? hint,
        TextInputType? keyboard,
        String? Function(String?)? validate}) =>
    Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        decoration:
            InputDecoration(labelText: label, hintText: hint, counterText: ''),
        maxLength: max,
        maxLines: lines,
        keyboardType: keyboard,
        validator: validate ??
            (v) => required && (v ?? '').trim().isEmpty
                ? s.t('Không được để trống', 'Required')
                : null,
      ),
    );

Future<List<String>?> _textEditor(
  BuildContext c,
  MamaState s, {
  required String title,
  required Clay art,
  required List<
          ({
            String label,
            String value,
            bool required,
            int lines,
            int max,
            TextInputType? keyboard
          })>
      fields,
}) async {
  final controllers =
      fields.map((f) => TextEditingController(text: f.value)).toList();
  final form = GlobalKey<FormState>();
  try {
    return await showMamaSheet<List<String>>(c,
        builder: (sheet) => MamaSheet(
              title: title,
              subtitle: s.t('Thông tin của riêng mẹ', 'Your private notes'),
              art: art,
              action: s.t('Lưu', 'Save'),
              onSubmit: () {
                if (form.currentState?.validate() == true) {
                  Navigator.pop(
                      sheet, controllers.map((e) => e.text.trim()).toList());
                }
              },
              child: Form(
                  key: form,
                  child: Column(
                    children: [
                      for (var i = 0; i < fields.length; i++)
                        _field(s, controllers[i], fields[i].label,
                            required: fields[i].required,
                            lines: fields[i].lines,
                            max: fields[i].max,
                            keyboard: fields[i].keyboard),
                    ],
                  )),
            ));
  } finally {
    for (final c in controllers) {
      c.dispose();
    }
  }
}

({
  String label,
  String value,
  bool required,
  int lines,
  int max,
  TextInputType? keyboard
}) _spec(String label, String value,
        {bool required = false,
        int lines = 1,
        int max = 150,
        TextInputType? keyboard}) =>
    (
      label: label,
      value: value,
      required: required,
      lines: lines,
      max: max,
      keyboard: keyboard
    );

class _ExtraPage extends StatelessWidget {
  final String title, detail, action;
  final Clay art;
  final VoidCallback onAdd;
  final List<Widget> children;
  const _ExtraPage(
      {required this.title,
      required this.detail,
      required this.action,
      required this.art,
      required this.onAdd,
      required this.children});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: MamaAppBar(title: Text(title)),
        body: SafeArea(
          child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 22),
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                      gradient: heroGradient,
                      borderRadius: BorderRadius.circular(25),
                      border: Border.all(color: Colors.white)),
                  child: Row(children: [
                    Expanded(
                        child: Text(detail,
                            style: const TextStyle(
                                fontSize: 17,
                                height: 1.3,
                                fontWeight: FontWeight.w700))),
                    const SizedBox(width: 12),
                    ClayArt(art, size: 82),
                  ]),
                ),
                const SizedBox(height: 14),
                ...children,
              ]),
        ),
        bottomNavigationBar: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 12),
              child: PrimaryAction(
                  label: action, icon: MamaIcons.add, onPressed: onAdd),
            )),
      );
}

class _Pills extends StatelessWidget {
  final List<String> labels;
  final int selected;
  final ValueChanged<int> onChanged;
  const _Pills(this.labels, this.selected, this.onChanged);
  @override
  Widget build(BuildContext context) =>
      Wrap(spacing: 7, runSpacing: 5, children: [
        for (int i = 0; i < labels.length; i++)
          ChoiceChip(
            label: Text(labels[i]),
            selected: selected == i,
            onSelected: (_) => onChanged(i),
            selectedColor: lavender,
            showCheckmark: false,
            labelStyle: TextStyle(
                fontWeight: selected == i ? FontWeight.w800 : FontWeight.w500,
                color: selected == i ? purple : ink),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
                side: BorderSide(color: selected == i ? purple : lilacBorder)),
          ),
      ]);
}

class _Empty extends StatelessWidget {
  final Clay art;
  final String title, detail;
  const _Empty(this.art, this.title, this.detail);
  @override
  Widget build(BuildContext context) => SoftCard(
          child: Column(children: [
        ClayArt(art, size: 82),
        const SizedBox(height: 8),
        Text(title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
        const SizedBox(height: 6),
        Text(detail,
            textAlign: TextAlign.center,
            style: TextStyle(color: muted, height: 1.4)),
      ]));
}

Widget _actions(MamaState s, VoidCallback edit, VoidCallback remove) =>
    PopupMenuButton<int>(
      tooltip: s.t('Tùy chọn', 'Options'),
      icon: Icon(MamaIcons.more, color: muted),
      onSelected: (v) => v == 0 ? edit() : remove(),
      itemBuilder: (_) => [
        PopupMenuItem(value: 0, child: Text(s.t('Chỉnh sửa', 'Edit'))),
        PopupMenuItem(
            value: 1,
            child: Text(s.t('Xóa', 'Delete'),
                style: const TextStyle(color: danger))),
      ],
    );

class BabyNamesScreen extends StatefulWidget {
  final MamaState state;
  const BabyNamesScreen({super.key, required this.state});
  @override
  State<BabyNamesScreen> createState() => _BabyNamesScreenState();
}

class _BabyNamesScreenState extends State<BabyNamesScreen> {
  int tab = 0;
  String query = '';
  MamaState get s => widget.state;
  Future<void> edit([BabyNameIdea? item]) async {
    final values = await _textEditor(context, s,
        title: item == null
            ? s.t('Thêm tên bé', 'Add a baby name')
            : s.t('Chỉnh sửa', 'Edit'),
        art: Clay.crib,
        fields: [
          _spec(s.t('Tên bé', 'Baby name'), item?.name ?? '',
              required: true, max: 60),
          _spec(s.t('Ghi chú', 'Note'), item?.note ?? '', lines: 3, max: 300),
        ]);
    if (values == null || !mounted) return;
    await _saved(
        context,
        s,
        s.upsertExtra(s.customBabyNames,
            BabyNameIdea(item?.id ?? s.newId(), values[0], values[1])));
    if (mounted) {
      setState(() {
        tab = 2;
        query = '';
      });
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
      listenable: s,
      builder: (c, _) {
        // Suggestions read A–Z so the letter headers below make sense.
        final ideas = suggestedBabyNames(s.english)
          ..sort((a, b) => normalizeGuideSearch(a.name)
              .compareTo(normalizeGuideSearch(b.name)));
        final all = [...s.customBabyNames, ...ideas];
        final favorites = [...s.customBabyNames, ...allSuggestedBabyNames()]
            .where((e) => s.favoriteBabyNames.contains(e.id))
            .toList();
        final list = (tab == 1
                ? favorites
                : tab == 2
                    ? s.customBabyNames
                    : all)
            .where((e) {
          final plain = query.toLowerCase().trim();
          final folded = normalizeGuideSearch(query);
          return e.name.toLowerCase().contains(plain) ||
              (folded.isNotEmpty &&
                  normalizeGuideSearch(e.name).contains(folded));
        }).toList();
        return _ExtraPage(
            title: s.t('Tên cho bé', 'Baby names'),
            art: Clay.crib,
            detail: s.t('Tìm một cái tên thật đáng yêu cho con.',
                'Find a name to fall in love with.'),
            action: s.t('Thêm tên riêng', 'Add your own name'),
            onAdd: edit,
            children: [
              _Pills([
                s.t('Gợi ý', 'Ideas'),
                s.t('Yêu thích', 'Favorites'),
                s.t('Tên của mẹ', 'My names')
              ], tab, (i) => setState(() => tab = i)),
              const SizedBox(height: 10),
              _NameSearch(
                  key: ValueKey(tab),
                  initial: query,
                  hint: s.t('Tìm tên bé', 'Search names'),
                  onChanged: (v) => setState(() => query = v)),
              const SizedBox(height: 12),
              if (list.isEmpty)
                _Empty(
                    Clay.crib,
                    s.t('Chưa có tên nào', 'No names here yet'),
                    s.t('Thêm tên hoặc chạm trái tim để lưu tên yêu thích.',
                        'Add a name or tap a heart to save a favorite.')),
              for (final (i, item) in list.indexed) ...[
                if (tab == 0 &&
                    query.isEmpty &&
                    !s.customBabyNames.any((e) => e.id == item.id) &&
                    (i == 0 ||
                        s.customBabyNames.any((e) => e.id == list[i - 1].id) ||
                        list[i - 1].name.characters.first.toUpperCase() !=
                            item.name.characters.first.toUpperCase()))
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 6, 4, 6),
                    child: Text(item.name.characters.first.toUpperCase(),
                        key: ValueKey(
                            'name-letter-${item.name.characters.first.toUpperCase()}'),
                        style: TextStyle(
                            color: coral,
                            fontSize: 15,
                            fontWeight: FontWeight.w900)),
                  ),
                Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: SoftCard(
                      padding: const EdgeInsets.fromLTRB(14, 8, 3, 8),
                      child: Row(children: [
                        CircleAvatar(
                            backgroundColor: rose,
                            foregroundColor: coral,
                            child: Text(
                                item.name.isEmpty
                                    ? '?'
                                    : item.name.characters.first.toUpperCase(),
                                style: const TextStyle(
                                    fontWeight: FontWeight.w800))),
                        const SizedBox(width: 12),
                        Expanded(
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                              Text(item.name,
                                  style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800)),
                              if (item.note.isNotEmpty)
                                Text(item.note,
                                    style: TextStyle(color: muted))
                              else if (babyNameMeanings[item.name]
                                  case final m?)
                                Text(s.t(m.$1, m.$2),
                                    key: ValueKey('name-meaning-${item.name}'),
                                    style: TextStyle(
                                        color: muted, fontSize: 13)),
                            ])),
                        IconButton(
                          tooltip: s.favoriteBabyNames.contains(item.id)
                              ? s.t('Bỏ yêu thích', 'Remove favorite')
                              : s.t('Lưu yêu thích', 'Save favorite'),
                          onPressed: () =>
                              _saved(c, s, s.toggleBabyName(item.id)),
                          icon: Icon(
                              s.favoriteBabyNames.contains(item.id)
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_border_rounded,
                              color: coral),
                        ),
                        if (s.customBabyNames.any((e) => e.id == item.id))
                          _actions(
                              s,
                              () => edit(item),
                              () => _delete(
                                  c, s, s.customBabyNames, item, Clay.crib)),
                      ]),
                    )),
              ],
            ]);
      });
}

class _NameSearch extends StatefulWidget {
  final String initial, hint;
  final ValueChanged<String> onChanged;
  const _NameSearch(
      {super.key,
      required this.initial,
      required this.hint,
      required this.onChanged});
  @override
  State<_NameSearch> createState() => _NameSearchState();
}

class _NameSearchState extends State<_NameSearch> {
  late final TextEditingController controller =
      TextEditingController(text: widget.initial);
  @override
  void didUpdateWidget(covariant _NameSearch oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initial != widget.initial &&
        controller.text != widget.initial) {
      controller.text = widget.initial;
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TextField(
      controller: controller,
      onChanged: widget.onChanged,
      decoration: InputDecoration(
          hintText: widget.hint,
          prefixIcon: Icon(MamaIcons.search),
          suffixIcon: IconButton(
              tooltip: MaterialLocalizations.of(context).deleteButtonTooltip,
              onPressed: () {
                controller.clear();
                widget.onChanged('');
              },
              icon: Icon(MamaIcons.close))));
}

class VisitQuestionsScreen extends StatefulWidget {
  final MamaState state;
  const VisitQuestionsScreen({super.key, required this.state});
  @override
  State<VisitQuestionsScreen> createState() => _VisitQuestionsScreenState();
}

class _VisitQuestionsScreenState extends State<VisitQuestionsScreen> {
  int tab = 0;
  MamaState get s => widget.state;
  Future<void> edit([VisitQuestion? item]) async {
    final values = await _textEditor(context, s,
        title: item == null
            ? s.t('Thêm câu hỏi', 'Add a question')
            : s.t('Chỉnh sửa', 'Edit'),
        art: Clay.note,
        fields: [
          _spec(s.t('Câu hỏi cho bác sĩ', 'Question for your doctor'),
              item?.question ?? '',
              required: true, lines: 3, max: 400),
          _spec(s.t('Ghi lại câu trả lời', 'Answer notes'), item?.answer ?? '',
              lines: 4, max: 1200),
        ]);
    if (values == null || !mounted) return;
    await _saved(
        context,
        s,
        s.upsertExtra(
            s.visitQuestions,
            VisitQuestion(item?.id ?? s.newId(), values[0],
                answer: values[1], answered: item?.answered ?? false)));
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
      listenable: s,
      builder: (c, _) {
        final list = s.visitQuestions
            .where((e) => tab == 0 || (tab == 1 ? !e.answered : e.answered))
            .toList();
        final count = s.visitQuestions.where((e) => e.answered).length;
        return _ExtraPage(
            title: s.t('Hỏi bác sĩ', 'Ask your doctor'),
            art: Clay.note,
            detail: s.t('Chuẩn bị câu hỏi trước mỗi lần khám.',
                'Prepare your questions before each visit.'),
            action: s.t('Thêm câu hỏi', 'Add a question'),
            onAdd: edit,
            children: [
              SoftCard(
                  color: lavender,
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(s.t('Đã giải đáp', 'Answered'),
                            style: TextStyle(
                                color: purple, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 4),
                        Text('$count / ${s.visitQuestions.length}',
                            style: const TextStyle(
                                fontSize: 29, fontWeight: FontWeight.w900)),
                        const SizedBox(height: 8),
                        LinearProgressIndicator(
                            value: s.visitQuestions.isEmpty
                                ? 0
                                : count / s.visitQuestions.length,
                            borderRadius: BorderRadius.circular(8),
                            minHeight: 8,
                            backgroundColor: Colors.white,
                            color: purple),
                      ])),
              const SizedBox(height: 9),
              _Pills([
                s.t('Tất cả', 'All'),
                s.t('Chưa hỏi', 'Open'),
                s.t('Đã giải đáp', 'Answered')
              ], tab, (i) => setState(() => tab = i)),
              const SizedBox(height: 10),
              if (list.isEmpty)
                _Empty(
                    Clay.note,
                    s.t('Chưa có câu hỏi', 'No questions yet'),
                    s.t('Ghi những điều mẹ muốn hỏi trong lần khám tới.',
                        'Write down anything you want to discuss at your next visit.')),
              for (final item in list)
                Padding(
                    padding: const EdgeInsets.only(bottom: 9),
                    child: SoftCard(
                        padding: const EdgeInsets.fromLTRB(6, 10, 4, 10),
                        child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Checkbox(
                                  value: item.answered,
                                  semanticLabel: s.t('Đã giải đáp', 'Answered'),
                                  onChanged: (v) => _saved(
                                      c,
                                      s,
                                      s.upsertExtra(
                                          s.visitQuestions,
                                          VisitQuestion(item.id, item.question,
                                              answer: item.answer,
                                              answered: v ?? false)))),
                              Expanded(
                                  child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 8),
                                      child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(item.question,
                                                style: const TextStyle(
                                                    fontWeight: FontWeight.w800,
                                                    fontSize: 16)),
                                            if (item.answer.isNotEmpty) ...[
                                              const SizedBox(height: 7),
                                              Text(item.answer,
                                                  style: TextStyle(
                                                      color: muted,
                                                      height: 1.35))
                                            ],
                                            if (item.answered)
                                              Text(
                                                  s.t('Đã giải đáp',
                                                      'Answered'),
                                                  style: TextStyle(
                                                      color: purple,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      fontSize: 12)),
                                          ]))),
                              _actions(
                                  s,
                                  () => edit(item),
                                  () => _delete(
                                      c, s, s.visitQuestions, item, Clay.note)),
                            ]))),
            ]);
      });
}

String _glucoseText(double value) {
  final text = value.toString();
  return text.endsWith('.0') ? text.substring(0, text.length - 2) : text;
}

String glucoseContextLabel(MamaState s, GlucoseContext value) =>
    switch (value) {
      GlucoseContext.fasting => s.t('Lúc đói', 'Fasting'),
      GlucoseContext.beforeMeal => s.t('Trước ăn', 'Before meal'),
      GlucoseContext.afterMeal => s.t('Sau ăn', 'After meal'),
      GlucoseContext.other => s.t('Khác', 'Other'),
    };

class GlucoseScreen extends StatefulWidget {
  final MamaState state;
  const GlucoseScreen({super.key, required this.state});
  @override
  State<GlucoseScreen> createState() => _GlucoseScreenState();
}

class _GlucoseScreenState extends State<GlucoseScreen> {
  int tab = 0;
  MamaState get s => widget.state;
  Future<void> edit([GlucoseReading? item]) async {
    final value = TextEditingController(text: item?.value.toString() ?? '');
    final note = TextEditingController(text: item?.note ?? '');
    final form = GlobalKey<FormState>();
    var unit = item?.unit ?? (tab == 2 ? GlucoseUnit.mmolL : GlucoseUnit.mgDl);
    var timing = item?.context ?? GlucoseContext.other;
    var time = item?.time ?? DateTime.now();
    try {
      final result = await showMamaSheet<GlucoseReading>(context,
          builder: (sheet) => StatefulBuilder(
              builder: (c, update) => MamaSheet(
                    title: item == null
                        ? s.t('Ghi đường huyết', 'Log glucose')
                        : s.t('Chỉnh sửa', 'Edit'),
                    subtitle: s.t('Nhập số đo từ thiết bị của mẹ',
                        'Enter the reading from your device'),
                    art: Clay.glucoseMeter,
                    action: s.t('Lưu', 'Save'),
                    onSubmit: () {
                      if (form.currentState?.validate() == true) {
                        Navigator.pop(
                            sheet,
                            GlucoseReading(
                                item?.id ?? s.newId(),
                                GlucoseReading.parseValue(value.text)!,
                                unit,
                                timing,
                                time,
                                note.text.trim()));
                      }
                    },
                    child: Form(
                        key: form,
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(s.t('Đơn vị đo', 'Measurement unit'),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w800)),
                              _Pills(
                                  GlucoseUnit.values
                                      .map((e) => e.label)
                                      .toList(),
                                  unit.index,
                                  (i) => update(
                                      () => unit = GlucoseUnit.values[i])),
                              const SizedBox(height: 8),
                              _field(s, value,
                                  '${s.t('Số đo', 'Reading')} (${unit.label})',
                                  required: true,
                                  max: 12,
                                  keyboard:
                                      const TextInputType.numberWithOptions(
                                          decimal: true),
                                  validate: (v) =>
                                      GlucoseReading.parseValue(v ?? '') == null
                                          ? s.t('Nhập số dương hợp lệ',
                                              'Enter a valid positive number')
                                          : null),
                              Text(s.t('Thời điểm đo', 'Measurement context'),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w800)),
                              _Pills(
                                  GlucoseContext.values
                                      .map((e) => glucoseContextLabel(s, e))
                                      .toList(),
                                  timing.index,
                                  (i) => update(
                                      () => timing = GlucoseContext.values[i])),
                              const SizedBox(height: 12),
                              SoftCard(
                                  padding: EdgeInsets.zero,
                                  child: Column(children: [
                                    ListTile(
                                        leading: Icon(MamaIcons.calendar,
                                            color: purple),
                                        title: Text(fmtDate(time)),
                                        trailing:
                                            Icon(MamaIcons.chevronRight),
                                        onTap: () async {
                                          final d = await showMamaDatePicker(
                                              context: c,
                                              initialDate: time,
                                              firstDate: DateTime(1900),
                                              lastDate: DateTime.now(),
                                              english: s.english);
                                          if (d != null && c.mounted) {
                                            update(() => time = DateTime(
                                                d.year,
                                                d.month,
                                                d.day,
                                                time.hour,
                                                time.minute));
                                          }
                                        }),
                                    const Divider(height: 1),
                                    ListTile(
                                        leading: Icon(
                                            MamaIcons.clock,
                                            color: purple),
                                        title: Text(fmtClock(time)),
                                        trailing:
                                            Icon(MamaIcons.chevronRight),
                                        onTap: () async {
                                          final t = await showMamaTimePicker(
                                              context: c,
                                              initialTime:
                                                  TimeOfDay.fromDateTime(time),
                                              english: s.english);
                                          if (t != null && c.mounted) {
                                            update(() => time = DateTime(
                                                time.year,
                                                time.month,
                                                time.day,
                                                t.hour,
                                                t.minute));
                                          }
                                        }),
                                  ])),
                              const SizedBox(height: 12),
                              _field(s, note, s.t('Ghi chú', 'Note'),
                                  lines: 3, max: 400),
                            ])),
                  )));
      if (result != null && mounted) {
        await _saved(context, s, s.upsertExtra(s.glucoseReadings, result));
        if (mounted) setState(() => tab = 0);
      }
    } finally {
      value.dispose();
      note.dispose();
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
      listenable: s,
      builder: (c, _) {
        final list = s.glucoseReadings
            .where((e) => tab == 0 || e.unit == GlucoseUnit.values[tab - 1])
            .toList()
          ..sort((a, b) => b.time.compareTo(a.time));
        final latest = list.isEmpty ? null : list.first;
        return _ExtraPage(
            title: s.t('Đường huyết', 'Blood glucose'),
            art: Clay.glucoseMeter,
            detail: s.t('Lưu số đo và thời điểm đo để trao đổi khi khám.',
                'Keep your readings and their context for your visits.'),
            action: s.t('Ghi số đo', 'Log reading'),
            onAdd: edit,
            children: [
              if (latest != null) ...[
                SoftCard(
                    color: lavender,
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(s.t('Số đo gần nhất', 'Latest reading'),
                              style: TextStyle(
                                  color: purple, fontWeight: FontWeight.w700)),
                          Text(
                              '${_glucoseText(latest.value)} ${latest.unit.label}',
                              style: TextStyle(
                                  fontSize: 30,
                                  fontWeight: FontWeight.w900,
                                  color: purple)),
                          Text(
                              '${glucoseContextLabel(s, latest.context)} · ${fmtDate(latest.time)} ${fmtClock(latest.time)}',
                              style: TextStyle(color: muted)),
                        ])),
                const SizedBox(height: 12),
              ],
              SoftCard(
                  color: peach,
                  padding: const EdgeInsets.all(12),
                  child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(MamaIcons.info,
                            color: purple, size: 19),
                        const SizedBox(width: 9),
                        Expanded(
                            child: Text(
                                s.t('Chỉ ghi lại số đo, không chẩn đoán hoặc hướng dẫn tự điều chỉnh thuốc.',
                                    'For recording only, not diagnosis or medication adjustments.'),
                                style: TextStyle(
                                    color: muted, fontSize: 13, height: 1.4))),
                      ])),
              const SizedBox(height: 15),
              SectionTitle(s.t('Lịch sử số đo', 'Reading history')),
              _Pills([s.t('Tất cả', 'All'), 'mg/dL', 'mmol/L'], tab,
                  (i) => setState(() => tab = i)),
              const SizedBox(height: 8),
              if (list.isEmpty)
                _Empty(
                    Clay.glucoseMeter,
                    s.t('Chưa có số đo', 'No readings yet'),
                    s.t('Chạm nút bên dưới để lưu số đo đầu tiên.',
                        'Tap below to add your first reading.')),
              for (final item in list)
                Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: SoftCard(
                        padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
                        child: Row(children: [
                          const ClayArt(Clay.glucoseMeter, size: 46),
                          const SizedBox(width: 9),
                          Expanded(
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                Text(
                                    '${_glucoseText(item.value)} ${item.unit.label}',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w900,
                                        fontSize: 20)),
                                Text(
                                    '${glucoseContextLabel(s, item.context)} · ${fmtDate(item.time)} · ${fmtClock(item.time)}',
                                    style: TextStyle(
                                        color: muted, fontSize: 12)),
                                if (item.note.isNotEmpty)
                                  Text(item.note,
                                      style: TextStyle(color: muted)),
                              ])),
                          _actions(
                              s,
                              () => edit(item),
                              () => _delete(c, s, s.glucoseReadings, item,
                                  Clay.glucoseMeter)),
                        ]))),
            ]);
      });
}

class CareContactsScreen extends StatelessWidget {
  final MamaState state;
  const CareContactsScreen({super.key, required this.state});
  Future<void> edit(BuildContext c, [CareContact? item]) async {
    final s = state;
    final values = await _textEditor(c, s,
        title: item == null
            ? s.t('Thêm liên hệ', 'Add contact')
            : s.t('Chỉnh sửa', 'Edit'),
        art: Clay.support,
        fields: [
          _spec(s.t('Tên liên hệ', 'Contact name'), item?.name ?? '',
              required: true, max: 80),
          _spec(s.t('Vai trò', 'Role'), item?.role ?? '', max: 80),
          _spec(s.t('Số điện thoại', 'Phone number'), item?.phone ?? '',
              required: true, max: 50, keyboard: TextInputType.phone),
          _spec(s.t('Ghi chú', 'Note'), item?.note ?? '', lines: 3, max: 400),
        ]);
    if (values == null || !c.mounted) return;
    await _saved(
        c,
        s,
        s.upsertExtra(
            s.careContacts,
            CareContact(item?.id ?? s.newId(), values[0], values[1], values[2],
                values[3])));
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
      listenable: state,
      builder: (c, _) {
        final s = state;
        return _ExtraPage(
            title: s.t('Danh bạ chăm sóc', 'Care contacts'),
            art: Clay.support,
            detail: s.t('Lưu liên hệ của bác sĩ, bệnh viện và người hỗ trợ.',
                'Keep your doctor, hospital and support contacts together.'),
            action: s.t('Thêm liên hệ', 'Add contact'),
            onAdd: () => edit(c),
            children: [
              if (s.careContacts.isEmpty)
                _Empty(
                    Clay.support,
                    s.t('Chưa có liên hệ', 'No contacts yet'),
                    s.t('Thêm người mẹ muốn liên hệ nhanh khi cần.',
                        'Add people you want to find quickly.')),
              for (final item in s.careContacts)
                Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: SoftCard(
                        padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
                        child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const ClayArt(Clay.support, size: 48),
                              const SizedBox(width: 10),
                              Expanded(
                                  child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                    Text(item.name,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w900,
                                            fontSize: 17)),
                                    if (item.role.isNotEmpty)
                                      Text(item.role,
                                          style: TextStyle(color: muted)),
                                    const SizedBox(height: 5),
                                    SelectableText(item.phone,
                                        style: TextStyle(
                                            color: purple,
                                            fontWeight: FontWeight.w800)),
                                    if (item.note.isNotEmpty)
                                      Text(item.note,
                                          style: TextStyle(color: muted)),
                                    TextButton.icon(
                                        onPressed: () async {
                                          await Clipboard.setData(
                                              ClipboardData(text: item.phone));
                                          if (c.mounted) {
                                            _message(
                                                c,
                                                s.t('Đã sao chép số điện thoại',
                                                    'Phone number copied'));
                                          }
                                        },
                                        icon: Icon(MamaIcons.copy,
                                            size: 16),
                                        label: Text(s.t('Sao chép', 'Copy'))),
                                  ])),
                              _actions(
                                  s,
                                  () => edit(c, item),
                                  () => _delete(c, s, s.careContacts, item,
                                      Clay.support)),
                            ]))),
            ]);
      });
}
