# رسأل - Flutter Installation and APK Build Script
# This script automates Flutter installation and builds an APK for Rasael

$ProgressPreference = 'SilentlyContinue'
$ErrorActionPreference = 'Continue'

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "رسأل - Automated Setup and Build" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Check if Flutter is already installed
Write-Host "Checking for Flutter installation..." -ForegroundColor Yellow
$flutterInstalled = $false
try {
    $flutterVersion = flutter --version 2>&1
    Write-Host "✓ Flutter is already installed:" -ForegroundColor Green
    Write-Host $flutterVersion
    $flutterInstalled = $true
} catch {
    Write-Host "✗ Flutter not found. Will download and install..." -ForegroundColor Red
    $flutterInstalled = $false
}

# If Flutter is not installed, download and install it
if (-not $flutterInstalled) {
    Write-Host ""
    Write-Host "Downloading Flutter SDK..." -ForegroundColor Yellow
    
    $flutterUrl = "https://storage.googleapis.com/flutter_infra_release/releases/stable/windows/flutter_windows_3.16.0-stable.zip"
    $flutterZip = "$env:TEMP\flutter.zip"
    $flutterDir = "C:\src\flutter"
    
    # Create directory if it doesn't exist
    if (-not (Test-Path $flutterDir)) {
        New-Item -ItemType Directory -Path "C:\src" -Force | Out-Null
    }
    
    # Download Flutter
    try {
        Write-Host "Downloading from: $flutterUrl" -ForegroundColor Gray
        Invoke-WebRequest -Uri $flutterUrl -OutFile $flutterZip -ErrorAction Stop
        Write-Host "✓ Download complete" -ForegroundColor Green
    } catch {
        Write-Host "✗ Failed to download Flutter: $_" -ForegroundColor Red
        exit 1
    }
    
    # Extract Flutter
    Write-Host "Extracting Flutter SDK..." -ForegroundColor Yellow
    try {
        Expand-Archive -Path $flutterZip -DestinationPath "C:\src" -Force
        Write-Host "✓ Extraction complete" -ForegroundColor Green
        Remove-Item $flutterZip -Force
    } catch {
        Write-Host "✗ Failed to extract Flutter: $_" -ForegroundColor Red
        exit 1
    }
    
    # Add Flutter to PATH
    Write-Host "Adding Flutter to PATH..." -ForegroundColor Yellow
    try {
        $currentPath = [Environment]::GetEnvironmentVariable("PATH", "User")
        $flutterBin = "$flutterDir\bin"
        
        if ($currentPath -notlike "*$flutterBin*") {
            $newPath = "$currentPath;$flutterBin"
            [Environment]::SetEnvironmentVariable("PATH", $newPath, "User")
            Write-Host "✓ Flutter added to PATH" -ForegroundColor Green
        } else {
            Write-Host "✓ Flutter already in PATH" -ForegroundColor Green
        }
        
        # Also add to current session
        $env:PATH = "$env:PATH;$flutterBin"
    } catch {
        Write-Host "✗ Failed to update PATH: $_" -ForegroundColor Red
        exit 1
    }
    
    # Run flutter doctor
    Write-Host ""
    Write-Host "Running flutter doctor (this may take a moment)..." -ForegroundColor Yellow
    & flutter doctor
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Setting up Rasael project..." -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Navigate to project directory
$projectDir = "c:\Users\Pc\OneDrive\Desktop\ayman1"
Set-Location $projectDir

# Get dependencies
Write-Host "Fetching Flutter dependencies..." -ForegroundColor Yellow
try {
    & flutter pub get
    Write-Host "✓ Dependencies fetched" -ForegroundColor Green
} catch {
    Write-Host "✗ Failed to fetch dependencies: $_" -ForegroundColor Red
    exit 1
}

# Create Android files if they don't exist
Write-Host ""
Write-Host "Setting up Android platform..." -ForegroundColor Yellow
if (-not (Test-Path "$projectDir\android")) {
    Write-Host "Creating Android platform files..." -ForegroundColor Gray
    try {
        & flutter create . --platforms=android
        Write-Host "✓ Android files created" -ForegroundColor Green
    } catch {
        Write-Host "✗ Failed to create Android files: $_" -ForegroundColor Red
        exit 1
    }
} else {
    Write-Host "✓ Android files already exist" -ForegroundColor Green
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Building APK (this may take several minutes)..." -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Build APK
try {
    & flutter build apk --release
    Write-Host ""
    Write-Host "✓ APK build successful!" -ForegroundColor Green
} catch {
    Write-Host "✗ APK build failed: $_" -ForegroundColor Red
    exit 1
}

# Display APK location
Write-Host ""
Write-Host "========================================" -ForegroundColor Green
Write-Host "Build Complete!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""
Write-Host "APK file location:" -ForegroundColor Cyan
Write-Host "$projectDir\build\app\outputs\flutter-apk\app-release.apk" -ForegroundColor Yellow
Write-Host ""
Write-Host "Next steps:" -ForegroundColor Cyan
Write-Host "1. Transfer this APK to your Android device" -ForegroundColor White
Write-Host "2. Open the file on your Android device to install" -ForegroundColor White
Write-Host "3. Or use: adb install -r .\build\app\outputs\flutter-apk\app-release.apk" -ForegroundColor White
Write-Host ""
