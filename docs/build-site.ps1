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
  <meta name="theme-color" content="#080b12">
  <script>
  (() => {
    const root = document.documentElement;
    const media = matchMedia('(prefers-color-scheme: light)');
    let mode = 'auto';
    try { mode = localStorage.getItem('ddp-theme') || 'auto'; } catch {}
    if (!['auto', 'light', 'dark'].includes(mode)) mode = 'auto';
    const apply = () => {
      const resolved = mode === 'auto' ? (media.matches ? 'light' : 'dark') : mode;
      root.dataset.themeMode = mode;
      root.dataset.colorScheme = resolved;
      root.style.colorScheme = resolved;
      document.querySelector('meta[name="theme-color"]').content = resolved === 'light' ? '#f4f6fa' : '#080b12';
      const label = { auto: '\u8ddf\u968f\u6d4f\u89c8\u5668', light: '\u767d\u5929\u6a21\u5f0f', dark: '\u591c\u95f4\u6a21\u5f0f' }[mode];
      document.querySelectorAll('[data-theme-toggle]').forEach(button => {
        button.setAttribute('aria-label', '\u5916\u89c2\uff1a' + label + '\uff0c\u70b9\u51fb\u5207\u6362');
        button.title = '\u5916\u89c2\uff1a' + label;
      });
    };
    document.addEventListener('click', event => {
      if (!event.target.closest('[data-theme-toggle]')) return;
      mode = { auto: 'light', light: 'dark', dark: 'auto' }[mode];
      try { localStorage.setItem('ddp-theme', mode); } catch {}
      apply();
    });
    media.addEventListener('change', () => { if (mode === 'auto') apply(); });
    if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', apply, { once: true });
    else apply();
    apply();
  })();
  </script>
  <link rel="preconnect" href="https://fonts.googleapis.com">
  <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
  <link href="https://fonts.googleapis.com/css2?family=Outfit:wght@400..700&family=DM+Mono:wght@400;500&display=swap" rel="stylesheet">
  <style>
    :root { --accent: #b3c3ff; --ink: #f2f5fb; --muted: #9aa7bb; --bg: #080b12; --card: rgba(255,255,255,.055); --line: rgba(255,255,255,.12); }
    * { box-sizing: border-box; }
    body { margin: 0; background: radial-gradient(70% 36% at 50% 0%, rgba(70,94,180,.25), transparent 72%), var(--bg); color: var(--ink);
      font-family: "Outfit", "Noto Sans SC", "Microsoft YaHei", "PingFang SC", "Segoe UI", sans-serif;
      line-height: 1.8; }
    header { border-bottom: 1px solid var(--line); padding: 0 24px; background: rgba(8,11,18,.78); backdrop-filter: blur(22px); -webkit-backdrop-filter: blur(22px); }
    header .inner, main, footer { max-width: 920px; margin: 0 auto; }
    header .inner { min-height: 72px; display: flex; align-items: center; justify-content: space-between; gap: 20px; }
    header a { color: var(--ink); text-decoration: none; font-size: 14px; }
    header .brand { display: inline-flex; align-items: center; gap: 10px; font-size: 18px; font-weight: 700; }
    header .brand img { width: 28px; height: 28px; border-radius: 7px; }
    header .back { border: 1px solid var(--line); border-radius: 999px; padding: 8px 16px; background: rgba(255,255,255,.07); color: var(--ink); }
    header .back:hover { border-color: var(--accent); color: var(--accent); background: rgba(255,255,255,.12); }
    .header-actions { display: flex; align-items: center; gap: 10px; }
    .theme-toggle { display: grid; place-items: center; flex: none; width: 38px; height: 38px; padding: 0; border: 1px solid var(--line); border-radius: 999px; background: rgba(255,255,255,.07); color: var(--ink); cursor: pointer; }
    .theme-toggle:hover { border-color: var(--accent); color: var(--accent); }
    .theme-toggle svg { display: none; width: 18px; height: 18px; fill: none; stroke: currentColor; stroke-width: 1.6; stroke-linecap: round; stroke-linejoin: round; }
    html[data-theme-mode="auto"] [data-theme-icon="auto"], html[data-theme-mode="light"] [data-theme-icon="light"], html[data-theme-mode="dark"] [data-theme-icon="dark"] { display: block; }
    main { background: var(--card); border: 1px solid var(--line); border-radius: 18px;
      box-shadow: inset 0 1px 0 rgba(255,255,255,.08), 0 32px 90px -36px rgba(0,0,0,.8); backdrop-filter: blur(26px); -webkit-backdrop-filter: blur(26px); padding: 56px 64px; margin-top: 48px; margin-bottom: 40px; }
    h1 { font-size: 44px; font-weight: 550; line-height: 1.16; letter-spacing: -.035em; margin: 0 0 32px; }
    main > h1:first-child + p { font: 500 13px/1.5 "DM Mono", ui-monospace, monospace; color: var(--accent); }
    main > h1:first-child + p + p { font-size: 18px; line-height: 1.75; color: #b4c0d2; padding-bottom: 32px; border-bottom: 1px solid var(--line); }
    h2 { font-size: 20px; font-weight: 600; line-height: 1.4; margin: 40px 0 12px; color: var(--ink); }
    p, li { font-size: 16px; }
    p { margin: 12px 0; }
    ul { padding-left: 22px; }
    li { line-height: 1.75; }
    li + li { margin-top: 10px; }
    hr + h1 { font-size: 38px; }
    strong { font-weight: 650; }
    code { background: rgba(139,166,255,.12); color: var(--accent); border-radius: 5px; padding: 2px 6px; font-size: 13px; overflow-wrap: anywhere; }
    a { color: var(--accent); text-underline-offset: 3px; overflow-wrap: anywhere; }
    hr { border: 0; border-top: 1px solid var(--line); margin: 48px 0; }
    footer { color: var(--muted); font-size: 13px; padding: 0 0 40px; }
    html[data-color-scheme="light"] { --accent: #3657c8; --ink: #182130; --muted: #5c6879; --bg: #f4f6fa; --card: rgba(255,255,255,.68); --line: rgba(30,45,68,.12); }
    html[data-color-scheme="light"] body { background: radial-gradient(70% 36% at 50% 0%, rgba(122,150,225,.22), transparent 72%), var(--bg); }
    html[data-color-scheme="light"] header { background: rgba(255,255,255,.78); }
    html[data-color-scheme="light"] header .back, html[data-color-scheme="light"] .theme-toggle { background: rgba(255,255,255,.7); }
    html[data-color-scheme="light"] header .back:hover { background: #fff; }
    html[data-color-scheme="light"] main { box-shadow: inset 0 1px 0 rgba(255,255,255,.9), 0 32px 90px -40px rgba(35,55,90,.3); }
    html[data-color-scheme="light"] main > h1:first-child + p + p { color: #4f5e72; }
    html[data-color-scheme="light"] code { background: rgba(79,99,216,.09); }
    @media (max-width: 640px) {
      header { padding: 0 16px; }
      header .inner { min-height: 64px; }
      header .back { padding: 7px 12px; }
      main { margin: 20px 16px 28px; padding: 28px 22px; }
      h1 { font-size: 30px; }
      h2 { margin-top: 32px; }
      footer { padding: 0 20px 32px; }
    }
  </style>
</head>
<body>
  <header><div class="inner">
    <a class="brand" href="index.html"><img src="assets/logo.png" width="28" height="28" alt="">devdatapod</a>
    <div class="header-actions">
      <button class="theme-toggle" type="button" data-theme-toggle aria-label="Theme" title="Theme">
        <svg data-theme-icon="auto" viewBox="0 0 24 24" aria-hidden="true"><rect x="3" y="4" width="18" height="13" rx="2"/><path d="M8 21h8M12 17v4"/></svg>
        <svg data-theme-icon="light" viewBox="0 0 24 24" aria-hidden="true"><circle cx="12" cy="12" r="4"/><path d="M12 2v2M12 20v2M2 12h2M20 12h2M4.9 4.9l1.4 1.4M17.7 17.7l1.4 1.4M19.1 4.9l-1.4 1.4M6.3 17.7l-1.4 1.4"/></svg>
        <svg data-theme-icon="dark" viewBox="0 0 24 24" aria-hidden="true"><path d="M20 15.2A8.5 8.5 0 0 1 8.8 4 8.5 8.5 0 1 0 20 15.2Z"/></svg>
      </button>
      <a class="back" href="index.html">&#36820;&#22238;&#39318;&#39029;</a>
    </div>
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
