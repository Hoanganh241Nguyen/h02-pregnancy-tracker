# Mamá Journey — Extra tools & Plus QA

Source update following APK 2.3.0. APK explicitly not built.

## Implemented
- Data model: four typed extra records, separate persisted lists, defensive optional-record restore, upsert by ID, deletion, privacy reset. Existing storage key remains unchanged.
- Baby names: Vietnamese or international defaults, 24 each; search with or without Vietnamese accents, favorites across language changes, user-entered records and notes.
- Visit notebook: question/answer notes, required title, answered checkbox, status filters and progress.
- Glucose: numerical validation, original unit never mixed or converted, meal context, date and time via existing custom picker, latest reading and filtered history. No reference range, diagnosis, medication or treatment suggestions.
- Care contacts: local manual records with roles, notes and explicit clipboard copy; no contact permission, upload, dialing or transmission implemented.
- New screens follow existing clay palette, keyboard-safe sheets, animated route transitions and shared delete confirmation.
- Mamá Plus is a voluntary full-screen page in settings. Yearly/monthly plans, close and continue-free actions; price/renewal summary and restore flow via an injectable interface. No actual store adapter, verified entitlement persistence, ad suppression or feature gating. Production default: unavailable prices, disabled purchase/restore. Preview-only fixture: sample VND prices clearly labeled.
- Added 86 translation keys for all eight existing locales. Existing article translations are unchanged. Name suggestions are Vietnamese/international rather than market-specific.

## Verified
- `flutter test --no-pub --reporter expanded`: 259/259 passed (227 prior + 32 new).
- Targeted 12 cases: migration/reset, numeric validation, name search/favorites/edit/delete, doctor notebook, glucose filter, contact edit, production/fixture store flow, failure, accent search, compact layouts in all 8 languages.
- 20 added UI audits: 5 pages × 4 viewport/text/data combinations, including complete scroll.
- `flutter analyze --no-pub`: no errors or warnings; final output lists 21 existing informational lints.
- Actual Flutter preview test passed. Nine PNGs, using synthetic data; detail previews are navigable route renders and show real back buttons. The demo price labels are not production offers.
- No device performance, clinical, live billing or Google Play publication testing. Real purchases require product configuration, store SDK, entitlement verification, terms/policy and QA.
- No APK generated; version remains 2.3.0+14. Previous baby motion remains in this source archive.
