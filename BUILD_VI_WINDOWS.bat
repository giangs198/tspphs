@echo off
setlocal
cd /d "%~dp0"
where flutter >nul 2>&1
if errorlevel 1 (
  echo Flutter SDK not found. Install Flutter 3.44.1 and Android SDK first.
  exit /b 1
)
call flutter pub get
if errorlevel 1 exit /b 1
call flutter analyze lib --no-fatal-infos --no-fatal-warnings
if errorlevel 1 exit /b 1
call flutter test test/vi_text_test.dart test/app_build_config_test.dart test/speech_asset_manifest_test.dart
if errorlevel 1 exit /b 1
call flutter build apk --debug --target-platform android-arm64
if errorlevel 1 exit /b 1
 echo APK: build\app\outputs\flutter-apk\app-debug.apk
endlocal
