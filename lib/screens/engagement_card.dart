import 'package:flutter/material.dart';
import '../daily_engagement.dart';
import '../engagement.dart';
import '../onboarding_ads.dart';
import '../reminders.dart';
import '../state.dart';
import '../theme.dart';
import '../event_motion.dart';
import 'engagement_navigation.dart';
import 'notification_settings.dart';
import 'care.dart' show moods, moodLabels;
import 'postpartum.dart' show careChoice;

/// One optional, useful next action and a neutral reflection of saved records.
/// Uses existing clay art and card system; no fake streaks or daily rewards.
class DailyJourneyCard extends StatelessWidget {
  final MamaState state;
  final DateTime? now;
  final OnboardingAdSlots? notificationAds;
  const DailyJourneyCard({
    super.key,
    required this.state,
    this.now,
    this.notificationAds,
  });

  @override
  Widget build(BuildContext context) {
    final s = state;
    final date = now ?? DateTime.now();
    final route = todayJourneyDestination(s, date);
    final (art, heading, detail) = switch (route) {
      JourneyDestination.checkIn => (
          Clay.healthCheck,
          s.t('Mẹ hôm nay thế nào?', 'How are you today?'),
          s.t(
            'Lưu một ghi chép nhỏ, nếu mẹ muốn.',
            'Save a little note, if you like.',
          ),
        ),
      JourneyDestination.article => (
          Clay.knowledge,
          s.t('Một bài đọc cho hôm nay', 'A read for today'),
          todayJourneyArticle(s, date)?.title.get(s.english) ??
              s.t('Khám phá kiến thức', 'Explore articles'),
        ),
      JourneyDestination.week => (
          Clay.baby,
          s.t('Hành trình của bé', 'Baby’s journey'),
          s.t(
            'Khám phá tuần thai hiện tại.',
            'Explore your current pregnancy week.',
          ),
        ),
      JourneyDestination.album => (
          Clay.photoAlbum,
          s.t('Lưu một khoảnh khắc', 'Save a little moment'),
          s.t(
            'Thêm ảnh hoặc xem lại kỷ niệm.',
            'Add a photo or revisit your memories.',
          ),
        ),
      JourneyDestination.questions => (
          Clay.note,
          s.t('Hỏi bác sĩ', 'Questions for your doctor'),
          s.t(
            'Lưu câu hỏi cho lần khám tới.',
            'Save a question for your next visit.',
          ),
        ),
      JourneyDestination.preparation => (
          Clay.checklist,
          s.t('Chuẩn bị cho hành trình', 'Get ready for the journey'),
          s.t('Xem danh sách chuẩn bị của mẹ.',
              'Review your preparation list.'),
        ),
      JourneyDestination.appointments => (
          Clay.calendar,
          s.t('Lịch khám sắp tới', 'Upcoming appointments'),
          s.t('Xem các lịch hẹn đã lưu.', 'Review your saved appointments.'),
        ),
      JourneyDestination.routines => (
          Clay.checklist,
          s.t('Lịch chăm sóc', 'My routines'),
          s.t('Xem lịch chăm sóc cá nhân.', 'Review your personal routines.'),
        ),
      _ => (
          Clay.diary,
          s.t('Nhật ký của mẹ', 'Your journal'),
          s.t('Xem lại những điều đã lưu.', 'Revisit your saved notes.'),
        ),
    };
    final days = recentJourneyDays(s, date);
    final local = MaterialLocalizations.of(context);
    final count = days.where((d) => d.recorded).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SoftCard(
          key: const ValueKey('daily-journey-card'),
          color: lavender,
          padding: const EdgeInsets.all(13),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                s.t('Một chút cho hôm nay', 'A little moment today'),
                style: TextStyle(
                  color: purple,
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 9),
              InkWell(
                key: const ValueKey('daily-journey-action'),
                borderRadius: BorderRadius.circular(14),
                onTap: () => openJourneyDestination(context, s, route),
                child: Row(
                  children: [
                    ClayArt(art, size: 60),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            heading,
                            style: const TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 17,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            detail,
                            style: TextStyle(color: muted, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    Icon(MamaIcons.chevronRight, color: purple),
                  ],
                ),
              ),
              if (route == JourneyDestination.checkIn) ...[
                const SizedBox(height: 10),
                _QuickMood(state: s, date: date),
              ],
              const SizedBox(height: 12),
              const Divider(height: 1),
              const SizedBox(height: 11),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      s.t('7 ngày vừa qua', 'Last 7 days'),
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  Text(
                    s.t('$count ngày', count == 1 ? '1 day' : '$count days'),
                    style: TextStyle(
                      color: purple,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 9),
              Row(
                children: [
                  for (final day in days)
                    Expanded(
                      child: Tooltip(
                        message:
                            '${local.formatFullDate(day.day)} · ${day.recorded ? s.t('Có ghi chép', 'Has entries') : s.t('Chưa ghi chép', 'No entries')}',
                        child: Column(
                          children: [
                            Text(
                              local.narrowWeekdays[day.day.weekday % 7],
                              style: TextStyle(
                                color: muted,
                                fontSize: 11,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Container(
                              key: ValueKey('journey-day-${dayKey(day.day)}'),
                              width: 23,
                              height: 23,
                              decoration: BoxDecoration(
                                color: day.recorded ? null : surface,
                                gradient:
                                    day.recorded ? buttonGradient : null,
                                shape: BoxShape.circle,
                                border: day.recorded
                                    ? null
                                    : Border.all(color: lilacBorder, width: 1.5),
                              ),
                              child: day.recorded
                                  ? Icon(
                                      MamaIcons.check,
                                      size: 13,
                                      color: Colors.white,
                                    )
                                  : null,
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 7),
              Text(
                s.t(
                  'Những ngày mẹ đã lưu ghi chép.',
                  'Days with saved entries.',
                ),
                style: TextStyle(color: muted, fontSize: 11),
              ),
            ],
          ),
        ),
        if (ReminderBridge.supported && shouldInviteDailyReminder(s, date)) ...[
          const SizedBox(height: 10),
          SoftCard(
            key: const ValueKey('daily-reminder-invite'),
            padding: const EdgeInsets.all(12),
            color: rose,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(MamaIcons.notification, color: purple),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        s.t(
                          'Muốn được nhắc mỗi ngày?',
                          'Would you like a daily reminder?',
                        ),
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                    IconButton(
                      tooltip: s.t('Không, cảm ơn', 'No, thanks'),
                      onPressed: s.dismissDailyInvite,
                      icon: Icon(MamaIcons.close, color: muted, size: 18),
                    ),
                  ],
                ),
                Text(
                  s.t(
                    'Chọn giờ phù hợp với mẹ. Chỉ nhắc nếu mẹ chưa mở app hôm đó.',
                    'Choose a time that suits you. Only nudges on days you haven’t opened the app.',
                  ),
                  style: TextStyle(color: muted, fontSize: 12),
                ),
                const SizedBox(height: 8),
                OutlinedButton(
                  key: const ValueKey('daily-reminder-invite-action'),
                  onPressed: () => showNotificationSettings(
                    context,
                    s,
                    ads: notificationAds,
                    suggestDaily: true,
                  ),
                  child: Text(s.t('Chọn giờ nhắc', 'Choose reminder time')),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _QuickMood extends StatefulWidget {
  final MamaState state;
  final DateTime date;
  const _QuickMood({required this.state, required this.date});
  @override
  State<_QuickMood> createState() => _QuickMoodState();
}

class _QuickMoodState extends State<_QuickMood> {
  bool saving = false;
  int? lastTapped;
  int taps = 0;
  Future<void> saveMood(int index) async {
    if (saving) return;
    lastTapped = index;
    taps++;
    final s = widget.state;
    final messenger = ScaffoldMessenger.maybeOf(context);
    setState(() => saving = true);
    final ok = s.isPostpartum
        ? await s.putBabyLog(BabyCareLog(
            id: s.newId(),
            kind: CareLogKind.mood,
            time: DateTime.now(),
            choice: const ['low', 'worried', 'okay', 'good'][index]))
        : await s.putQuickMood(widget.date, index);
    if (mounted) setState(() => saving = false);
    if (messenger != null && messenger.mounted) {
      messenger.showSnackBar(SnackBar(
          content: Text(ok
              ? s.t('Đã lưu tâm trạng', 'Mood saved')
              : s.t('Không thể lưu dữ liệu. Hãy thử lại.',
                  'Could not save data. Try again.'))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final emoji = s.isPostpartum ? const ['😢', '😟', '😐', '🙂'] : moods;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(s.t('Chạm để lưu cảm xúc', 'Tap to save your mood'),
            style: TextStyle(
                fontSize: 12, fontWeight: FontWeight.w600, color: muted)),
        const SizedBox(height: 6),
        Row(children: [
          for (var i = 0; i < emoji.length; i++)
            Expanded(
                child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Tooltip(
                message: s.isPostpartum
                    ? careChoice(s, const ['low', 'worried', 'okay', 'good'][i])
                    : s.t(moodLabels[i].vi, moodLabels[i].en),
                child: Semantics(
                  button: true,
                  child: Material(
                    color: surface,
                    borderRadius: BorderRadius.circular(13),
                    child: InkWell(
                      key: ValueKey('journey-mood-$i'),
                      borderRadius: BorderRadius.circular(13),
                      onTap: saving ? null : () => saveMood(i),
                      child: SizedBox(
                        height: 46,
                        child: Center(
                            child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: ClayPop(
                                    key: ValueKey('journey-mood-pop-$i'),
                                    trigger: lastTapped == i ? taps : null,
                                    when: triggerSet,
                                    child: Text(emoji[i],
                                        style:
                                            const TextStyle(fontSize: 25))))),
                      ),
                    ),
                  ),
                ),
              ),
            )),
        ]),
      ],
    );
  }
}
