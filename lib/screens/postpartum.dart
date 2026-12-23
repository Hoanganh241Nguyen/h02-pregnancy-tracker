import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../state.dart';
import '../clay_motion.dart';
import '../theme.dart';
import '../sheets.dart';
import '../date_pickers.dart';
import '../mama_dialogs.dart';
import '../guide_data.dart';
import 'care.dart';
import 'tools.dart';
import 'photos.dart';
import 'insights.dart';
import 'extras.dart';
import '../trend_chart.dart';
import 'routines.dart';
import 'pregnancy_extras.dart';
import 'notification_settings.dart';
import 'medical_disclaimer.dart';
import '../onboarding_ads.dart';
import 'engagement_card.dart';
import 'due_date_fireworks.dart';
import 'reminder_shortcut.dart';

String careTitle(MamaState s, CareLogKind k) => switch (k) {
      CareLogKind.feeding => s.t('Cữ bú', 'Feeding'),
      CareLogKind.diaper => s.t('Thay tã', 'Diaper change'),
      CareLogKind.sleep => s.t('Giấc ngủ', 'Sleep'),
      CareLogKind.mood => s.t('Tâm trạng mẹ', 'Mom’s mood'),
      CareLogKind.growth => s.t('Tăng trưởng của bé', 'Baby growth'),
    };
Clay careArt(CareLogKind k) => switch (k) {
      CareLogKind.feeding => Clay.feedingBottle,
      CareLogKind.diaper => Clay.diaper,
      CareLogKind.sleep => Clay.crib,
      CareLogKind.mood => Clay.postpartumMood,
      CareLogKind.growth => Clay.babyScale,
    };
String careChoice(MamaState s, String v) => switch (v) {
      'breast' => s.t('Bú mẹ', 'Breast'),
      'bottle' => s.t('Bú bình', 'Bottle'),
      'other' => s.t('Khác', 'Other'),
      'wet' => s.t('Tã ướt', 'Wet'),
      'dirty' => s.t('Tã bẩn', 'Dirty'),
      'both' => s.t('Cả hai', 'Both'),
      'good' => s.t('Vui vẻ', 'Happy'),
      'okay' => s.t('Bình thường', 'Okay'),
      'low' => s.t('Buồn', 'Low'),
      'worried' => s.t('Lo lắng', 'Worried'),
      'sleep' => s.t('Đã ngủ', 'Slept'),
      'weight' => s.t('Cân nặng', 'Weight'),
      'length' => s.t('Chiều dài', 'Length'),
      'head' => s.t('Vòng đầu', 'Head'),
      _ => s.t('Số đo', 'Measurement'),
    };
String careReading(MamaState s, BabyCareLog e) {
  final v = e.value;
  if (v == null) return careChoice(s, e.choice);
  final n =
      v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(1);
  return switch (e.kind) {
    CareLogKind.sleep => '${v.toInt() ~/ 60}h ${v.toInt() % 60}m',
    CareLogKind.growth =>
      '${careChoice(s, e.choice)} · ${growthValue(s, e.choice, v)}',
    _ => '${careChoice(s, e.choice)} · $n mL',
  };
}

String _cm(double v) =>
    v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(1);

/// Weight follows the chosen kg/lbs unit; length and head are always cm.
String growthValue(MamaState s, String choice, double v) =>
    choice == 'weight' ? s.weightUnit.reading(v) : '${_cm(v)} cm';

Future<void> showBirthConfirmation(BuildContext context, MamaState s) =>
    showMamaSheet<void>(
      context,
      dismissible: false,
      draggable: false,
      builder: (_) => _BirthEditor(state: s),
    );

class _BirthEditor extends StatefulWidget {
  final MamaState state;
  const _BirthEditor({required this.state});
  @override
  State<_BirthEditor> createState() => _BirthEditorState();
}

class _BirthEditorState extends State<_BirthEditor> {
  late final TextEditingController name = TextEditingController(
    text: widget.state.babyProfile?.name ?? '',
  );
  late DateTime date =
      widget.state.babyProfile?.birthday ?? dayOnly(DateTime.now());
  bool busy = false;
  String? issue;
  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    return MamaSheet(
      title: s.isPostpartum
          ? s.t('Hồ sơ của bé', 'Baby profile')
          : s.t('Bé đã chào đời', 'Baby has arrived'),
      subtitle: s.t(
        'Một chương mới của mẹ và bé',
        'A new chapter for mom and baby',
      ),
      art: Clay.skinContact,
      action: s.isPostpartum
          ? s.t('Lưu thay đổi', 'Save changes')
          : s.t('Bắt đầu sau sinh', 'Start postpartum'),
      busy: busy,
      onSubmit: busy
          ? null
          : () async {
              setState(() => busy = true);
              final ok = await s.confirmBirth(
                BabyProfile(birthday: date, name: name.text),
              );
              if (!mounted) return;
              if (ok)
                Navigator.pop(context);
              else
                setState(() {
                  busy = false;
                  issue = s.t(
                    'Kiểm tra ngày sinh và nhật ký đã ghi.',
                    'Check the birth date and existing care logs.',
                  );
                });
            },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Center(child: ClayMotion(Clay.skinContact, size: 124)),
          Text(
            s.t(
              'Chỉ xác nhận khi bé đã sinh. Nhật ký thai kỳ và ảnh của mẹ vẫn được giữ lại.',
              'Confirm only after birth. Your pregnancy journal and photos stay with you.',
            ),
            textAlign: TextAlign.center,
            style: TextStyle(color: muted, height: 1.4),
          ),
          const SizedBox(height: 18),
          SheetPicker(
            label: s.t('Ngày sinh của bé', 'Baby’s birth date'),
            value: fmtDate(date),
            icon: MamaIcons.calendar,
            onTap: () async {
              final v = await showMamaDatePicker(
                context: context,
                initialDate: date,
                firstDate: s.earliestBirthDate,
                lastDate: DateTime.now(),
                english: s.english,
              );
              if (v != null && mounted) setState(() => date = v);
            },
          ),
          const SizedBox(height: 12),
          TextField(
            controller: name,
            maxLength: 40,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              labelText: s.t('Tên bé (không bắt buộc)', 'Baby name (optional)'),
            ),
          ),
          if (issue != null) Text(issue!, style: TextStyle(color: coral)),
        ],
      ),
    );
  }
}

/// The exact due date is celebrated once, without claiming that birth occurred.
Future<bool?> showDueMilestone(BuildContext context, MamaState s) =>
    showMamaSheet<bool>(
      context,
      dismissible: false,
      draggable: false,
      builder: (_) => _DueMilestone(state: s),
    );

class _DueMilestone extends StatelessWidget {
  final MamaState state;
  const _DueMilestone({required this.state});
  @override
  Widget build(BuildContext context) {
    final s = state;
    return MamaSheet(
      title: s.t('Ngày dự sinh đã đến!', 'Your due date is here!'),
      subtitle: fmtDate(s.dueDate!),
      art: Clay.dueDate,
      action: s.t('Bé đã chào đời', 'Baby has arrived'),
      onSubmit: () {
        Navigator.pop(context, true);
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(
            height: 190,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned.fill(child: DueDateFireworks()),
                ClayMotion(Clay.mother, size: 166),
              ],
            ),
          ),
          Text(
            s.t(
              'Mẹ đã đi một hành trình thật dài.',
              'You have come such a long way.',
            ),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.w900,
              height: 1.15,
            ),
          ),
          const SizedBox(height: 9),
          Text(
            s.t(
              'Ngày dự sinh là mốc ước tính. Bé có thể đến sớm hoặc muộn hơn. Mamá luôn ở đây cùng mẹ.',
              'The due date is an estimate. Baby may arrive earlier or later. Mamá is here with you.',
            ),
            textAlign: TextAlign.center,
            style: TextStyle(color: muted, height: 1.45),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () => Navigator.pop(context),
            child: Text(s.t('Mẹ vẫn đang chờ bé', 'I’m still waiting')),
          ),
          TextButton(
            onPressed: () async {
              await s.muteDueMilestone();
              if (context.mounted) Navigator.pop(context);
            },
            child: Text(s.t('Không nhắc mốc này nữa', 'Hide this milestone')),
          ),
        ],
      ),
    );
  }
}

class BirthTransitionCard extends StatelessWidget {
  final MamaState state;
  const BirthTransitionCard({super.key, required this.state});
  @override
  Widget build(BuildContext context) {
    final s = state;
    return SoftCard(
      color: rose,
      onTap: () => showBirthConfirmation(context, s),
      child: Row(
        children: [
          const ClayArt(Clay.skinContact, size: 66),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.t('Bé đã chào đời?', 'Has baby arrived?'),
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  s.t(
                    'Chuyển sang theo dõi mẹ và bé khi đã sinh.',
                    'Switch to mom and baby tracking after birth.',
                  ),
                  style: TextStyle(color: muted, fontSize: 12),
                ),
              ],
            ),
          ),
          IconButton.filledTonal(
            key: const ValueKey('confirm-birth'),
            tooltip: s.t('Xác nhận ngày sinh', 'Confirm birth'),
            onPressed: () => showBirthConfirmation(context, s),
            icon: Icon(MamaIcons.chevronRight),
          ),
        ],
      ),
    );
  }
}

class PostpartumHome extends StatelessWidget {
  final MamaState state;
  final VoidCallback onCalendar, onTools, onInsights;
  final OnboardingAdSlots? notificationAds;
  const PostpartumHome({
    super.key,
    required this.state,
    required this.onCalendar,
    required this.onTools,
    required this.onInsights,
    this.notificationAds,
  });
  @override
  Widget build(BuildContext context) {
    final s = state, b = s.babyProfile!;
    final today = s.babyLogsOn(DateTime.now());
    final countFeed = today.where((e) => e.kind == CareLogKind.feeding).length;
    final countDiaper = today.where((e) => e.kind == CareLogKind.diaper).length;
    final sleep = today
        .where((e) => e.kind == CareLogKind.sleep)
        .fold<int>(0, (a, e) => a + (e.value ?? 0).toInt());
    final age = s.babyAgeAt(DateTime.now());
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 25),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.t('Mẹ & bé', 'Mom & baby'),
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -.8,
                    ),
                  ),
                  Text(
                    s.t('Hành trình sau sinh', 'Your postpartum journey'),
                    style: TextStyle(color: muted, fontSize: 13),
                  ),
                ],
              ),
            ),
            IconButton.filledTonal(
              onPressed: onCalendar,
              icon: Icon(MamaIcons.calendar, color: purple),
            ),
            const SizedBox(width: 4),
            NotificationBell(
              state: s,
              onPressed: () => showNotificationSettings(
                context,
                s,
                ads: notificationAds,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        SoftCard(
          color: lavender,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          b.name.isEmpty ? s.t('Bé yêu', 'Little one') : b.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          age == 0
                              ? s.t('Ngày chào đời', 'Birthday')
                              : '$age ${s.t('ngày tuổi', 'days old')}',
                          style: TextStyle(
                            fontSize: 25,
                            fontWeight: FontWeight.w900,
                            color: purple,
                          ),
                        ),
                        if (age >= 7)
                          Text(
                            '${age ~/ 7} ${s.t('tuần', 'weeks')} · ${age % 7} ${s.t('ngày', 'days')}',
                            style: TextStyle(color: muted, fontSize: 12),
                          ),
                      ],
                    ),
                  ),
                  const ClaySpotlight(Clay.skinContact,
                      size: 130, animate: true),
                ],
              ),
              const Divider(),
              Row(
                children: [
                  Icon(MamaIcons.calendar, color: purple, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${s.t('Ngày sinh', 'Born')} · ${fmtDate(b.birthday)}',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                  TextButton(
                    onPressed: () => showBirthConfirmation(context, s),
                    child: Text(s.t('Sửa', 'Edit')),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 19),
        SectionTitle(s.t('Hôm nay của bé', 'Baby today')),
        const SizedBox(height: 10),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Metric(
                art: Clay.feedingBottle,
                label: s.t('Cữ bú', 'Feeds'),
                number: '$countFeed',
                color: rose,
              ),
              const SizedBox(width: 8),
              _Metric(
                art: Clay.diaper,
                label: s.t('Lần thay tã', 'Diapers'),
                number: '$countDiaper',
                color: mint,
              ),
              const SizedBox(width: 8),
              _Metric(
                art: Clay.crib,
                label: s.t('Ngủ', 'Sleep'),
                number: '${sleep ~/ 60}h ${sleep % 60}m',
                color: lavender,
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        SectionTitle(s.t('Ghi nhanh', 'Quick log')),
        const SizedBox(height: 9),
        _CareGrid(state: s),
        const SizedBox(height: 10),
        BabyGrowthCard(state: s),
        const SizedBox(height: 14),
        DailyJourneyCard(state: s, notificationAds: notificationAds),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: SectionTitle(s.t('Nhật ký hôm nay', 'Today’s journal')),
            ),
            TextButton(
              onPressed: () => openPage(context, BabyJournalScreen(state: s)),
              child: Text(s.t('Xem tất cả', 'See all')),
            ),
          ],
        ),
        if (today.isEmpty)
          SoftCard(
            child: Text(
              s.t('Chưa có ghi chép nào hôm nay.', 'No entries yet today.'),
              style: TextStyle(color: muted),
            ),
          ),
        for (final e in today.take(3)) _CareTile(state: s, entry: e),
        const SizedBox(height: 17),
        SectionTitle(s.t('Chăm sóc mẹ', 'Care for mom')),
        const SizedBox(height: 10),
        _LinkCard(
          state: s,
          art: Clay.postpartumMood,
          title: s.t('Tâm trạng của mẹ', 'Mom’s mood'),
          detail: s.t('Ghi lại cảm xúc mỗi ngày', 'Record how you feel'),
          onTap: () => showBabyCareEditor(context, s, CareLogKind.mood),
        ),
        _LinkCard(
          state: s,
          art: Clay.calendar,
          title: s.t('Lịch khám của mẹ và bé', 'Mom & baby appointments'),
          detail: s.t('Quản lý lịch hẹn', 'Manage visits'),
          onTap: () => openPage(context, AppointmentsScreen(state: s)),
        ),
        _LinkCard(
          state: s,
          art: Clay.photoAlbum,
          title: s.t('Album kỷ niệm', 'Memory album'),
          detail: s.t('Giữ lại từng khoảnh khắc', 'Save every little moment'),
          onTap: () => openPage(context, PhotoAlbumScreen(state: s)),
        ),
        const SizedBox(height: 8),
        PeriodCompanionCard(state: s),
        const SizedBox(height: 10),
        Text(
          s.t(
            'Chỉ thể hiện dữ liệu mẹ ghi, không đánh giá sức khỏe hoặc thay thế tư vấn y tế.',
            'Shows only your recorded data; not a health assessment or medical advice.',
          ),
          textAlign: TextAlign.center,
          style: TextStyle(color: muted, fontSize: 12),
        ),
      ],
    );
  }
}

class _Metric extends StatelessWidget {
  final Clay art;
  final String label, number;
  final Color color;
  const _Metric({
    required this.art,
    required this.label,
    required this.number,
    required this.color,
  });
  @override
  Widget build(BuildContext context) => Expanded(
        child: SoftCard(
          key: ValueKey('baby-metric-${art.name}'),
          color: color,
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClayBadge(art, tint: color, size: 36),
              const SizedBox(height: 7),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  number,
                  style: const TextStyle(
                      fontWeight: FontWeight.w900, fontSize: 23),
                ),
              ),
              const SizedBox(height: 4),
              Text(label, style: TextStyle(fontSize: 11, color: muted)),
            ],
          ),
        ),
      );
}

Color _careTint(CareLogKind kind) => switch (kind) {
      CareLogKind.feeding => rose,
      CareLogKind.diaper => mint,
      CareLogKind.sleep => lavender,
      CareLogKind.growth => peach,
      CareLogKind.mood => rose,
    };

class _CareGrid extends StatelessWidget {
  final MamaState state;
  const _CareGrid({required this.state});
  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) {
          final narrow = constraints.maxWidth < 280 ||
              MediaQuery.textScalerOf(context).scale(13) > 18;
          const kinds = [
            CareLogKind.feeding,
            CareLogKind.diaper,
            CareLogKind.sleep,
            CareLogKind.growth,
          ];
          Widget tile(CareLogKind k) => SoftCard(
                key: ValueKey('baby-quick-${k.name}'),
                padding: const EdgeInsets.all(10),
                onTap: () => showBabyCareEditor(context, state, k),
                child: Row(
                  children: [
                    ClayBadge(careArt(k), tint: _careTint(k), size: 44),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        careTitle(state, k),
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    Icon(
                      MamaIcons.addCircle,
                      color: purple,
                      size: 17,
                    ),
                  ],
                ),
              );
          return Column(
            children: [
              for (int i = 0; i < kinds.length; i += narrow ? 1 : 2) ...[
                if (i > 0) const SizedBox(height: 8),
                if (narrow)
                  tile(kinds[i])
                else
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(child: tile(kinds[i])),
                        const SizedBox(width: 8),
                        Expanded(child: tile(kinds[i + 1])),
                      ],
                    ),
                  ),
              ],
            ],
          );
        },
      );
}

class _LinkCard extends StatelessWidget {
  final MamaState state;
  final Clay art;
  final String title, detail;
  final VoidCallback onTap;
  const _LinkCard({
    required this.state,
    required this.art,
    required this.title,
    required this.detail,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: SoftCard(
          onTap: onTap,
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ClayArt(art, size: 48),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                    Text(
                      detail,
                      style: TextStyle(color: muted, fontSize: 12),
                    ),
                  ],
                ),
              ),
              Icon(MamaIcons.chevronRight, color: purple, size: 19),
            ],
          ),
        ),
      );
}

class PostpartumTools extends StatelessWidget {
  final MamaState state;
  const PostpartumTools({super.key, required this.state});
  @override
  Widget build(BuildContext context) {
    final s = state;
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Text(
          s.t('Công cụ sau sinh', 'Postpartum tools'),
          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 17),
        SectionTitle(s.t('Theo dõi bé', 'Baby trackers')),
        const SizedBox(height: 9),
        _CareGrid(state: s),
        _LinkCard(
          state: s,
          art: Clay.diary,
          title: s.t('Nhật ký mẹ & bé', 'Mom & baby journal'),
          detail: s.t(
            'Xem, sửa và xóa ghi chép',
            'View, edit and delete entries',
          ),
          onTap: () => openPage(context, BabyJournalScreen(state: s)),
        ),
        _LinkCard(
          state: s,
          art: Clay.babyScale,
          title: s.t('Biểu đồ tăng trưởng', 'Growth chart'),
          detail: s.t('Cân nặng, chiều dài, vòng đầu',
              'Weight, length and head'),
          onTap: () => openPage(context, BabyGrowthScreen(state: s)),
        ),
        const SizedBox(height: 12),
        SectionTitle(s.t('Theo dõi mẹ', 'Mom trackers')),
        const SizedBox(height: 9),
        _LinkCard(
          state: s,
          art: Clay.postpartumMood,
          title: careTitle(s, CareLogKind.mood),
          detail: s.t('Ghi cảm xúc', 'Record feelings'),
          onTap: () => showBabyCareEditor(context, s, CareLogKind.mood),
        ),
        _LinkCard(
          state: s,
          art: Clay.weight,
          title: s.t('Cân nặng của mẹ', 'Mom’s weight'),
          detail: s.t('Lịch sử số đo', 'Measurement history'),
          onTap: () => openPage(context, WeightScreen(state: s)),
        ),
        _LinkCard(
          state: s,
          art: Clay.bloodPressure,
          title: s.t('Huyết áp & mạch', 'Blood pressure'),
          detail: s.t('Ghi chỉ số', 'Record readings'),
          onTap: () => openPage(context, VitalsScreen(state: s)),
        ),
        _LinkCard(
          state: s,
          art: Clay.calendar,
          title: s.t('Lịch khám', 'Appointments'),
          detail: s.t('Lịch và nhắc hẹn', 'Visits & reminders'),
          onTap: () => openPage(context, AppointmentsScreen(state: s)),
        ),
        _LinkCard(
          state: s,
          art: Clay.checklist,
          title: s.t('Lịch chăm sóc', 'Care routines'),
          detail: s.t('Lịch cá nhân đã đặt', 'Your planned routines'),
          onTap: () => openPage(context, RoutinesScreen(state: s)),
        ),
        _LinkCard(
          state: s,
          art: Clay.photoAlbum,
          title: s.t('Album kỷ niệm', 'Memory album'),
          detail: s.t('Ảnh của mẹ và bé', 'Mom and baby photos'),
          onTap: () => openPage(context, PhotoAlbumScreen(state: s)),
        ),
        _LinkCard(
          state: s,
          art: Clay.note,
          title: s.t('Hỏi bác sĩ', 'Ask your doctor'),
          detail: s.t('Câu hỏi & trả lời', 'Visit questions'),
          onTap: () => openPage(context, VisitQuestionsScreen(state: s)),
        ),
        _LinkCard(
          state: s,
          art: Clay.ultrasound,
          title: s.t('Lưu trữ thai kỳ', 'Pregnancy archive'),
          detail: s.t('Xem lịch sử đã lưu', 'View saved history'),
          onTap: () => openPage(context, PregnancyArchive(state: s)),
        ),
        PeriodCompanionCard(state: s),
      ],
    );
  }
}

class PregnancyArchive extends StatelessWidget {
  final MamaState state;
  const PregnancyArchive({super.key, required this.state});
  @override
  Widget build(BuildContext context) {
    final s = state;
    return Scaffold(
      appBar: MamaAppBar(
        title: Text(s.t('Lưu trữ thai kỳ', 'Pregnancy archive')),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            SoftCard(
              color: lavender,
              child: Row(
                children: [
                  const ClayArt(Clay.mother, size: 80),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.t('Hành trình đã qua', 'Your pregnancy journey'),
                          style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 21,
                          ),
                        ),
                        Text(
                          '${s.t('Ngày dự sinh', 'Estimated due date')} · ${fmtDate(s.dueDate!)}',
                          style: TextStyle(color: muted, fontSize: 12),
                        ),
                        if (s.isPostpartum)
                          Text(
                            '${s.t('Ngày sinh', 'Born')} · ${fmtDate(s.babyProfile!.birthday)}',
                            style: TextStyle(color: purple, fontSize: 12),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 15),
            _LinkCard(
              state: s,
              art: Clay.medicalRecords,
              title: s.t('Hồ sơ thai kỳ', 'Medical records'),
              detail: s.t('Siêu âm, xét nghiệm', 'Scans & tests'),
              onTap: () => openPage(context, MedicalRecordsScreen(state: s)),
            ),
            _LinkCard(
              state: s,
              art: Clay.photoAlbum,
              title: s.t('Album kỷ niệm', 'Memory album'),
              detail: s.t('Ảnh đã lưu', 'Saved photos'),
              onTap: () => openPage(context, PhotoAlbumScreen(state: s)),
            ),
            _LinkCard(
              state: s,
              art: Clay.healthReport,
              title: s.t('Báo cáo sức khỏe', 'Health reports'),
              detail: s.t('Lịch sử đã ghi', 'Recorded history'),
              onTap: () => openPage(context, HealthHistoryScreen(state: s)),
            ),
            SoftCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.t('Cú đạp & cơn gò', 'Kicks & contractions'),
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${s.kickHistory.length} ${s.t('phiên đếm cú đạp', 'kick sessions')} · ${s.contractions.length} ${s.t('cơn gò', 'contractions')}',
                    style: TextStyle(color: muted),
                  ),
                  for (final session in s.kickHistory.reversed)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(MamaIcons.timer, color: purple),
                      title: Text(fmtDate(session.start)),
                      subtitle: Text(
                        '${session.kicks.length} ${s.t('cú đạp', 'kicks')}',
                      ),
                    ),
                  for (final event in s.contractions.reversed)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(MamaIcons.timer, color: purple),
                      title: Text(
                        '${fmtDate(event.start)} · ${fmtClock(event.start)}',
                      ),
                      subtitle: Text(fmtDuration(event.duration)),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PostpartumLearn extends StatelessWidget {
  final MamaState state;
  const PostpartumLearn({super.key, required this.state});
  @override
  Widget build(BuildContext context) {
    final s = state;
    final articles =
        guideArticles.where((a) => a.category == 'postpartum').toList();
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Text(
          s.t('Kiến thức sau sinh', 'Postpartum learning'),
          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 28),
        ),
        const SizedBox(height: 12),
        SoftCard(
          color: rose,
          child: Row(
            children: [
              Expanded(
                child: Text(
                  s.t(
                    'Một ngày một chút, mẹ hãy chăm sóc chính mình.',
                    'One day at a time, make space for yourself.',
                  ),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    height: 1.2,
                  ),
                ),
              ),
              const ClayMotion(Clay.postpartumMood, size: 95),
            ],
          ),
        ),
        const SizedBox(height: 14),
        for (final a in articles)
          _LinkCard(
            state: s,
            art: articleArt(a),
            title: a.title.get(s.english),
            detail: s.t('Đọc bài viết', 'Read article'),
            onTap: () => openPage(context, ArticleScreen(state: s, article: a)),
          ),
        const SizedBox(height: 8),
        MedicalNotice(state: s),
      ],
    );
  }
}

class PeriodCompanionCard extends StatelessWidget {
  final MamaState state;
  const PeriodCompanionCard({super.key, required this.state});
  @override
  Widget build(BuildContext context) {
    final s = state;
    return SoftCard(
      color: lavender,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const ClayArt(Clay.calendar, size: 56),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.t('Theo dõi chu kỳ trở lại', 'Track your cycle again'),
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 17,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      s.t(
                        'Khi mẹ sẵn sàng, khám phá ứng dụng theo dõi kỳ kinh cùng hệ sinh thái.',
                        'When you’re ready, explore our companion period tracker.',
                      ),
                      style: TextStyle(
                        color: muted,
                        fontSize: 12,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            s.t(
              'Không dùng dự đoán chu kỳ để tránh thai sau sinh. Không tự động chia sẻ dữ liệu.',
              'Do not use cycle predictions as postpartum contraception. No data is shared automatically.',
            ),
            style: TextStyle(color: muted, fontSize: 11),
          ),
          const SizedBox(height: 10),
          if (PeriodCompanion.configured)
            OutlinedButton(
              onPressed: () async {
                bool ok = false;
                try {
                  ok = await const MethodChannel(
                        'com.mitora.mama_journey/companion',
                      ).invokeMethod<bool>('openPeriodStore', {
                        'package': PeriodCompanion.package,
                      }) ??
                      false;
                } catch (_) {}
                if (!ok && context.mounted)
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        s.t(
                          'Không mở được cửa hàng ứng dụng.',
                          'Could not open the app store.',
                        ),
                      ),
                    ),
                  );
              },
              child: Text(s.t('Khám phá ứng dụng', 'Explore app')),
            )
          else
            Text(
              s.t('Ứng dụng đồng hành · Sắp có', 'Companion app · Coming soon'),
              style: TextStyle(
                color: purple,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
        ],
      ),
    );
  }
}

Future<void> showBabyCareEditor(
  BuildContext context,
  MamaState s,
  CareLogKind kind, {
  BabyCareLog? old,
  DateTime? day,
  String? choice,
}) =>
    showMamaSheet<void>(
      context,
      dismissible: false,
      draggable: false,
      builder: (_) =>
          _CareEditor(state: s, kind: kind, old: old, day: day, choice: choice),
    );

class _CareEditor extends StatefulWidget {
  final MamaState state;
  final CareLogKind kind;
  final BabyCareLog? old;
  final DateTime? day;
  final String? choice;
  const _CareEditor({
    required this.state,
    required this.kind,
    this.old,
    this.day,
    this.choice,
  });
  @override
  State<_CareEditor> createState() => _CareEditorState();
}

class _CareEditorState extends State<_CareEditor> {
  MamaState get s => widget.state;
  CareLogKind get kind => widget.kind;
  late DateTime time = widget.old?.time ??
      (widget.day == null || dayKey(widget.day!) == dayKey(DateTime.now())
          ? DateTime.now()
          : DateTime(widget.day!.year, widget.day!.month, widget.day!.day, 12));
  late String choice =
      widget.old?.choice ?? widget.choice ?? BabyCareLog.choices[kind]!.first;
  bool get isWeight => kind == CareLogKind.growth && choice == 'weight';
  late WeightDraft weight = WeightDraft(
    s.weightUnit,
    isWeight ? widget.old?.value : null,
  );
  late TextEditingController value = TextEditingController(
    text: isWeight
        ? weight.text
        : kind == CareLogKind.growth && widget.old?.value != null
            ? _cm(widget.old!.value!)
            : widget.old?.value?.toStringAsFixed(0) ?? '',
  );
  late TextEditingController note = TextEditingController(
    text: widget.old?.note ?? '',
  );
  bool busy = false;
  String? issue;
  @override
  void dispose() {
    value.dispose();
    note.dispose();
    super.dispose();
  }

  bool get numeric =>
      kind == CareLogKind.sleep ||
      kind == CareLogKind.growth ||
      (kind == CareLogKind.feeding && choice == 'bottle');
  Future<void> save() async {
    double? amount;
    if (numeric) {
      final raw = value.text.trim();
      amount = isWeight
          ? weight.kilograms
          : double.tryParse(raw.replaceAll(',', '.'));
      if ((kind != CareLogKind.feeding || raw.isNotEmpty) && amount == null) {
        setState(() => issue = s.t('Nhập số hợp lệ.', 'Enter a valid number.'));
        return;
      }
    }
    final record = BabyCareLog(
      id: widget.old?.id ?? s.newId(),
      kind: kind,
      time: time,
      choice: choice,
      note: note.text.trim(),
      value: amount,
    );
    if (!record.valid ||
        time.isAfter(DateTime.now()) ||
        dayOnly(time).isBefore(s.babyProfile!.birthday)) {
      setState(
        () => issue = s.t(
          'Kiểm tra số nhập và thời gian ghi.',
          'Check the amount and entry time.',
        ),
      );
      return;
    }
    setState(() => busy = true);
    final ok = await s.putBabyLog(
      record,
      unit: isWeight ? weight.unit : null,
    );
    if (!mounted) return;
    if (ok)
      Navigator.pop(context);
    else
      setState(() {
        busy = false;
        issue = s.t(
          'Không thể lưu dữ liệu. Hãy thử lại.',
          'Could not save data. Try again.',
        );
      });
  }

  @override
  Widget build(BuildContext context) {
    final options = BabyCareLog.choices[kind]!;
    return MamaSheet(
      title: careTitle(s, kind),
      subtitle: s.t('Ghi nhật ký của mẹ và bé', 'Record mom and baby care'),
      art: careArt(kind),
      action: s.t('Lưu ghi chép', 'Save entry'),
      busy: busy,
      onSubmit: busy ? null : save,
      animateContentSize: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (options.length > 1) ...[
            Text(
              s.t('Chọn loại', 'Choose type'),
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                for (final v in options)
                  ChoiceChip(
                    label: Text(careChoice(s, v)),
                    selected: choice == v,
                    onSelected: busy
                        ? null
                        : (_) => setState(() {
                              if (kind == CareLogKind.growth && choice != v) {
                                value.clear();
                                weight.input('');
                              }
                              choice = v;
                              issue = null;
                            }),
                  ),
              ],
            ),
            const SizedBox(height: 14),
          ],
          if (numeric) ...[
            SoftCard(
              color: rose,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (isWeight) ...[
                    SegmentedButton<WeightUnit>(
                      segments: const [
                        ButtonSegment(value: WeightUnit.kg, label: Text('kg')),
                        ButtonSegment(
                          value: WeightUnit.lbs,
                          label: Text('lbs'),
                        ),
                      ],
                      selected: {weight.unit},
                      onSelectionChanged: (v) => setState(() {
                        weight.select(v.first);
                        value.text = weight.text;
                      }),
                      showSelectedIcon: false,
                    ),
                    const SizedBox(height: 10),
                  ],
                  Text(
                    kind == CareLogKind.sleep
                        ? s.t('Thời lượng (phút)', 'Duration (minutes)')
                        : kind == CareLogKind.growth
                            ? '${careChoice(s, choice)} (${isWeight ? weight.unit.name : 'cm'})'
                            : s.t(
                                'Lượng sữa (mL, tùy chọn)',
                                'Milk volume (mL, optional)',
                              ),
                    style: const TextStyle(fontWeight: FontWeight.w800),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    key: const ValueKey('baby-care-number'),
                    controller: value,
                    textAlign: TextAlign.center,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    style: const TextStyle(
                      fontSize: 31,
                      fontWeight: FontWeight.w900,
                    ),
                    decoration: const InputDecoration(hintText: '0'),
                    onChanged: (v) {
                      if (isWeight) weight.input(v);
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
          SheetPicker(
            label: s.t('Ngày ghi', 'Entry date'),
            value: fmtDate(time),
            icon: MamaIcons.calendar,
            onTap: () async {
              final d = await showMamaDatePicker(
                context: context,
                initialDate: time,
                firstDate: s.babyProfile!.birthday,
                lastDate: DateTime.now(),
                english: s.english,
              );
              if (d != null && mounted)
                setState(
                  () => time = DateTime(
                    d.year,
                    d.month,
                    d.day,
                    time.hour,
                    time.minute,
                  ),
                );
            },
          ),
          const SizedBox(height: 10),
          SheetPicker(
            label: s.t('Thời gian', 'Time'),
            value: fmtClock(time),
            icon: MamaIcons.clock,
            onTap: () async {
              final v = await showMamaTimePicker(
                context: context,
                initialTime: TimeOfDay.fromDateTime(time),
                english: s.english,
              );
              if (v != null && mounted)
                setState(
                  () => time = DateTime(
                    time.year,
                    time.month,
                    time.day,
                    v.hour,
                    v.minute,
                  ),
                );
            },
          ),
          const SizedBox(height: 13),
          TextField(
            controller: note,
            maxLength: 300,
            maxLines: 2,
            decoration: InputDecoration(
              labelText: s.t('Ghi chú tùy chọn', 'Optional note'),
            ),
          ),
          if (issue != null)
            Text(
              issue!,
              style: TextStyle(color: coral, fontWeight: FontWeight.w700),
            ),
        ],
      ),
    );
  }
}

class _CareTile extends StatelessWidget {
  final MamaState state;
  final BabyCareLog entry;
  const _CareTile({required this.state, required this.entry});
  @override
  Widget build(BuildContext context) {
    final s = state, e = entry;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: SoftCard(
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            ClayBadge(careArt(e.kind), tint: _careTint(e.kind), size: 42),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    careTitle(s, e.kind),
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    '${fmtClock(e.time)} · ${careReading(s, e)}',
                    style: TextStyle(color: purple, fontSize: 12),
                  ),
                  if (e.note.isNotEmpty)
                    Text(
                      e.note,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: muted, fontSize: 12),
                    ),
                ],
              ),
            ),
            PopupMenuButton<String>(
              onSelected: (action) async {
                if (action == 'edit')
                  await showBabyCareEditor(context, s, e.kind, old: e);
                if (action == 'delete') {
                  final yes = await showMamaConfirm(
                    context,
                    title: s.t('Xóa ghi chép?', 'Delete entry?'),
                    message: s.t(
                      'Ghi chép này sẽ bị xóa.',
                      'This entry will be deleted.',
                    ),
                    subject: careTitle(s, e.kind),
                    art: careArt(e.kind),
                    icon: MamaIcons.delete,
                    cancel: s.t('Giữ lại', 'Keep'),
                    confirm: s.t('Xóa', 'Delete'),
                  );
                  if (yes == true) await s.removeBabyLog(e.id);
                }
              },
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: 'edit',
                  child: Text(s.t('Sửa', 'Edit')),
                ),
                PopupMenuItem(
                  value: 'delete',
                  child: Text(s.t('Xóa', 'Delete')),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class BabyJournalScreen extends StatefulWidget {
  final MamaState state;
  const BabyJournalScreen({super.key, required this.state});
  @override
  State<BabyJournalScreen> createState() => _BabyJournalScreenState();
}

class _BabyJournalScreenState extends State<BabyJournalScreen> {
  CareLogKind? filter;
  DateTime? day;
  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    return AnimatedBuilder(
      animation: s,
      builder: (context, _) {
        final rows = s.babyCareLogs
            .where(
              (e) =>
                  (filter == null || e.kind == filter) &&
                  (day == null || dayKey(e.time) == dayKey(day!)),
            )
            .toList()
          ..sort((a, b) => b.time.compareTo(a.time));
        return Scaffold(
          appBar: MamaAppBar(
            title: Text(s.t('Nhật ký mẹ & bé', 'Mom & baby journal')),
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(18),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        day == null
                            ? s.t('Tất cả ngày', 'All dates')
                            : fmtDate(day!),
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 19,
                        ),
                      ),
                    ),
                    IconButton.filledTonal(
                      onPressed: () async {
                        final d = await showMamaDatePicker(
                          context: context,
                          initialDate: day ?? DateTime.now(),
                          firstDate: s.babyProfile!.birthday,
                          lastDate: DateTime.now(),
                          english: s.english,
                        );
                        if (d != null && mounted) setState(() => day = d);
                      },
                      icon: Icon(MamaIcons.calendar),
                    ),
                    if (day != null)
                      IconButton(
                        onPressed: () => setState(() => day = null),
                        icon: Icon(MamaIcons.close),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 7,
                  runSpacing: 4,
                  children: [
                    ChoiceChip(
                      label: Text(s.t('Tất cả', 'All')),
                      selected: filter == null,
                      onSelected: (_) => setState(() => filter = null),
                    ),
                    for (final k in CareLogKind.values)
                      ChoiceChip(
                        label: Text(careTitle(s, k)),
                        selected: filter == k,
                        onSelected: (_) => setState(() => filter = k),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                if (rows.isEmpty)
                  SoftCard(
                    child: Center(
                      child: Text(
                        s.t('Chưa có ghi chép nào.', 'No entries yet.'),
                      ),
                    ),
                  ),
                for (var i = 0; i < rows.length; i++) ...[
                  if (i == 0 ||
                      dayKey(rows[i - 1].time) != dayKey(rows[i].time))
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        fmtDate(rows[i].time),
                        style: TextStyle(
                          color: purple,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  _CareTile(state: s, entry: rows[i]),
                ],
              ],
            ),
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: () => showBabyCareEditor(
              context,
              s,
              filter ?? CareLogKind.feeding,
              day: day,
            ),
            child: Icon(MamaIcons.add),
          ),
        );
      },
    );
  }
}

/// Postpartum records also appear on the existing calendar for the selected date.
class BabyDayEntries extends StatelessWidget {
  final MamaState state;
  final DateTime day;
  const BabyDayEntries({super.key, required this.state, required this.day});
  @override
  Widget build(BuildContext context) {
    final s = state, rows = s.babyLogsOn(day);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(s.t('Nhật ký mẹ & bé', 'Mom & baby journal')),
        const SizedBox(height: 8),
        if (rows.isEmpty)
          SoftCard(
            child: Text(
              s.t('Chưa có ghi chép nào.', 'No entries yet.'),
              style: TextStyle(color: muted),
            ),
          ),
        for (final e in rows) _CareTile(state: s, entry: e),
        if (!dayOnly(day).isBefore(s.babyProfile!.birthday) &&
            !dayOnly(day).isAfter(dayOnly(DateTime.now())))
          OutlinedButton(
            onPressed: () => showBabyCareEditor(
              context,
              s,
              CareLogKind.feeding,
              day: day,
            ),
            child: Text(s.t('Thêm cữ bú', 'Add feeding')),
          ),
        const SizedBox(height: 16),
      ],
    );
  }
}

const growthChoices = ['weight', 'length', 'head'];

/// Latest recorded value per growth measure (weight kg, length/head cm).
BabyCareLog? latestGrowth(MamaState s, String choice) {
  BabyCareLog? best;
  for (final e in s.babyCareLogs) {
    if (e.kind != CareLogKind.growth || e.choice != choice || e.value == null) {
      continue;
    }
    if (best == null || e.time.isAfter(best.time)) best = e;
  }
  return best;
}

String _growthAgo(MamaState s, DateTime when) {
  final d = dayOnly(DateTime.now()).difference(dayOnly(when)).inDays;
  if (d <= 0) return s.t('hôm nay', 'today');
  if (d == 1) return s.t('hôm qua', 'yesterday');
  return s.t('$d ngày trước', '$d days ago');
}

/// Home summary: the latest weight, length and head reading side by side.
class BabyGrowthCard extends StatelessWidget {
  final MamaState state;
  const BabyGrowthCard({super.key, required this.state});
  @override
  Widget build(BuildContext context) {
    final s = state;
    Widget cell(String c) {
      final e = latestGrowth(s, c);
      return Expanded(
        child: Column(
          key: ValueKey('growth-latest-$c'),
          children: [
            Text(careChoice(s, c),
                style: TextStyle(color: muted, fontSize: 12)),
            const SizedBox(height: 3),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                e == null ? '—' : growthValue(s, c, e.value!),
                style: TextStyle(
                    fontWeight: FontWeight.w900, fontSize: 18, color: ink),
              ),
            ),
          ],
        ),
      );
    }

    return SoftCard(
      key: const ValueKey('baby-growth-card'),
      color: peach,
      onTap: () => openPage(context, BabyGrowthScreen(state: s)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              ClayBadge(Clay.babyScale, tint: peach, size: 36),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  s.t('Tăng trưởng của bé', 'Baby growth'),
                  style: const TextStyle(
                      fontWeight: FontWeight.w900, fontSize: 15),
                ),
              ),
              Icon(MamaIcons.chevronRight, color: purple, size: 18),
            ],
          ),
          const SizedBox(height: 12),
          Row(children: [for (final c in growthChoices) cell(c)]),
        ],
      ),
    );
  }
}

/// Recorded weight, length and head circumference over time. Shows only
/// what was entered: no percentiles, targets or growth assessments.
class BabyGrowthScreen extends StatefulWidget {
  final MamaState state;
  const BabyGrowthScreen({super.key, required this.state});
  @override
  State<BabyGrowthScreen> createState() => _BabyGrowthScreenState();
}

class _BabyGrowthScreenState extends State<BabyGrowthScreen> {
  String metric = 'weight';
  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    return AnimatedBuilder(
      animation: s,
      builder: (context, _) {
        final rows = s.babyCareLogs
            .where((e) =>
                e.kind == CareLogKind.growth &&
                e.choice == metric &&
                e.value != null)
            .toList()
          ..sort((a, b) => a.time.compareTo(b.time));
        final weight = metric == 'weight';
        double shown(double v) => weight ? s.weightUnit.fromKilograms(v) : v;
        return Scaffold(
          appBar: MamaAppBar(
            title: Text(s.t('Tăng trưởng của bé', 'Baby growth')),
          ),
          floatingActionButton: FloatingActionButton.extended(
            key: const ValueKey('growth-add'),
            onPressed: () => showBabyCareEditor(context, s, CareLogKind.growth,
                choice: metric),
            icon: Icon(MamaIcons.add),
            label: Text(s.t('Ghi số đo', 'Add measurement')),
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 96),
              children: [
                SegmentedButton<String>(
                  key: const ValueKey('growth-metric'),
                  segments: [
                    for (final c in growthChoices)
                      ButtonSegment(value: c, label: Text(careChoice(s, c))),
                  ],
                  selected: {metric},
                  showSelectedIcon: false,
                  onSelectionChanged: (v) => setState(() => metric = v.first),
                ),
                const SizedBox(height: 14),
                SoftCard(
                  key: const ValueKey('growth-chart'),
                  child: rows.isEmpty
                      ? Padding(
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          child: Text(
                            s.t('Chưa có số đo nào. Ghi lần đầu sau buổi khám của bé.',
                                'No measurements yet. Add one after baby’s check-up.'),
                            textAlign: TextAlign.center,
                            style: TextStyle(color: muted),
                          ),
                        )
                      : MamaTrendChart(
                          values: [for (final e in rows) shown(e.value!)],
                          labels: [
                            for (final e in rows)
                              '${e.time.day}/${e.time.month}'
                          ],
                          color: weight ? coral : purple,
                          unit: weight ? s.weightUnit.name : 'cm',
                          zeroBaseline: false,
                          english: s.english,
                        ),
                ),
                const SizedBox(height: 16),
                if (rows.isNotEmpty)
                  SectionTitle(s.t('Các lần đo', 'Measurements')),
                const SizedBox(height: 8),
                for (final e in rows.reversed)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: SoftCard(
                      key: ValueKey('growth-row-${e.id}'),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 12),
                      onTap: () => showBabyCareEditor(
                          context, s, CareLogKind.growth,
                          old: e),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(fmtDate(e.time),
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w800)),
                                Text(
                                  '${_babyAgeLabel(s, e.time)} · ${_growthAgo(s, e.time)}',
                                  style: TextStyle(
                                      color: muted, fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            growthValue(s, metric, e.value!),
                            style: TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: 17,
                                color: purple),
                          ),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 6),
                Text(
                  s.t(
                    'Chỉ hiển thị số mẹ ghi. Hãy hỏi bác sĩ nhi về đường tăng trưởng của bé.',
                    'Shows only what you record. Ask your pediatrician about baby’s growth curve.',
                  ),
                  textAlign: TextAlign.center,
                  style: TextStyle(color: muted, fontSize: 12),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

String _babyAgeLabel(MamaState s, DateTime when) {
  final d = s.babyAgeAt(when);
  if (d < 7) return s.t('$d ngày tuổi', '$d days old');
  if (d < 60) return s.t('${d ~/ 7} tuần tuổi', '${d ~/ 7} weeks old');
  return s.t('${d ~/ 30} tháng tuổi', '${d ~/ 30} months old');
}
