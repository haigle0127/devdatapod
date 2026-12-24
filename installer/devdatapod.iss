; devdatapod 2.1.1 安装包脚本（Inno Setup 6）
; 发布命名约定：Release tag = v<版本>，安装包资产 = DevDataPod-v<版本>-Windows.exe
; 便携版资产 = DevDataPod-v<版本>-Windows-portable.exe
; 设置页「检查更新」按这个约定从 releases/latest 里抠版本号。
; 与 1.0.x 共用同一个 AppId，装 2.1.1 会原地升级已安装的 1.0.x/2.0.x/2.1.0（保留其安装目录）。

#define MyAppName "devdatapod"
#define MyAppVersion "2.1.1"
#define MyAppPublisher "devdatapod contributors"
#define MyAppExeName "devdatapod.exe"
#define RepoRoot "D:\code\devdatapod"

[Setup]
AppId={{B8A3F2E1-7C4D-4E5F-9A1B-2C3D4E5F6A7B}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppPublisher={#MyAppPublisher}
DefaultDirName={autopf}\devdatapod
; 必须开 64 位安装模式，否则 32 位安装器下 {autopf} 会展开成 C:\Program Files (x86)
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
DefaultGroupName={#MyAppName}
DisableProgramGroupPage=yes
PrivilegesRequiredOverridesAllowed=dialog
OutputDir={#RepoRoot}\dist
OutputBaseFilename=DevDataPod-v{#MyAppVersion}-Windows
Compression=lzma2/ultra64
SolidCompression=yes
WizardStyle=modern
PrivilegesRequired=lowest
SetupIconFile={#RepoRoot}\crates\ddp-app\assets\logo.ico
UninstallDisplayIcon={app}\{#MyAppExeName}
VersionInfoVersion={#MyAppVersion}
VersionInfoDescription=devdatapod - local dev services panel
VersionInfoProductName=devdatapod
CloseApplications=yes
RestartApplications=no

[Languages]
Name: "chinesesimp"; MessagesFile: "compiler:Default.isl"

[Messages]
; 本机 Inno 未附带简体中文语言包，直接用 [Messages] 覆盖全部向导文案。
SetupAppTitle=安装程序
SetupWindowTitle=%1 安装程序
ButtonBack=< 上一步(&B)
ButtonNext=下一步(&N) >
ButtonInstall=安装(&I)
ButtonCancel=取消
ButtonFinish=完成(&F)
BrowseDialogTitle=浏览文件夹
BrowseDialogLabel=请在下面的列表中选择一个文件夹，然后点击“确定”。
WelcomeLabel1=欢迎使用 [name] 安装向导
WelcomeLabel2=本向导将在你的电脑上安装 [name/ver]。%n%n建议在继续之前关闭所有其他应用程序。
SelectDirDesc=应将 [name] 安装到哪个目录？
SelectDirLabel3=安装向导将把 [name] 安装到下面的文件夹中。
SelectDirBrowseLabel=点击“下一步”继续。若想选择其他文件夹，请点击“浏览”。
DirExistsTitle=文件夹已存在
DirExists=文件夹：%n%n%1%n%n已存在。是否仍要安装到该文件夹？
SelectTasksDesc=要执行哪些附加任务？
SelectTasksLabel2=请选择安装 [name] 时需要执行的附加任务，然后点击“下一步”。
SelectStartMenuFolderDesc=安装向导应把程序的快捷方式放到哪个开始菜单文件夹？
SelectStartMenuFolderLabel3=安装向导将创建程序快捷方式到下面的开始菜单文件夹中。
ReadyLabel1=安装向导已准备好将 [name] 安装到你的电脑上。
ReadyLabel2a=点击“安装”继续；若想复查或修改设置，请点击“上一步”。
ReadyLabel2b=点击“安装”继续。
ReadyMemoDir=目标位置：
ReadyMemoGroup=开始菜单文件夹：
ReadyMemoTasks=附加任务：
InstallingLabel=请稍候，安装向导正在将 [name] 安装到你的电脑上。
FinishedLabel=安装向导已完成 [name] 的安装。可以勾选下方选项立即启动程序。
FinishedLabelNoIcons=安装向导已完成 [name] 的安装。
ClickFinish=点击“完成”退出安装向导。
PrivilegesRequiredOverrideTitle=选择安装模式
PrivilegesRequiredOverrideInstruction=选择安装模式
PrivilegesRequiredOverrideText1=%1 可以为所有用户安装（需要管理员权限），或仅为当前用户安装。
PrivilegesRequiredOverrideText2=%1 可以仅为当前用户安装，或为所有用户安装（需要管理员权限）。
PrivilegesRequiredOverrideAllUsers=为所有用户安装(&A)
PrivilegesRequiredOverrideAllUsersRecommended=为所有用户安装（推荐）(&A)
PrivilegesRequiredOverrideCurrentUser=仅为我安装(&M)
PrivilegesRequiredOverrideCurrentUserRecommended=仅为我安装（推荐）(&M)

[UninstallDelete]
; 卸载时清掉记录数据位置的 install.ini；用户数据目录（data/Extensions/WWW）保留不删
Type: files; Name: "{app}\install.ini"

[Code]
var
  DataDirPage: TInputDirWizardPage;
  LastAppDir: String;

// 默认安装目录用 {autopf}\devdatapod 遵循 Windows 官方规范：
// 仅当前用户安装 -> %LOCALAPPDATA%\Programs\devdatapod；为所有用户安装 -> C:\Program Files\devdatapod。
// 数据默认放在 %LOCALAPPDATA%\devdatapod，与程序目录分离，装到 Program Files 也无需管理员运行面板。
procedure InitializeWizard;
begin
  DataDirPage := CreateInputDirPage(wpSelectDir,
    '选择数据目录',
    '存放配置（data）、日志（logs）、下载的组件（Extensions）和网站文件（WWW）。',
    '默认放在当前用户的 %LOCALAPPDATA%\devdatapod，与程序目录分离；' + #13#10 +
    '若 C 盘空间紧张，可点击“浏览”改到 D 盘等其他位置。',
    False, '');
  DataDirPage.Add('数据目录：');
  LastAppDir := WizardDirValue;
  if DirExists(LastAppDir + '\data') then
    // 覆盖升级且旧数据在安装目录下：默认沿用原目录，避免升级后找不到已有配置和组件
    DataDirPage.Values[0] := LastAppDir
  else
    DataDirPage.Values[0] := ExpandConstant('{localappdata}\devdatapod');
end;

function NextButtonClick(CurPageID: Integer): Boolean;
var
  DataDir: String;
begin
  Result := True;
  if CurPageID = wpSelectDir then
  begin
    // 用户改了安装目录时，若数据目录仍在跟着默认安装目录走，则同步更新
    if SameText(DataDirPage.Values[0], LastAppDir) then
      DataDirPage.Values[0] := WizardDirValue;
    LastAppDir := WizardDirValue;
  end;
  if CurPageID = DataDirPage.ID then
  begin
    DataDir := Trim(DataDirPage.Values[0]);
    if DataDir = '' then
    begin
      MsgBox('请选择数据目录。', mbError, MB_OK);
      Result := False;
      exit;
    end;
    DataDirPage.Values[0] := DataDir;
    if DirExists(WizardDirValue + '\data') and (not SameText(DataDir, WizardDirValue)) then
    begin
      if MsgBox('检测到安装目录下已有数据（data / Extensions / WWW）。' + #13#10 +
                '更改数据目录不会自动搬迁旧数据，旧数据仍会保留在原处。是否继续？',
                mbConfirmation, MB_YESNO) = IDNO then
        Result := False;
    end;
  end;
end;

procedure CurStepChanged(CurStep: TSetupStep);
begin
  if CurStep = ssPostInstall then
    // Inno 按系统 ANSI 写文件，Rust 端读 install.ini 时已兼容 UTF-8 与系统 ANSI（含中文路径）
    SaveStringToFile(ExpandConstant('{app}\install.ini'),
      '[Paths]' + #13#10 + 'DataRoot=' + DataDirPage.Values[0] + #13#10, False);
end;

[Files]
; stage 目录由 scripts/build.ps1 -Installer 生成（单个 devdatapod.exe）
Source: "{#RepoRoot}\dist\stage\{#MyAppExeName}"; DestDir: "{app}"; Flags: ignoreversion

[Tasks]
Name: "desktopicon"; Description: "创建桌面快捷方式"; GroupDescription: "附加快捷方式:"; Flags: checkedonce

[Icons]
Name: "{group}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon

[Run]
Filename: "{app}\{#MyAppExeName}"; Description: "启动 devdatapod"; Flags: postinstall skipifsilent
