#!/usr/bin/env python3
"""
Rasael APK Builder - استخدم Python 3 لبناء APK
شغّل: python build_rasael.py
"""

import os
import sys
import subprocess
import shutil
import platform
import urllib.request
import zipfile
from pathlib import Path

class RasaelBuilder:
    def __init__(self):
        self.project_dir = r"c:\Users\Pc\OneDrive\Desktop\ayman1"
        self.flutter_dir = r"C:\src\flutter"
        self.flutter_bin = os.path.join(self.flutter_dir, "bin", "flutter.bat")
        
    def log(self, msg, level="INFO"):
        """Log messages with formatting"""
        colors = {
            "INFO": "\033[94m",      # Blue
            "SUCCESS": "\033[92m",   # Green
            "ERROR": "\033[91m",     # Red
            "WARNING": "\033[93m",   # Yellow
        }
        reset = "\033[0m"
        
        # Windows console doesn't support ANSI by default
        if platform.system() == "Windows":
            print(f"[{level}] {msg}")
        else:
            print(f"{colors.get(level, '')}[{level}] {msg}{reset}")
    
    def run_cmd(self, cmd, shell=False):
        """Run a command and return success status"""
        try:
            self.log(f"Running: {cmd}", "INFO")
            result = subprocess.run(cmd, shell=shell, check=True, capture_output=True, text=True)
            if result.stdout:
                print(result.stdout)
            return True
        except subprocess.CalledProcessError as e:
            self.log(f"Command failed: {e}", "ERROR")
            if e.stderr:
                print(e.stderr)
            return False
        except FileNotFoundError:
            return False
    
    def check_flutter(self):
        """Check if Flutter is available"""
        self.log("Checking for Flutter...", "INFO")
        
        # Check if flutter exists in PATH
        if shutil.which("flutter"):
            self.log("✓ Flutter found in PATH", "SUCCESS")
            return True
        
        # Check default location
        if os.path.exists(self.flutter_bin):
            self.log(f"✓ Flutter found at {self.flutter_dir}", "SUCCESS")
            # Add to PATH
            os.environ['PATH'] = f"{os.path.dirname(self.flutter_bin)};{os.environ['PATH']}"
            return True
        
        self.log("✗ Flutter not found", "ERROR")
        return False
    
    def install_flutter(self):
        """Download and install Flutter"""
        self.log("Installing Flutter (this may take 5-10 minutes)...", "WARNING")
        
        # Create src directory
        os.makedirs("C:\\src", exist_ok=True)
        
        flutter_zip = r"C:\src\flutter_windows.zip"
        flutter_url = "https://storage.googleapis.com/flutter_infra_release/releases/stable/windows/flutter_windows_3.16.0-stable.zip"
        
        # Download
        self.log("Downloading Flutter SDK (500+ MB)...", "INFO")
        try:
            urllib.request.urlretrieve(flutter_url, flutter_zip)
            self.log("✓ Download complete", "SUCCESS")
        except Exception as e:
            self.log(f"✗ Download failed: {e}", "ERROR")
            return False
        
        # Extract
        self.log("Extracting Flutter...", "INFO")
        try:
            with zipfile.ZipFile(flutter_zip, 'r') as zip_ref:
                zip_ref.extractall("C:\\src")
            os.remove(flutter_zip)
            self.log("✓ Extraction complete", "SUCCESS")
        except Exception as e:
            self.log(f"✗ Extraction failed: {e}", "ERROR")
            return False
        
        # Add to PATH
        self.log("Configuring PATH...", "INFO")
        flutter_bin_dir = os.path.join(self.flutter_dir, "bin")
        os.environ['PATH'] = f"{flutter_bin_dir};{os.environ['PATH']}"
        
        self.log("✓ Flutter installed successfully!", "SUCCESS")
        return True
    
    def build_apk(self):
        """Build the APK"""
        os.chdir(self.project_dir)
        
        self.log("", "INFO")
        self.log("=" * 50, "INFO")
        self.log("RASAEL - Building APK", "INFO")
        self.log("=" * 50, "INFO")
        self.log("", "INFO")
        
        # Get dependencies
        self.log("Step 1/3: Fetching dependencies...", "INFO")
        if not self.run_cmd("flutter pub get", shell=True):
            self.log("✗ Failed to fetch dependencies", "ERROR")
            return False
        self.log("✓ Dependencies fetched", "SUCCESS")
        
        # Create Android platform
        self.log("Step 2/3: Preparing Android platform...", "INFO")
        if not os.path.exists("android"):
            if not self.run_cmd("flutter create . --platforms=android", shell=True):
                self.log("✗ Failed to create Android platform", "ERROR")
                return False
        self.log("✓ Android platform ready", "SUCCESS")
        
        # Build APK
        self.log("Step 3/3: Building APK (this may take 10-15 minutes)...", "INFO")
        self.log("Do not close this window...", "WARNING")
        self.log("", "INFO")
        
        if not self.run_cmd("flutter build apk --release", shell=True):
            self.log("✗ Build failed", "ERROR")
            return False
        
        self.log("", "INFO")
        self.log("=" * 50, "SUCCESS")
        self.log("✓ SUCCESS! APK CREATED", "SUCCESS")
        self.log("=" * 50, "SUCCESS")
        
        # Verify APK exists
        apk_path = os.path.join(self.project_dir, "build", "app", "outputs", "flutter-apk", "app-release.apk")
        if os.path.exists(apk_path):
            size_mb = os.path.getsize(apk_path) / (1024 * 1024)
            self.log("", "INFO")
            self.log(f"APK Location: {apk_path}", "SUCCESS")
            self.log(f"File Size: {size_mb:.2f} MB", "SUCCESS")
            self.log("", "INFO")
            self.log("Next steps:", "INFO")
            self.log("1. Copy app-release.apk to your Android device", "INFO")
            self.log("2. Open and install on your phone", "INFO")
            self.log("", "INFO")
            return True
        else:
            self.log("✗ APK file not found", "ERROR")
            return False
    
    def main(self):
        """Main build process"""
        self.log("", "INFO")
        self.log("Rasael APK Builder", "INFO")
        self.log("", "INFO")
        
        # Check Flutter
        if not self.check_flutter():
            self.log("", "WARNING")
            response = input("Flutter not found. Install now? (y/n): ")
            if response.lower() != 'y':
                self.log("Aborted by user", "WARNING")
                return False
            
            if not self.install_flutter():
                self.log("Installation failed", "ERROR")
                return False
        
        # Build APK
        if self.build_apk():
            return True
        else:
            self.log("", "ERROR")
            self.log("Build failed. Try:", "INFO")
            self.log("1. flutter clean", "INFO")
            self.log("2. flutter pub get", "INFO")
            self.log("3. python build_rasael.py", "INFO")
            return False

if __name__ == "__main__":
    builder = RasaelBuilder()
    success = builder.main()
    sys.exit(0 if success else 1)
