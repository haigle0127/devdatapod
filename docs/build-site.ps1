# Regenerate docs/privacy.html from store/listing/privacy-policy.md.
# ASCII only (Windows PowerShell 5.1 reads no-BOM .ps1 as the system ANSI code page).
#
#   powershell -File docs\build-site.ps1
#
# The markdown file is the single source of truth: edit it, run this script, commit
# the generated docs/privacy.html, and GitHub Pages serves the new policy.

param()

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$mdPath = Join-Path $root 'store\listing\privacy-policy.md'
$outPath = Join-Path $root 'docs\privacy.html'
if (-not (Test-Path $mdPath)) { throw "Privacy policy source not found: $mdPath" }

$lines = Get-Content $mdPath -Encoding UTF8

# Skip the template heading and the editor-only note block; publish from the first rule.
$start = -1
for ($i = 0; $i -lt $lines.Count; $i++) {
    if ($lines[$i].Trim() -eq '---') { $start = $i + 1; break }
}
if ($start -lt 0) { throw 'No separator found in privacy-policy.md' }

function Escape-Html {
    param([string]$Text)
    return $Text.Replace('&', '&amp;').Replace('<', '&lt;').Replace('>', '&gt;').Replace('"', '&quot;')
}

function Convert-Inline {
    param([string]$Text)
    $text = Escape-Html $Text
    $text = [regex]::Replace($text, '`([^`]+)`', '<code>$1</code>')
    $text = [regex]::Replace($text, '\*\*([^*]+)\*\*', '<strong>$1</strong>')
    $text = [regex]::Replace($text, '&lt;([^&]+@[^&]+)&gt;', '<a href="mailto:$1">$1</a>')
    $text = [regex]::Replace($text, '(https?://[^\s<]+)', '<a href="$1" rel="noopener">$1</a>')
    return $text
}

$body = New-Object System.Collections.Generic.List[string]
$paragraph = New-Object System.Collections.Generic.List[string]
$listDepth = 0

function Flush-Paragraph {
    if ($paragraph.Count -gt 0) {
        $body.Add('<p>' + (Convert-Inline ($paragraph -join ' ')) + '</p>')
        $paragraph.Clear()
    }
}
function Close-Lists {
    while ($listDepth -gt 0) {
        $body.Add('</ul>')
        $script:listDepth--
    }
}

for ($i = $start; $i -lt $lines.Count; $i++) {
    $line = $lines[$i]
    $trimmed = $line.Trim()

    if ([string]::IsNullOrWhiteSpace($line)) {
        Flush-Paragraph
        Close-Lists
        continue
    }
    if ($trimmed -eq '---') {
        Flush-Paragraph
        Close-Lists
        $body.Add('<hr>')
        continue
    }
    if ($trimmed -match '^(#{1,3})\s+(.*)$') {
        Flush-Paragraph
        Close-Lists
        $level = $Matches[1].Length
        $body.Add("<h$level>" + (Convert-Inline $Matches[2]) + "</h$level>")
        continue
    }
    if ($trimmed -match '^[-*]\s+(.*)$') {
        Flush-Paragraph
        $indent = $line.Length - $line.TrimStart(' ').Length
        $level = [Math]::Min(2, [int][Math]::Floor($indent / 2) + 1)
        if ($level -gt $listDepth) {
            while ($listDepth -lt $level) { $body.Add('<ul>'); $script:listDepth++ }
        } elseif ($level -lt $listDepth) {
            while ($listDepth -gt $level) { $body.Add('</ul>'); $script:listDepth-- }
        }
        $body.Add('<li>' + (Convert-Inline $Matches[1]) + '</li>')
        continue
    }
    # A wrapped list item continues on the following indented line: append it to the
    # current <li> instead of emitting a <p> inside the <ul>.
    if ($listDepth -gt 0 -and $body.Count -gt 0 -and $body[$body.Count - 1] -match '^\s*<li>') {
        $last = $body[$body.Count - 1]
        $body[$body.Count - 1] = $last.Replace('</li>', ' ' + (Convert-Inline $trimmed) + '</li>')
        continue
    }
    $paragraph.Add($trimmed)
}
Flush-Paragraph
Close-Lists

$content = $body -join "`n    "
$html = @"
<!doctype html>
<html lang="zh-CN">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>devdatapod Privacy Policy</title>
  <style>
    :root { --accent: #6C5CE7; --ink: #262040; --muted: #6F6985; --bg: #F7F4EC; --card: #fff; --line: #E8E2D3; }
    * { box-sizing: border-box; }
    body { margin: 0; background: var(--bg); color: var(--ink);
      font-family: "Noto Sans SC", "Microsoft YaHei", "PingFang SC", "Segoe UI", sans-serif;
      line-height: 1.75; }
    header { background: #2A2450; color: #fff; padding: 28px 20px; }
    header .inner, main, footer { max-width: 860px; margin: 0 auto; }
    header a { color: #B7B1D6; text-decoration: none; font-size: 14px; }
    header h1 { margin: 6px 0 0; font-size: 24px; }
    main { background: var(--card); border: 1px solid var(--line); border-radius: 14px;
      padding: 28px 32px; margin-top: 24px; margin-bottom: 32px; }
    h1 { font-size: 22px; margin-top: 32px; }
    h1:first-child { margin-top: 0; }
    h2 { font-size: 17px; margin-top: 26px; color: var(--accent); }
    p, li { font-size: 15px; }
    ul { padding-left: 22px; }
    code { background: #EFECFF; color: var(--accent); border-radius: 4px; padding: 1px 5px; font-size: 13px; }
    a { color: var(--accent); }
    hr { border: 0; border-top: 1px solid var(--line); margin: 36px 0; }
    footer { color: var(--muted); font-size: 13px; padding: 0 20px 32px; }
    @media (max-width: 640px) { main { margin: 16px; padding: 20px; } }
  </style>
</head>
<body>
  <header><div class="inner">
    <a href="index.html">&#8592; devdatapod</a>
    <h1>Privacy Policy</h1>
  </div></header>
  <main>
    $content
  </main>
  <footer>devdatapod contributors &middot; <a href="index.html">&#36820;&#22238;&#39318;&#39029;</a></footer>
</body>
</html>
"@

[System.IO.File]::WriteAllText($outPath, $html, (New-Object System.Text.UTF8Encoding($false)))
Write-Host "Generated $outPath from $mdPath"
