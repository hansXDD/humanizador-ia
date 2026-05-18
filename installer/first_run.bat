@echo off
title J.A.R.V.I.S - First Time Setup
cd /d "%~dp0"
echo ============================================================
echo   J.A.R.V.I.S MARK XXXIX - First Time Setup
echo ============================================================
echo.
echo This script will help you configure the assistant.
echo.
echo STEP 1: Get a Gemini API Key
echo   1. Go to: https://makersuite.google.com/app/apikey
echo   2. Click "Create API Key"
echo   3. Copy the key
echo.
echo STEP 2: Open config file to add your API key
echo.
pause
notepad config\api_keys.json
echo.
echo STEP 3: Install Playwright browser (required for web automation)
echo.
python -m playwright install chromium
if %errorlevel% neq 0 (
    echo [WARNING] Playwright install had issues. Browser features may not work.
)
echo.
echo ============================================================
echo   Setup complete! Run JARVIS_MARK_XXXIX.exe to start.
echo ============================================================
pause
