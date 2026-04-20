# Lepaskan kunci file build Windows (R8 / classes.dex), lalu siapkan release.
# Jalankan: .\scripts\android_release_unlock.ps1
# Setelah selesai: flutter run --release

$ErrorActionPreference = "Stop"
$root = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
Set-Location $root

Write-Host "Stopping Gradle daemons..." -ForegroundColor Cyan
$gw = Join-Path $root "android\gradlew.bat"
if (Test-Path $gw) { & $gw --stop 2>$null }

Write-Host "flutter clean..." -ForegroundColor Cyan
flutter clean

if (Test-Path (Join-Path $root "build")) {
  Write-Host "Removing build\ ..." -ForegroundColor Cyan
  Remove-Item -LiteralPath (Join-Path $root "build") -Recurse -Force -ErrorAction SilentlyContinue
}

Write-Host "flutter pub get..." -ForegroundColor Cyan
flutter pub get

Write-Host ""
Write-Host "Selesai. Jalankan: flutter run --release" -ForegroundColor Green
Write-Host "Jika masih error: tutup Android Studio, nonaktifkan sementara real-time scan AV untuk folder ini, atau restart PC." -ForegroundColor Yellow
