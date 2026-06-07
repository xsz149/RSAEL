@echo off
REM Setup Android platform for the Flutter project (Windows)

:: Check for flutter
nwhere flutter >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
  echo Flutter not found in PATH. Please install Flutter first: https://flutter.dev/docs/get-started/install
  pause
  exit /b 1
)

n:: Create Android platform files if missing
nflutter create . --platforms=android
nif %ERRORLEVEL% NEQ 0 (
  echo flutter create failed.
  pause
  exit /b 1
)

n:: Fetch packages
nflutter pub get
nif %ERRORLEVEL% NEQ 0 (
  echo flutter pub get failed.
  pause
  exit /b 1
)

necho Android platform created. Next steps:
echo 1) Open android/ in Android Studio to set applicationId and icons.
echo 2) Fill lib/firebase_options.dart with your Firebase Android config.
echo 3) Run: flutter run -d <your-android-device>
pause
