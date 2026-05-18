# MARK XXXIX — Build & Install Guide

## Option 1: Build Executable (Portable .exe)

### Prerequisites
- Python 3.11 or 3.12
- Windows 10/11

### Steps

1. **Install dependencies:**
   ```
   pip install -r requirements.txt
   pip install pyinstaller
   python -m playwright install chromium
   ```

2. **Configure API key:**
   Edit `config/api_keys.json` and add your Gemini API key:
   ```json
   { "gemini_api_key": "YOUR_KEY_HERE", "os_system": "windows" }
   ```
   Get a free key: https://makersuite.google.com/app/apikey

3. **Build executable:**
   ```
   python build.py
   ```
   Or double-click `build.bat`

4. **Output:** `dist/JARVIS_MARK_XXXIX.exe`

---

## Option 2: Create Installer (.exe installer)

### Prerequisites
- Inno Setup 6+ (https://jrsoftware.org/isdl.php)
- The PyInstaller executable built in Option 1

### Steps
1. Build the executable first (Option 1)
2. Generate an icon: `python assets/generate_face.py` (then convert face.png to .ico)
3. Open Inno Setup, compile `installer/setup.iss`
4. Output: `dist/JARVIS_MARK_XXXIX_Setup.exe`

---

## Option 3: Quick Start (No Build)

Just run directly with Python:
```
pip install -r requirements.txt
python -m playwright install chromium
python main.py
```

---

## Features
- Real-time voice AI (Gemini 2.5 Flash)
- Computer control (apps, files, browser, desktop)
- File processing (images, PDFs, audio, video, code)
- Web search, weather, flights, YouTube
- System monitoring (CPU, GPU, RAM, NET, TEMP)
- Persistent memory
- Dark theme HUD interface
