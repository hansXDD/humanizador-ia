<#
.SYNOPSIS
  One-click build script for MARK XXXIX - JARVIS Personal AI Assistant
.DESCRIPTION
  This script automates the entire build process:
  1. Clones the repository
  2. Installs all dependencies
  3. Configures the API key
  4. Builds the executable with PyInstaller
  5. Creates an installer (optional)
#>

$ErrorActionPreference = "Stop"
$Host.UI.RawUI.WindowTitle = "MARK XXXIX - Build Wizard"

function Write-Step {
    param([string]$Text, [string]$Color = "Cyan")
    Write-Host "`n>>> $Text" -ForegroundColor $Color
}

function Test-Command {
    param([string]$Command)
    return [bool](Get-Command $Command -ErrorAction SilentlyContinue)
}

# ============================================================
# CHECK PREREQUISITES
# ============================================================
Write-Step "Checking prerequisites..." "Yellow"

if (-not (Test-Command git)) {
    Write-Host "[ERROR] Git not found. Install Git from: https://git-scm.com/" -ForegroundColor Red
    exit 1
}

if (-not (Test-Command python)) {
    Write-Host "[ERROR] Python not found. Install Python 3.11+ from: https://python.org/" -ForegroundColor Red
    exit 1
}

$pythonVer = python --version 2>&1
Write-Host "  Found: $pythonVer" -ForegroundColor Green
Write-Host "  Found: git" -ForegroundColor Green

# ============================================================
# SETUP DIRECTORIES
# ============================================================
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$BuildDir = Join-Path $ScriptDir "build_output"
$SourceDir = Join-Path $BuildDir "Mark-XXXIX"

New-Item -ItemType Directory -Path $BuildDir -Force | Out-Null
Set-Location $BuildDir

Write-Step "Working directory: $BuildDir" "Green"

# ============================================================
# CLONE OR UPDATE REPOSITORY
# ============================================================
if (Test-Path $SourceDir) {
    Write-Step "Updating existing repository..." "Yellow"
    Set-Location $SourceDir
    git pull
} else {
    Write-Step "Cloning repository..." "Yellow"
    git clone --depth 1 https://github.com/FatihMakes/Mark-XXXIX.git
    Set-Location $SourceDir
}

# ============================================================
# CREATE VIRTUAL ENVIRONMENT
# ============================================================
$VenvDir = Join-Path $SourceDir "venv"
if (-not (Test-Path $VenvDir)) {
    Write-Step "Creating virtual environment..." "Yellow"
    python -m venv $VenvDir
}

$Pip = if ($IsWindows -or $env:OS) {
    Join-Path $VenvDir "Scripts\pip.exe"
} else {
    Join-Path $VenvDir "bin\pip"
}

$Python = if ($IsWindows -or $env:OS) {
    Join-Path $VenvDir "Scripts\python.exe"
} else {
    Join-Path $VenvDir "bin\python"
}

# ============================================================
# INSTALL DEPENDENCIES
# ============================================================
Write-Step "Installing Python dependencies (this may take a while)..." "Yellow"
& $Pip install --upgrade pip | Out-Null
& $Pip install -r requirements.txt --timeout 120
if ($LASTEXITCODE -ne 0) {
    Write-Host "  Some packages failed, continuing..." -ForegroundColor DarkYellow
}

& $Pip install pyinstaller --quiet

Write-Step "Installing Playwright Chromium..." "Yellow"
& $Python -m playwright install chromium
if ($LASTEXITCODE -ne 0) {
    Write-Host "  Playwright install had issues. Browser control may not work." -ForegroundColor DarkYellow
}

# ============================================================
# CONFIGURE API KEY
# ============================================================
$ConfigFile = Join-Path $SourceDir "config\api_keys.json"
if (-not (Test-Path $ConfigFile)) {
    New-Item -ItemType Directory -Path (Split-Path $ConfigFile -Parent) -Force | Out-Null
    @{
        gemini_api_key = "YOUR_GEMINI_API_KEY_HERE"
        os_system = "windows"
    } | ConvertTo-Json | Set-Content $ConfigFile -Encoding UTF8
}

$Config = Get-Content $ConfigFile -Raw | ConvertFrom-Json
if ($Config.gemini_api_key -eq "YOUR_GEMINI_API_KEY_HERE") {
    Write-Step "API Key not configured!" "Red"
    Write-Host "  You need a Gemini API key to use JARVIS." -ForegroundColor Yellow
    Write-Host "  1. Get a free key: https://makersuite.google.com/app/apikey" -ForegroundColor Yellow
    Write-Host "  2. Edit: $ConfigFile" -ForegroundColor Yellow
    $key = Read-Host "`nPaste your API key here (or press Enter to do it later)"
    if ($key -and $key -ne "YOUR_GEMINI_API_KEY_HERE" -and $key.Length -gt 10) {
        $Config.gemini_api_key = $key
        $Config | ConvertTo-Json | Set-Content $ConfigFile -Encoding UTF8
        Write-Host "  API key saved!" -ForegroundColor Green
    }
}

# ============================================================
# GENERATE FACE ICON
# ============================================================
Write-Step "Generating assets..." "Yellow"
$AssetsDir = Join-Path $SourceDir "assets"
New-Item -ItemType Directory -Path $AssetsDir -Force | Out-Null

if (-not (Test-Path (Join-Path $AssetsDir "face.png"))) {
    # Generate face using Python + Pillow
    $genScript = @'
from PIL import Image, ImageDraw
import sys
from pathlib import Path
path = Path(sys.argv[1])
size = 512
img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
draw = ImageDraw.Draw(img)
for i in range(30, 0, -1):
    r = size // 2 - i * 2
    alpha = max(0, min(255, 40 - i * 2))
    draw.ellipse([size//2 - r, size//2 - r, size//2 + r, size//2 + r], fill=(0, 180, 255, alpha))
draw.ellipse([size//4, size//4, size*3//4, size*3//4], fill=(0, 40, 80, 200), outline=(0, 180, 255, 180), width=3)
draw.ellipse([size//3, size//3, size*2//3, size*2//3], fill=(0, 60, 120, 100))
path.parent.mkdir(parents=True, exist_ok=True)
img.save(str(path), "PNG")
print("Face icon generated.")
'@
    $genScript | & $Python -c "$(Get-Content)" (Join-Path $AssetsDir "face.png") 2>$null
}

# ============================================================
# BUILD EXECUTABLE
# ============================================================
Write-Step "Building executable with PyInstaller (this will take several minutes)..." "Yellow"

$DistDir = Join-Path $SourceDir "dist"
if (Test-Path $DistDir) {
    Remove-Item $DistDir -Recurse -Force -ErrorAction SilentlyContinue
}

$PyInstallerArgs = @(
    "--name=JARVIS_MARK_XXXIX",
    "--onefile",
    "--windowed",
    "--noconfirm",
    "--clean",
    "--add-data", "config;config",
    "--add-data", "core;core",
    "--add-data", "memory;memory",
    "--add-data", "actions;actions",
    "--add-data", "agent;agent",
    "--add-data", "assets;assets",
    "--hidden-import=PyQt6.QtCore",
    "--hidden-import=PyQt6.QtGui",
    "--hidden-import=PyQt6.QtWidgets",
    "--hidden-import=google.genai",
    "--hidden-import=PIL",
    "--hidden-import=numpy",
    "--hidden-import=cv2",
    "--hidden-import=psutil",
    "--hidden-import=pyautogui",
    "--hidden-import=pyperclip",
    "--hidden-import=mss",
    "--hidden-import=comtypes",
    "--hidden-import=requests",
    "--hidden-import=beautifulsoup4",
    "--hidden-import=pandas",
    "--hidden-import=playwright",
    "--hidden-import=sounddevice",
    "--hidden-import=docx",
    "--hidden-import=pdfplumber",
    "--hidden-import=pptx",
    "--hidden-import=pydub",
    "--hidden-import=send2trash",
    "--collect-all=google.genai",
    "--collect-all=playwright",
    "main.py"
)

& $Python -m PyInstaller $PyInstallerArgs 2>&1 | ForEach-Object {
    if ($_ -match "error|ERROR|Error") {
        Write-Host $_ -ForegroundColor Red
    } elseif ($_ -match "warning|WARNING|Warning") {
        Write-Host $_ -ForegroundColor DarkYellow
    } else {
        Write-Host $_ -ForegroundColor Gray
    }
}

$ExePath = Join-Path $SourceDir "dist\JARVIS_MARK_XXXIX.exe"

# ============================================================
# RESULTS
# ============================================================
Clear-Host
Write-Host "=" -ForegroundColor Cyan * 60
Write-Host "  MARK XXXIX - BUILD COMPLETE!" -ForegroundColor Cyan
Write-Host "=" -ForegroundColor Cyan * 60
Write-Host ""

if (Test-Path $ExePath) {
    $Size = [math]::Round((Get-Item $ExePath).Length / 1MB, 1)
    Write-Host "  Executable:" -ForegroundColor White
    Write-Host "  $ExePath" -ForegroundColor Green
    Write-Host "  Size: $Size MB" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "  Copy this file anywhere and run it:" -ForegroundColor White
    Write-Host "  No Python installation needed on target PC" -ForegroundColor DarkGray
    Write-Host ""

    $CreateInstaller = Read-Host "Create Windows installer (.exe setup)? (y/N)"
    if ($CreateInstaller -eq "y") {
        Write-Step "Creating installer..." "Yellow"
        $IcoPath = Join-Path $SourceDir "assets\face.ico"
        # Convert PNG to ICO using PowerShell
        Add-Type -AssemblyName System.Drawing
        $img = [System.Drawing.Image]::FromFile((Join-Path $AssetsDir "face.png"))
        $ico = Join-Path $SourceDir "assets\face.ico"
        $img.Save($ico, [System.Drawing.Imaging.ImageFormat]::Icon)
        $img.Dispose()

        # Create NSIS or simple self-extracting archive
        $InstallerDir = Join-Path $SourceDir "installer"
        New-Item -ItemType Directory -Path $InstallerDir -Force | Out-Null

        # Create a simple batch launcher
        $LauncherPath = Join-Path $SourceDir "dist\JARVIS_Portable.bat"
        @"
@echo off
title J.A.R.V.I.S - MARK XXXIX
cd /d "%~dp0"
start "" "JARVIS_MARK_XXXIX.exe"
"@ | Set-Content $LauncherPath -Encoding ASCII

        Write-Host "  Installer components prepared!" -ForegroundColor Green
        Write-Host "  To create a proper .exe installer, install Inno Setup from:" -ForegroundColor Yellow
        Write-Host "  https://jrsoftware.org/isdl.php" -ForegroundColor Yellow
        Write-Host "  Then compile: installer\setup.iss" -ForegroundColor Yellow
    }
} else {
    Write-Host "  [ERROR] Build failed. Check the output above." -ForegroundColor Red
}

Write-Host ""
Write-Host "  IMPORTANT: First run setup" -ForegroundColor White
Write-Host "  1. Edit config\api_keys.json with your Gemini API key" -ForegroundColor Yellow
Write-Host "  2. Get a free key: https://makersuite.google.com/app/apikey" -ForegroundColor Yellow
Write-Host ""
Write-Host "=" -ForegroundColor Cyan * 60

Set-Location $ScriptDir
pause
