@echo off
REM Rasael - Flutter Installation and APK Build
setlocal enabledelayedexpansion

echo.
echo ========================================
echo   Rasael - Flutter Setup and Build
echo ========================================
echo.

REM Check if Flutter exists
where flutter >nul 2>&1
if errorlevel 1 (
    echo Flutter not found. Installing...
    
    REM Create src directory
    if not exist C:\src mkdir C:\src
    
    echo Downloading Flutter SDK...
    REM Note: Using a simpler download method
    powershell -Command "& {[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; Invoke-WebRequest -Uri 'https://storage.googleapis.com/flutter_infra_release/releases/stable/windows/flutter_windows_3.16.0-stable.zip' -OutFile 'C:\src\flutter.zip'}"
    
    if exist C:\src\flutter.zip (
        echo Extracting Flutter...
        powershell -Command "Expand-Archive -Path 'C:\src\flutter.zip' -DestinationPath 'C:\src' -Force"
        del C:\src\flutter.zip
        
        echo Adding Flutter to PATH...
        setx PATH "!PATH!;C:\src\flutter\bin"
        
        REM Set for current session
        set PATH=!PATH!;C:\src\flutter\bin
        
        echo.
        echo Flutter installed successfully!
        echo Please restart PowerShell/Command Prompt and run this script again.
        pause
        exit /b 0
    ) else (
        echo Failed to download Flutter. Please install manually from https://flutter.dev
        pause
        exit /b 1
    )
) else (
    echo Flutter found!
    flutter --version
)

echo.
echo Setting up Rasael...
cd /d c:\Users\Pc\OneDrive\Desktop\ayman1

echo Getting dependencies...
call flutter pub get

if not exist android (
    echo Creating Android platform...
    call flutter create . --platforms=android
)

echo.
echo Building APK (this may take several minutes)...
call flutter build apk --release

if exist "build\app\outputs\flutter-apk\app-release.apk" (
    echo.
    echo ========================================
    echo   SUCCESS! APK Created
    echo ========================================
    echo.
    echo File: build\app\outputs\flutter-apk\app-release.apk
    echo.
    echo You can now transfer this APK to your Android device.
) else (
    echo ERROR: APK was not created
)

pause
