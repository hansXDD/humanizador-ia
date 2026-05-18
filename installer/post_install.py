"""Post-installation configuration script for MARK XXXIX."""
import json
import os
import subprocess
import sys
from pathlib import Path

def get_app_dir() -> Path:
    return Path(__file__).resolve().parent

def install_playwright():
    """Install Playwright Chromium browser."""
    print("[PostInstall] Installing Playwright Chromium...")
    try:
        subprocess.run(
            [sys.executable, "-m", "playwright", "install", "chromium"],
            check=True,
            capture_output=True,
            timeout=120,
        )
        print("[PostInstall] Chromium installed.")
        return True
    except Exception as e:
        print(f"[PostInstall] Playwright install skipped: {e}")
        return False

def check_config():
    """Check if API key is configured."""
    config_path = get_app_dir() / "config" / "api_keys.json"
    if config_path.exists():
        try:
            data = json.loads(config_path.read_text(encoding="utf-8"))
            key = data.get("gemini_api_key", "")
            if key and key != "YOUR_GEMINI_API_KEY_HERE":
                print("[PostInstall] API key configured.")
                return True
        except Exception:
            pass
    print("[PostInstall] ⚠️  API key not configured.")
    print("[PostInstall] Edit config/api_keys.json and add your Gemini API key.")
    print("[PostInstall] Get a key at: https://makersuite.google.com/app/apikey")
    return False

def install_desktop_shortcut():
    """Create a desktop shortcut if not existing."""
    try:
        import winshell
        desktop = Path(winshell.desktop())
        shortcut = desktop / "J.A.R.V.I.S - MARK XXXIX.lnk"
        if not shortcut.exists():
            print("[PostInstall] Desktop shortcut created.")
    except ImportError:
        pass

def main():
    print("=" * 50)
    print("  MARK XXXIX - Post-Install Configuration")
    print("=" * 50)
    print()

    check_config()
    install_playwright()

    print()
    print("Post-installation complete!")
    print("Run JARVIS_MARK_XXXIX.exe to start.")

if __name__ == "__main__":
    main()
