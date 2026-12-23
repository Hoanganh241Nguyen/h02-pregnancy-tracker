import '../ads.dart';
import 'package:flutter/material.dart';
import '../state.dart';
import '../theme.dart';
import '../event_motion.dart';
import 'calendar.dart';
import 'care.dart';
import 'insights.dart';
import 'extras.dart';
import 'routines.dart';
import '../guide_data.dart';
import '../baby_size_widgets.dart';
import 'notification_settings.dart';
import 'postpartum.dart';
import '../onboarding_ads.dart';
import 'engagement_card.dart';
import 'reminder_shortcut.dart';

class HomeScreen extends StatelessWidget {
  final MamaState state;
  final VoidCallback onCalendar, onTools, onInsights;
  final OnboardingAdSlots? notificationAds;
  const HomeScreen({
    super.key,
    required this.state,
    required this.onCalendar,
    required this.onTools,
    required this.onInsights,
    this.notificationAds,
  });

  @override
  Widget build(BuildContext context) {
    final s = state;
    final p = s.progress;
    final now = DateTime.now();
    final entries = s.logsOn(now);
    final suggested = guideForWeek(s.currentWeek, s.readArticles).first;
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 26),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.t('Thai kỳ', 'Pregnancy'),
                    style: const TextStyle(
                      fontSize: 27,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -.8,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    s.language.hasOriginalContent
                        ? s.t(
                            'Chào ${s.name.isEmpty ? 'mẹ' : s.name}!',
                            'Hello, ${s.name.isEmpty ? 'mama' : s.name}!',
                          )
                        : '${s.t('Chào', 'Hello')}, ${s.name.isEmpty ? 'mama' : s.name}!',
                    style: TextStyle(color: muted, fontSize: 14),
                  ),
                ],
              ),
            ),
            IconButton.filledTonal(
              tooltip: s.t('Mở lịch', 'Open calendar'),
              onPressed: onCalendar,
              icon: Icon(MamaIcons.calendar, color: purple),
            ),
            const SizedBox(width: 5),
            NotificationBell(
              key: const ValueKey('home-notification-settings'),
              state: s,
              onPressed: () => showNotificationSettings(
                context,
                s,
                ads: notificationAds,
              ),
            ),
            const SizedBox(width: 6),
            CircleAvatar(
              backgroundColor: rose,
              radius: 24,
              child: ClayArt(Clay.mother, size: 45),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          clipBehavior: Clip.antiAlias,
          decoration: claySurface(
            color: lavender,
            radius: 24,
            gradient: heroGradient,
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      flex: 5,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: surface,
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Text(
                              s.t(
                                'Tam cá nguyệt ${p.trimester}',
                                'Trimester ${p.trimester}',
                              ),
                              style: TextStyle(
                                color: purple,
                                fontWeight: FontWeight.w800,
                                fontSize: 11,
                              ),
                            ),
                          ),
                          const SizedBox(height: 13),
                          Text(
                            s.t('Tuần ${p.week}', 'Week ${p.week}'),
                            style: TextStyle(
                              color: ink,
                              fontSize: 34,
                              fontWeight: FontWeight.w900,
                              height: 1.04,
                              letterSpacing: -1.25,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            s.t('+ ${p.day} ngày', '+ ${p.day} days'),
                            style: TextStyle(
                              color: purple,
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 13),
                          Text(
                            p.remaining >= 0
                                ? s.t(
                                    'Còn ${p.remaining} ngày đến dự sinh',
                                    '${p.remaining} days until due date',
                                  )
                                : s.t(
                                    'Qua dự sinh ${-p.remaining} ngày',
                                    '${-p.remaining} days past due date',
                                  ),
                            style: TextStyle(
                              fontSize: 12,
                              color: muted,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 7),
                          InkWell(
                            borderRadius: BorderRadius.circular(10),
                            onTap: () =>
                                openPage(context, WeekScreen(state: s)),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Flexible(
                                    child: Text(
                                      s.t('Xem bé tuần này', 'Baby this week'),
                                      style: TextStyle(
                                        color: purple,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                  Icon(
                                    MamaIcons.chevronRight,
                                    color: purple,
                                    size: 17,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      flex: 5,
                      child: LayoutBuilder(
                        builder: (c, b) => ClaySpotlight(
                          Clay.mother,
                          size: b.maxWidth.clamp(0, 190).toDouble(),
                          animate: true,
                          semanticLabel: s.t(
                            'Minh họa mẹ bầu',
                            'Pregnancy character illustration',
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ClayProgressBar(
                  value: p.fraction,
                  label: s.t('Tiến trình thai kỳ', 'Pregnancy progress'),
                ),
                const SizedBox(height: 9),
                Row(
                  children: [
                    Text(
                      s.t('Bắt đầu', 'Start'),
                      style: TextStyle(color: muted, fontSize: 11),
                    ),
                    const Spacer(),
                    Text(
                      '${(p.fraction * 100).round()}%',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: purple,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '40w',
                      style: TextStyle(color: muted, fontSize: 11),
                    ),
                  ],
                ),
                const SizedBox(height: 9),
                InkWell(
                  onTap: onCalendar,
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(.7),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        const ClayArt(Clay.dueDate, size: 36),
                        const SizedBox(width: 9),
                        Expanded(
                          child: Text(
                            s.t('Ngày dự sinh', 'Estimated due date'),
                            style: TextStyle(
                              fontSize: 12,
                              color: muted,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Text(
                          fmtDate(s.dueDate!),
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          MamaIcons.chevronRight,
                          color: purple,
                          size: 18,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        PrimaryAction(
          label: s.t('Ghi nhanh hôm nay', 'Quick capture today'),
          icon: MamaIcons.add,
          onPressed: () => showQuickCapture(context, s),
        ),
        const SizedBox(height: 14),
        BabySizeCard(
          state: s,
          week: s.currentWeek,
          compact: true,
          onTap: () => openPage(context, WeekScreen(state: s)),
        ),
        const SizedBox(height: 18),
        const SmallNativeAd(AdPlacement.home),
        if (p.week >= 34 && !s.isPostpartum) ...[
          BirthTransitionCard(state: s),
          const SizedBox(height: 15),
        ],
        DailyJourneyCard(state: s, notificationAds: notificationAds),
        const SizedBox(height: 15),
        SectionTitle(
          s.t('Hôm nay của mẹ', 'Your day'),
          action: TextButton(
            onPressed: () => openPage(context, HealthHistoryScreen(state: s)),
            child: Text(s.t('Báo cáo', 'Report')),
          ),
        ),
        // Daily care, water, routines and the next visit share one card so the
        // page stays short; the full tool list lives in the Tools tab.
        SoftCard(
          key: const ValueKey('home-today-card'),
          padding: const EdgeInsets.fromLTRB(12, 6, 12, 6),
          child: Column(
            children: [
              _todayRow(
                art: const ClayArt(Clay.healthCheck, size: 42),
                title: s.dailyOn(now).hasData
                    ? s.t('Nhật ký đã ghi', 'Check-in recorded')
                    : s.t('Ghi sức khỏe hôm nay', 'Daily check-in'),
                subtitle: s.t(
                  'Tâm trạng · Triệu chứng · Giấc ngủ',
                  'Mood · Symptoms · Sleep',
                ),
                done: s.dailyOn(now).hasData,
                onTap: () => openPage(context, DailyHealthScreen(state: s)),
              ),
              Divider(height: 1, color: lilacBorder),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    ClayPop(
                      key: const ValueKey('water-pop'),
                      trigger: s.dailyOn(now).waterMl ?? 0,
                      when: triggerIncreased,
                      style: PopStyle.hop,
                      child: const ClayArt(Clay.water, size: 42),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.t('Nước uống', 'Water'),
                            style: TextStyle(color: muted, fontSize: 12),
                          ),
                          Text(
                            '${s.dailyOn(now).waterMl ?? 0} ml',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton.outlined(
                      tooltip: s.t('Bớt 250 ml', 'Remove 250 ml'),
                      onPressed: () => s.addWater(now, -250),
                      icon: Icon(MamaIcons.remove, size: 20),
                    ),
                    const SizedBox(width: 6),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(80, 42),
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                      ),
                      onPressed: () async {
                        await s.addWater(now, 250);
                        if (context.mounted) {
                          await offerReminderOnce(
                              context, s, ReminderShortcutKind.water);
                        }
                      },
                      child: const Text(
                        '+250 ml',
                        style: TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: ReminderShortcut(
                  state: s,
                  kind: ReminderShortcutKind.water,
                  compact: true,
                ),
              ),
              Divider(height: 1, color: lilacBorder),
              _todayRow(
                art: Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: lavender,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child:
                      Icon(MamaIcons.checklist, color: purple, size: 22),
                ),
                title: s.t('Lịch chăm sóc', 'My routines'),
                subtitle: s.routinesOn(now).isEmpty
                    ? s.t(
                        'Tạo lịch cá nhân hằng ngày',
                        'Create a daily care plan',
                      )
                    : s.t(
                        '${s.completedRoutinesOn(now)}/${s.routinesOn(now).length} mục đã hoàn thành',
                        '${s.completedRoutinesOn(now)}/${s.routinesOn(now).length} completed',
                      ),
                done: s.routinesOn(now).isNotEmpty &&
                    s.completedRoutinesOn(now) == s.routinesOn(now).length,
                onTap: () => openPage(context, RoutinesScreen(state: s)),
              ),
              Divider(height: 1, color: lilacBorder),
              _todayRow(
                key: const ValueKey('home-next-visit'),
                art: const ClayArt(Clay.calendar, size: 42),
                title: s.upcomingAppointments.isEmpty
                    ? s.t('Lịch khám', 'Appointments')
                    : s.upcomingAppointments.first.title,
                subtitle: s.upcomingAppointments.isEmpty
                    ? s.t(
                        'Thêm lịch khám và nhắc hẹn',
                        'Add appointment and reminder',
                      )
                    : '${fmtDate(s.upcomingAppointments.first.date)} · ${fmtClock(s.upcomingAppointments.first.date)}',
                onTap: () => s.upcomingAppointments.isEmpty
                    ? showAppointmentEditor(context, s)
                    : openPage(context, AppointmentsScreen(state: s)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        SectionTitle(
          s.t('Nhật ký hôm nay', 'Today’s diary'),
          action: TextButton.icon(
            onPressed: () => showLogEditor(context, s, now),
            icon: Icon(MamaIcons.add, size: 18, color: coral),
            label: Text(
              s.t('Thêm', 'Add'),
              style: TextStyle(color: coral),
            ),
          ),
        ),
        const SizedBox(height: 7),
        if (entries.isEmpty)
          SoftCard(
            onTap: () => showLogEditor(context, s, now),
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                const ClayArt(Clay.diary, size: 63),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    s.t(
                      'Lưu lại khoảnh khắc của mẹ hôm nay.',
                      'Save a little moment from today.',
                    ),
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ),
                Icon(MamaIcons.addCircle, color: coral),
              ],
            ),
          )
        else
          ...entries.map(
            (e) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: LogCard(state: s, entry: e),
            ),
          ),
        const SizedBox(height: 18),
        SectionTitle(
          s.t('Kiến thức cho mẹ', 'Pregnancy insights'),
          action: TextButton(
            onPressed: onInsights,
            child: Text(s.t('Xem thêm', 'Explore')),
          ),
        ),
        SoftCard(
          onTap: () => openPage(
            context,
            ArticleScreen(state: s, article: suggested),
          ),
          child: Row(
            children: [
              ClayArt(articleArt(suggested), size: 62),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  suggested.title.get(s.english),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              Icon(MamaIcons.chevronRight),
            ],
          ),
        ),
        if (s.storageError)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(
              s.t(
                'Có lỗi đọc hoặc lưu dữ liệu. Hãy kiểm tra bộ nhớ thiết bị.',
                'There was a storage error. Please check device storage.',
              ),
              style: TextStyle(color: coral),
            ),
          ),
      ],
    );
  }

  Widget _todayRow({
    Key? key,
    required Widget art,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool done = false,
  }) =>
      InkWell(
        key: key,
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              art,
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontWeight: FontWeight.w800, fontSize: 15),
                    ),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: muted, fontSize: 12),
                    ),
                  ],
                ),
              ),
              if (done)
                Padding(
                  padding: EdgeInsets.only(right: 6),
                  child: Icon(MamaIcons.checkCircle, color: purple, size: 20),
                ),
              Icon(MamaIcons.chevronRight, color: purple),
            ],
          ),
        ),
      );
}
