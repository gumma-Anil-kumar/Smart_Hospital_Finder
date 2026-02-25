Write-Host "Setting up Smart Hospital Finder Flutter App..." -ForegroundColor Green
Write-Host ""

Write-Host "Checking Flutter installation..." -ForegroundColor Yellow
try {
    $flutterVersion = flutter --version
    Write-Host $flutterVersion -ForegroundColor Cyan
} catch {
    Write-Host "Flutter is not installed or not in PATH" -ForegroundColor Red
    Write-Host "Please install Flutter from https://flutter.dev/docs/get-started/install" -ForegroundColor Red
    Read-Host "Press Enter to exit"
    exit 1
}

Write-Host ""
Write-Host "Installing dependencies..." -ForegroundColor Yellow
flutter pub get

Write-Host ""
Write-Host "Setting up Android project..." -ForegroundColor Yellow
Set-Location android
if (Test-Path "gradlew.bat") {
    .\gradlew.bat clean
} else {
    Write-Host "Gradle wrapper not found, skipping clean" -ForegroundColor Yellow
}
Set-Location ..

Write-Host ""
Write-Host "Project setup complete!" -ForegroundColor Green
Write-Host ""
Write-Host "To run the app:" -ForegroundColor Cyan
Write-Host "1. Connect an Android device or start an emulator" -ForegroundColor White
Write-Host "2. Run: flutter run" -ForegroundColor White
Write-Host ""
Write-Host "To build APK:" -ForegroundColor Cyan
Write-Host "Run: flutter build apk" -ForegroundColor White
Write-Host ""
Read-Host "Press Enter to exit"
