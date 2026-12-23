import 'package:flutter/material.dart';
import '../daily_engagement.dart';
import '../engagement.dart';
import '../state.dart';
import 'calendar.dart';
import 'care.dart';
import 'insights.dart';
import 'photos.dart';
import 'postpartum.dart';
import 'pregnancy_extras.dart';
import 'routines.dart';
import 'tools.dart';

/// Shared in-app / Android notification destination router. All destinations
/// are internal, allowlisted and checked against the *current* tracking mode.
Future<void> openJourneyDestination(
  BuildContext context,
  MamaState s,
  JourneyDestination destination, {
  DateTime? day,
}) async {
  if (!s.ready || !context.mounted) return;
  final date = day ?? DateTime.now();
  if (s.isPostpartum) {
    final kind = switch (destination) {
      JourneyDestination.checkIn => CareLogKind.mood,
      JourneyDestination.feeding => CareLogKind.feeding,
      JourneyDestination.sleep => CareLogKind.sleep,
      JourneyDestination.diaper => CareLogKind.diaper,
      _ => null,
    };
    if (kind != null) {
      await showBabyCareEditor(context, s, kind, day: date);
      return;
    }
  }
  final Widget page;
  switch (destination) {
    case JourneyDestination.checkIn:
      page = DailyHealthScreen(state: s, date: date);
      break;
    case JourneyDestination.week:
      page =
          s.isPostpartum ? BabyJournalScreen(state: s) : WeekScreen(state: s);
      break;
    case JourneyDestination.article:
      final article = todayJourneyArticle(s, date);
      page = article != null
          ? ArticleScreen(state: s, article: article)
          : s.isPostpartum
              ? BabyJournalScreen(state: s)
              : InsightsScreen(state: s);
      break;
    case JourneyDestination.album:
      page = PhotoAlbumScreen(state: s);
      break;
    case JourneyDestination.journal:
      if (!s.isPostpartum && day == null) {
        await showLogEditor(context, s, date);
        return;
      }
      page = s.isPostpartum
          ? BabyJournalScreen(state: s)
          : DailyHealthScreen(state: s, date: date);
      break;
    case JourneyDestination.appointments:
      page = AppointmentsScreen(state: s);
      break;
    case JourneyDestination.questions:
      page = VisitQuestionsScreen(state: s);
      break;
    case JourneyDestination.preparation:
      page = s.isPostpartum
          ? BabyJournalScreen(state: s)
          : PreparationScreen(state: s);
      break;
    case JourneyDestination.routines:
      page = RoutinesScreen(state: s);
      break;
    case JourneyDestination.kicks:
      page = s.isPostpartum
          ? DailyHealthScreen(state: s)
          : KickScreen(state: s);
      break;
    case JourneyDestination.feeding:
    case JourneyDestination.sleep:
    case JourneyDestination.diaper:
      // An old postpartum notification must not open a postpartum-only form
      // after the user returns to prenatal tracking.
      page = DailyHealthScreen(state: s);
      break;
  }
  if (context.mounted) {
    await Navigator.of(
      context,
    ).push<void>(MaterialPageRoute(builder: (_) => page));
  }
}
