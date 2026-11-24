; ProFolio installer - build with Inno Setup 6 (build.bat does it for you)
#define AppName  "ProFolio"
#define AppVer   "2.0.0"
#define AppExe   "ProFolio.exe"

[Setup]
AppId={{7D2A4C1E-93B5-4F6A-8E0D-1C5B7A9F3E42}
AppName={#AppName}
AppVersion={#AppVer}
AppVerName={#AppName} {#AppVer}
AppPublisher=ProFolio
VersionInfoVersion={#AppVer}.0
VersionInfoDescription={#AppName} Setup
DefaultDirName={autopf}\{#AppName}
DefaultGroupName={#AppName}
DisableProgramGroupPage=yes
DisableWelcomePage=no
UninstallDisplayName={#AppName}
UninstallDisplayIcon={app}\{#AppExe}
SetupIconFile=profolio.ico
WizardImageFile=wizard_big.bmp
WizardSmallImageFile=wizard_small.bmp
WizardStyle=modern
OutputDir=installer
OutputBaseFilename=ProFolio-Setup
Compression=lzma2
SolidCompression=yes
ArchitecturesInstallIn64BitMode=x64compatible
ChangesAssociations=yes
CloseApplications=yes
PrivilegesRequired=lowest
PrivilegesRequiredOverridesAllowed=dialog
ShowLanguageDialog=auto

[Languages]
Name: "arabic"; MessagesFile: "Arabic.isl"
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"
Name: "assoc"; Description: "Use {#AppName} to open PDF files (default app)"; GroupDescription: "File associations:"

[Files]
Source: "dist\ProFolio\*"; DestDir: "{app}"; Flags: recursesubdirs ignoreversion createallsubdirs

[Icons]
Name: "{group}\{#AppName}"; Filename: "{app}\{#AppExe}"
Name: "{group}\{cm:UninstallProgram,{#AppName}}"; Filename: "{uninstallexe}"
Name: "{autodesktop}\{#AppName}"; Filename: "{app}\{#AppExe}"; Tasks: desktopicon

[Registry]
; "Open with" list + file type
Root: HKA; Subkey: "Software\Classes\Applications\{#AppExe}"; ValueType: string; ValueName: "FriendlyAppName"; ValueData: "{#AppName}"; Flags: uninsdeletekey
Root: HKA; Subkey: "Software\Classes\Applications\{#AppExe}\SupportedTypes"; ValueType: string; ValueName: ".pdf"; ValueData: ""
Root: HKA; Subkey: "Software\Classes\Applications\{#AppExe}\shell\open\command"; ValueType: string; ValueData: """{app}\{#AppExe}"" ""%1"""
Root: HKA; Subkey: "Software\Classes\.pdf\OpenWithProgids"; ValueType: string; ValueName: "ProFolio.pdf"; ValueData: ""; Flags: uninsdeletevalue
Root: HKA; Subkey: "Software\Classes\ProFolio.pdf"; ValueType: string; ValueData: "PDF Document"; Flags: uninsdeletekey
Root: HKA; Subkey: "Software\Classes\ProFolio.pdf\DefaultIcon"; ValueType: string; ValueData: "{app}\{#AppExe},0"
Root: HKA; Subkey: "Software\Classes\ProFolio.pdf\shell\open\command"; ValueType: string; ValueData: """{app}\{#AppExe}"" ""%1"""
; Register in Windows "Default apps"
Root: HKA; Subkey: "Software\ProFolio\Capabilities"; ValueType: string; ValueName: "ApplicationName"; ValueData: "{#AppName}"; Flags: uninsdeletekey
Root: HKA; Subkey: "Software\ProFolio\Capabilities"; ValueType: string; ValueName: "ApplicationDescription"; ValueData: "PDF viewer, editor and printer"
Root: HKA; Subkey: "Software\ProFolio\Capabilities\FileAssociations"; ValueType: string; ValueName: ".pdf"; ValueData: "ProFolio.pdf"
Root: HKA; Subkey: "Software\RegisteredApplications"; ValueType: string; ValueName: "ProFolio"; ValueData: "Software\ProFolio\Capabilities"; Flags: uninsdeletevalue
; If the user ticked "default app": claim .pdf (Windows 10/11 may still ask for confirmation once)
Root: HKA; Subkey: "Software\Classes\.pdf"; ValueType: string; ValueData: "ProFolio.pdf"; Tasks: assoc; Flags: uninsdeletevalue

[Run]
Filename: "ms-settings:defaultapps"; Description: "Open Windows Default apps to confirm ProFolio for PDF"; Flags: shellexec postinstall skipifsilent unchecked; Tasks: assoc
Filename: "{app}\{#AppExe}"; Description: "{cm:LaunchProgram,{#AppName}}"; Flags: nowait postinstall skipifsilent
