import '../ads.dart';
import 'dart:async';
import 'dart:ui' show FontFeature;
import 'package:flutter/material.dart';
import '../state.dart';
import '../theme.dart';
import '../event_motion.dart';
import '../sheets.dart';
import '../date_pickers.dart';
import 'calendar.dart';
import 'care.dart';
import 'insights.dart';
import 'medical_disclaimer.dart';
import 'photos.dart';
import 'extras.dart';
import 'routines.dart';
import 'pregnancy_extras.dart';
import 'pregnancy_calcs_screens.dart';
import '../guide_data.dart';
import '../baby_size.dart';
import '../extra_records.dart';
import 'reminder_shortcut.dart';

typedef ToolShortcut = ({
  Clay art,
  Color tint,
  String title,
  String detail,
  Widget page
});

/// "today", "yesterday", "3 days ago" for the latest saved entry.
String _ago(MamaState s, DateTime when) {
  final d = daysBetween(dayOnly(when), dayOnly(DateTime.now()));
  if (d <= 0) return s.t('hôm nay', 'today');
  if (d == 1) return s.t('hôm qua', 'yesterday');
  return s.t('$d ngày trước', '$d days ago');
}

/// Same number style as the glucose screen (56.8, 95).
String _glucoseValue(double v) {
  final text = v.toString();
  return text.endsWith('.0') ? text.substring(0, text.length - 2) : text;
}

T? _latest<T>(Iterable<T> items, DateTime Function(T) at) {
  T? best;
  for (final e in items) {
    if (best == null || at(e).isAfter(at(best))) best = e;
  }
  return best;
}

/// Tools that matter most at this point of the pregnancy, most urgent first.
List<Clay> _stagePicks(int week) {
  if (week >= 36) return [Clay.timer, Clay.kicks, Clay.bag];
  if (week >= 28) return [Clay.kicks, Clay.bloodPressure, Clay.bag];
  if (week >= 14) return [Clay.weight, Clay.babyBooties, Clay.photoAlbum];
  return [Clay.healthCheck, Clay.baby, Clay.medicalRecords];
}

class ToolsScreen extends StatelessWidget {
  final MamaState state;
  const ToolsScreen({super.key, required this.state});
  @override
  Widget build(BuildContext context) {
    final s = state;
    final done = s.bag.where((e) => e.done).length;
    final week = s.currentWeek;
    final now = DateTime.now();
    // Live one-line summaries; each falls back to a plain hint when empty.
    final checkedIn = s.dailyOn(now).hasData;
    final weight =
        _latest(s.logs.where((e) => e.weightKg != null), (e) => e.date);
    final vital = _latest(
        s.vitals.where((v) => v.systolic != null && v.diastolic != null),
        (v) => v.time);
    final next =
        s.upcomingAppointments.isEmpty ? null : s.upcomingAppointments.first;
    final nextIn =
        next == null ? null : daysBetween(dayOnly(now), dayOnly(next.date));
    final glucose = _latest(s.glucoseReadings, (g) => g.time);
    final openQuestions = s.visitQuestions.where((q) => !q.answered).length;
    final size = babySizes[week];
    final kick = _latest(s.kickHistory, (k) => k.end);
    final contractionsToday =
        s.contractions.where((c) => dayOnly(c.start) == dayOnly(now)).length;
    final tasksDone = s.tasks.where((e) => e.done).length;
    final shopDone = s.shopping.where((e) => e.done).length;
    final progress = <Clay, double>{
      if (s.bag.isNotEmpty) Clay.bag: done / s.bag.length,
      if (s.tasks.isNotEmpty) Clay.checklist: tasksDone / s.tasks.length,
      if (s.shopping.isNotEmpty) Clay.shopping: shopDone / s.shopping.length,
    };
    final health = <ToolShortcut>[
      (
        art: Clay.healthCheck,
        tint: rose,
        title: s.t('Nhật ký sức khỏe', 'Health check-in'),
        detail: checkedIn
            ? s.t('Đã ghi hôm nay', 'Logged today')
            : s.t('Chưa ghi hôm nay', 'Not logged today'),
        page: DailyHealthScreen(state: s)
      ),
      (
        art: Clay.healthReport,
        tint: lavender,
        title: s.t('Báo cáo sức khỏe', 'Health reports'),
        detail: s.t('Thống kê theo giai đoạn', 'Health trends'),
        page: HealthHistoryScreen(state: s)
      ),
      (
        art: Clay.weight,
        tint: rose,
        title: s.t('Cân nặng', 'Weight log'),
        detail: weight == null
            ? s.t('Chưa có số đo', 'No readings yet')
            : '${s.logTitle(weight)} · ${_ago(s, weight.date)}',
        page: WeightScreen(state: s)
      ),
      (
        art: Clay.bloodPressure,
        tint: peach,
        title: s.t('Huyết áp & mạch', 'Blood pressure'),
        detail: vital == null
            ? s.t('Ghi chỉ số', 'Record readings')
            : '${vital.systolic}/${vital.diastolic} · ${_ago(s, vital.time)}',
        page: VitalsScreen(state: s)
      ),
      (
        art: Clay.calendar,
        tint: lavender,
        title: s.t('Lịch khám', 'Appointments'),
        detail: nextIn == null
            ? s.t('Chưa có lịch hẹn', 'No upcoming visit')
            : nextIn == 0
                ? s.t('Hẹn khám hôm nay', 'Visit today')
                : nextIn == 1
                    ? s.t('Hẹn khám ngày mai', 'Visit tomorrow')
                    : s.t('Còn $nextIn ngày nữa', 'In $nextIn days'),
        page: AppointmentsScreen(state: s)
      ),
      (
        art: Clay.medicalRecords,
        tint: rose,
        title: s.t('Hồ sơ thai kỳ', 'Medical records'),
        detail: s.t('Siêu âm, xét nghiệm', 'Scans & tests'),
        page: MedicalRecordsScreen(state: s)
      ),
    ];
    health.addAll([
      (
        art: Clay.glucoseMeter,
        tint: peach,
        title: s.t('Đường huyết', 'Blood glucose'),
        detail: glucose == null
            ? s.t('Lưu số đo', 'Log readings')
            : '${_glucoseValue(glucose.value)} ${glucose.unit.label} · ${_ago(s, glucose.time)}',
        page: GlucoseScreen(state: s)
      ),
      (
        art: Clay.note,
        tint: lavender,
        title: s.t('Hỏi bác sĩ', 'Ask your doctor'),
        detail: openQuestions == 0
            ? s.t('Câu hỏi & trả lời', 'Visit questions')
            : s.t('$openQuestions câu chưa hỏi', '$openQuestions to ask'),
        page: VisitQuestionsScreen(state: s)
      ),
    ]);
    final babyTools = <ToolShortcut>[
      (
        art: Clay.babyBooties,
        tint: mint,
        title: s.t('Kích thước của bé', 'Baby size'),
        detail: size == null
            ? s.t('So sánh theo tuần', 'Weekly comparison')
            : s.english
                ? s.t(size.vi, size.en)
                : 'Bằng ${size.vi.toLowerCase()}',
        page: BabySizeScreen(state: s)
      ),
      (
        art: Clay.photoAlbum,
        tint: rose,
        title: s.t('Album thai kỳ', 'Pregnancy album'),
        detail: s.photos.isEmpty
            ? s.t('Lưu ảnh kỷ niệm', 'Save memories')
            : s.t('${s.photos.length} ảnh kỷ niệm',
                '${s.photos.length} memories'),
        page: PhotoAlbumScreen(state: s)
      ),
      (
        art: Clay.baby,
        tint: rose,
        title: s.t('Bé theo tuần', 'Baby week by week'),
        detail: s.t('Đang ở tuần $week', 'Now in week $week'),
        page: WeekScreen(state: s)
      ),
      (
        art: Clay.kicks,
        tint: lavender,
        title: s.t('Đếm cú đạp', 'Kick counter'),
        detail: kick == null
            ? s.t('Chuyển động của bé', 'Baby movements')
            : '${s.t('${kick.kicks.length} cú', '${kick.kicks.length} kicks')} · ${_ago(s, kick.end)}',
        page: KickScreen(state: s)
      ),
      (
        art: Clay.ultrasound,
        tint: mint,
        title: s.t('Cân nặng thai ước tính', 'Estimated fetal weight'),
        detail: s.t('Từ số đo siêu âm', 'From scan measurements'),
        page: FetalWeightScreen(state: s)
      ),
    ];
    babyTools.add((
      art: Clay.crib,
      tint: mint,
      title: s.t('Tên cho bé', 'Baby names'),
      detail: s.favoriteBabyNames.isEmpty
          ? s.t('Gợi ý & yêu thích', 'Ideas & favorites')
          : s.t('${s.favoriteBabyNames.length} tên yêu thích',
              '${s.favoriteBabyNames.length} favorites'),
      page: BabyNamesScreen(state: s)
    ));
    final birth = <ToolShortcut>[
      (
        art: Clay.timer,
        tint: peach,
        title: s.t('Bấm giờ cơn gò', 'Contraction timer'),
        detail: contractionsToday == 0
            ? s.t('Bấm giờ & lưu', 'Time and record')
            : s.t('$contractionsToday cơn hôm nay', '$contractionsToday today'),
        page: ContractionsScreen(state: s)
      ),
      (
        art: Clay.bag,
        tint: mint,
        title: s.t('Túi đi sinh', 'Hospital bag'),
        detail: s.t('$done/${s.bag.length} đã chuẩn bị',
            '$done/${s.bag.length} packed'),
        page: BagScreen(state: s)
      ),
      (
        art: Clay.checklist,
        tint: lavender,
        title: s.t('Việc cần làm', 'To-do list'),
        detail: s.t('$tasksDone/${s.tasks.length} việc đã xong',
            '$tasksDone/${s.tasks.length} done'),
        page: PreparationScreen(state: s)
      ),
      (
        art: Clay.shopping,
        tint: rose,
        title: s.t('Mua sắm cho bé', 'Baby shopping'),
        detail: s.t('$shopDone/${s.shopping.length} món đã mua',
            '$shopDone/${s.shopping.length} bought'),
        page: PreparationScreen(state: s, shopping: true)
      ),
      (
        art: Clay.birthPlan,
        tint: peach,
        title: s.t('Kế hoạch sinh', 'Birth plan'),
        detail: s.t('Mong muốn của mẹ', 'Your preferences'),
        page: BirthPlanScreen(state: s)
      ),
      (
        art: Clay.expenses,
        tint: lavender,
        title: s.t('Chi phí thai kỳ', 'Pregnancy expenses'),
        detail: s.t('Thống kê theo tháng', 'Monthly spending'),
        page: ExpensesScreen(state: s)
      ),
    ];
    birth.add((
      art: Clay.support,
      tint: peach,
      title: s.t('Danh bạ chăm sóc', 'Care contacts'),
      detail: s.careContacts.isEmpty
          ? s.t('Người hỗ trợ', 'Support contacts')
          : s.t('${s.careContacts.length} người hỗ trợ',
              '${s.careContacts.length} contacts'),
      page: CareContactsScreen(state: s)
    ));
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
      children: [
        Text(s.t('Công cụ cho mẹ', 'Your tools'),
            style: const TextStyle(
                fontWeight: FontWeight.w900, fontSize: 28, letterSpacing: -.8)),
        const SizedBox(height: 2),
        Text(
            s.t('Tuần $week · Tam cá nguyệt ${s.progress.trimester}',
                'Week $week · Trimester ${s.progress.trimester}'),
            style: TextStyle(
                color: muted, fontSize: 14, fontWeight: FontWeight.w600)),
        const SizedBox(height: 14),
        _picks(context, week, [...health, ...babyTools, ...birth],
            soon: nextIn != null && nextIn <= 7),
        const SizedBox(height: 12),
        MedicalNotice(state: s, compact: true),
        const SizedBox(height: 18),
        SectionTitle(s.t('Theo dõi sức khỏe', 'Health tracking')),
        const SizedBox(height: 10),
        _grid(context, health, rose),
        const SizedBox(height: 10),
        SoftCard(
          onTap: () => openPage(context, RoutinesScreen(state: s)),
          child: Row(children: [
            Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                    color: lavender, borderRadius: BorderRadius.circular(15)),
                child:
                    Icon(MamaIcons.checklist, color: purple, size: 25)),
            const SizedBox(width: 12),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(s.t('Lịch chăm sóc', 'My routines'),
                      style: const TextStyle(
                          fontWeight: FontWeight.w800, fontSize: 15)),
                  Text(
                      s.t('Lịch lặp lại · đánh dấu mỗi ngày',
                          'Repeat plans · daily checkmarks'),
                      style: TextStyle(color: muted, fontSize: 12)),
                ])),
            Icon(MamaIcons.chevronRight, color: purple),
          ]),
        ),
        const SizedBox(height: 18),
        SectionTitle(s.t('Theo dõi bé', 'Baby tracking')),
        const SizedBox(height: 10),
        _grid(context, babyTools, mint),
        const SizedBox(height: 18),
        SectionTitle(s.t('Chuẩn bị sinh', 'Birth preparation')),
        const SizedBox(height: 10),
        _grid(context, birth, peach, progress: progress),
        const SizedBox(height: 18),
        SoftCard(
            color: peach,
            onTap: () => openPage(
                context,
                ArticleScreen(
                    state: s,
                    article:
                        guideArticles.firstWhere((a) => a.id == 'warning'))),
            child: Row(children: [
              const ClayArt(Clay.safety, size: 58),
              const SizedBox(width: 12),
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text(
                        s.t('Dấu hiệu cần chăm sóc ngay',
                            'Urgent warning signs'),
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w800)),
                    Text(
                        s.t('Thông tin tham khảo từ CDC',
                            'CDC reference information'),
                        style: TextStyle(color: muted, fontSize: 12))
                  ])),
              Icon(MamaIcons.chevronRight, color: muted),
            ])),
        const SizedBox(height: 18),
        // Kept apart from the urgent-warning card so safety info stays first.
        const SmallNativeAd(AdPlacement.tools,
            padding: EdgeInsets.only(bottom: 6)),
        Text(
            s.t('Ứng dụng là nhật ký cá nhân, không chẩn đoán hay thay thế tư vấn y tế.',
                'A personal journal, not a diagnostic tool or substitute for medical advice.'),
            style: TextStyle(color: muted, fontSize: 12, height: 1.4)),
      ],
    );
  }

  /// Highlighted card with the tools that fit this week (plus a visit soon).
  Widget _picks(BuildContext context, int week, List<ToolShortcut> all,
      {required bool soon}) {
    final s = state;
    final keys = [if (soon) Clay.calendar, ..._stagePicks(week)].take(3);
    final picks = [
      for (final k in keys) ...all.where((t) => t.art == k).take(1)
    ];
    return Container(
      key: const ValueKey('tools-picks'),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
      decoration: claySurface(gradient: heroGradient, radius: 24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(MamaIcons.heart, color: coral, size: 20),
          const SizedBox(width: 6),
          Expanded(
            child: Text(s.t('Gợi ý cho tuần $week', 'Picked for week $week'),
                style: TextStyle(
                    fontWeight: FontWeight.w900, fontSize: 17, color: ink)),
          ),
        ]),
        const SizedBox(height: 4),
        for (final item in picks)
          InkWell(
            key: ValueKey('tool-pick-${item.art.name}'),
            borderRadius: BorderRadius.circular(16),
            onTap: () => openPage(context, item.page),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 7),
              child: Row(children: [
                ClayBadge(item.art, tint: item.tint, size: 48),
                const SizedBox(width: 12),
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text(item.title,
                          style: const TextStyle(
                              fontWeight: FontWeight.w800, fontSize: 15)),
                      Text(item.detail,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: muted, fontSize: 12)),
                    ])),
                Icon(MamaIcons.chevronRight, color: purple, size: 20),
              ]),
            ),
          ),
      ]),
    );
  }

  Widget _grid(BuildContext context, List<ToolShortcut> items, Color tint,
          {Map<Clay, double> progress = const {}}) =>
      LayoutBuilder(builder: (c, b) {
        final large = MediaQuery.textScalerOf(c).scale(14) > 18;
        final columns = large || b.maxWidth < 285 ? 1 : 2;
        // Each section keeps a faint wash of its own color.
        final wash = Color.lerp(tint, surface, .55)!;
        Widget card(ToolShortcut item) => SoftCard(
              key: ValueKey('tool-tile-${item.art.name}'),
              color: wash,
              padding: const EdgeInsets.fromLTRB(13, 12, 13, 12),
              onTap: () => openPage(context, item.page),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: columns == 1 ? 0 : 116),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        ClayBadge(item.art, tint: item.tint, size: 60),
                        const Spacer(),
                        Icon(MamaIcons.chevronRight,
                            color: muted, size: 19),
                      ]),
                      const SizedBox(height: 9),
                      Text(item.title,
                          style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                              height: 1.16)),
                      const SizedBox(height: 5),
                      Text(item.detail,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              color: muted, fontSize: 12, height: 1.2)),
                      if (progress[item.art] case final p?) ...[
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                              key: ValueKey('tool-progress-${item.art.name}'),
                              value: p,
                              minHeight: 6,
                              color: purple,
                              backgroundColor: Colors.white),
                        ),
                      ],
                    ]),
              ),
            );
        // Tiles settle in one after another when the tab first opens.
        Widget tile(ToolShortcut item) =>
            StaggeredEntrance(index: items.indexOf(item), child: card(item));
        return Column(children: [
          for (var i = 0; i < items.length; i += columns) ...[
            if (i > 0) const SizedBox(height: 10),
            if (columns == 1)
              tile(items[i])
            else
              IntrinsicHeight(
                  child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: tile(items[i])),
                  const SizedBox(width: 10),
                  Expanded(
                      child: i + 1 < items.length
                          ? tile(items[i + 1])
                          : const SizedBox.shrink()),
                ],
              )),
          ],
        ]);
      });
}

class KickScreen extends StatefulWidget {
  final MamaState state;
  const KickScreen({super.key, required this.state});
  @override
  State<KickScreen> createState() => _KickScreenState();
}

class _KickScreenState extends State<KickScreen> {
  Timer? timer;
  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && widget.state.kickStart != null) setState(() {});
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    return AnimatedBuilder(
      animation: s,
      builder: (c, _) {
        final count = s.currentKicks.length;
        final elapsed = s.kickStart == null
            ? Duration.zero
            : DateTime.now().difference(s.kickStart!);
        return Scaffold(
          appBar: MamaAppBar(
            title: Text(s.t('Đếm cú đạp', 'Kick counter')),
            actions: [
              IconButton(
                tooltip: s.t('Mục tiêu cá nhân', 'Personal goal'),
                onPressed: () => _goal(context, s),
                icon: Icon(MamaIcons.sliders),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              SoftCard(
                color: lavender,
                child: Column(
                  children: [
                    Text(
                      s.t('Phiên đếm hiện tại', 'Current session'),
                      style: TextStyle(
                        color: muted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: 188,
                      height: 188,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Positioned.fill(
                            child: TweenAnimationBuilder<double>(
                              tween: Tween(
                                  end: (count / s.kickGoal)
                                      .clamp(0, 1)
                                      .toDouble()),
                              duration: MediaQuery.disableAnimationsOf(c)
                                  ? Duration.zero
                                  : const Duration(milliseconds: 450),
                              curve: Curves.easeOutCubic,
                              builder: (_, v, __) => CircularProgressIndicator(
                                value: v,
                                strokeWidth: 12,
                                backgroundColor: Colors.white.withOpacity(.75),
                                color: violet,
                                strokeCap: StrokeCap.round,
                              ),
                            ),
                          ),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              HeartBurst(
                                key: const ValueKey('kick-burst'),
                                trigger: count,
                                when: triggerIncreased,
                                child: ClayPop(
                                  key: const ValueKey('kick-pop'),
                                  trigger: count,
                                  when: triggerIncreased,
                                  style: PopStyle.hop,
                                  child: const ClayArt(Clay.kicks, size: 55),
                                ),
                              ),
                              Text(
                                '$count',
                                style: const TextStyle(
                                  fontSize: 50,
                                  fontWeight: FontWeight.w900,
                                  height: 1.12,
                                ),
                              ),
                              Text(
                                s.t(
                                  'Mục tiêu ${s.kickGoal}',
                                  'Goal ${s.kickGoal}',
                                ),
                                style: TextStyle(color: muted),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      fmtDuration(elapsed),
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 24,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                    if (count >= s.kickGoal)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          s.t(
                            'Đã đạt mục tiêu ghi chép của mẹ',
                            'Your recording goal is reached',
                          ),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: coral,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    const SizedBox(height: 8),
                    Text(
                      s.t(
                        'Mục tiêu chỉ dùng để ghi chép cá nhân.',
                        'The goal is for personal logging only.',
                      ),
                      style: TextStyle(fontSize: 12, color: muted),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              infoCard(
                  s.t('Không có một số cú đạp cố định bảo đảm bé khỏe. Nếu thai máy ít, ngừng hoặc khác thường, liên hệ khoa sản ngay, không chờ đạt mục tiêu.',
                      'No fixed kick number establishes wellbeing. Contact maternity care immediately if movements decrease, stop or change. Do not wait for the goal.'),
                  color: peach,
                  icon: MamaIcons.warning),
              const SizedBox(height: 16),
              PrimaryAction(
                onPressed: () => s.addKick(),
                icon: MamaIcons.addCircle,
                label: s.t('Bé vừa chuyển động', 'Baby just moved'),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: count == 0 ? null : () => s.undoKick(),
                      icon: Icon(MamaIcons.undo),
                      label: Text(s.t('Hoàn tác', 'Undo')),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: count == 0
                          ? null
                          : () async {
                              await s.finishKicks();
                              if (context.mounted) {
                                toast(context,
                                    s.t('Đã lưu phiên đếm', 'Session saved'));
                                await offerReminderOnce(
                                    context, s, ReminderShortcutKind.kick);
                              }
                            },
                      icon: Icon(MamaIcons.checkCircle),
                      label: Text(s.t('Lưu phiên', 'Save session')),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              ReminderShortcut(state: s, kind: ReminderShortcutKind.kick),
              if (s.kickHistory.isNotEmpty) ...[
                const SizedBox(height: 25),
                SectionTitle(s.t('Khung giờ', 'Time of day')),
                const SizedBox(height: 10),
                KickPatternCard(state: s),
              ],
              const SizedBox(height: 25),
              SectionTitle(s.t('Lịch sử', 'History')),
              const SizedBox(height: 10),
              if (s.kickHistory.isEmpty)
                SoftCard(
                  child: Text(
                    s.t(
                      'Các phiên đã lưu sẽ xuất hiện ở đây.',
                      'Saved sessions will appear here.',
                    ),
                    style: TextStyle(color: muted),
                  ),
                ),
              ...s.kickHistory.asMap().entries.map(
                    (e) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: SoftCard(
                        child: Row(
                          children: [
                            IconTile(MamaIcons.heart, lavender),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    s.t(
                                      '${e.value.kicks.length} chuyển động',
                                      '${e.value.kicks.length} movements',
                                    ),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  Text(
                                    '${fmtDate(e.value.start)} · ${fmtClock(e.value.start)} · ${fmtDuration(e.value.end.difference(e.value.start))}',
                                    style: TextStyle(
                                      color: muted,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: s.t('Xóa', 'Delete'),
                              onPressed: () async {
                                if (await confirmDelete(context, s,
                                    subject: fmtDate(e.value.start),
                                    art: Clay.kicks))
                                  await s.removeKicks(e.key);
                              },
                              icon: Icon(
                                MamaIcons.delete,
                                color: muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _goal(BuildContext c, MamaState s) async {
    int goal = s.kickGoal;
    final selected = await showMamaSheet<int>(c,
        builder: (ctx) => StatefulBuilder(
            builder: (ctx, set) => MamaSheet(
                  title: s.t('Mục tiêu ghi chép', 'Recording goal'),
                  subtitle: s.t('Số lần muốn lưu trong một phiên',
                      'Movements to record in one session'),
                  art: Clay.kicks,
                  action: s.t('Lưu', 'Save'),
                  onSubmit: () => Navigator.pop(ctx, goal),
                  child: Column(children: [
                    SoftCard(
                        color: rose,
                        child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              IconButton.filledTonal(
                                  onPressed:
                                      goal > 1 ? () => set(() => goal--) : null,
                                  icon: Icon(MamaIcons.remove)),
                              Text('$goal',
                                  style: TextStyle(
                                      fontSize: 43,
                                      fontWeight: FontWeight.w900,
                                      color: purple)),
                              IconButton.filledTonal(
                                  onPressed: goal < 30
                                      ? () => set(() => goal++)
                                      : null,
                                  icon: Icon(MamaIcons.add)),
                            ])),
                    Slider(
                        value: goal.toDouble(),
                        min: 1,
                        max: 30,
                        divisions: 29,
                        onChanged: (v) => set(() => goal = v.round())),
                    Wrap(
                        spacing: 8,
                        children: [5, 10, 15, 20]
                            .map((n) => SheetChoice(
                                label: '$n',
                                selected: goal == n,
                                onTap: () => set(() => goal = n)))
                            .toList()),
                    const SizedBox(height: 14),
                    infoCard(s.t(
                        'Đây là mục tiêu ghi chép cá nhân, không phải ngưỡng đánh giá sức khỏe thai.',
                        'This is a personal recording goal, not a fetal health threshold.')),
                  ]),
                )));
    if (selected != null) await s.setKickGoal(selected);
  }
}

class ContractionsScreen extends StatefulWidget {
  final MamaState state;
  const ContractionsScreen({super.key, required this.state});
  @override
  State<ContractionsScreen> createState() => _ContractionsScreenState();
}

class _ContractionsScreenState extends State<ContractionsScreen> {
  Timer? timer;
  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && widget.state.contractionStart != null) setState(() {});
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    return AnimatedBuilder(
      animation: s,
      builder: (c, _) {
        final active = s.contractionStart != null;
        final elapsed = active
            ? DateTime.now().difference(s.contractionStart!)
            : Duration.zero;
        final latest = s.contractions.isEmpty ? null : s.contractions.first;
        final interval = s.contractions.length < 2
            ? null
            : s.contractions[0].start.difference(s.contractions[1].start);
        return Scaffold(
          appBar: MamaAppBar(
            title: Text(s.t('Bấm giờ cơn gò', 'Contraction timer')),
          ),
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              SoftCard(
                color: lavender,
                child: Column(
                  children: [
                    Text(
                      active
                          ? s.t('Đang bấm giờ', 'Timing in progress')
                          : s.t('Sẵn sàng', 'Ready to record'),
                      style: TextStyle(
                        color: muted,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 20),
                    AnimatedContainer(
                      key: const ValueKey('timer-ring'),
                      duration: MediaQuery.disableAnimationsOf(c)
                          ? Duration.zero
                          : const Duration(milliseconds: 900),
                      curve: Curves.easeInOut,
                      width: 190,
                      height: 190,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(.65),
                        border: Border.all(
                          width: 9,
                          color: active ? violet : Colors.white,
                        ),
                        // While timing, the ring breathes once per second.
                        boxShadow: [
                          BoxShadow(
                            color: violet.withOpacity(
                                active && elapsed.inSeconds.isEven ? .34 : 0),
                            blurRadius: 22,
                            spreadRadius: 3,
                          ),
                        ],
                      ),
                      child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  ClayPop(
                                    key: const ValueKey('timer-tick'),
                                    trigger: active ? elapsed.inSeconds : null,
                                    when: triggerSet,
                                    style: PopStyle.tick,
                                    child: const ClayArt(Clay.timer, size: 65),
                                  ),
                                  Text(
                                    fmtDuration(elapsed),
                                    style: const TextStyle(
                                      fontSize: 38,
                                      fontWeight: FontWeight.w900,
                                      fontFeatures: [
                                        FontFeature.tabularFigures()
                                      ],
                                    ),
                                  ),
                                ],
                              ))),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      active
                          ? s.t(
                              'Nhấn kết thúc khi cơn gò chấm dứt.',
                              'Tap stop when it ends.',
                            )
                          : s.t(
                              'Nhấn bắt đầu để ghi một cơn gò.',
                              'Tap start to record a contraction.',
                            ),
                      textAlign: TextAlign.center,
                      style: TextStyle(color: muted),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              PrimaryAction(
                onPressed: () => s.toggleContraction(),
                icon: active ? MamaIcons.stop : MamaIcons.play,
                label: active
                    ? s.t('Kết thúc & lưu', 'Stop & save')
                    : s.t('Bắt đầu', 'Start timer'),
              ),
              const SizedBox(height: 17),
              Row(
                children: [
                  Expanded(
                    child: _metric(
                      s.t('Thời lượng gần nhất', 'Last duration'),
                      latest == null ? '—' : fmtDuration(latest.duration),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _metric(
                      s.t('Khoảng cách gần nhất', 'Start-to-start interval'),
                      interval == null ? '—' : fmtDuration(interval),
                    ),
                  ),
                ],
              ),
              if (s.contractions.isNotEmpty) ...[
                const SizedBox(height: 23),
                SectionTitle(s.t('Xu hướng', 'Trend')),
                const SizedBox(height: 10),
                ContractionTrendCard(state: s),
              ],
              const SizedBox(height: 23),
              SectionTitle(s.t('Lịch sử cơn gò', 'Contraction history')),
              const SizedBox(height: 10),
              if (s.contractions.isEmpty)
                SoftCard(
                  child: Text(
                    s.t(
                      'Chưa có cơn gò được ghi lại.',
                      'No contractions recorded yet.',
                    ),
                    style: TextStyle(color: muted),
                  ),
                ),
              ...s.contractions.asMap().entries.map((e) {
                final older = e.key + 1 < s.contractions.length
                    ? s.contractions[e.key + 1]
                    : null;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: SoftCard(
                    child: Row(
                      children: [
                        IconTile(MamaIcons.timer, peach),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                fmtDate(e.value.start) +
                                    ' · ' +
                                    fmtClock(e.value.start),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                s.t('Thời lượng', 'Duration') +
                                    ': ' +
                                    fmtDuration(e.value.duration),
                                style: TextStyle(
                                  color: muted,
                                  fontSize: 13,
                                ),
                              ),
                              if (older != null)
                                Text(
                                  s.t('Khoảng cách', 'Interval') +
                                      ': ' +
                                      fmtDuration(
                                        e.value.start.difference(older.start),
                                      ),
                                  style: TextStyle(
                                    color: muted,
                                    fontSize: 12,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: s.t('Xóa', 'Delete'),
                          onPressed: () async {
                            if (await confirmDelete(context, s,
                                subject: fmtDate(e.value.start),
                                art: Clay.timer))
                              await s.removeContraction(e.key);
                          },
                          icon: Icon(
                            MamaIcons.delete,
                            color: muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
              const SizedBox(height: 12),
              Text(
                s.t(
                  'Chỉ ghi thời gian, không chẩn đoán chuyển dạ. Nếu vỡ ối, ra máu, thai máy giảm hoặc nghi chuyển dạ trước 37 tuần, liên hệ khoa sản ngay.',
                  'Timing only, not a diagnosis. Seek urgent maternity advice for ruptured membranes, bleeding, reduced movements or suspected labour before 37 weeks.',
                ),
                style: TextStyle(color: muted, fontSize: 12),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _metric(String label, String value) => SoftCard(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(color: muted, fontSize: 12)),
            const SizedBox(height: 5),
            Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 25),
            ),
          ],
        ),
      );
}

class BagScreen extends StatelessWidget {
  final MamaState state;
  const BagScreen({super.key, required this.state});
  @override
  Widget build(BuildContext context) {
    final s = state;
    final groups = {
      'mom': s.t('Cho mẹ', 'For mama'),
      'baby': s.t('Cho bé', 'For baby'),
      'other': s.t('Đồ dùng khác', 'Other essentials'),
    };
    return AnimatedBuilder(
      animation: s,
      builder: (c, _) {
        final n = s.bag.where((e) => e.done).length;
        return Scaffold(
          appBar: MamaAppBar(
            title: Text(s.t('Túi đi sinh', 'Hospital bag')),
          ),
          bottomNavigationBar: SafeArea(
              child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                  child: PrimaryAction(
                      onPressed: () => _add(context, s, groups),
                      icon: MamaIcons.add,
                      label: s.t('Thêm vật dụng', 'Add an item')))),
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              SoftCard(
                color: lavender,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      HeartBurst(
                        key: const ValueKey('bag-burst'),
                        trigger: s.bag.isNotEmpty && n == s.bag.length,
                        when: (a, b) => b == true,
                        count: 7,
                        spread: 1.25,
                        child: ClayPop(
                          key: const ValueKey('bag-pop'),
                          trigger: n,
                          when: triggerIncreased,
                          style: PopStyle.hop,
                          child: const ClayArt(Clay.bag, size: 82),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                            Text(s.t('Đã chuẩn bị', 'Packed'),
                                style: TextStyle(
                                    color: muted, fontWeight: FontWeight.w600)),
                            const SizedBox(height: 4),
                            Text('$n / ${s.bag.length}',
                                style: const TextStyle(
                                    fontSize: 35, fontWeight: FontWeight.w900)),
                          ])),
                    ]),
                    const SizedBox(height: 13),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(end: s.bag.isEmpty ? 0 : n / s.bag.length),
                        duration: MediaQuery.disableAnimationsOf(c)
                            ? Duration.zero
                            : const Duration(milliseconds: 400),
                        curve: Curves.easeOutCubic,
                        builder: (_, v, __) => LinearProgressIndicator(
                          value: v,
                          minHeight: 9,
                          color: violet,
                          backgroundColor: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              ...groups.entries.map(
                (g) => Padding(
                  padding: const EdgeInsets.only(top: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SectionTitle(
                        g.value,
                        // Per-group count so mom sees which part is behind.
                        action: Text(
                          '${s.bag.where((e) => e.group == g.key && e.done).length}/${s.bag.where((e) => e.group == g.key).length}',
                          key: ValueKey('bag-count-${g.key}'),
                          style: TextStyle(
                              color: muted, fontWeight: FontWeight.w700),
                        ),
                      ),
                      const SizedBox(height: 9),
                      SoftCard(
                        padding: const EdgeInsets.symmetric(
                          vertical: 5,
                          horizontal: 8,
                        ),
                        child: Column(
                          children: [
                            if (!s.bag.any((e) => e.group == g.key))
                              Padding(
                                padding: const EdgeInsets.all(12),
                                child: Text(
                                  s.t('Chưa có mục nào', 'No items yet'),
                                  style: TextStyle(color: muted),
                                ),
                              ),
                            ...s.bag.where((e) => e.group == g.key).map(
                                  (e) => Row(
                                    children: [
                                      Expanded(
                                        child: CheckboxListTile(
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                            horizontal: 6,
                                          ),
                                          controlAffinity:
                                              ListTileControlAffinity.leading,
                                          value: e.done,
                                          onChanged: (_) => s.toggleBag(e.id),
                                          title: Text(
                                            s.t(e.vi, e.en),
                                            style: TextStyle(
                                              decoration: e.done
                                                  ? TextDecoration.lineThrough
                                                  : null,
                                              color: e.done ? muted : ink,
                                            ),
                                          ),
                                        ),
                                      ),
                                      IconButton(
                                        tooltip: s.t('Xóa', 'Delete'),
                                        onPressed: () async {
                                          if (await confirmDelete(context, s,
                                              subject: s.t(e.vi, e.en),
                                              art: Clay.bag))
                                            await s.removeBag(e.id);
                                        },
                                        icon: Icon(
                                          MamaIcons.close,
                                          size: 19,
                                          color: muted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _add(
    BuildContext c,
    MamaState s,
    Map<String, String> groups,
  ) async {
    final controller = TextEditingController();
    String group = 'mom';
    final ok = await showMamaSheet<bool>(c,
        builder: (ctx) => StatefulBuilder(
            builder: (ctx, set) => MamaSheet(
                  title: s.t('Thêm vật dụng', 'Add item'),
                  subtitle: s.t('Chuẩn bị túi đi sinh của mẹ',
                      'Prepare your hospital bag'),
                  art: Clay.bag,
                  action: s.t('Thêm vào túi', 'Add to bag'),
                  onSubmit: controller.text.trim().isEmpty
                      ? null
                      : () => Navigator.pop(ctx, true),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SheetLabel(s.t('Danh mục', 'Category')),
                        Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: groups.entries
                                .map((e) => SheetChoice(
                                    label: e.value,
                                    icon: e.key == 'baby'
                                        ? MamaIcons.baby
                                        : e.key == 'mom'
                                            ? MamaIcons.profile
                                            : MamaIcons.bag,
                                    selected: group == e.key,
                                    onTap: () => set(() => group = e.key)))
                                .toList()),
                        const SizedBox(height: 16),
                        TextField(
                            controller: controller,
                            maxLength: 100,
                            textCapitalization: TextCapitalization.sentences,
                            decoration: sheetInput(
                                s.t('Tên vật dụng', 'Item name'),
                                MamaIcons.bag),
                            onChanged: (_) => set(() {})),
                      ]),
                )));
    if (ok == true) await s.addBag(controller.text, group);
    controller.dispose();
  }
}

class WeightScreen extends StatefulWidget {
  final MamaState state;
  const WeightScreen({super.key, required this.state});
  @override
  State<WeightScreen> createState() => _WeightScreenState();
}

class _WeightScreenState extends State<WeightScreen> {
  int limit = 7;
  double? _weight(LogEntry entry, WeightUnit unit) {
    final kg = entry.weightKg;
    return kg == null ? null : unit.fromKilograms(kg);
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    return AnimatedBuilder(
      animation: s,
      builder: (c, _) {
        final items = s.logs.where((e) => e.type == 'weight').toList()
          ..sort((a, b) => b.date.compareTo(a.date));
        final readings = items.take(limit).toList().reversed.toList();
        final unit = s.weightUnit;
        double? weight(LogEntry entry) => _weight(entry, unit);
        final valid = readings.map(weight).whereType<double>().toList();
        final delta = valid.length >= 2 ? valid.last - valid.first : null;
        return Scaffold(
          appBar:
              MamaAppBar(title: Text(s.t('Nhật ký cân nặng', 'Weight diary'))),
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              SoftCard(
                color: rose,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      IconTile(MamaIcons.weight, Colors.white),
                      const Spacer(),
                      SizedBox(
                          width: 144,
                          child: WeightUnitSwitch(
                            unit: unit,
                            keyPrefix: 'weight-screen',
                            onChanged: (value) => s.setWeightUnit(value),
                          )),
                    ]),
                    const SizedBox(height: 10),
                    Text(
                      s.t('Lần ghi gần nhất', 'Latest entry'),
                      style: TextStyle(color: muted),
                    ),
                    Text(
                      items.isEmpty ? '—' : s.logTitle(items.first),
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 37,
                      ),
                    ),
                    if (items.isNotEmpty)
                      Text(
                        fmtDate(items.first.date),
                        style: TextStyle(color: muted),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              PrimaryAction(
                onPressed: () => _add(context, s),
                icon: MamaIcons.add,
                label: s.t('Ghi cân nặng', 'Log weight'),
              ),
              if (!s.isPostpartum) ...[
                const SizedBox(height: 12),
                WeightGainReferenceCard(
                    state: s,
                    latestKg: items.isEmpty ? null : items.first.weightKg),
              ],
              if (items.isNotEmpty) ...[
                section(s.t('Xu hướng cân nặng', 'Weight trend'),
                    art: Clay.weight),
                SoftCard(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                      Wrap(spacing: 7, runSpacing: 7, children: [
                        for (final n in [7, 14, 30])
                          ChoiceChip(
                              label: Text(s.t('$n lần', '$n readings')),
                              selected: limit == n,
                              onSelected: (_) => setState(() => limit = n)),
                      ]),
                      const SizedBox(height: 10),
                      if (delta != null)
                        Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Row(children: [
                              Expanded(
                                  child: Text(
                                      s.t('Thay đổi trong giai đoạn',
                                          'Change within selected readings'),
                                      style: TextStyle(
                                          color: muted, fontSize: 12))),
                              Text(
                                  '${delta >= 0 ? '+' : ''}${delta.toStringAsFixed(1)} ${unit.name}',
                                  style: TextStyle(
                                      color: purple,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 19)),
                            ])),
                      HistoryChart(
                          values: readings.map(weight).toList(),
                          labels: readings
                              .map((e) => '${e.date.day}/${e.date.month}')
                              .toList(),
                          color: violet,
                          unit: unit.name,
                          zeroBaseline: false,
                          english: s.english),
                    ])),
                const SizedBox(height: 10),
                infoCard(s.t(
                    'Số đo được lưu theo lịch sử cá nhân, không đặt mục tiêu tăng hoặc giảm cân.',
                    'Measurements are your personal history, without weight-change targets.')),
              ],
              const SizedBox(height: 22),
              SectionTitle(s.t('Lịch sử', 'History')),
              const SizedBox(height: 10),
              if (items.isEmpty)
                SoftCard(
                  child: Text(
                    s.t('Chưa có số đo nào.', 'No measurements yet.'),
                    style: TextStyle(color: muted),
                  ),
                ),
              ...items.map(
                (e) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: SoftCard(
                    child: Row(
                      children: [
                        IconTile(MamaIcons.weight, rose),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                s.logTitle(e),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w900,
                                  fontSize: 19,
                                ),
                              ),
                              Text(
                                fmtDate(e.date),
                                style: TextStyle(color: muted),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                            tooltip: s.t('Sửa', 'Edit'),
                            onPressed: () =>
                                showWeightEditor(context, s, entry: e),
                            icon: Icon(MamaIcons.edit, color: purple)),
                        IconButton(
                          tooltip: s.t('Xóa', 'Delete'),
                          onPressed: () async {
                            if (await confirmDelete(context, s,
                                subject: s.logTitle(e),
                                art: Clay.weight)) await s.removeLog(e.id);
                          },
                          icon: Icon(
                            MamaIcons.delete,
                            color: muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _add(BuildContext c, MamaState s) => showWeightEditor(c, s);
}

/// Compact, accessible unit switch matching the existing purple/rose UI.
class WeightUnitSwitch extends StatelessWidget {
  final WeightUnit unit;
  final ValueChanged<WeightUnit> onChanged;
  final String keyPrefix;
  const WeightUnitSwitch(
      {super.key,
      required this.unit,
      required this.onChanged,
      required this.keyPrefix});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: .85),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: lilacBorder),
        ),
        child: Row(children: [
          for (final option in WeightUnit.values)
            Expanded(
                child: Semantics(
              button: true,
              selected: option == unit,
              child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    key: ValueKey('$keyPrefix-${option.name}'),
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => onChanged(option),
                    child: AnimatedContainer(
                      duration: MediaQuery.disableAnimationsOf(context)
                          ? Duration.zero
                          : const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(
                          vertical: 11, horizontal: 4),
                      decoration: BoxDecoration(
                        color: option == unit ? purple : Colors.transparent,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(option.name,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: option == unit ? Colors.white : muted)),
                    ),
                  )),
            )),
        ]),
      );
}

Future<void> showWeightEditor(BuildContext c, MamaState s,
    {LogEntry? entry}) async {
  final draft = WeightDraft(s.weightUnit, entry?.weightKg);
  final controller = TextEditingController(text: draft.text);
  final note = TextEditingController(text: entry?.note ?? '');
  final form = GlobalKey<FormState>();
  DateTime date = entry?.date ?? dayOnly(DateTime.now());
  bool busy = false;
  final id = entry?.id ?? s.newId();
  final recent = s.logs
      .where((e) => e.type == 'weight' && e.weightKg != null)
      .toList()
    ..sort((a, b) => b.date.compareTo(a.date));
  void setText(String value) {
    controller.value = TextEditingValue(
        text: value, selection: TextSelection.collapsed(offset: value.length));
  }

  try {
    await showMamaSheet<void>(c,
        builder: (ctx) => StatefulBuilder(
              builder: (ctx, set) => MamaSheet(
                title: s.t('Ghi cân nặng', 'Log weight'),
                subtitle: s.t('Theo dõi số đo của mẹ theo thời gian',
                    'Track your measurements over time'),
                art: Clay.weight,
                action: s.t('Lưu cân nặng', 'Save weight'),
                busy: busy,
                onSubmit: () async {
                  if (busy || !form.currentState!.validate()) return;
                  set(() => busy = true);
                  final ok = await s.putWeight(
                      id: id,
                      kilograms: draft.kilograms!,
                      unit: draft.unit,
                      date: date,
                      note: note.text.trim());
                  if (!ctx.mounted) return;
                  if (ok) {
                    Navigator.pop(ctx);
                  } else {
                    set(() => busy = false);
                    ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
                        content: Text(s.t('Không thể lưu dữ liệu. Hãy thử lại.',
                            'Could not save data. Try again.'))));
                  }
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
                                Row(children: [
                                  Expanded(
                                      child: Text(s.t('Cân nặng', 'Weight'),
                                          style: TextStyle(
                                              color: muted,
                                              fontWeight: FontWeight.w700))),
                                  SizedBox(
                                      width: 144,
                                      child: WeightUnitSwitch(
                                        unit: draft.unit,
                                        keyPrefix: 'weight-editor',
                                        onChanged: (unit) {
                                          if (busy || unit == draft.unit) {
                                            return;
                                          }
                                          set(() {
                                            draft.select(unit);
                                            // Preserve the exact measurement instead of converting
                                            // an already rounded representation a second time.
                                            if (draft.kilograms != null) {
                                              setText(draft.text);
                                            } else {
                                              // Preserve unfinished input and validate it in
                                              // the newly selected unit.
                                              draft.input(controller.text);
                                            }
                                          });
                                        },
                                      )),
                                ]),
                                const SizedBox(height: 12),
                                TextFormField(
                                  key: const ValueKey('weight-input'),
                                  controller: controller,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                      fontSize: 34,
                                      fontWeight: FontWeight.w900,
                                      color: purple),
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                          decimal: true),
                                  decoration: InputDecoration(
                                      hintText: '0.0',
                                      suffixText: draft.unit.name),
                                  onChanged: draft.input,
                                  validator: (_) =>
                                      WeightUnit.validKilograms(draft.kilograms)
                                          ? null
                                          : s.t('Nhập số hợp lệ',
                                              'Enter a valid number'),
                                ),
                                if (recent.isNotEmpty)
                                  TextButton.icon(
                                    onPressed: () => set(() {
                                      draft.kilograms = recent.first.weightKg;
                                      setText(draft.text);
                                    }),
                                    icon: Icon(MamaIcons.history),
                                    label: Text(s.t('Dùng số đo gần nhất',
                                        'Use last measurement')),
                                  ),
                              ],
                            )),
                        const SizedBox(height: 14),
                        SheetPicker(
                          label: s.t('Ngày cân', 'Measurement date'),
                          value: fmtDate(date),
                          icon: MamaIcons.calendar,
                          onTap: () async {
                            final d = await showMamaDatePicker(
                                context: ctx,
                                english: s.english,
                                title: s.t('Ngày cân', 'Measurement date'),
                                initialDate: dayOnly(date),
                                firstDate: DateTime(1900),
                                lastDate: DateTime.now());
                            if (d != null && ctx.mounted) set(() => date = d);
                          },
                        ),
                        const SizedBox(height: 14),
                        TextField(
                          controller: note,
                          maxLength: 300,
                          maxLines: 2,
                          decoration: sheetInput(
                              s.t('Ghi chú tùy chọn', 'Optional note'),
                              MamaIcons.note),
                        ),
                      ],
                    )),
              ),
            ));
  } finally {
    controller.dispose();
    note.dispose();
  }
}
