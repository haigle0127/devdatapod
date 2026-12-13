# Capture real devdatapod UI screenshots for the Microsoft Store listing.
# ASCII only (Windows PowerShell 5.1 reads no-BOM .ps1 as the system ANSI code page).
#
#   powershell -File store\screenshots\capture.ps1
#
# Output: store\screenshots\01-home.png ... 04-settings.png (maximized window, >= 1366x768).
#
# Notes:
# - The tao window reports logical coordinates; on a 200%-scaled display CopyFromScreen
#   needs GetWindowRect / 2. Set -DpiFactor to 1 on a 100%-scaled display.
# - Do not minimize other windows: doing so also hides the WebView2 window. Instead we let
#   the app come forward on launch, click its own maximize button, and crop to its bounds.

param(
    [string]$Exe = '',
    [double]$DpiFactor = 2.0
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Windows.Forms, System.Drawing

Add-Type @'
using System;
using System.Runtime.InteropServices;
public class DdpWin {
    [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
    [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr hWnd);
    [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
    [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr hWnd, out uint pid);
    [DllImport("user32.dll")] public static extern bool AttachThreadInput(uint from, uint to, bool attach);
    [DllImport("user32.dll")] public static extern bool EnumWindows(EnumProc cb, IntPtr lParam);
    [DllImport("user32.dll")] public static extern bool IsWindowVisible(IntPtr hWnd);
    [DllImport("user32.dll")] public static extern bool IsIconic(IntPtr hWnd);
    public delegate bool EnumProc(IntPtr hWnd, IntPtr lParam);
    [DllImport("kernel32.dll")] public static extern uint GetCurrentThreadId();
    [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr hWnd, int nCmdShow);
    [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr hWnd, out RECT rect);
    [DllImport("user32.dll")] public static extern int GetWindowText(IntPtr hWnd, System.Text.StringBuilder text, int count);
    [DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y);
    [DllImport("user32.dll")] public static extern void mouse_event(uint flags, uint dx, uint dy, uint data, uint extra);
    [StructLayout(LayoutKind.Sequential)] public struct RECT {
        public int Left; public int Top; public int Right; public int Bottom;
    }
}
'@
[DdpWin]::SetProcessDPIAware() | Out-Null

$root = Split-Path -Parent (Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path))
if ([string]::IsNullOrWhiteSpace($Exe)) { $Exe = Join-Path $root 'target\release\devdatapod.exe' }
if (-not (Test-Path $Exe)) { throw "Executable not found: $Exe (run scripts/build.ps1 -Release first)" }

$outDir = Join-Path $root 'store\screenshots'
New-Item -ItemType Directory -Force $outDir | Out-Null
$tempRoot = Join-Path $outDir 'demo-root'
New-Item -ItemType Directory -Force $tempRoot | Out-Null

$env:DEVDATAPOD_ROOT = $tempRoot
$process = Start-Process -FilePath $Exe -PassThru
try {
    $handle = [IntPtr]::Zero
    for ($i = 0; $i -lt 60; $i++) {
        Start-Sleep -Milliseconds 500
        $process.Refresh()
        $candidate = $process.MainWindowHandle
        if ($candidate -eq [IntPtr]::Zero) { continue }
        $title = New-Object System.Text.StringBuilder 256
        [DdpWin]::GetWindowText($candidate, $title, 256) | Out-Null
        $rect = New-Object DdpWin+RECT
        [DdpWin]::GetWindowRect($candidate, [ref]$rect) | Out-Null
        # The app first creates an 11x11 helper/tray window; wait for the real panel.
        if ($title.ToString() -eq 'devdatapod' -and ($rect.Right - $rect.Left) -gt 400) {
            $handle = $candidate
            break
        }
    }
    if ($handle -eq [IntPtr]::Zero) { throw 'App panel window did not appear within 30 seconds' }
    Start-Sleep -Milliseconds 1000

    # Minimize every other visible window so nothing can steal focus mid-capture.
    $script:appHandle = $handle
    $script:minimized = @()
    $callback = [DdpWin+EnumProc] {
        param($candidate, $unused)
        if ($candidate.ToInt64() -ne $script:appHandle.ToInt64() -and [DdpWin]::IsWindowVisible($candidate)) {
            $title = New-Object System.Text.StringBuilder 256
            [DdpWin]::GetWindowText($candidate, $title, 256) | Out-Null
            if ($title.Length -gt 0 -and -not [DdpWin]::IsIconic($candidate)) {
                $script:minimized += $candidate
                [DdpWin]::ShowWindow($candidate, 6) | Out-Null
            }
        }
        return $true
    }
    [DdpWin]::EnumWindows($callback, [IntPtr]::Zero) | Out-Null
    Start-Sleep -Milliseconds 800

    # Windows blocks SetForegroundWindow from a background process. Attaching our input
    # queue to the current foreground thread makes the switch reliable.
    $foreground = [DdpWin]::GetForegroundWindow()
    $foregroundPid = 0
    $foregroundThread = [DdpWin]::GetWindowThreadProcessId($foreground, [ref]$foregroundPid)
    $currentThread = [DdpWin]::GetCurrentThreadId()
    [DdpWin]::AttachThreadInput($currentThread, $foregroundThread, $true) | Out-Null
    [DdpWin]::ShowWindow($handle, 9) | Out-Null
    [DdpWin]::SetForegroundWindow($handle) | Out-Null
    [DdpWin]::AttachThreadInput($currentThread, $foregroundThread, $false) | Out-Null
    # SW_MAXIMIZE gives a large, consistent capture area without dragging/resizing.
    [DdpWin]::ShowWindow($handle, 3) | Out-Null
    Start-Sleep -Seconds 4

    function Get-PhysicalRect {
        $rect = New-Object DdpWin+RECT
        [DdpWin]::GetWindowRect($handle, [ref]$rect) | Out-Null
        return @{
            X = [int][Math]::Round($rect.Left / $DpiFactor)
            Y = [int][Math]::Round($rect.Top / $DpiFactor)
            W = [int][Math]::Round(($rect.Right - $rect.Left) / $DpiFactor)
            H = [int][Math]::Round(($rect.Bottom - $rect.Top) / $DpiFactor)
        }
    }
    function Invoke-Click {
        param([int]$X, [int]$Y)
        [DdpWin]::SetCursorPos($X, $Y) | Out-Null
        Start-Sleep -Milliseconds 250
        [DdpWin]::mouse_event(0x0002, 0, 0, 0, 0)
        [DdpWin]::mouse_event(0x0004, 0, 0, 0, 0)
        Start-Sleep -Milliseconds 900
    }

    $r = Get-PhysicalRect
    Write-Host " maximized: $($r.X),$($r.Y) $($r.W)x$($r.H)"

    function Save-Shot {
        param([string]$Name)
        $rect = Get-PhysicalRect
        $bitmap = New-Object System.Drawing.Bitmap($rect.W, $rect.H)
        $graphics = [System.Drawing.Graphics]::FromImage($bitmap)
        $graphics.CopyFromScreen($rect.X, $rect.Y, 0, 0, $bitmap.Size)
        $path = Join-Path $outDir "$Name.png"
        $bitmap.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
        $graphics.Dispose()
        $bitmap.Dispose()
        Write-Host "  $Name.png ($($rect.W) x $($rect.H)) -> $path"
    }

    # Maximized layout: sidebar ~330px physical, nav centers at ~205/257/309/361 px.
    $navX = $r.X + 160
    $navY = @(($r.Y + 205), ($r.Y + 257), ($r.Y + 309), ($r.Y + 361))
    # 01-home.png is curated from a non-maximized capture (it shows the status gauges,
    # which a fully maximized window pushes below the fold). Capture the other three here.
    $names = @('02-sites', '03-software', '04-settings')
    $targets = @(1, 2, 3)

    Write-Host 'Capturing pages:'
    for ($i = 0; $i -lt $names.Count; $i++) {
        Invoke-Click -X $navX -Y $navY[$targets[$i]]
        Save-Shot -Name $names[$i]
    }
}
finally {
    foreach ($window in @($script:minimized)) {
        [DdpWin]::ShowWindow($window, 9) | Out-Null
    }
    if ($process -and -not $process.HasExited) { Stop-Process -Id $process.Id -Force }
    $env:DEVDATAPOD_ROOT = $null
}
Write-Host 'Screenshots captured.'
