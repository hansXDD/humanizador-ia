@echo off
title MARK XXXIX - Building Executable
cd /d "%~dp0"

echo ============================================================
echo   MARK XXXIX - Build Executable
echo ============================================================
echo.

:: Check Python
python --version >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] Python not found. Install Python 3.11 or 3.12 first.
    pause
    exit /b 1
)

:: Check PyInstaller
python -m PyInstaller --version >nul 2>&1
if %errorlevel% neq 0 (
    echo [*] Installing PyInstaller...
    pip install pyinstaller
)

:: Install dependencies
echo [*] Installing dependencies...
pip install -r requirements.txt
if %errorlevel% neq 0 (
    echo [WARNING] Some packages may have failed.
)

:: Install Playwright
echo [*] Installing Playwright browsers...
python -m playwright install chromium
if %errorlevel% neq 0 (
    echo [WARNING] Playwright install may have failed.
)

:: Run build
echo.
echo [*] Building executable...
python build.py
if %errorlevel% neq 0 (
    echo [ERROR] Build failed!
    pause
    exit /b 1
)

echo.
echo ============================================================
echo   BUILD COMPLETE!
echo   Executable: dist\JARVIS_MARK_XXXIX.exe
echo ============================================================
pause
