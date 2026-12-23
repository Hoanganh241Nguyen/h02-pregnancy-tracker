$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot
if (!(Get-Command flutter -ErrorAction SilentlyContinue)) { throw 'Install the Flutter SDK, then add flutter to PATH.' }
if ((Test-Path android) -and (Test-Path ios)) {
  Write-Host 'Native scaffold already exists; preserving it.'
} elseif ((Test-Path android) -or (Test-Path ios)) {
  throw 'One native platform already exists. Back it up before generating the other.'
} else {
  $temp = Join-Path ([System.IO.Path]::GetTempPath()) ('mama_' + [guid]::NewGuid().ToString())
  try {
    New-Item -ItemType Directory -Path $temp | Out-Null
    $project = Join-Path $temp 'mama_journey'
    flutter create --platforms=android,ios --project-name=mama_journey --org=com.mitora --no-pub $project
    if ($LASTEXITCODE -ne 0) { throw 'flutter create failed' }
    Copy-Item -Path (Join-Path $project 'android') -Destination . -Recurse
    Copy-Item -Path (Join-Path $project 'ios') -Destination . -Recurse
    Copy-Item -Path (Join-Path $project '.metadata') -Destination .
    $manifest = Join-Path $PSScriptRoot 'android/app/src/main/AndroidManifest.xml'
    $data = [System.IO.File]::ReadAllText($manifest)
    $data = $data.Replace('android:label="mama_journey"', 'android:label="Mamá Journey" android:allowBackup="false"')
    [System.IO.File]::WriteAllText($manifest,$data,[System.Text.UTF8Encoding]::new($false))
    $plist = Join-Path $PSScriptRoot 'ios/Runner/Info.plist'
    $data = [System.IO.File]::ReadAllText($plist).Replace('<string>Mama Journey</string>', '<string>Mamá Journey</string>')
    [System.IO.File]::WriteAllText($plist,$data,[System.Text.UTF8Encoding]::new($false))
  } finally {
    if (Test-Path $temp) { Remove-Item -Recurse -Force $temp }
  }
}
flutter pub get
if ($LASTEXITCODE -ne 0) { throw "flutter pub get failed" }
dart run flutter_launcher_icons
if ($LASTEXITCODE -ne 0) { throw "launcher icon generation failed" }
Write-Host 'Ready. Run: flutter run'
