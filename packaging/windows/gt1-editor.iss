; Windows installer for gt1-editor (Inno Setup 6).
; Built by CI: iscc /DAppVersion=0.3.0 /DSourceDir=<windeployqt folder> gt1-editor.iss
; Installs per user by default (no admin needed); per machine when chosen.

#ifndef AppVersion
  #define AppVersion "0.0.0"
#endif
#ifndef SourceDir
  #define SourceDir "..\..\dist\gt1-editor"
#endif

[Setup]
AppId={{6C1E2F0A-4B7D-4E8A-9C3B-2D5F7A1E9B40}
AppName=GT-1 Editor
AppVersion={#AppVersion}
AppVerName=GT-1 Editor {#AppVersion}
AppPublisher=gt1-editor contributors
AppPublisherURL=https://github.com/danielcarli/gt1-editor
AppSupportURL=https://github.com/danielcarli/gt1-editor/issues
DefaultDirName={autopf}\GT-1 Editor
DefaultGroupName=GT-1 Editor
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
PrivilegesRequiredOverridesAllowed=dialog
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
LicenseFile=..\..\LICENSE
SetupIconFile=gt1-editor.ico
UninstallDisplayIcon={app}\gt1-editor.exe
OutputDir=..\..\dist
OutputBaseFilename=gt1-editor-windows-x64-setup
Compression=lzma2
SolidCompression=yes
WizardStyle=modern

[Languages]
Name: "en"; MessagesFile: "compiler:Default.isl"
Name: "ptbr"; MessagesFile: "compiler:Languages\BrazilianPortuguese.isl"
Name: "fr"; MessagesFile: "compiler:Languages\French.isl"
Name: "de"; MessagesFile: "compiler:Languages\German.isl"
Name: "es"; MessagesFile: "compiler:Languages\Spanish.isl"
Name: "it"; MessagesFile: "compiler:Languages\Italian.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked

[Files]
Source: "{#SourceDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{group}\GT-1 Editor"; Filename: "{app}\gt1-editor.exe"
Name: "{group}\{cm:UninstallProgram,GT-1 Editor}"; Filename: "{uninstallexe}"
Name: "{autodesktop}\GT-1 Editor"; Filename: "{app}\gt1-editor.exe"; Tasks: desktopicon

[Run]
Filename: "{app}\gt1-editor.exe"; Description: "{cm:LaunchProgram,GT-1 Editor}"; Flags: nowait postinstall skipifsilent
; Silent install (the editor updating itself): start it again.
Filename: "{app}\gt1-editor.exe"; Flags: nowait; Check: WizardSilent
