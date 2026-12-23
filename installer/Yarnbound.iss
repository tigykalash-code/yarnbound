; Yarnbound v0.1.0 Windows installer
#define AppName "Yarnbound"
#define AppVersion "0.1.0"
#define AppPublisher "Yarnbound"
#define AppExeName "Yarnbound.exe"

[Setup]
AppId={{7C2C64AB-AD28-45F8-9B95-7BFE8E7D9142}
AppName={#AppName}
AppVersion={#AppVersion}
AppPublisher={#AppPublisher}
DefaultDirName={localappdata}\Programs\Yarnbound
DefaultGroupName={#AppName}
OutputDir=..\build
OutputBaseFilename=Yarnbound-Setup-v0.1.0
UninstallDisplayIcon={app}\{#AppExeName}
ArchitecturesInstallIn64BitMode=x64
PrivilegesRequired=lowest
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
DisableProgramGroupPage=yes
Uninstallable=yes

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"
Name: "russian"; MessagesFile: "compiler:Languages\Russian.isl"

[Tasks]
Name: "desktopicon"; Description: "Создать ярлык на рабочем столе"; GroupDescription: "Дополнительные значки:"

[Files]
Source: "..\build\Yarnbound.exe"; DestDir: "{app}"; Flags: ignoreversion

[Icons]
Name: "{group}\Yarnbound"; Filename: "{app}\{#AppExeName}"
Name: "{autodesktop}\Yarnbound"; Filename: "{app}\{#AppExeName}"; Tasks: desktopicon

[Run]
Filename: "{app}\{#AppExeName}"; Description: "Запустить Yarnbound"; Flags: postinstall nowait skipifsilent
