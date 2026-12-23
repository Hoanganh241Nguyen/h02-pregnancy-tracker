# Mamá Journey v2.7 — Retention plan

## Product loop
Activation = establish a profile, then complete a real first use, like logging a mood, entering a personal note or exploring the current journey. The Today card invites a single relevant next action. The seven-day history reflects actual records, not obligations. One-tap mood writes a local journal entry after explicit tap; the full editors remain available. Users who do not want reminders can dismiss the invite and never see it again, and can enable reminders manually from Settings.

## Notifications
The existing 20:00 opt-in default stays in local time; legacy hours and opt-outs are preserved. Daily messages remain at most once per day and suppressed after any app-open that civil day. No catch-up or engagement delays for explicitly scheduled care reminders. New native allowlisted routes map one-to-one to 14 message indices in each tracking mode; unknown/missing routes open the app normally. A running editor is not popped to open a destination; the due-date milestone takes priority and a tapped route can be deferred until it closes. Notification visibility stays private. The native widget is launcher-added and holds no user health data.

## Measurement after adding approved analytics configuration
- Baseline: current v2.6 cohort, compare v2.7 with a contemporaneous randomized rollout where practical. D1/D7/D14 retention = percent of first-open cohort returning on the specific day, not cumulative opens. Denominator is eligible first opens, not just notification opt-ins.
- Primary KPI: D7 retention and D7 meaningful activity (a generic feature completion or interaction), activation completion and D1; secondary D14, opt-in, notification-open rate, disable rate, crash-free sessions, uninstall signal if available.
- Assess the daily reminder separately: eligible consented users can choose hours; experiment assignment should not override explicit preferences. Compare control with 09:00 and 20:00 device-local time only when consented and eligible. Keep copy and suppression policy equal. Use stable cohort assignment and adequate sample size, at least a 14-day cohort window with follow-up; account for locale/install cohort. No guaranteed uplift or benchmark asserted.
- Suggested generic events: app_open, onboarding_complete, feature_open, feature_complete, daily_card_open, reminder_invite_shown/dismissed, reminder_opt_in/out, notification_posted/opened, widget_open. Do not transmit event params containing names, dates of pregnancy/birth, photos, identifiers for records, precise health status or values, medication, journal text or inferred health profiles. No personal health info for ads. Use consent and data minimization; review provider policies and health-app data safety requirements before adding any SDK.
- No cloud analytics connector/credentials or experiments are configured in this version; there are no observed retention results.

## Real-device checklist
1. Upgrade an installed v2.6 debug-signed test APK; confirm old profile/records remain.
2. Fresh install: first recorded mood makes optional invitation appear. Close it and reopen. Check saved settings are not overridden.
3. Grant/deny/revoke notifications; choose a new local hour. Verify actual delivery, suppression on same-day app open, reboot and clock changes, and tap while app is backgrounded/closed.
4. Tap all notification destinations; ensure old notification after change of tracking mode opens a safe corresponding view. Verify an editor isn't discarded. 
5. Add Mamá Journey widget from launcher; check both shortcut buttons, small grids, font scaling, launcher reset, device locale/RTL. Android widget strings follow OS locale; in-app strings follow chosen app language. No personal data visible outside app.
6. Confirm due-date milestone, pregnancy-to-postpartum migration and reset behavior. Run actual Play/internal track QA with production signing and policy review before release.

## Validation results
- Full Flutter regression: 297/297 pass (including eight v2.7 tests). Preview render: 1/1.
- Targeted analyzer: 0 errors, 0 warnings; 19 style/info lints. Android Gradle assembleRelease completed successfully; application ID/version and widget manifest inspected, APK signature verified. See logs in this directory.
- No physical device or launcher, real notification delivery, retention lift, cloud analytics, store experiment or production signing verification has been performed.
