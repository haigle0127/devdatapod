# Build an MSIX package for devdatapod (local test identity by default).
# ASCII only (Windows PowerShell 5.1 reads no-BOM .ps1 as the system ANSI code page).
#
# Local test:
#   powershell -File store\msix\build-msix.ps1
#
# Store submission (use the EXACT values from Partner Center > View app identity details):
#   powershell -File store\msix\build-msix.ps1 `
#       -PackageName '12345DevDataPod.abc123' -Publisher 'CN=ABCD-1234-...' `
#       -PublisherDisplayName 'Your Name' -Version '2.1.0.0'

param(
    [string]$PackageName = '',
    [string]$Publisher = '',
    [string]$PublisherDisplayName = '',
    [string]$Version = '',
    [string]$MaxTested = '10.0.26100.0',
    [string]$Configuration = 'release',
    [switch]$SkipBuild,
    [switch]$SkipSelftest,
    [switch]$Sign,
    [string]$Pfx = '',
    [string]$PfxPassword = ''
)

$ErrorActionPreference = 'Stop'
$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$root = Split-Path -Parent (Split-Path -Parent $scriptDir)
Set-Location $root

# Store identity lives in identity.json (single source of truth). Command-line parameters
# still override it; without the file we fall back to a sideload-only local identity.
$identityPath = Join-Path $scriptDir 'identity.json'
$identity = $null
if (Test-Path $identityPath) { $identity = Get-Content $identityPath -Raw | ConvertFrom-Json }
if ([string]::IsNullOrWhiteSpace($PackageName)) { $PackageName = if ($identity) { $identity.PackageName } else { '' } }
if ([string]::IsNullOrWhiteSpace($Publisher)) { $Publisher = if ($identity) { $identity.Publisher } else { '' } }
if ([string]::IsNullOrWhiteSpace($PublisherDisplayName)) { $PublisherDisplayName = if ($identity) { $identity.PublisherDisplayName } else { '' } }
if ([string]::IsNullOrWhiteSpace($PackageName)) { $PackageName = 'DevDataPod.LocalTest' }
if ([string]::IsNullOrWhiteSpace($Publisher)) { $Publisher = 'CN=Local Test' }
if ([string]::IsNullOrWhiteSpace($PublisherDisplayName)) { $PublisherDisplayName = 'Local Test' }

if ([string]::IsNullOrWhiteSpace($Version)) {
    $Version = [regex]::Match((Get-Content Cargo.toml -Raw), '(?m)^version = "([0-9.]+)"').Groups[1].Value
}
if ($Version -notmatch '^\d+\.\d+\.\d+\.\d+$') { $Version = "$Version.0" }

$kits = 'C:\Program Files (x86)\Windows Kits\10'
$makeappx = Join-Path $kits 'App Certification Kit\makeappx.exe'
if (-not (Test-Path $makeappx)) {
    $makeappx = (Get-ChildItem (Join-Path $kits 'bin') -Filter makeappx.exe -Recurse -ErrorAction SilentlyContinue |
        Sort-Object FullName -Descending | Select-Object -First 1).FullName
}
$makepri = (Get-ChildItem (Join-Path $kits 'bin') -Filter makepri.exe -Recurse -ErrorAction SilentlyContinue |
    Sort-Object FullName -Descending | Select-Object -First 1).FullName
$signtool = Join-Path $kits 'App Certification Kit\signtool.exe'
if (-not (Test-Path $signtool)) { $signtool = (Get-ChildItem (Join-Path $kits 'bin') -Filter signtool.exe -Recurse -ErrorAction SilentlyContinue | Sort-Object FullName -Descending | Select-Object -First 1).FullName }
if (-not $makeappx) { throw 'makeappx.exe not found (install Windows SDK / App Certification Kit).' }
if (-not $makepri) { throw 'makepri.exe not found (install Windows SDK).' }

Write-Host "==> tools: makeappx=$makeappx"
Write-Host "           makepri=$makepri"

if (-not $SkipBuild) {
    Write-Host "==> cargo build ($Configuration)"
    cargo build --profile $Configuration -p ddp-app
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

    if (-not $SkipSelftest) {
        Write-Host '==> selftest'
        $env:DEVDATAPOD_ROOT = $root
        cargo build --profile $Configuration -p ddp-cli | Out-Null
        & "target\$Configuration\ddp-cli.exe" --selftest
        if ($LASTEXITCODE -ne 0) { throw 'selftest failed' }
    }
}

$exe = Join-Path $root "target\$Configuration\devdatapod.exe"
if (-not (Test-Path $exe)) { throw "Build output missing: $exe" }

Write-Host '==> assets'
$global:LASTEXITCODE = 0
& (Join-Path $root 'store\msix\make-assets.ps1')
if ($LASTEXITCODE -ne 0) { throw 'asset generation failed' }

$stage = Join-Path $root 'store\msix\staging'
if (Test-Path $stage) { Remove-Item -Recurse -Force $stage }
New-Item -ItemType Directory -Force $stage, (Join-Path $stage 'Assets') | Out-Null

Copy-Item $exe (Join-Path $stage 'devdatapod.exe') -Force
Copy-Item (Join-Path $root 'store\msix\Assets\*.png') (Join-Path $stage 'Assets') -Force

$manifest = Get-Content (Join-Path $root 'store\msix\Package.appxmanifest') -Raw
$manifest = $manifest.Replace('__PACKAGE_NAME__', $PackageName)
$manifest = $manifest.Replace('__PUBLISHER__', $Publisher)
$manifest = $manifest.Replace('__PUBLISHER_DISPLAY_NAME__', $PublisherDisplayName)
$manifest = $manifest.Replace('__VERSION__', $Version)
$manifest = $manifest.Replace('__MAX_TESTED__', $MaxTested)
[System.IO.File]::WriteAllText((Join-Path $stage 'AppxManifest.xml'), $manifest, (New-Object System.Text.UTF8Encoding($false)))

# Generate resources.pri so scale-* qualifier variants are picked up at runtime.
$priconfig = Join-Path $stage 'priconfig.xml'
& $makepri createconfig /cf $priconfig /dq en-US /o | Out-Null
if ($LASTEXITCODE -ne 0) { throw 'makepri createconfig failed' }
& $makepri new /pr $stage /cf $priconfig /mn (Join-Path $stage 'AppxManifest.xml') /of (Join-Path $stage 'resources.pri') /o | Out-Null
if ($LASTEXITCODE -ne 0) { throw 'makepri new failed' }
Remove-Item $priconfig -Force

$outputDir = Join-Path $root 'dist\msix'
New-Item -ItemType Directory -Force $outputDir | Out-Null
$msix = Join-Path $outputDir "DevDataPod-v$Version-$PackageName.msix"
Remove-Item $msix -Force -ErrorAction SilentlyContinue
Write-Host '==> makeappx pack'
& $makeappx pack /h SHA256 /d $stage /p $msix /o
if ($LASTEXITCODE -ne 0) { throw 'makeappx failed' }

if ($Sign) {
    if (-not $Pfx -or -not (Test-Path $Pfx)) { throw '-Sign requires a valid -Pfx path' }
    Write-Host '==> signtool sign'
    & $signtool sign /fd SHA256 /f $Pfx /p $PfxPassword /tr 'http://timestamp.digicert.com' /td SHA256 $msix
    if ($LASTEXITCODE -ne 0) { throw 'signtool failed' }
}

Write-Host ''
Write-Host "MSIX ready: $msix"
Write-Host "Identity: Name=$PackageName Publisher=$Publisher Version=$Version"
Write-Host 'Next: run Windows App Certification Kit (appcertui.exe) on this package,'
Write-Host 'then upload it in Partner Center. The Store re-signs it, so no CA cert is needed.'
