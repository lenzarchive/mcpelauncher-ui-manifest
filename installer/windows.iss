#ifndef StageDir
  #define StageDir "..\stage"
#endif
#ifndef OutDir
  #define OutDir "..\out"
#endif
#ifndef AppVersion
  #define AppVersion "1.0"
#endif
#define AppName "Windows Minecraft Launcher"
#define AppExe "mcpelauncher-ui-qt.exe"

[Setup]
AppId={{B7C1F5E2-6D0A-4B58-9C41-3A7E2D9F1C64}
AppName={#AppName}
AppVersion={#AppVersion}
AppPublisher=lenzarchive
DefaultDirName={autopf}\{#AppName}
DefaultGroupName={#AppName}
DisableProgramGroupPage=yes
DisableDirPage=no
PrivilegesRequired=lowest
PrivilegesRequiredOverridesAllowed=dialog
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
SetupIconFile=app.ico
UninstallDisplayIcon={app}\{#AppExe}
OutputDir={#OutDir}
OutputBaseFilename=WindowsMinecraftLauncher-Setup
Compression=lzma2
SolidCompression=yes
WizardStyle=modern

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked

[Files]
Source: "{#StageDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{autoprograms}\{#AppName}"; Filename: "{app}\{#AppExe}"
Name: "{autodesktop}\{#AppName}"; Filename: "{app}\{#AppExe}"; Tasks: desktopicon

[Run]
Filename: "{app}\{#AppExe}"; Description: "{cm:LaunchProgram,{#AppName}}"; Flags: nowait postinstall skipifsilent

[UninstallDelete]
Type: files; Name: "{app}\home.txt"

[Code]
var
  DataPage: TInputDirWizardPage;

function DefaultDataDir: String;
begin
  Result := ExpandConstant('{localappdata}\mcpelauncher');
end;

procedure InitializeWizard;
begin
  DataPage := CreateInputDirPage(wpSelectDir, 'Data folder', 'Where should the launcher store its data?',
    'Game versions, worlds and configuration are kept in this folder. Keep the default to use the standard location. Existing data in the standard location is migrated on the first start.',
    False, '');
  DataPage.Add('');
  DataPage.Values[0] := DefaultDataDir;
end;

procedure CurStepChanged(CurStep: TSetupStep);
var
  Custom: String;
  Lines: TArrayOfString;
begin
  if CurStep = ssPostInstall then
  begin
    Custom := RemoveBackslash(Trim(DataPage.Values[0]));
    if (Custom <> '') and (CompareText(Custom, DefaultDataDir) <> 0) then
    begin
      ForceDirectories(Custom);
      SetArrayLength(Lines, 1);
      Lines[0] := Custom;
      SaveStringsToUTF8File(ExpandConstant('{app}\home.txt'), Lines, False);
    end
    else
      DeleteFile(ExpandConstant('{app}\home.txt'));
  end;
end;
