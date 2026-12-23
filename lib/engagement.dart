import 'daily_engagement.dart';
import 'guide_data.dart';
import 'state.dart';

/// Local civil dates are used rather than elapsed 24-hour windows (DST safe).
DateTime engagementDay(DateTime now, int offset) =>
    DateTime(now.year, now.month, now.day + offset);
int engagementOrdinal(DateTime date) =>
    DateTime.utc(
      date.year,
      date.month,
      date.day,
    ).difference(DateTime.utc(1970)).inDays;

/// Count real saved records, not app opens, scheduled appointments or invented streaks.
bool hasJourneyEntry(MamaState s, DateTime day) {
  final key = dayKey(day);
  if (s.isPostpartum) {
    if (dayOnly(day).isBefore(s.babyProfile!.birthday)) return false;
    return s.babyLogsOn(day).isNotEmpty ||
        s.photos.any((p) => dayKey(p.date) == key);
  }
  return s.dailyOn(day).hasData ||
      s.logsOn(day).any((e) => e.type != 'appointment' || e.completed) ||
      s.photos.any((p) => dayKey(p.date) == key) ||
      s.vitals.any((v) => dayKey(v.time) == key) ||
      s.kickHistory.any((v) => dayKey(v.start) == key) ||
      s.contractions.any((v) => dayKey(v.start) == key) ||
      s.completedRoutinesOn(day) > 0;
}

List<({DateTime day, bool recorded})> recentJourneyDays(
  MamaState s,
  DateTime now,
) => List.generate(7, (i) {
  final day = engagementDay(now, i - 6);
  return (day: day, recorded: hasJourneyEntry(s, day));
});

/// First useful action, then change the suggestion every civil day. No medical
/// advice, quota or penalty. A missed day never blocks access to content.
JourneyDestination todayJourneyDestination(MamaState s, DateTime now) {
  if (!hasJourneyEntry(s, now)) return JourneyDestination.checkIn;
  final week = s.isPostpartum ? 0 : PregnancyProgress(s.dueDate!, now).week;
  final options =
      s.isPostpartum
          ? [
            JourneyDestination.article,
            JourneyDestination.album,
            JourneyDestination.journal,
            JourneyDestination.appointments,
          ]
          : [
            JourneyDestination.article,
            JourneyDestination.week,
            JourneyDestination.album,
            JourneyDestination.questions,
            if (week >= 14) JourneyDestination.preparation,
            JourneyDestination.routines,
          ];
  return options[engagementOrdinal(now) % options.length];
}

GuideArticle? todayJourneyArticle(MamaState s, DateTime now) {
  final candidates =
      s.isPostpartum
          ? guideArticles
              .where((a) => a.stages.contains(4) && !a.urgent)
              .toList()
          : guideForWeek(
            PregnancyProgress(s.dueDate!, now).week,
            s.readArticles,
          );
  if (candidates.isEmpty) return null;
  final unread =
      candidates.where((a) => !s.readArticles.contains(a.id)).toList();
  final pool = unread.isEmpty ? candidates : unread;
  return pool[engagementOrdinal(now) % pool.length];
}

bool shouldInviteDailyReminder(MamaState s, DateTime now) =>
    s.ready &&
    !s.storageError &&
    !s.notificationPrefs.configured &&
    !s.notificationPrefs.daily &&
    !s.dailyInviteDismissed &&
    hasJourneyEntry(s, now);
