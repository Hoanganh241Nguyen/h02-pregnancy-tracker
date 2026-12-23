# Mamá Journey — Weight units and notification audit
Source change after APK 2.4.0 (not built).

- Added kg/lbs segmented control in the weight editor and weight diary.
- Canonical weight stored as full-precision kg; legacy title-only records parsed in their original unit. Preference separately persisted. Conversion factor 0.45359237 kg/lb. Display rounded to one decimal; repeated toggles preserve the original measurement. Existing records not rescaled.
- History, delta, chart and calendar/search use the selected unit. Last-measurement button converts to selected unit; cancel preserves prior preference.
- 8 new targeted tests + existing 259 = 267 passed. 4 UI renders via preview test. Existing compact/keyboard editor audit passes. No device test or APK build.
- Notification audit (no changes): Android appointment reminders exist, one-time, no/at time/30 min/1 hour/1 day before. Native inexact alarms restore future alarms on boot. Permission checked; app settings lacks a centralized notification screen; planned routines are not scheduled notifications. No iOS notification delivery in current bridge. No real notification delivery testing.
