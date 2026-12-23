import 'dart:io';
import 'package:flutter/material.dart';
import '../date_pickers.dart';
import '../mama_dialogs.dart';
import '../sheets.dart';
import '../state.dart';
import '../theme.dart';
import 'care.dart' show openPage, toast;
import 'calendar.dart' show confirmDelete;

String photoCategory(MamaState s, String value) => switch (value) {
      'bump' => s.t('Bụng bầu', 'Bump'),
      'scan' => s.t('Siêu âm', 'Ultrasound'),
      'memory' => s.t('Kỷ niệm', 'Memory'),
      _ => s.t('Tất cả', 'All'),
    };
Clay photoArt(String value) => switch (value) {
      'bump' => Clay.mother,
      'scan' => Clay.ultrasound,
      _ => Clay.photoAlbum,
    };
String photoWeekLabel(MamaState s, int? week) => week == null
    ? s.t('Không gắn tuần', 'No week')
    : s.t('Tuần $week', 'Week $week');

/// Lazy thumbnail decode; full-resolution viewer never accesses any external URI.
class MemoryImage extends StatefulWidget {
  final MamaState state;
  final String fileName;
  final bool full;
  const MemoryImage(
      {super.key,
      required this.state,
      required this.fileName,
      this.full = false});
  @override
  State<MemoryImage> createState() => _MemoryImageState();
}

class _MemoryImageState extends State<MemoryImage> {
  late Future<File> _file;
  @override
  void initState() {
    super.initState();
    _file = widget.state.photoStore.file(widget.fileName);
  }

  @override
  void didUpdateWidget(covariant MemoryImage old) {
    super.didUpdateWidget(old);
    if (old.fileName != widget.fileName || old.state != widget.state)
      _file = widget.state.photoStore.file(widget.fileName);
  }

  Widget unavailable() => Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
        const ClayArt(Clay.photoAlbum, size: 54),
        Text(widget.state.t('Ảnh không khả dụng', 'Photo unavailable'),
            textAlign: TextAlign.center,
            style: TextStyle(color: muted, fontSize: 12)),
      ]));
  @override
  Widget build(BuildContext context) => DecoratedBox(
      decoration: BoxDecoration(gradient: heroGradient),
      child: FutureBuilder<File>(
          future: _file,
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting)
              return const Center(
                  child: SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2)));
            if (!snap.hasData) return unavailable();
            return Image.file(snap.data!,
                fit: widget.full ? BoxFit.contain : BoxFit.cover,
                width: double.infinity,
                height: double.infinity,
                cacheWidth: widget.full ? null : 600,
                errorBuilder: (_, __, ___) => unavailable());
          }));
}

class PhotoAlbumScreen extends StatefulWidget {
  final MamaState state;
  const PhotoAlbumScreen({super.key, required this.state});
  @override
  State<PhotoAlbumScreen> createState() => _PhotoAlbumScreenState();
}

class _PhotoAlbumScreenState extends State<PhotoAlbumScreen> {
  String category = 'all', weekFilter = 'all';
  MamaState get s => widget.state;
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
      animation: s,
      builder: (c, _) {
        final all = s.photos.toList()..sort((a, b) => b.date.compareTo(a.date));
        final shown = all
            .where((p) =>
                (category == 'all' || p.category == category) &&
                (weekFilter == 'all' ||
                    (p.week == null ? 'none' : p.week.toString()) ==
                        weekFilter))
            .toList();
        final weeks = all.map((p) => p.week).toSet().toList()
          ..sort((a, b) => (b ?? -1).compareTo(a ?? -1));
        final distinct = weeks.whereType<int>().length;
        final bump = all.where((p) => p.category == 'bump').toList();
        return Scaffold(
          appBar: MamaAppBar(
              title: Text(s.isPostpartum
                  ? s.t('Album kỷ niệm', 'Memory album')
                  : s.t('Album thai kỳ', 'Pregnancy album'))),
          bottomNavigationBar: SafeArea(
              child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 8, 18, 12),
                  child: PrimaryAction(
                      label: s.t('Thêm ảnh', 'Add photo'),
                      icon: MamaIcons.add,
                      onPressed: all.length >= PhotoStore.maxPhotoCount
                          ? null
                          : () => showPhotoEditor(c, s)))),
          body: LayoutBuilder(builder: (c, layout) {
            final columns = layout.maxWidth < 340 ||
                    MediaQuery.textScalerOf(c).scale(14) > 18
                ? 1
                : 2;
            final width = (layout.maxWidth - 36 - 10 * (columns - 1)) / columns;
            return CustomScrollView(slivers: [
              SliverToBoxAdapter(
                  child: Padding(
                      padding: const EdgeInsets.fromLTRB(18, 8, 18, 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SoftCard(
                              color: rose,
                              child: Row(children: [
                                Expanded(
                                    child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                      Text(
                                          s.t('Từng khoảnh khắc nhỏ',
                                              'Every little moment'),
                                          style: const TextStyle(
                                              fontSize: 23,
                                              fontWeight: FontWeight.w900,
                                              height: 1.12)),
                                      const SizedBox(height: 8),
                                      Text(
                                          s.t('${all.length} ảnh · $distinct tuần',
                                              '${all.length} photos · $distinct weeks'),
                                          style: TextStyle(
                                              fontWeight: FontWeight.w700,
                                              color: purple)),
                                      const SizedBox(height: 9),
                                      Text(
                                          s.t('Lưu riêng trên thiết bị',
                                              'Stored privately on this device'),
                                          style: TextStyle(
                                              color: muted, fontSize: 12)),
                                    ])),
                                const SizedBox(width: 10),
                                const ClayArt(Clay.photoAlbum, size: 105),
                              ])),
                          const SizedBox(height: 14),
                          Wrap(spacing: 6, runSpacing: 6, children: [
                            for (final item in [
                              'all',
                              'bump',
                              'scan',
                              'memory'
                            ])
                              ChoiceChip(
                                  label: Text(photoCategory(s, item)),
                                  showCheckmark: false,
                                  labelPadding:
                                      const EdgeInsets.symmetric(horizontal: 2),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 7, vertical: 6),
                                  selected: category == item,
                                  onSelected: (_) =>
                                      setState(() => category = item)),
                          ]),
                          const SizedBox(height: 9),
                          Row(children: [
                            Expanded(
                                child: Text(
                                    s.t('${shown.length} ảnh',
                                        '${shown.length} photos'),
                                    style: TextStyle(
                                        color: muted,
                                        fontWeight: FontWeight.w700))),
                            if (weeks.isNotEmpty)
                              TextButton.icon(
                                  onPressed: () async {
                                    final v = await showMamaOptions<String>(c,
                                        title: s.t(
                                            'Lọc theo tuần', 'Filter by week'),
                                        subtitle: s.t('Chọn tuần đã lưu ảnh',
                                            'Choose a week with photos'),
                                        art: Clay.photoAlbum,
                                        initial: weekFilter,
                                        apply: s.t('Áp dụng', 'Apply'),
                                        options: [
                                          MamaOption(
                                              'all',
                                              s.t('Tất cả các tuần',
                                                  'All weeks'),
                                              icon: MamaIcons.calendar),
                                          for (final w in weeks)
                                            MamaOption(w?.toString() ?? 'none',
                                                photoWeekLabel(s, w),
                                                icon: MamaIcons.calendarNote),
                                        ]);
                                    if (v != null && mounted)
                                      setState(() => weekFilter = v);
                                  },
                                  icon: Icon(MamaIcons.sliders),
                                  label: Text(weekFilter == 'all'
                                      ? s.t('Theo tuần', 'By week')
                                      : photoWeekLabel(
                                          s,
                                          weekFilter == 'none'
                                              ? null
                                              : int.tryParse(weekFilter)))),
                          ]),
                          if (bump.length >= 2)
                            OutlinedButton.icon(
                                icon: Icon(MamaIcons.copy),
                                label: Text(s.t('So sánh hai ảnh bụng bầu',
                                    'Compare bump photos')),
                                onPressed: () =>
                                    openPage(c, PhotoCompareScreen(state: s))),
                          if (all.length >= PhotoStore.maxPhotoCount)
                            Text(
                                s.t('Album đã đạt giới hạn 300 ảnh. Xóa bớt ảnh để thêm ảnh mới.',
                                    'Album limit: 300 photos. Remove some before adding more.'),
                                style: TextStyle(
                                    color: muted, fontSize: 12)),
                          if (shown.isEmpty)
                            SoftCard(
                                child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 18),
                                    child: Column(children: [
                                      const ClayArt(Clay.photoCamera,
                                          size: 112),
                                      const SizedBox(height: 12),
                                      Text(
                                          all.isEmpty
                                              ? s.t('Bắt đầu lưu kỷ niệm',
                                                  'Start your photo journal')
                                              : s.t('Không có ảnh phù hợp',
                                                  'No matching photos'),
                                          style: const TextStyle(
                                              fontSize: 19,
                                              fontWeight: FontWeight.w900),
                                          textAlign: TextAlign.center),
                                      const SizedBox(height: 6),
                                      Text(
                                          all.isEmpty
                                              ? s.t(
                                                  'Một ảnh bụng bầu, ảnh siêu âm hay khoảnh khắc đáng nhớ.',
                                                  'A bump photo, ultrasound image or a favorite memory.')
                                              : s.t(
                                                  'Thử thay đổi bộ lọc tuần hoặc danh mục.',
                                                  'Try another week or category.'),
                                          textAlign: TextAlign.center,
                                          style: TextStyle(color: muted)),
                                    ]))),
                        ],
                      ))),
              SliverPadding(
                  padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
                  sliver: SliverGrid(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: columns,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                        mainAxisExtent: width * .86 +
                            104 * MediaQuery.textScalerOf(c).scale(1)),
                    delegate: SliverChildBuilderDelegate((c, i) {
                      final p = shown[i];
                      return SoftCard(
                          padding: EdgeInsets.zero,
                          onTap: () => openPage(
                              c, PhotoDetailScreen(state: s, id: p.id)),
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Expanded(
                                    child: ClipRRect(
                                        borderRadius:
                                            const BorderRadius.vertical(
                                                top: Radius.circular(20)),
                                        child: MemoryImage(
                                            state: s, fileName: p.fileName))),
                                Padding(
                                    padding:
                                        const EdgeInsets.fromLTRB(10, 9, 10, 9),
                                    child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(photoWeekLabel(s, p.week),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                  fontWeight: FontWeight.w900,
                                                  color: purple)),
                                          const SizedBox(height: 3),
                                          Text(
                                              '${fmtDate(p.date)} · ${photoCategory(s, p.category)}',
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                  color: muted, fontSize: 12)),
                                          if (p.note.isNotEmpty)
                                            Padding(
                                                padding: const EdgeInsets.only(
                                                    top: 4),
                                                child: Text(p.note,
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis)),
                                        ])),
                              ]));
                    }, childCount: shown.length),
                  )),
            ]);
          }),
        );
      });
}

Future<void> showPhotoEditor(BuildContext c, MamaState s,
    {MemoryPhoto? entry}) async {
  if (entry == null && s.photos.length >= PhotoStore.maxPhotoCount) {
    toast(
        c,
        s.t('Album đã đầy. Xóa bớt ảnh trước khi thêm.',
            'Album is full. Remove a photo before adding.'));
    return;
  }
  final note = TextEditingController(text: entry?.note ?? '');
  DateTime date = entry?.date ?? dayOnly(DateTime.now());
  var category = entry?.category ?? 'bump';
  String? selected = entry?.fileName;
  String? pending;
  String? error;
  bool busy = false, saved = false;
  try {
    await showMamaSheet<void>(c,
        dismissible: false,
        draggable: false,
        builder: (ctx) => StatefulBuilder(
            builder: (ctx, set) => MamaSheet(
                  title: entry == null
                      ? s.t('Lưu khoảnh khắc', 'Save a moment')
                      : s.t('Sửa kỷ niệm', 'Edit memory'),
                  subtitle: s.t('Ảnh chỉ lưu trong album của ứng dụng',
                      'Photo stays in your private app album'),
                  art: Clay.photoCamera,
                  action: s.t('Lưu ảnh', 'Save photo'),
                  busy: busy,
                  onSubmit: selected == null || busy
                      ? null
                      : () async {
                          set(() => busy = true);
                          final p = MemoryPhoto(
                              id: entry?.id ?? s.newId(),
                              fileName: selected!,
                              category: category,
                              note: note.text.trim(),
                              date: date,
                              week: s.photoWeek(date));
                          final ok = await s.putPhoto(p);
                          if (!ctx.mounted) {
                            if (ok) saved = true;
                            return;
                          }
                          if (ok) {
                            saved = true;
                            Navigator.pop(ctx);
                          } else
                            set(() {
                              busy = false;
                              error = s.t(
                                  'Không lưu được ảnh. Kiểm tra dung lượng và thử lại.',
                                  'Could not save photo. Check storage and retry.');
                            });
                        },
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: AspectRatio(
                                aspectRatio: 1.7,
                                child: selected == null
                                    ? Container(
                                        color: lavender,
                                        child: Center(
                                            child: Column(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                              const ClayArt(Clay.photoCamera,
                                                  size: 82),
                                              Text(
                                                  s.t('Chọn một ảnh để lưu',
                                                      'Choose a photo'),
                                                  style: TextStyle(
                                                      color: purple,
                                                      fontWeight:
                                                          FontWeight.w700)),
                                            ])))
                                    : MemoryImage(
                                        state: s, fileName: selected!))),
                        const SizedBox(height: 10),
                        OutlinedButton.icon(
                            icon: Icon(MamaIcons.addCircle),
                            label: Text(selected == null
                                ? s.t('Chọn ảnh từ thiết bị',
                                    'Choose from device')
                                : s.t('Đổi ảnh', 'Change photo')),
                            onPressed: busy
                                ? null
                                : () async {
                                    set(() {
                                      busy = true;
                                      error = null;
                                    });
                                    try {
                                      final file = await s.photoStore.pick();
                                      if (!ctx.mounted) {
                                        if (file != null)
                                          await s.photoStore.remove(file);
                                        return;
                                      }
                                      if (file != null) {
                                        if (pending != null && pending != file)
                                          await s.photoStore.remove(pending!);
                                        set(() {
                                          pending = file;
                                          selected = file;
                                        });
                                      }
                                    } catch (_) {
                                      if (ctx.mounted)
                                        set(() => error = s.t(
                                            'Không mở được ảnh. Hãy chọn ảnh khác (tối đa 25 MB).',
                                            'Unable to import photo. Choose another image (up to 25 MB).'));
                                    } finally {
                                      if (ctx.mounted) set(() => busy = false);
                                    }
                                  }),
                        if (error != null)
                          Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Text(error!,
                                  style: TextStyle(color: coral))),
                        const SizedBox(height: 14),
                        SheetLabel(s.t('Loại kỷ niệm', 'Memory type')),
                        Wrap(spacing: 6, runSpacing: 6, children: [
                          for (final v in ['bump', 'scan', 'memory'])
                            SheetChoice(
                                label: photoCategory(s, v),
                                selected: category == v,
                                onTap: () => set(() => category = v)),
                        ]),
                        const SizedBox(height: 12),
                        SheetPicker(
                            label: s.t('Ngày chụp', 'Photo date'),
                            value: fmtDate(date),
                            icon: MamaIcons.calendar,
                            onTap: () async {
                              final d = await showMamaDatePicker(
                                  context: ctx,
                                  initialDate: date,
                                  firstDate: DateTime(2000),
                                  lastDate: dayOnly(DateTime.now()),
                                  english: s.english,
                                  title: s.t('Ngày chụp ảnh', 'Photo date'));
                              if (d != null && ctx.mounted) set(() => date = d);
                            }),
                        Padding(
                            padding: const EdgeInsets.only(top: 6, bottom: 12),
                            child: Text(photoWeekLabel(s, s.photoWeek(date)),
                                style: TextStyle(
                                    color: purple,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12))),
                        TextField(
                            controller: note,
                            maxLength: 300,
                            minLines: 2,
                            maxLines: 3,
                            decoration: sheetInput(
                                s.t('Ghi chú kỷ niệm', 'Memory note'),
                                MamaIcons.note)),
                      ]),
                )));
  } finally {
    if (!saved && pending != null) {
      try {
        await s.photoStore.remove(pending!);
      } catch (_) {}
    }
    note.dispose();
  }
  if (saved && c.mounted) toast(c, s.t('Đã lưu ảnh', 'Photo saved'));
}

class PhotoDetailScreen extends StatelessWidget {
  final MamaState state;
  final String id;
  const PhotoDetailScreen({super.key, required this.state, required this.id});
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
      animation: state,
      builder: (c, _) {
        final s = state;
        final items = s.photos.where((p) => p.id == id);
        if (items.isEmpty)
          return Scaffold(
              appBar: MamaAppBar(title: Text(s.t('Ảnh', 'Photo'))),
              body:
                  Center(child: Text(s.t('Ảnh đã được xóa', 'Photo removed'))));
        final p = items.first;
        return Scaffold(
            appBar:
                MamaAppBar(title: Text(photoWeekLabel(s, p.week)), actions: [
              MamaMoreButton<String>(
                  title: s.t('Tùy chọn ảnh', 'Photo options'),
                  subject: photoCategory(s, p.category),
                  close: s.t('Đóng', 'Close'),
                  art: Clay.photoAlbum,
                  actions: [
                    MamaAction('edit', s.t('Sửa', 'Edit'), MamaIcons.edit),
                    MamaAction('delete', s.t('Xóa ảnh', 'Delete photo'),
                        MamaIcons.delete,
                        destructive: true)
                  ],
                  onSelected: (action) async {
                    if (action == 'edit') {
                      await showPhotoEditor(c, s, entry: p);
                    } else if (await confirmDelete(c, s,
                        subject: fmtDate(p.date), art: Clay.photoAlbum)) {
                      final ok = await s.removePhoto(p.id);
                      if (c.mounted) {
                        if (ok)
                          Navigator.maybePop(c);
                        else
                          toast(
                              c,
                              s.t('Không xóa được ảnh hoàn toàn',
                                  'Could not fully remove photo'));
                      }
                    }
                  }),
            ]),
            body: ListView(padding: const EdgeInsets.all(18), children: [
              ClipRRect(
                  borderRadius: BorderRadius.circular(22),
                  child: AspectRatio(
                      aspectRatio: .9,
                      child: InteractiveViewer(
                          minScale: 1,
                          maxScale: 4,
                          child: MemoryImage(
                              state: s, fileName: p.fileName, full: true)))),
              const SizedBox(height: 12),
              SoftCard(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Row(children: [
                      ClayArt(photoArt(p.category), size: 48),
                      const SizedBox(width: 9),
                      Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                            Text(photoCategory(s, p.category),
                                style: const TextStyle(
                                    fontSize: 19, fontWeight: FontWeight.w900)),
                            Text(fmtDate(p.date),
                                style: TextStyle(color: muted)),
                          ])),
                    ]),
                    if (p.note.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Text(p.note)
                    ],
                  ])),
              const SizedBox(height: 10),
              Text(s.t('Chạm và kéo để phóng to ảnh.', 'Pinch to zoom in.'),
                  textAlign: TextAlign.center,
                  style: TextStyle(color: muted, fontSize: 12)),
            ]));
      });
}

class PhotoCompareScreen extends StatefulWidget {
  final MamaState state;
  const PhotoCompareScreen({super.key, required this.state});
  @override
  State<PhotoCompareScreen> createState() => _PhotoCompareScreenState();
}

class _PhotoCompareScreenState extends State<PhotoCompareScreen> {
  String? first, second;
  MamaState get s => widget.state;
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
      animation: s,
      builder: (c, _) {
        final items = s.photos.where((p) => p.category == 'bump').toList()
          ..sort((a, b) => a.date.compareTo(b.date));
        if (items.length < 2)
          return Scaffold(
              appBar:
                  MamaAppBar(title: Text(s.t('So sánh ảnh', 'Compare photos'))),
              body: Center(
                  child: Text(s.t('Cần ít nhất 2 ảnh bụng bầu.',
                      'Add at least 2 bump photos.'))));
        MemoryPhoto getPhoto(String? id, MemoryPhoto fallback) =>
            items.where((p) => p.id == id).firstOrNull ?? fallback;
        final a = getPhoto(first, items.first);
        final candidate = getPhoto(second, items.last);
        final b = candidate.id == a.id
            ? items.lastWhere((p) => p.id != a.id)
            : candidate;
        Widget panel(MemoryPhoto p, bool left) => SoftCard(
            padding: const EdgeInsets.all(8),
            child: Column(children: [
              ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: AspectRatio(
                      aspectRatio: .8,
                      child: MemoryImage(state: s, fileName: p.fileName))),
              const SizedBox(height: 8),
              Text(photoWeekLabel(s, p.week),
                  style: TextStyle(
                      color: purple, fontWeight: FontWeight.w900)),
              Text(fmtDate(p.date),
                  style: TextStyle(color: muted, fontSize: 12)),
              TextButton(
                  onPressed: () async {
                    final chosen = await showMamaOptions<String>(c,
                        title: s.t('Chọn ảnh', 'Choose photo'),
                        subtitle:
                            s.t('Ảnh bụng bầu đã lưu', 'Saved bump photos'),
                        art: Clay.photoAlbum,
                        apply: s.t('Áp dụng', 'Apply'),
                        initial: p.id,
                        options: [
                          for (final item in items
                              .where((item) => item.id != (left ? b.id : a.id)))
                            MamaOption(item.id, photoWeekLabel(s, item.week),
                                detail: fmtDate(item.date),
                                icon: MamaIcons.calendarNote),
                        ]);
                    if (chosen != null && mounted)
                      setState(() {
                        if (left) {
                          first = chosen;
                        } else {
                          second = chosen;
                        }
                      });
                  },
                  child: Text(s.t('Đổi ảnh', 'Change'))),
            ]));
        return Scaffold(
            appBar:
                MamaAppBar(title: Text(s.t('So sánh ảnh', 'Compare photos'))),
            body: ListView(padding: const EdgeInsets.all(18), children: [
              SoftCard(
                  color: rose,
                  child: Text(
                      s.t('Nhìn lại hành trình của mẹ qua hai khoảnh khắc.',
                          'Look back at your journey through two moments.'),
                      style: const TextStyle(fontWeight: FontWeight.w800))),
              const SizedBox(height: 12),
              LayoutBuilder(
                  builder: (c, bounds) => bounds.maxWidth < 285 ||
                          MediaQuery.textScalerOf(c).scale(14) > 18
                      ? Column(children: [
                          panel(a, true),
                          const SizedBox(height: 10),
                          panel(b, false)
                        ])
                      : Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                              Expanded(child: panel(a, true)),
                              const SizedBox(width: 8),
                              Expanded(child: panel(b, false))
                            ])),
              const SizedBox(height: 12),
              Text(
                  s.t('Chỉ để lưu kỷ niệm, không dùng ảnh để đánh giá tăng trưởng thai nhi.',
                      'For memories only; photos do not assess fetal growth.'),
                  textAlign: TextAlign.center,
                  style: TextStyle(color: muted, fontSize: 12))
            ]));
      });
}
