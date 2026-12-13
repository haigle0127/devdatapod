# Generate MSIX manifest icons and Store listing art from the app's logo.ico.
# ASCII only (Windows PowerShell 5.1 reads no-BOM .ps1 as the system ANSI code page).
#
#   powershell -File store\msix\make-assets.ps1

param()

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing

$root = Split-Path -Parent (Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path))
$logo = Join-Path $root 'crates\ddp-app\assets\logo.ico'
$outDir = Join-Path $root 'store\msix\Assets'
$listingDir = Join-Path $root 'store\assets'
New-Item -ItemType Directory -Force -Path $outDir, $listingDir | Out-Null

# Pick the largest frame out of the multi-size ICO.
$bytes = [System.IO.File]::ReadAllBytes($logo)
$count = [System.BitConverter]::ToUInt16($bytes, 4)
$bestIndex = -1
$bestWidth = -1
for ($i = 0; $i -lt $count; $i++) {
    $base = 6 + ($i * 16)
    if (($base + 16) -gt $bytes.Length) { break }
    $w = [int]$bytes[$base]
    if ($w -eq 0) { $w = 256 }
    if ($w -gt $bestWidth) {
        $bestWidth = $w
        $bestIndex = $i
    }
}
if ($bestIndex -lt 0) { throw 'No icon frames found in logo.ico' }
$base = 6 + ($bestIndex * 16)
$size = [System.BitConverter]::ToUInt32($bytes, $base + 8)
$offset = [System.BitConverter]::ToUInt32($bytes, $base + 12)
$ms = New-Object System.IO.MemoryStream
$ms.Write($bytes, [int]$offset, [int]$size)
$ms.Position = 0
$source = [System.Drawing.Image]::FromStream($ms)
Write-Host "Source icon frame: $($source.Width)x$($source.Height)"

function Save-Scaled {
    param(
        [string]$Name,
        [int]$Width,
        [int]$Height,
        [int]$Scale,
        [switch]$BrandBackground
    )
    $w = [int][Math]::Round($Width * $Scale / 100.0)
    $h = [int][Math]::Round($Height * $Scale / 100.0)
    $suffix = if ($Scale -eq 100) { '' } else { ".scale-$Scale" }
    $path = Join-Path $outDir "$Name$suffix.png"

    $bitmap = New-Object System.Drawing.Bitmap($w, $h)
    $graphics = [System.Drawing.Graphics]::FromImage($bitmap)
    $graphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
    $graphics.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
    $graphics.CompositingQuality = [System.Drawing.Drawing2D.CompositingQuality]::HighQuality

    if ($BrandBackground) {
        $brush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 108, 92, 231))
        $graphics.FillRectangle($brush, 0, 0, $w, $h)
        $brush.Dispose()
        $ratio = [Math]::Min(($w * 0.62) / $source.Width, ($h * 0.62) / $source.Height)
        $dw = [int][Math]::Round($source.Width * $ratio)
        $dh = [int][Math]::Round($source.Height * $ratio)
        $dx = [int][Math]::Round(($w - $dw) / 2.0)
        $dy = [int][Math]::Round(($h - $dh) / 2.0)
        $graphics.DrawImage($source, (New-Object System.Drawing.Rectangle($dx, $dy, $dw, $dh)),
            (New-Object System.Drawing.Rectangle(0, 0, $source.Width, $source.Height)),
            [System.Drawing.GraphicsUnit]::Pixel)
    } else {
        $graphics.DrawImage($source, (New-Object System.Drawing.Rectangle(0, 0, $w, $h)),
            (New-Object System.Drawing.Rectangle(0, 0, $source.Width, $source.Height)),
            [System.Drawing.GraphicsUnit]::Pixel)
    }

    $bitmap.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
    $graphics.Dispose()
    $bitmap.Dispose()
    Write-Host "  $Name$suffix.png ($w x $h)"
}

$scales = @(100, 125, 150, 200, 400)
foreach ($scale in $scales) {
    Save-Scaled -Name 'StoreLogo'           -Width 50       -Height 50      -Scale $scale
    Save-Scaled -Name 'Square44x44Logo'     -Width 44       -Height 44      -Scale $scale
    Save-Scaled -Name 'Square71x71Logo'     -Width 71       -Height 71      -Scale $scale
    Save-Scaled -Name 'Square150x150Logo'   -Width 150      -Height 150     -Scale $scale
    Save-Scaled -Name 'Square310x310Logo'   -Width 310      -Height 310     -Scale $scale
    Save-Scaled -Name 'Wide310x150Logo'     -Width 310      -Height 150     -Scale $scale -BrandBackground
    Save-Scaled -Name 'SplashScreen'        -Width 620      -Height 300     -Scale $scale -BrandBackground
}

# Store listing art (uploaded in Partner Center, not part of the package).
function Save-Listing {
    param([string]$Name, [int]$Width, [int]$Height, [switch]$BrandBackground)
    $path = Join-Path $listingDir "$Name.png"
    $bitmap = New-Object System.Drawing.Bitmap($Width, $Height)
    $graphics = [System.Drawing.Graphics]::FromImage($bitmap)
    $graphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
    if ($BrandBackground) {
        $brush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 108, 92, 231))
        $graphics.FillRectangle($brush, 0, 0, $Width, $Height)
        $brush.Dispose()
        $ratio = [Math]::Min(($Width * 0.34) / $source.Width, ($Height * 0.62) / $source.Height)
    } else {
        $ratio = [Math]::Min(($Width * 0.80) / $source.Width, ($Height * 0.80) / $source.Height)
    }
    $dw = [int][Math]::Round($source.Width * $ratio)
    $dh = [int][Math]::Round($source.Height * $ratio)
    $dx = [int][Math]::Round(($Width - $dw) / 2.0)
    $dy = [int][Math]::Round(($Height - $dh) / 2.0)
    $graphics.DrawImage($source, (New-Object System.Drawing.Rectangle($dx, $dy, $dw, $dh)),
        (New-Object System.Drawing.Rectangle(0, 0, $source.Width, $source.Height)),
        [System.Drawing.GraphicsUnit]::Pixel)
    $bitmap.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
    $graphics.Dispose()
    $bitmap.Dispose()
    Write-Host "  listing/$Name.png ($Width x $Height)"
}

Write-Host 'Store listing art:'
Save-Listing -Name 'AppTile-300' -Width 300 -Height 300
Save-Listing -Name 'SuperHero-1920x1080' -Width 1920 -Height 1080 -BrandBackground

$source.Dispose()
$ms.Dispose()
Write-Host 'Assets generated.'
