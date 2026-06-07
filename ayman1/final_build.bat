@echo off
setlocal enabledelayedexpansion

title Rasael - APK Builder
color 0B
cls

echo.
echo ============================================
echo   Rasael - APK Builder
echo ============================================
echo.

REM Check if flutter is in PATH
where flutter >nul 2>&1
if errorlevel 1 (
    echo [!] Flutter not found in PATH
    echo [*] Checking common locations...
    
    if exist C:\src\flutter\bin\flutter.bat (
        echo [+] Found Flutter at C:\src\flutter
        set PATH=!PATH!;C:\src\flutter\bin
    ) else if exist "C:\Program Files\Flutter\bin\flutter.bat" (
        echo [+] Found Flutter at C:\Program Files\Flutter
        set PATH=!PATH!;C:\Program Files\Flutter\bin
    ) else (
        echo.
        echo [X] Flutter not installed!
        echo.
        echo Please install Flutter first:
        echo 1. Go to https://flutter.dev/docs/get-started/install/windows
        echo 2. Download Flutter SDK
        echo 3. Extract to C:\src\flutter
        echo 4. Add C:\src\flutter\bin to Windows PATH
        echo 5. Restart this script
        echo.
        pause
        exit /b 1
    )
)

echo [+] Flutter found!
echo.

REM Set project directory
set PROJ_DIR=c:\Users\Pc\OneDrive\Desktop\ayman1
cd /d !PROJ_DIR!

if errorlevel 1 (
    echo [X] Failed to navigate to project directory
    pause
    exit /b 1
)

echo [*] Project directory: !PROJ_DIR!
echo.

REM Get dependencies
echo [*] Fetching dependencies...
call flutter pub get
if errorlevel 1 (
    echo [X] Failed to get dependencies
    pause
    exit /b 1
)
echo [+] Dependencies fetched
echo.

REM Create Android if not exists
if not exist android (
    echo [*] Creating Android platform...
    call flutter create . --platforms=android
    if errorlevel 1 (
        echo [X] Failed to create Android platform
        pause
        exit /b 1
    )
    echo [+] Android platform created
    echo.
)

REM Build APK
echo [*] Building APK (this may take several minutes)...
echo.
call flutter build apk --release
if errorlevel 1 (
    echo.
    echo [X] Build failed!
    pause
    exit /b 1
)

echo.
echo ============================================
echo   [+] SUCCESS!
echo ============================================
echo.

REM Check if APK exists
if exist "!PROJ_DIR!\build\app\outputs\flutter-apk\app-release.apk" (
    echo [+] APK created successfully!
    echo.
    echo Location:
    echo !PROJ_DIR!\build\app\outputs\flutter-apk\app-release.apk
    echo.
    echo File size:
    for /f %%A in ('dir "!PROJ_DIR!\build\app\outputs\flutter-apk\app-release.apk" ^| find ".apk"') do echo %%A
    echo.
    echo Next steps:
    echo 1. Copy app-release.apk to your Android device
    echo 2. Open the file on your phone to install
    echo.
) else (
    echo [X] APK file not found!
    pause
    exit /b 1
)

pause
