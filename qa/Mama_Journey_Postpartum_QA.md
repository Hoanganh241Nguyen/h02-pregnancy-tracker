# Mamá Journey — Due date and postpartum source QA

## Scope
Source version 2.4.0+15. No APK build. Includes previous kg/lbs update and the notification settings implementation. Builds remain Android-focused; the store bridge and local notification scheduling are Android only.

| Area | Test and result |
|---|---|
| Due milestone | Exact local due day, no auto-birth, once per due-date key, dismissed state persists, silent after birth, user can hide the milestone. PASS. |
| Milestone -> birth editor | Waits for sheet close animation; explicit confirmation only, optional child name and actual birth date, future date rejected. PASS. |
| Postpartum mode | Home, Tools, Learn replaced; calendar and profile context change; pregnancy entries and completed kick/contraction history retained. Correction returns to pregnancy with baby logs retained. PASS. |
| Care journal | Feeding, diapers, sleep minutes, mood, baby weight; number, dates, duplicate ID and future-time validation, persisted CRUD, shared kg/lbs preference. PASS. |
| Responsive | Tests at 320×568 and text scale 1.2; eight languages render postpartum Tools; core labels localized. PASS. |
| Native notifications | Separate preferences, planned recurring rules, restore, denial, explicit save, master toggle, optional ad slot. Native Kotlin compilation passed; Flutter channel tests mocked. No actual device delivery verified. |
| Companion link | Valid application-ID guard; no configured real ID, companion card displays Coming soon. Android native store bridge compiled; actual store destination not tested. |
| General regression | 280/280 Flutter tests passed; afterward archive list limit removed, calendar marker optimized, additional language test added. Final targeted run: 15/15 incl notification tests, postpartum tests, eight-locale layout test and actual Flutter preview. |
| Visual QA | 8 Flutter screenshots manually reviewed; 3 earlier notification screenshots included. No layout overflow observed in tested states. |

## Limits
- Records are entered manually. Sleep totals sum logged session durations; they are not inferred from sensors or clinical monitoring. No normal-range/diagnosis claims or cycle predictions in this implementation. Actual notification delivery depends on device access and battery/clock settings.
- App companion has no real application ID yet. It does not automatically transfer health data or open a store. Build-time configuration: PERIOD_TRACKER_ANDROID_PACKAGE, when user provides a real package ID.
- No physical Android/iOS device test, store install, native ad SDK, real billing or medical validation. Android Kotlin compile is not an APK build. The last APK remains unchanged.
- Due date is estimated: NHS https://www.nhs.uk/best-start-in-life/pregnancy/preparing-for-labour-and-birth/overdue-have-you-gone-past-your-due-date/
- Postpartum contraception context: NHS https://www.nhs.uk/baby/support-and-services/sex-and-contraception-after-birth/
- New UI strings translated in the six additional locales, existing health articles VI/EN; translations have not been professionally proofread. Older analyzer info-level lints remain.
