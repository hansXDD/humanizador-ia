; MARK XXXIX - Inno Setup Installer Script
; Requires Inno Setup 6+ (https://jrsoftware.org/isdl.php)
;
; To compile: iscc setup.iss

#define MyAppName "J.A.R.V.I.S - MARK XXXIX"
#define MyAppVersion "39.0"
#define MyAppPublisher "FatihMakes"
#define MyAppURL "https://github.com/FatihMakes/Mark-XXXIX"
#define MyAppExeName "JARVIS_MARK_XXXIX.exe"

[Setup]
AppId={{A1B2C3D4-E5F6-7890-ABCD-EF1234567890}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppPublisher={#MyAppPublisher}
AppPublisherURL={#MyAppURL}
AppSupportURL={#MyAppURL}
AppUpdatesURL={#MyAppURL}
DefaultDirName={autopf}\JARVIS-MARK-XXXIX
DefaultGroupName={#MyAppName}
AllowNoIcons=yes
OutputDir=..\dist
OutputBaseFilename=JARVIS_MARK_XXXIX_Setup
SetupIconFile=..\assets\face.ico
Compression=lzma2/max
SolidCompression=yes
WizardStyle=modern
PrivilegesRequired=admin
DisableProgramGroupPage=yes
UninstallDisplayIcon={app}\{#MyAppExeName}
ChangesEnvironment=yes

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"
Name: "spanish"; MessagesFile: "compiler:Languages\Spanish.isl"

[Tasks]
Name: "desktopicon"; Description: "Create a &desktop shortcut"; GroupDescription: "Shortcuts:"
Name: "startup"; Description: "&Launch on Windows startup"; GroupDescription: "Startup:"
Name: "playwright"; Description: "Install &Chromium for browser automation"; GroupDescription: "Dependencies:"

[Files]
Source: "..\dist\{#MyAppExeName}"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\assets\face.png"; DestDir: "{app}\assets"; Flags: ignoreversion
Source: "..\config\api_keys.json"; DestDir: "{app}\config"; Flags: ignoreversion
Source: "..\config\config_os.py"; DestDir: "{app}\config"; Flags: ignoreversion
Source: "..\core\prompt.txt"; DestDir: "{app}\core"; Flags: ignoreversion
Source: "..\memory\*"; DestDir: "{app}\memory"; Flags: ignoreversion recursesubdirs
Source: "..\installer\post_install.py"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\installer\first_run.bat"; DestDir: "{app}"; Flags: ignoreversion

[Icons]
Name: "{autoprograms}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; WorkingDir: "{app}"
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; WorkingDir: "{app}"; Tasks: desktopicon
Name: "{autostartup}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; WorkingDir: "{app}"; Tasks: startup

[Run]
Filename: "{app}\{#MyAppExeName}"; Description: "Launch J.A.R.V.I.S"; Flags: postinstall nowait skipifsilent shellexec
Filename: "{app}\first_run.bat"; Description: "Run first-time setup"; Flags: postinstall nowait skipifsilent
Filename: "{sys}\cmd.exe"; Parameters: "/c python ""{app}\post_install.py"""; Description: "Install Playwright Chromium"; Tasks: playwright; Flags: runhidden postinstall runascurrentuser

;[Code]
;function InitializeSetup: Boolean;
;begin
;  Result := True;
;end;
