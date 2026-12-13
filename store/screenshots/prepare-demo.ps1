# Populate the screenshot demo root with real, locally available service components.
# ASCII only (Windows PowerShell 5.1 reads no-BOM .ps1 as the system ANSI code page).
#
#   powershell -File store\screenshots\prepare-demo.ps1
#
# Copies components from the read-only reference install into demo-root\Extensions and
# registers them with ddp-cli, so the Home page shows real service rows in screenshots.
# Adjust -ReferenceExtensions if your reference install lives elsewhere.

param(
    [string]$ReferenceExtensions = 'D:\phpstudy_pro\Extensions'
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent (Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path))
$demo = Join-Path $root 'store\screenshots\demo-root'
$extensions = Join-Path $demo 'Extensions'
New-Item -ItemType Directory -Force $extensions, (Join-Path $demo 'data') | Out-Null

$names = @('redis3.0.504', 'MySQL8.0.12')
foreach ($name in $names) {
    $source = Join-Path $ReferenceExtensions $name
    $target = Join-Path $extensions $name
    if (-not (Test-Path $source)) { Write-Host "skip (reference missing): $source"; continue }
    if (-not (Test-Path (Join-Path $target '*.exe'))) {
        Write-Host "copying $name ..."
        robocopy $source $target /E /NFL /NDL /NJH /NJS /NC /NS /NP | Out-Null
    }
}

$env:DEVDATAPOD_ROOT = $demo
$cli = Join-Path $root 'target\release\ddp-cli.exe'
if (-not (Test-Path $cli)) { throw "Build ddp-cli first: powershell -File scripts\build.ps1 -Release" }
$dirs = Get-ChildItem -Directory $extensions | ForEach-Object { $_.FullName }
if ($dirs.Count -gt 0) {
    & $cli --stage $dirs
    Write-Host "stage exit code: $LASTEXITCODE"
}

# Two local virtual hosts so the Sites page is not empty.
$sites = @{
    schema = 1
    items  = @(
        @{
            domain = 'dev.test'
            aliases = @('www.dev.test')
            port = 30080
            rootDir = 'WWW/dev.test'
            expireAt = ''
            remark = 'Demo site for Store screenshots'
        },
        @{
            domain = 'api.test'
            aliases = @()
            port = 30081
            rootDir = 'WWW/api.test'
            expireAt = ''
            remark = 'Local API mock'
        }
    )
}
$sitesPath = Join-Path $demo 'data\sites.json'
[System.IO.File]::WriteAllText($sitesPath, ($sites | ConvertTo-Json -Depth 6), (New-Object System.Text.UTF8Encoding($false)))
$env:DEVDATAPOD_ROOT = $null
Write-Host "Demo root ready: $demo"
