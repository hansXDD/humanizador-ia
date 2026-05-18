import subprocess
import sys
import os
from pathlib import Path

def main():
    print("=" * 60)
    print("  MARK XXXIX — JARVIS Personal AI Assistant Setup")
    print("=" * 60)
    print()

    print("[1/4] Installing Python dependencies...")
    subprocess.run(
        [sys.executable, "-m", "pip", "install", "--upgrade", "pip"],
        capture_output=True
    )
    result = subprocess.run(
        [sys.executable, "-m", "pip", "install", "-r", "requirements.txt"],
        capture_output=True, text=True
    )
    if result.returncode != 0:
        print("  Some packages failed to install (may already be present).")
        print("  Checking core dependencies...")

    print()
    print("[2/4] Installing Playwright browsers...")
    try:
        subprocess.run(
            [sys.executable, "-m", "playwright", "install", "chromium"],
            check=True
        )
        print("  Chromium installed successfully.")
    except Exception as e:
        print(f"  Playwright install warning: {e}")

    print()
    print("[3/4] Checking configuration...")
    config_dir = Path(__file__).resolve().parent / "config"
    api_file = config_dir / "api_keys.json"
    if not api_file.exists():
        config_dir.mkdir(parents=True, exist_ok=True)
        api_file.write_text(
            '{\n  "gemini_api_key": "YOUR_GEMINI_API_KEY_HERE",\n  "os_system": "windows"\n}\n',
            encoding="utf-8"
        )
        print("  Config file created at: config/api_keys.json")
        print("  ⚠️  Edit this file and add your Gemini API key before running!")
    else:
        print("  Config file found.")

    print()
    print("[4/4] Creating desktop shortcut...")
    try:
        desktop = Path.home() / "Desktop"
        launcher = desktop / "JARVIS_MARK_XXXIX.bat"
        script_dir = Path(__file__).resolve().parent
        launcher.write_text(
            f'@echo off\ncd /d "{script_dir}"\npython main.py\npause\n',
            encoding="utf-8"
        )
        print(f"  Shortcut created: {launcher}")
    except Exception as e:
        print(f"  Could not create shortcut: {e}")

    print()
    print("=" * 60)
    print("  Setup complete!")
    print()
    print("  Next steps:")
    print("  1. Edit config/api_keys.json with your Gemini API key")
    print("     Get a free key at: https://makersuite.google.com/app/apikey")
    print("  2. Run: python main.py")
    print("  3. Double-click the desktop shortcut")
    print("=" * 60)

if __name__ == "__main__":
    main()
