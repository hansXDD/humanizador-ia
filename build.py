"""
MARK XXXIX - Build Script
Creates a standalone executable using PyInstaller.

Requirements:
  pip install pyinstaller
  pip install -r requirements.txt
  python -m playwright install chromium

Usage:
  python build.py          # Build executable
  python build.py --clean  # Clean build artifacts first
"""

import os
import sys
import shutil
import subprocess
import argparse
from pathlib import Path

BASE_DIR = Path(__file__).resolve().parent
DIST_DIR = BASE_DIR / "dist"
BUILD_DIR = BASE_DIR / "build"
ASSETS_DIR = BASE_DIR / "assets"

PYINSTALLER_ARGS = [
    "--name=JARVIS_MARK_XXXIX",
    "--onefile",
    "--windowed",
    "--noconfirm",
    "--clean",
    f"--workpath={BUILD_DIR}",
    f"--distpath={DIST_DIR}",
    "--add-data", f"config{os.pathsep}config",
    "--add-data", f"core{os.pathsep}core",
    "--add-data", f"memory{os.pathsep}memory",
    "--add-data", f"actions{os.pathsep}actions",
    "--add-data", f"agent{os.pathsep}agent",
    "--add-data", f"assets{os.pathsep}assets",
    "--hidden-import=PyQt6.QtCore",
    "--hidden-import=PyQt6.QtGui",
    "--hidden-import=PyQt6.QtWidgets",
    "--hidden-import=google.genai",
    "--hidden-import=google.generativeai",
    "--hidden-import=PIL",
    "--hidden-import=PIL._imaging",
    "--hidden-import=numpy",
    "--hidden-import=cv2",
    "--hidden-import=psutil",
    "--hidden-import=pyautogui",
    "--hidden-import=pyperclip",
    "--hidden-import=pygetwindow",
    "--hidden-import=mss",
    "--hidden-import=comtypes",
    "--hidden-import=requests",
    "--hidden-import=beautifulsoup4",
    "--hidden-import=pandas",
    "--hidden-import=playwright",
    "--hidden-import=sounddevice",
    "--hidden-import=_sounddevice_data",
    "--hidden-import=docx",
    "--hidden-import=pdfplumber",
    "--hidden-import=pptx",
    "--hidden-import=pydub",
    "--hidden-import=send2trash",
    "--exclude-module=matplotlib",
    "--exclude-module=tkinter",
    "--exclude-module=PyQt5",
    "--exclude-module=PySide6",
    "--exclude-module=PySide2",
    "--exclude-module=IPython",
    "--exclude-module=jupyter",
    "--exclude-module=notebook",
    "--collect-all=google.genai",
    "--collect-all=playwright",
    "main.py",
]

def clean():
    for d in [DIST_DIR, BUILD_DIR]:
        if d.exists():
            print(f"Cleaning: {d}")
            shutil.rmtree(d, ignore_errors=True)
    spec_file = BASE_DIR / "JARVIS_MARK_XXXIX.spec"
    if spec_file.exists():
        spec_file.unlink()
    print("Clean complete.")

def build():
    print("=" * 60)
    print("  MARK XXXIX - Building executable")
    print("=" * 60)
    print()

    # Ensure assets
    face_png = ASSETS_DIR / "face.png"
    if not face_png.exists():
        print("Generating face icon...")
        subprocess.run([sys.executable, str(ASSETS_DIR / "generate_face.py")], check=True)

    # Verify config exists
    config_file = BASE_DIR / "config" / "api_keys.json"
    if not config_file.exists():
        config_file.parent.mkdir(parents=True, exist_ok=True)
        config_file.write_text(
            '{\n  "gemini_api_key": "YOUR_GEMINI_API_KEY_HERE",\n  "os_system": "windows"\n}\n'
        )

    # Run PyInstaller
    cmd = [sys.executable, "-m", "PyInstaller"] + PYINSTALLER_ARGS
    print("Running PyInstaller...")
    print(f"Command: {' '.join(cmd)}")
    print()
    result = subprocess.run(cmd)
    if result.returncode != 0:
        print(f"\nBuild failed with code {result.returncode}")
        sys.exit(result.returncode)

    print()
    print("=" * 60)
    exe_path = DIST_DIR / "JARVIS_MARK_XXXIX.exe"
    if exe_path.exists():
        size_mb = exe_path.stat().st_size / (1024 * 1024)
        print(f"  Build successful!")
        print(f"  Executable: {exe_path}")
        print(f"  Size: {size_mb:.1f} MB")
    else:
        print("  Build completed but executable not found.")
    print("=" * 60)

def main():
    parser = argparse.ArgumentParser(description="Build MARK XXXIX executable")
    parser.add_argument("--clean", action="store_true", help="Clean build artifacts")
    args = parser.parse_args()

    if args.clean:
        clean()
    else:
        build()

if __name__ == "__main__":
    main()
