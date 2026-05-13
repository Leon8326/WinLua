#define MyAppName "WinLua"
#define MyAppVersion "5.4.8"
#define MyAppPublisher "WinLua Project"

[Setup]
AppId={{C2B9F7C2-9B7A-4C4A-8A11-WINLUA555000}}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppPublisher={#MyAppPublisher}

DefaultDirName={pf}\{#MyAppName}
DefaultGroupName={#MyAppName}
OutputDir=dist
OutputBaseFilename=WinLua-Setup
Compression=lzma
SolidCompression=yes

ArchitecturesAllowed=x64
ArchitecturesInstallIn64BitMode=x64

PrivilegesRequired=admin

[Files]
; Embed ZIP into installer temp folder
Source: "WinLua-package-5.4.8-x86_64.zip"; DestDir: "{tmp}"; Flags: deleteafterinstall

[Run]
; Extract ZIP into install directory
Filename: "powershell.exe"; \
  Parameters: "-NoProfile -Command Expand-Archive -Path '{tmp}\WinLua-package-5.4.8-x86_64.zip' -DestinationPath '{app}' -Force"; \
  Flags: runhidden

; Configure LuaRocks after extraction
Filename: "{app}\luarocks\luarocks.exe"; \
  Parameters: "config variables.LUA '{app}\lua\lua.exe'"; \
  Flags: runhidden; \
  StatusMsg: "Configuring LuaRocks..."

Filename: "{app}\luarocks\luarocks.exe"; \
  Parameters: "config variables.LUA_INCDIR '{app}\lua_include'"; \
  Flags: runhidden; \
  StatusMsg: "Configuring LuaRocks..."

[Registry]
; Add Lua + LuaRocks to system PATH
Root: HKLM; Subkey: "SYSTEM\CurrentControlSet\Control\Session Manager\Environment"; \
  ValueType: expandsz; ValueName: "Path"; \
  ValueData: "{olddata};{app}\lua;{app}\luarocks"; \
  Check: NeedsAddPath('{app}\lua')

[Icons]
Name: "{group}\Lua"; Filename: "{app}\lua\lua.exe"
Name: "{group}\LuaRocks"; Filename: "{app}\luarocks\luarocks.exe"

[Code]
function NeedsAddPath(Dir: string): Boolean;
var
  Path: string;
begin
  if not RegQueryStringValue(HKLM,
    'SYSTEM\CurrentControlSet\Control\Session Manager\Environment',
    'Path', Path)
  then begin
    Result := True;
    exit;
  end;

  Result := Pos(Dir, Path) = 0;
end;
