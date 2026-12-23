import 'package:url_launcher/url_launcher.dart';
import '../ads.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../state.dart';
import '../theme.dart';
import '../guide_data.dart';
import '../baby_size.dart';
import '../baby_size_widgets.dart';
import 'photos.dart';
import 'care.dart';
import '../mama_dialogs.dart';
import 'medical_disclaimer.dart';
import 'reminder_shortcut.dart';

const guideCategories = [
  'baby',
  'nutrition',
  'symptoms',
  'wellness',
  'mental',
  'care',
  'birth',
  'postpartum'
];

String categoryLabel(MamaState s, String cat) => switch (cat) {
      'baby' => s.t('Em bé', 'Baby'),
      'nutrition' => s.t('Dinh dưỡng', 'Nutrition'),
      'symptoms' => s.t('Triệu chứng', 'Symptoms'),
      'wellness' => s.t('Sống khỏe', 'Wellbeing'),
      'mental' => s.t('Tinh thần', 'Mental health'),
      'birth' => s.t('Sinh nở', 'Birth'),
      'care' => s.t('Khám & chăm sóc', 'Maternity care'),
      'postpartum' => s.t('Sau sinh', 'Postpartum'),
      'saved' => s.t('Đã lưu', 'Saved'),
      'read' => s.t('Đã đọc', 'Read'),
      _ => s.t('Tất cả', 'All')
    };

String guideStageLabel(MamaState s, int stage) => switch (stage) {
      1 => s.t('Tam cá nguyệt 1', 'First trimester'),
      2 => s.t('Tam cá nguyệt 2', 'Second trimester'),
      3 => s.t('Tam cá nguyệt 3', 'Third trimester'),
      4 => s.t('Sau sinh', 'Postpartum'),
      _ => s.t('Mọi giai đoạn', 'All stages'),
    };

Color guideTopicColor(String cat) => switch (cat) {
      'baby' => lavender,
      'nutrition' => const Color(0xfff7ebda),
      'symptoms' => peach,
      'wellness' => const Color(0xffe6f3ea),
      'mental' => rose,
      'care' => const Color(0xffe9e7fa),
      'birth' => peach,
      'postpartum' => rose,
      _ => lavender,
    };

/// Distinct original clay thumbnail per article; no generic duplicated art.
Clay articleArt(GuideArticle article) => switch (article.id) {
      'visits' => Clay.calendar,
      'movements' => Clay.kicks,
      'diet' => Clay.nutrition,
      'activity' => Clay.activity,
      'first' => Clay.earlyPregnancy,
      'weeks' => Clay.baby,
      'birthplan' => Clay.birthPlan,
      'bag' => Clay.bag,
      'labour' => Clay.timer,
      'warning' => Clay.safety,
      'positive_test' => Clay.pregnancyTest,
      'due_date' => Clay.dueDate,
      'scans' => Clay.ultrasound,
      'screening' => Clay.labTest,
      'medicine' => Clay.medication,
      'vaccines' => Clay.vaccine,
      'blood_pressure' => Clay.bloodPressure,
      'glucose' => Clay.glucoseMeter,
      'folic' => Clay.vitamins,
      'safe_food' => Clay.foodSafety,
      'caffeine' => Clay.coffee,
      'hydration' => Clay.water,
      'alcohol' => Clay.noAlcohol,
      'smoking' => Clay.noSmoking,
      'nausea' => Clay.nausea,
      'heartburn' => Clay.heartburn,
      'constipation' => Clay.digestive,
      'back_pain' => Clay.backPain,
      'pelvic_pain' => Clay.pelvic,
      'swelling' => Clay.swollenFoot,
      'headache' => Clay.headache,
      'itching' => Clay.skinItch,
      'tiredness' => Clay.sleep,
      'bleeding' => Clay.bleeding,
      'anxiety' => Clay.mood,
      'depression' => Clay.support,
      'selfcare' => Clay.diary,
      'travel' => Clay.travel,
      'urinary' => Clay.urineSample,
      'preterm' => Clay.preterm,
      'waters' => Clay.waterBreak,
      'induction' => Clay.induction,
      'cesarean' => Clay.cesarean,
      'feeding' => Clay.breastfeeding,
      'skin_contact' => Clay.skinContact,
      'post_check' => Clay.healthCheck,
      'safe_sleep' => Clay.crib,
      'postpartum_depression' => Clay.postpartumMood,
      _ => Clay.knowledge,
    };

class WeekScreen extends StatefulWidget {
  final MamaState state;
  final int? initial;
  const WeekScreen({super.key, required this.state, this.initial});
  @override
  State<WeekScreen> createState() => _WeekState();
}

class _WeekState extends State<WeekScreen> {
  late int w;
  late final ScrollController _weekScroll;
  static const _weekItemExtent = 56.0;
  MamaState get s => widget.state;
  @override
  void initState() {
    super.initState();
    w = (widget.initial ?? s.currentWeek).clamp(0, 42).toInt();
    _weekScroll = ScrollController(
        initialScrollOffset: (w * _weekItemExtent - 140)
            .clamp(0.0, 42 * _weekItemExtent)
            .toDouble());
    WidgetsBinding.instance
        .addPostFrameCallback((_) => _centerWeek(animate: false));
  }

  @override
  void dispose() {
    _weekScroll.dispose();
    super.dispose();
  }

  void _centerWeek({bool animate = true}) {
    if (!mounted || !_weekScroll.hasClients) return;
    final p = _weekScroll.position;
    final offset =
        (w * _weekItemExtent + _weekItemExtent / 2 - p.viewportDimension / 2)
            .clamp(0.0, p.maxScrollExtent)
            .toDouble();
    if (animate && !MediaQuery.of(context).disableAnimations) {
      _weekScroll.animateTo(offset,
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOutCubic);
    } else {
      _weekScroll.jumpTo(offset);
    }
  }

  void _selectWeek(int value) {
    setState(() => w = value);
    _centerWeek();
  }

  Widget _weekChip(int i) => SizedBox(
        width: _weekItemExtent,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 3),
          child: Semantics(
            selected: w == i,
            button: true,
            label: s.t('Tuần $i', 'Week $i'),
            child: DecoratedBox(
              decoration: claySurface(
                  radius: 14, gradient: w == i ? buttonGradient : null),
              child: Material(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(14),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => _selectWeek(i),
                  child: SizedBox(
                    height: 48,
                    child: Center(
                        child: Text('$i',
                            style: TextStyle(
                                color: w == i ? Colors.white : ink,
                                fontWeight: FontWeight.w800))),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
      animation: s,
      builder: (c, _) {
        final weeks = s.tasks.where((e) => e.week == w).toList();
        return Scaffold(
            appBar: MamaAppBar(
                title: Text(s.t('Hành trình của bé', 'Baby’s journey')),
                actions: [
                  TextButton(
                      onPressed: () => _selectWeek(s.currentWeek),
                      child: Text(s.t('Tuần này', 'This week')))
                ]),
            body: ListView(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 26),
                children: [
                  SoftCard(
                      color: lavender,
                      child: Column(children: [
                        Row(children: [
                          IconButton.filledTonal(
                              onPressed:
                                  w == 0 ? null : () => _selectWeek(w - 1),
                              icon: Icon(MamaIcons.chevronLeft)),
                          Expanded(
                              child: Column(children: [
                            Text(s.t('Tuần $w', 'Week $w'),
                                style: const TextStyle(
                                    fontSize: 32, fontWeight: FontWeight.w900)),
                            Text(
                                s.t('Tam cá nguyệt ${w < 14 ? 1 : w < 28 ? 2 : 3}',
                                    'Trimester ${w < 14 ? 1 : w < 28 ? 2 : 3}'),
                                style: TextStyle(
                                    color: purple, fontWeight: FontWeight.w700))
                          ])),
                          IconButton.filledTonal(
                              onPressed:
                                  w == 42 ? null : () => _selectWeek(w + 1),
                              icon: Icon(MamaIcons.chevronRight))
                        ]),
                        const SizedBox(height: 8),
                        AnimatedSwitcher(
                            duration: MediaQuery.disableAnimationsOf(c)
                                ? Duration.zero
                                : const Duration(milliseconds: 220),
                            child: BabyStageArt(w,
                                key: ValueKey(w < 4
                                    ? 0
                                    : w <= 8
                                        ? 1
                                        : w <= 12
                                            ? 2
                                            : w <= 27
                                                ? 3
                                                : 4),
                                size: 142,
                                animate: true)),
                        Text(
                            w == s.currentWeek
                                ? s.t(
                                    'Tuần hiện tại của mẹ', 'Your current week')
                                : s.t('Khám phá tuần này', 'Explore this week'),
                            style: TextStyle(color: muted)),
                        const SizedBox(height: 8),
                        ClayProgressBar(
                            // Match Home: the current week shows the exact
                            // day-based progress; other weeks use w / 40.
                            value: w == s.currentWeek && s.dueDate != null
                                ? s.progress.fraction
                                : w / 40,
                            label:
                                s.t('Tiến trình thai kỳ', 'Pregnancy progress'))
                      ])),
                  const SizedBox(height: 13),
                  SingleChildScrollView(
                      controller: _weekScroll,
                      scrollDirection: Axis.horizontal,
                      child: Row(children: List.generate(43, _weekChip))),
                  const SizedBox(height: 12),
                  ReminderShortcut(
                      state: s, kind: ReminderShortcutKind.weekly),
                  const SizedBox(height: 12),
                  BabySizeCard(state: s, week: w),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                      onPressed: () => openPage(c, BabySizeScreen(state: s)),
                      icon: Icon(MamaIcons.baby),
                      label: Text(s.t(
                          'Xem kích thước các tuần', 'View all baby sizes'))),
                  section(s.t('Bé đang phát triển', 'Baby development')),
                  SoftCard(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                        Text(developmentFor(w).get(s.english),
                            style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                height: 1.4)),
                        const SizedBox(height: 9),
                        Text(
                            s.t('Mốc phát triển tham khảo, không phải đánh giá sức khỏe của bé. Hình minh họa không thể hiện kích thước thực.',
                                'General milestones, not an assessment of your baby’s health. Illustration is not to scale.'),
                            style: TextStyle(
                                color: muted, fontSize: 12, height: 1.4))
                      ])),
                  section(s.t('Gợi ý dành cho mẹ', 'For mama')),
                  SoftCard(
                      color: rose,
                      child: Row(children: [
                        const ClayArt(Clay.healthCheck, size: 68),
                        const SizedBox(width: 10),
                        Expanded(
                            child: Text(weekPrompts[w].get(s.english),
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700, height: 1.35)))
                      ])),
                  section(s.t('Việc chuẩn bị', 'Preparation')),
                  if (weeks.isEmpty)
                    SoftCard(
                        onTap: () => openPage(c, PreparationScreen(state: s)),
                        child: Row(children: [
                          Icon(MamaIcons.checklist, color: purple),
                          const SizedBox(width: 10),
                          Expanded(
                              child: Text(s.t('Xem toàn bộ danh sách công việc',
                                  'View full preparation list'))),
                          Icon(MamaIcons.chevronRight)
                        ]))
                  else
                    ...weeks.map((e) => Padding(
                        padding: const EdgeInsets.only(bottom: 7),
                        child: SoftCard(
                            padding: const EdgeInsets.all(6),
                            child: CheckboxListTile(
                                value: e.done,
                                onChanged: (_) => s.toggleTask(e.id),
                                title: Text(s.t(e.vi, e.en)),
                                controlAffinity:
                                    ListTileControlAffinity.leading)))),
                  section(s.t('Kỷ niệm tuần này', 'Memories this week')),
                  SoftCard(
                      onTap: () => openPage(c, PhotoAlbumScreen(state: s)),
                      color: rose,
                      child: Row(children: [
                        const ClayArt(Clay.photoAlbum, size: 62),
                        const SizedBox(width: 10),
                        Expanded(
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                              Text(s.t('Album thai kỳ', 'Pregnancy album'),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w900)),
                              Text(
                                  s.t('${s.photos.where((p) => p.week == w).length} ảnh của tuần $w',
                                      '${s.photos.where((p) => p.week == w).length} photos for week $w'),
                                  style: TextStyle(
                                      color: muted, fontSize: 12)),
                            ])),
                        Icon(MamaIcons.chevronRight, color: purple),
                      ])),
                  section(s.t('Nguồn tham khảo', 'References')),
                  SoftCard(
                      child: Column(children: [
                    Text(s.t('MedlinePlus – phát triển thai nhi',
                        'MedlinePlus – fetal development')),
                    TextButton.icon(
                        onPressed: () => openReference(c, s, developmentSource),
                        icon: Icon(MamaIcons.link),
                        label: Text(s.t('Mở liên kết', 'Open link'))),
                    const Divider(),
                    Text(s.t('NHS – hướng dẫn theo tuần',
                        'NHS – week-by-week guide')),
                    TextButton.icon(
                        onPressed: () => openReference(
                            c, s, babySizes[w]?.reference ?? weekSource),
                        icon: Icon(MamaIcons.link),
                        label: Text(s.t('Mở liên kết', 'Open link')))
                  ]))
                ]));
      });
}

class BabySizeScreen extends StatefulWidget {
  final MamaState state;
  const BabySizeScreen({super.key, required this.state});
  @override
  State<BabySizeScreen> createState() => _BabySizeScreenState();
}

class _BabySizeScreenState extends State<BabySizeScreen> {
  late int trimester = widget.state.currentWeek < 14
      ? 1
      : widget.state.currentWeek < 28
          ? 2
          : 3;
  MamaState get s => widget.state;
  @override
  Widget build(BuildContext context) {
    final selected = babySizes.values
        .where((v) => trimester == 1
            ? v.week < 14
            : trimester == 2
                ? v.week >= 14 && v.week < 28
                : v.week >= 28)
        .toList();
    return Scaffold(
        appBar: MamaAppBar(title: Text(s.t('Kích thước của bé', 'Baby size'))),
        body: ListView(padding: const EdgeInsets.all(18), children: [
          BabySizeCard(
              state: s,
              week: s.currentWeek,
              onTap: () => openPage(context, WeekScreen(state: s))),
          const SizedBox(height: 16),
          SectionTitle(s.t('Hành trình lớn lên', 'Growing week by week')),
          const SizedBox(height: 8),
          Wrap(spacing: 7, runSpacing: 7, children: [
            for (final t in [1, 2, 3])
              ChoiceChip(
                  label: Text(s.t('Tam cá nguyệt $t', 'Trimester $t')),
                  selected: trimester == t,
                  onSelected: (_) => setState(() => trimester = t)),
          ]),
          const SizedBox(height: 12),
          LayoutBuilder(builder: (c, b) {
            final columns =
                b.maxWidth < 280 || MediaQuery.textScalerOf(c).scale(14) > 18
                    ? 1
                    : 2;
            final width = (b.maxWidth - 10 * (columns - 1)) / columns;
            return Wrap(spacing: 10, runSpacing: 10, children: [
              for (final v in selected)
                SizedBox(
                    width: width,
                    child: SoftCard(
                        color: v.week == s.currentWeek ? rose : surface,
                        onTap: () =>
                            openPage(c, WeekScreen(state: s, initial: v.week)),
                        padding: const EdgeInsets.all(10),
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(children: [
                                Expanded(
                                    child: Text(
                                        s.t('Tuần ${v.week}', 'Week ${v.week}'),
                                        style: TextStyle(
                                            color: purple,
                                            fontWeight: FontWeight.w800,
                                            fontSize: 12))),
                                if (v.week == s.currentWeek)
                                  Icon(MamaIcons.checkCircle,
                                      color: purple, size: 18)
                              ]),
                              Center(child: SizeArtwork(v.asset, size: 100)),
                              Text(s.t(v.vi, v.en),
                                  style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w900)),
                              const SizedBox(height: 4),
                              Text(
                                  v.lengthCm == null
                                      ? s.t('Tham khảo', 'Reference')
                                      : v.comparesWeight
                                          ? '≈ ${v.weight(s.english)} · ${v.length(s.english)}'
                                          : '≈ ${v.length(s.english)}',
                                  style: TextStyle(
                                      color: muted, fontSize: 12)),
                            ]))),
            ]);
          }),
          const SizedBox(height: 16),
          SoftCard(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(s.t('Nguồn tham khảo NHS', 'NHS reference'),
                    style: const TextStyle(fontWeight: FontWeight.w900)),
                const SizedBox(height: 6),
                Text(
                    s.t('Chiều dài theo NHS. Từ tuần 20, cân nặng ước tính theo bảng Hadlock (trung vị) và loại quả được chọn có cân nặng tự nhiên tương đương. Đây là số tham khảo, không phải kết quả siêu âm. Hình ảnh không theo tỷ lệ thực.',
                        'Lengths follow the NHS. From week 20, weight is estimated from the Hadlock chart (median) and each fruit has a similar natural weight. These are reference values, not ultrasound results. Illustrations are not to scale.'),
                    style: TextStyle(color: muted, fontSize: 12)),
                TextButton.icon(
                    onPressed: () => openReference(context, s,
                        'https://www.nhs.uk/best-start-in-life/pregnancy/week-by-week-guide-to-pregnancy/'),
                    icon: Icon(MamaIcons.link),
                    label: Text(s.t('Mở nguồn NHS', 'Open NHS reference'))),
              ])),
        ]));
  }
}

/// Opens a reference in the browser; copies it when no browser can open it.
Future<void> openReference(BuildContext c, MamaState s, String url) async {
  final uri = Uri.tryParse(url);
  var ok = false;
  if (uri != null && uri.scheme == 'https') {
    try {
      ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      ok = false;
    }
  }
  if (!ok && c.mounted) await copyReference(c, s, url);
}

Future<void> copyReference(BuildContext c, MamaState s, String url) async {
  await Clipboard.setData(ClipboardData(text: url));
  if (c.mounted)
    toast(c, s.t('Đã sao chép liên kết nguồn', 'Reference link copied'));
}

class InsightsScreen extends StatefulWidget {
  final MamaState state;
  const InsightsScreen({super.key, required this.state});
  @override
  State<InsightsScreen> createState() => _InsightsState();
}

class _InsightsState extends State<InsightsScreen> {
  String category = 'all', topic = 'all', query = '';
  int stage = 0;
  final search = TextEditingController();
  final scroll = ScrollController();
  MamaState get s => widget.state;

  @override
  void dispose() {
    search.dispose();
    scroll.dispose();
    super.dispose();
  }

  void setCategory(String value) {
    setState(() => category = value);
    if (scroll.hasClients) scroll.jumpTo(0);
  }

  void clearFilters() {
    search.clear();
    setState(() {
      category = 'all';
      topic = 'all';
      query = '';
      stage = 0;
    });
    if (scroll.hasClients) scroll.jumpTo(0);
  }

  int searchRank(GuideArticle a) {
    final q = normalizeGuideSearch(query);
    final title = normalizeGuideSearch('${a.title.vi} ${a.title.en}');
    final summary = normalizeGuideSearch('${a.summary.vi} ${a.summary.en}');
    if (title.contains(q)) return 0;
    if (q.split(' ').every(title.contains)) return 1;
    if (summary.contains(q)) return 2;
    return 3;
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
      animation: s,
      builder: (c, _) {
        final list = guideArticles
            .where((a) =>
                (category == 'all' ||
                    category == 'saved' && s.savedArticles.contains(a.id) ||
                    category == 'read' && s.readArticles.contains(a.id)) &&
                (topic == 'all' || a.category == topic) &&
                (stage == 0 || a.stages.contains(stage)) &&
                (query.isEmpty || matchesGuideSearch(a, query)))
            .toList();
        if (query.isNotEmpty) {
          list.sort((a, b) {
            final rank = searchRank(a).compareTo(searchRank(b));
            return rank != 0
                ? rank
                : guideArticles.indexOf(a).compareTo(guideArticles.indexOf(b));
          });
        }
        final discover =
            category == 'all' && topic == 'all' && query.isEmpty && stage == 0;
        // Stage-aware picks are educational, not a clinical recommendation.
        final featured = discover && s.ready
            ? guideForWeek(s.currentWeek, s.readArticles).take(4).toList()
            : const <GuideArticle>[];
        final readCount =
            guideArticles.where((a) => s.readArticles.contains(a.id)).length;
        final header =
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(s.t('Kiến thức', 'Insights'),
                      style: const TextStyle(
                          fontSize: 28, fontWeight: FontWeight.w900)),
                  Text(
                      s.t('${guideArticles.length} bài viết cho hành trình của mẹ',
                          '${guideArticles.length} articles for your journey'),
                      style: TextStyle(color: muted, fontSize: 13)),
                  const SizedBox(height: 6),
                  Row(children: [
                    SizedBox(
                      width: 90,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                            key: const ValueKey('guide-read-progress'),
                            value: readCount / guideArticles.length,
                            minHeight: 5,
                            color: purple,
                            backgroundColor: lavender),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                        s.t('Đã đọc $readCount/${guideArticles.length}',
                            'Read $readCount/${guideArticles.length}'),
                        style: TextStyle(
                            color: purple,
                            fontSize: 12,
                            fontWeight: FontWeight.w700)),
                  ]),
                ])),
            IconButton.filledTonal(
                tooltip: s.t('Đã lưu', 'Saved'),
                onPressed: () {
                  search.clear();
                  setState(() {
                    category = 'saved';
                    topic = 'all';
                    query = '';
                    stage = 0;
                  });
                  if (scroll.hasClients) scroll.jumpTo(0);
                },
                icon: Icon(
                    category == 'saved'
                        ? MamaIcons.bookmarkSelected
                        : MamaIcons.bookmark,
                    color: purple))
          ]),
          if (!s.language.hasOriginalContent) ...[
            const SizedBox(height: 8),
            Text(
                s.t('Bài viết giáo dục có tiếng Anh và tiếng Việt.',
                    'Educational articles are available in English and Vietnamese.'),
                style: TextStyle(color: muted, fontSize: 12)),
          ],
          const SizedBox(height: 14),
          TextField(
              controller: search,
              textInputAction: TextInputAction.search,
              onChanged: (v) => setState(() => query = v.trim()),
              decoration: InputDecoration(
                  hintText: s.t('Tìm kiến thức…', 'Search articles…'),
                  prefixIcon: Icon(MamaIcons.search),
                  suffixIcon: query.isEmpty
                      ? null
                      : IconButton(
                          tooltip: s.t('Xóa tìm kiếm', 'Clear search'),
                          onPressed: () {
                            search.clear();
                            setState(() => query = '');
                          },
                          icon: Icon(MamaIcons.close)))),
          const SizedBox(height: 12),
          SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(children: [
                for (final cat in ['all', 'saved', 'read'])
                  Padding(
                      padding: const EdgeInsets.only(right: 7),
                      child: ChoiceChip(
                          label: Text(categoryLabel(s, cat)),
                          selected: cat == category,
                          onSelected: (_) => setCategory(cat))),
              ])),
          const SizedBox(height: 8),
          // Colored topic strip: one tap filters, color matches article art.
          SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(children: [
                for (final v in ['all', ...guideCategories])
                  Padding(
                    padding: const EdgeInsets.only(right: 7),
                    child: ChoiceChip(
                      key: ValueKey('topic-$v'),
                      showCheckmark: false,
                      label: Text(v == 'all'
                          ? s.t('Mọi chủ đề', 'All topics')
                          : categoryLabel(s, v)),
                      selected: topic == v,
                      backgroundColor:
                          v == 'all' ? surface : guideTopicColor(v),
                      selectedColor: purple,
                      labelStyle: TextStyle(
                          color: topic == v ? Colors.white : ink,
                          fontWeight: FontWeight.w700),
                      onSelected: (_) {
                        setState(() => topic = v);
                        if (scroll.hasClients) scroll.jumpTo(0);
                      },
                    ),
                  ),
              ])),
          Wrap(
              spacing: 8,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                ActionChip(
                    avatar:
                        Icon(MamaIcons.filter, size: 17, color: purple),
                    label: Text(guideStageLabel(s, stage)),
                    onPressed: () async {
                      final selected = await showMamaOptions<int>(c,
                          title: s.t('Giai đoạn thai kỳ', 'Pregnancy stage'),
                          subtitle: s.t(
                              'Lọc bài viết theo giai đoạn, không giới hạn nội dung được đọc.',
                              'Filter by stage; all articles remain available.'),
                          art: Clay.dueDate,
                          apply: s.t('Áp dụng', 'Apply'),
                          initial: stage,
                          options: [
                            for (final v in [0, 1, 2, 3, 4])
                              MamaOption(v, guideStageLabel(s, v),
                                  icon: MamaIcons.calendar)
                          ]);
                      if (selected != null && mounted)
                        setState(() => stage = selected);
                    }),
                if (!discover)
                  TextButton(
                      onPressed: clearFilters,
                      child: Text(s.t('Bỏ lọc', 'Clear filters'))),
              ]),
          const SizedBox(height: 10),
          MedicalNotice(state: s, compact: true),
          if (featured.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(
                s.t('Đọc trong tuần ${s.currentWeek}',
                    'Reading for week ${s.currentWeek}'),
                style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
            const SizedBox(height: 9),
            SizedBox(
              height: 214,
              child: ListView.separated(
                key: const ValueKey('guide-featured'),
                scrollDirection: Axis.horizontal,
                clipBehavior: Clip.none,
                itemCount: featured.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (c, i) =>
                    _FeaturedArticle(state: s, article: featured[i]),
              ),
            ),
          ],
          if (discover && s.ready) ...[
            const SizedBox(height: 12),
            SoftCard(
                color: lavender,
                padding: const EdgeInsets.all(12),
                onTap: () => openPage(c, WeekScreen(state: s)),
                child: Row(children: [
                  babySizes[s.currentWeek] == null
                      ? BabyStageArt(s.currentWeek, size: 72)
                      : SizeArtwork(babySizes[s.currentWeek]!.asset, size: 72),
                  const SizedBox(width: 10),
                  Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                        Text(
                            s.t('Bé tuần ${s.currentWeek}',
                                'Baby at week ${s.currentWeek}'),
                            style: const TextStyle(
                                fontSize: 19, fontWeight: FontWeight.w900)),
                        const SizedBox(height: 4),
                        Text(
                            s.t('Khám phá hành trình phát triển',
                                'Explore weekly development'),
                            style: TextStyle(
                                color: purple,
                                fontWeight: FontWeight.w700,
                                fontSize: 12)),
                      ])),
                  Icon(MamaIcons.chevronRight, color: purple)
                ])),
          ],
          const SizedBox(height: 14),
          Row(children: [
            Expanded(
                child: Text(
                    category == 'all'
                        ? (topic == 'all'
                            ? s.t('Bài viết', 'Articles')
                            : categoryLabel(s, topic))
                        : categoryLabel(s, category),
                    style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.w900))),
            Text(s.t('${list.length} bài viết', '${list.length} articles'),
                style: TextStyle(
                    color: muted, fontSize: 12, fontWeight: FontWeight.w600)),
          ]),
          const SizedBox(height: 9),
          if (list.isEmpty)
            emptyCard(category == 'saved' &&
                    topic == 'all' &&
                    query.isEmpty &&
                    stage == 0
                ? s.t(
                    'Chưa có bài viết đã lưu. Chạm biểu tượng đánh dấu để lưu bài.',
                    'No saved articles. Tap a bookmark to save one.')
                : s.t('Không tìm thấy bài viết phù hợp.',
                    'No matching articles.')),
        ]);
        return ListView.builder(
            controller: scroll,
            padding: const EdgeInsets.fromLTRB(18, 13, 18, 25),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            itemCount: list.length + 2,
            itemBuilder: (c, i) {
              if (i == 0) return header;
              if (i == list.length + 1)
                return Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                        s.t('Nội dung diễn giải từ NHS, MedlinePlus và CDC. Mỗi bài có liên kết nguồn.',
                            'Original educational summaries informed by NHS, MedlinePlus and CDC. Each article includes a reference.'),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: muted, fontSize: 12, height: 1.4)));
              final k = i - 1;
              final tile = Padding(
                  padding: const EdgeInsets.only(bottom: 9),
                  child: GuideArticleTile(
                      key: ValueKey(list[k].id), state: s, article: list[k]));
              // In-feed small native after the 3rd article, then every 6.
              if (k >= 2 && (k - 2) % 6 == 0 && k < list.length - 1) {
                return Column(children: [
                  tile,
                  SmallNativeAd(AdPlacement.guideList,
                      key: ValueKey('guide-ad-$k'),
                      padding: const EdgeInsets.only(bottom: 9)),
                ]);
              }
              return tile;
            });
      });
}

class _FeaturedArticle extends StatelessWidget {
  final MamaState state;
  final GuideArticle article;
  const _FeaturedArticle({required this.state, required this.article});
  @override
  Widget build(BuildContext c) {
    final s = state, a = article;
    return SizedBox(
      width: 210,
      child: SoftCard(
        key: ValueKey('featured-${a.id}'),
        padding: EdgeInsets.zero,
        onTap: () => openPage(c, ArticleScreen(state: s, article: a)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            height: 98,
            width: double.infinity,
            decoration: BoxDecoration(
                color: guideTopicColor(a.category),
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(20))),
            child: Center(child: ClayArt(articleArt(a), size: 84)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 9, 12, 10),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(categoryLabel(s, a.category),
                  style: TextStyle(
                      color: purple,
                      fontSize: 10,
                      fontWeight: FontWeight.w800)),
              const SizedBox(height: 3),
              Text(a.title.get(s.english),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w800, height: 1.2)),
              const SizedBox(height: 4),
              Text(
                  s.t('${a.readingMinutes(false)} phút đọc',
                      '${a.readingMinutes(true)} min read'),
                  style: TextStyle(color: muted, fontSize: 11)),
            ]),
          ),
        ]),
      ),
    );
  }
}

class GuideArticleTile extends StatelessWidget {
  final MamaState state;
  final GuideArticle article;
  const GuideArticleTile(
      {super.key, required this.state, required this.article});
  @override
  Widget build(BuildContext c) {
    final s = state, a = article;
    final saved = s.savedArticles.contains(a.id);
    return SoftCard(
        padding: const EdgeInsets.fromLTRB(10, 10, 4, 10),
        onTap: () => openPage(c, ArticleScreen(state: s, article: a)),
        child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
          Stack(clipBehavior: Clip.none, children: [
            Container(
                decoration: BoxDecoration(
                    color: guideTopicColor(a.category),
                    borderRadius: BorderRadius.circular(16)),
                child: ClayArt(articleArt(a), size: 65)),
            if (s.readArticles.contains(a.id))
              Positioned(
                right: -4,
                bottom: -4,
                child: Container(
                  key: ValueKey('read-badge-${a.id}'),
                  decoration: const BoxDecoration(
                      color: Colors.white, shape: BoxShape.circle),
                  child: Icon(MamaIcons.checkCircle,
                      color: purple, size: 20),
                ),
              ),
          ]),
          const SizedBox(width: 11),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(categoryLabel(s, a.category),
                    style: TextStyle(
                        color: purple,
                        fontSize: 10,
                        fontWeight: FontWeight.w800)),
                const SizedBox(height: 3),
                Text(a.title.get(s.english),
                    style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        height: 1.2)),
                const SizedBox(height: 4),
                Text(a.summary.get(s.english),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        color: muted, fontSize: 12, height: 1.3)),
                const SizedBox(height: 6),
                Wrap(
                    spacing: 6,
                    runSpacing: 3,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                          s.t('${a.readingMinutes(false)} phút đọc',
                              '${a.readingMinutes(true)} min read'),
                          style: TextStyle(color: muted, fontSize: 10)),
                      Text(a.sourceName,
                          style: TextStyle(color: muted, fontSize: 10)),
                      if (s.readArticles.contains(a.id))
                        Text(s.t('Đã đọc', 'Read'),
                            style: TextStyle(
                                color: purple,
                                fontWeight: FontWeight.w700,
                                fontSize: 10)),
                      if (a.urgent)
                        Tooltip(
                            message: s.t(
                                'Có hướng dẫn khi cần chăm sóc khẩn cấp',
                                'Includes urgent-care guidance'),
                            child: Icon(MamaIcons.warning,
                                size: 13, color: coral)),
                    ]),
              ])),
          IconButton(
              tooltip: saved
                  ? s.t('Bỏ lưu bài', 'Remove bookmark')
                  : s.t('Lưu bài', 'Save article'),
              onPressed: () => s.toggleArticle(a.id),
              icon: Icon(
                  saved ? MamaIcons.bookmarkSelected : MamaIcons.bookmark,
                  color: purple)),
        ]));
  }
}

class ArticleScreen extends StatelessWidget {
  final MamaState state;
  final GuideArticle article;
  const ArticleScreen({super.key, required this.state, required this.article});
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
      animation: state,
      builder: (c, _) {
        final s = state, a = article;
        final paragraphs = a.body.get(s.english).split(RegExp(r'\n\s*\n'));
        final related = guideArticles
            .where((r) => r.id != a.id && r.category == a.category)
            .take(3)
            .toList();
        final isSaved = s.savedArticles.contains(a.id);
        return Scaffold(
            appBar:
                MamaAppBar(title: Text(categoryLabel(s, a.category)), actions: [
              IconButton(
                  tooltip: isSaved
                      ? s.t('Bỏ lưu bài', 'Remove bookmark')
                      : s.t('Lưu bài', 'Save article'),
                  onPressed: () => s.toggleArticle(a.id),
                  icon: Icon(
                      isSaved ? MamaIcons.bookmarkSelected : MamaIcons.bookmark,
                      color: purple)),
            ]),
            body: ListView(
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 26),
                children: [
                  Container(
                      height: 166,
                      decoration: BoxDecoration(
                          color: guideTopicColor(a.category),
                          borderRadius: BorderRadius.circular(26)),
                      child: Center(child: ClayArt(articleArt(a), size: 148))),
                  const SizedBox(height: 15),
                  Wrap(spacing: 6, runSpacing: 6, children: [
                    Text(categoryLabel(s, a.category),
                        style: TextStyle(
                            color: purple,
                            fontWeight: FontWeight.w800,
                            fontSize: 12)),
                    Text('·',
                        style: TextStyle(color: muted, fontSize: 12)),
                    Text(
                        s.t('${a.readingMinutes(false)} phút đọc',
                            '${a.readingMinutes(true)} min read'),
                        style: TextStyle(color: muted, fontSize: 12)),
                    Text('·',
                        style: TextStyle(color: muted, fontSize: 12)),
                    Text(a.sourceName,
                        style: TextStyle(color: muted, fontSize: 12)),
                  ]),
                  const SizedBox(height: 7),
                  Text(a.title.get(s.english),
                      style: const TextStyle(
                          fontSize: 27,
                          fontWeight: FontWeight.w900,
                          height: 1.15)),
                  const SizedBox(height: 9),
                  Text(a.summary.get(s.english),
                      style: TextStyle(
                          color: muted, fontSize: 15, height: 1.4)),
                  const SizedBox(height: 13),
                  MedicalNotice(state: s, compact: true),
                  const SizedBox(height: 12),
                  if (a.urgent) ...[
                    SoftCard(
                        color: peach,
                        child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(MamaIcons.warning,
                                  color: coral, size: 23),
                              const SizedBox(width: 9),
                              Expanded(
                                  child: Text(
                                      s.t('Nếu có dấu hiệu đáng lo, ưu tiên liên hệ cơ sở y tế ngay. Không chờ ứng dụng.',
                                          'For concerning symptoms, seek medical care promptly. Do not wait for this app.'),
                                      style: const TextStyle(
                                          fontSize: 13,
                                          height: 1.4,
                                          fontWeight: FontWeight.w700))),
                            ])),
                    const SizedBox(height: 10),
                  ],
                  SoftCard(
                      padding: const EdgeInsets.all(17),
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            for (int i = 0; i < paragraphs.length; i++) ...[
                              if (i > 0) const SizedBox(height: 16),
                              SelectableText(paragraphs[i],
                                  style: const TextStyle(
                                      fontSize: 16, height: 1.65)),
                            ],
                          ])),
                  const SmallNativeAd(AdPlacement.article,
                      padding: EdgeInsets.only(top: 14)),
                  section(s.t('Nguồn tham khảo', 'Reference')),
                  SoftCard(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                        Row(children: [
                          Icon(MamaIcons.link, color: purple, size: 18),
                          const SizedBox(width: 8),
                          Expanded(
                              child: Text(a.sourceName,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 15))),
                        ]),
                        const SizedBox(height: 8),
                        InkWell(
                            key: const ValueKey('article-source-link'),
                            onTap: () => openReference(c, s, a.source),
                            child: Text(a.source,
                                style: TextStyle(
                                    color: purple,
                                    fontSize: 12,
                                    height: 1.4,
                                    decoration: TextDecoration.underline,
                                    decorationColor: purple))),
                        Wrap(spacing: 4, children: [
                          TextButton.icon(
                              key: const ValueKey('article-source-open'),
                              onPressed: () => openReference(c, s, a.source),
                              icon: Icon(MamaIcons.link),
                              label: Text(s.t('Mở liên kết', 'Open link'))),
                          TextButton.icon(
                              onPressed: () => copyReference(c, s, a.source),
                              icon: Icon(MamaIcons.copy),
                              label:
                                  Text(s.t('Sao chép liên kết', 'Copy link'))),
                        ]),
                      ])),
                  const SizedBox(height: 14),
                  FilledButton.icon(
                      onPressed: () => s.markArticleRead(a.id),
                      icon: Icon(s.readArticles.contains(a.id)
                          ? MamaIcons.checkCircle
                          : MamaIcons.check),
                      label: Text(s.readArticles.contains(a.id)
                          ? s.t('Đã đọc', 'Read')
                          : s.t('Đánh dấu đã đọc', 'Mark as read'))),
                  if (related.isNotEmpty) ...[
                    section(s.t('Đọc thêm cùng chủ đề', 'More on this topic')),
                    for (final r in related)
                      Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: GuideArticleTile(state: s, article: r)),
                  ],
                ]));
      });
}
