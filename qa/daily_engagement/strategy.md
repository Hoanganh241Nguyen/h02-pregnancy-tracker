# Mamá Journey — daily engagement notification strategy

## Goal
Increase meaningful daily opens and D1/D7/D14 retention without adding unnecessary interruptions. The implemented schedule is a local opt-in reminder, not a marketing blast or cloud push. No Firebase/FCM/backend dependency. Default for new choices 20:00 local time; user-selected time persists. An existing opted-in user with stored 09:00 remains at 09:00.

## Content and guardrails
One native recurring rule at the chosen time. 14 calendar-day variants for pregnancy and 14 for confirmed postpartum, localized into all 8 app languages (224 strings). Date-based rotation works when Flutter is not running. No child name, actual week, actual health readings, clinical claim, fear, urgency, shame, invented streak or bait. Home provides the current pregnancy week or postpartum dashboard. Notification titles currently use the brand; tapping resumes app, not a content-specific deep link.
- Pregnancy topics: week journey, size comparison, personal journal, memory/album, emotions, articles, appointment questions, preparation.
- Postpartum topics: journal, feeding entries, diaper entries, sleep entries, emotions, appointments, articles and album. No prescribed logging frequency or thresholds.
- Skip if app in foreground, opened already on device's local day, delivered already today, alarm early or >60 minutes late, or on a different civil day. Do not queue missed engagement notifications. Appointment and explicitly planned routine channels retain their previous behavior. Opt-out cancels daily rules. No exact-alarm permission. Android daily channel LOW for a newly created channel; existing channel settings retained. OS permission and battery management may delay or prevent notifications.
- The native scheduler supports Android only. No real-device delivery verification yet.

## Experiment vNext (proposal, not implemented)
Among eligible volunteers for an experiment, randomly assign a stable cohort: control (no additional daily engagement), 09:00 local or 20:00 local. Never override explicit reminder preferences. Keep message library identical in A/B arms and use the same suppression policy. Analyze intent-to-treat by assigned eligible cohort, stratify by locale and install cohort, not individual pregnancy or medical information. Run for at least 14 days and until planned sample size is reached. Use primary D7 retention and next-day meaningful activity; secondary D1/D14, notification opens, opt-out, and uninstalls. Report uncertainty and denominator. Include holdout to estimate incremental opens (correlation of taps is not uplift).
- Event schema proposal: engagement_opt_in, engagement_opt_out, engagement_scheduled, engagement_posted, engagement_open, app_open/session_start; experiment arm, app version, coarse locale and scheduled local-hour bucket only where consent permits. Do not send baby names, due dates, pregnancy stage, notes, symptoms, photos, health log values, ad tracking IDs, or notification body text to analytics. Posted is not guaranteed seen/delivered.
- Future deep links: when tapped, go straight to relevant journey/journal/album/article list, after normal startup, no forced ad or misleading action. Verify cold start, resume, mode switches, permission loss, reboot, clock change and time zones on Android real device.
- Consider a separately tested optional 7–14-day inactivity taper or pause; not in this build. User can disable daily via settings now. User-set reminders should never be muted by retention logic.

## Evidence
- Exploratory trial: daily and occasional notifications were compared in a stress management app. Timing findings were inconclusive, and participants reported repetitive copy as a demotivator. The sample and context do not establish an optimal hour for this pregnancy app. https://pmc.ncbi.nlm.nih.gov/articles/PMC5207732/
- Android notification permission guidance: ask in context and respect permission. https://developer.android.com/develop/ui/compose/notifications/notification-permission
- Android alarm scheduling: use inexact alarms unless precision is central; daily engagement can be delayed by OS. https://developer.android.com/develop/background-work/services/alarms
- Firebase A/B Testing supports evaluating engagement settings and retention; integration is future work. https://firebase.google.com/docs/ab-testing
- iOS native local calendar triggers are a potential future implementation. https://developer.apple.com/documentation/UserNotifications/scheduling-a-notification-locally-from-your-app

## Verified
289/289 Flutter tests, Kotlin/JVM policy assertions, direct source Kotlin compilation against the existing SDK and dependency cache, Flutter settings preview. Two compatibility warnings for Notification.Builder legacy SDK constructor; no compiler errors. No APK was built, no physical push delivery or analytics experiment was executed.
