#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
command -v flutter >/dev/null 2>&1 || { echo "Install Flutter SDK and add flutter to PATH."; exit 1; }
if [[ -d android && -d ios ]]; then
  echo 'Native scaffold already exists; preserving it.'
elif [[ -e android || -e ios ]]; then
  echo 'One native platform already exists; back it up before generating the other.' >&2
  exit 1
else
  temp="$(mktemp -d)"
  trap 'rm -rf "$temp"' EXIT
  flutter create --platforms=android,ios --project-name=mama_journey --org=com.mitora --no-pub "$temp/mama_journey"
  cp -R "$temp/mama_journey/android" .
  cp -R "$temp/mama_journey/ios" .
  cp "$temp/mama_journey/.metadata" .
  python3 - <<'PY'
from pathlib import Path
p = Path("android/app/src/main/AndroidManifest.xml")
t = p.read_text().replace('android:label="mama_journey"', 'android:label="Mamá Journey" android:allowBackup="false"')
p.write_text(t)
p = Path("ios/Runner/Info.plist")
t = p.read_text().replace("<string>Mama Journey</string>", "<string>Mamá Journey</string>")
p.write_text(t)
PY
fi
flutter pub get
dart run flutter_launcher_icons
echo "Ready. Run: flutter run"
