@echo off
echo Setting up Smart Hospital Finder Flutter App...
echo.

echo Checking Flutter installation...
flutter --version
if %errorlevel% neq 0 (
    echo Flutter is not installed or not in PATH
    echo Please install Flutter from https://flutter.dev/docs/get-started/install
    pause
    exit /b 1
)

echo.
echo Installing dependencies...
flutter pub get

echo.
echo Setting up Android project...
cd android
gradlew clean
cd ..

echo.
echo Project setup complete!
echo.
echo To run the app:
echo 1. Connect an Android device or start an emulator
echo 2. Run: flutter run
echo.
echo To build APK:
echo Run: flutter build apk
echo.
pause
