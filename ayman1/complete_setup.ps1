# Rasael - Complete Flutter Setup and Build

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Rasael - Complete Setup & Build" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

$projectDir = "c:\Users\Pc\OneDrive\Desktop\ayman1"
$flutterDir = "C:\src\flutter"
$flutterZip = "$env:TEMP\flutter_windows.zip"

# Function to check if Flutter is installed
function Test-Flutter {
    try {
        $output = & flutter --version 2>&1
        return $true
    } catch {
        return $false
    }
}

# Check existing Flutter
Write-Host "Checking for Flutter..." -ForegroundColor Yellow
if (Test-Flutter) {
    Write-Host "✓ Flutter is already installed" -ForegroundColor Green
    & flutter --version
} else {
    Write-Host "✗ Flutter not found, installing..." -ForegroundColor Yellow
    
    # Create src directory
    if (-not (Test-Path "C:\src")) {
        New-Item -ItemType Directory -Path "C:\src" -Force | Out-Null
    }
    
    # Clean up old files
    if (Test-Path $flutterZip) {
        Remove-Item $flutterZip -Force -ErrorAction SilentlyContinue
    }
    
    # Download Flutter
    Write-Host "Downloading Flutter (this may take 2-5 minutes)..." -ForegroundColor Yellow
    $url = "https://storage.googleapis.com/flutter_infra_release/releases/stable/windows/flutter_windows_3.16.0-stable.zip"
    
    try {
        [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
        
        $webClient = New-Object System.Net.WebClient
        $webClient.DownloadFile($url, $flutterZip)
        
        Write-Host "✓ Download complete" -ForegroundColor Green
    } catch {
        Write-Host "✗ Download failed: $_" -ForegroundColor Red
        Write-Host "Please download Flutter manually from: https://flutter.dev" -ForegroundColor Yellow
        Read-Host "Press Enter to exit"
        exit 1
    }
    
    # Extract
    Write-Host "Extracting Flutter..." -ForegroundColor Yellow
    try {
        Expand-Archive -Path $flutterZip -DestinationPath "C:\src" -Force
        Remove-Item $flutterZip -Force
        Write-Host "✓ Extraction complete" -ForegroundColor Green
    } catch {
        Write-Host "✗ Extraction failed: $_" -ForegroundColor Red
        exit 1
    }
    
    # Add to PATH
    Write-Host "Configuring PATH..." -ForegroundColor Yellow
    $currentPath = [Environment]::GetEnvironmentVariable("PATH", "User")
    if ($currentPath -notlike "*flutter\bin*") {
        $newPath = "$currentPath;$flutterDir\bin"
        [Environment]::SetEnvironmentVariable("PATH", $newPath, "User")
        $env:PATH = "$env:PATH;$flutterDir\bin"
        Write-Host "✓ PATH configured" -ForegroundColor Green
    }
    
    Write-Host ""
    Write-Host "✓ Flutter installed successfully!" -ForegroundColor Green
}

# Navigate to project
Write-Host ""
Write-Host "Setting up project..." -ForegroundColor Yellow
Set-Location $projectDir

# Get dependencies
Write-Host "Fetching dependencies..." -ForegroundColor Yellow
& flutter pub get
if ($LASTEXITCODE -ne 0) {
    Write-Host "✗ Failed to fetch dependencies" -ForegroundColor Red
    exit 1
}
Write-Host "✓ Dependencies ready" -ForegroundColor Green

# Create Android platform
if (-not (Test-Path "$projectDir\android")) {
    Write-Host "Creating Android platform..." -ForegroundColor Yellow
    & flutter create . --platforms=android
    Write-Host "✓ Android platform created" -ForegroundColor Green
}

# Build APK
Write-Host ""
Write-Host "Building APK (this may take 5-10 minutes)..." -ForegroundColor Yellow
Write-Host "Do not close this window..." -ForegroundColor Gray
Write-Host ""

& flutter build apk --release

$apkPath = "$projectDir\build\app\outputs\flutter-apk\app-release.apk"

Write-Host ""
if (Test-Path $apkPath) {
    $size = (Get-Item $apkPath).Length / 1MB
    
    Write-Host ""
    Write-Host "========================================" -ForegroundColor Green
    Write-Host "  ✓ SUCCESS! APK CREATED" -ForegroundColor Green
    Write-Host "========================================" -ForegroundColor Green
    Write-Host ""
    Write-Host "File: $apkPath" -ForegroundColor Yellow
    Write-Host "Size: $([Math]::Round($size, 2)) MB" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Next steps:" -ForegroundColor Cyan
    Write-Host "1. Copy app-release.apk to your Android device" -ForegroundColor White
    Write-Host "2. Open and install on your phone" -ForegroundColor White
    Write-Host ""
    
    # Offer to copy to desktop
    $desktop = [Environment]::GetFolderPath("Desktop")
    $copy = Read-Host "Copy to Desktop? (y/n)"
    if ($copy -eq "y") {
        Copy-Item $apkPath "$desktop\rasael.apk"
        Write-Host "✓ Copied to Desktop\rasael.apk" -ForegroundColor Green
    }
} else {
    Write-Host "✗ APK not found" -ForegroundColor Red
}

Write-Host ""
Read-Host "Press Enter to exit"
