# Mamá Journey 2.7.1+19: due-date fireworks
- Six staggered pastel fireworks, one 3.8-second animation, inside the illustration only.
- Existing exact local due-date milestone logic and actions preserved.
- Pointer-transparent, reduced-motion aware, stops when dismissed, no audio or new dependencies.
- Targeted widget tests and rendered preview passed (4/4, including preview harness).
- Full normal Flutter test suite passed (300/300).
- Flutter analyzer: zero errors or warnings; one pre-existing informational curly-braces lint in lib/postpartum.dart.
- Android release-mode universal APK assembled offline; signature verification passed using the existing debug key; versionCode 19, versionName 2.7.1.
- Preview PNG comes from a Flutter widget render of the actual sheet. Real-device installation and animation performance are not verified.
