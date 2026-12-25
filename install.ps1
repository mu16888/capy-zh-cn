param(
  [string]$AppDir = ""
)

$ErrorActionPreference = "Stop"

if (-not $AppDir) {
  $AppDir = Join-Path $env:LOCALAPPDATA "Programs\Capy\resources\renderer"
}

if (-not (Test-Path (Join-Path $AppDir "_shell.html"))) {
  Write-Host "找不到 Capy 桌面端目录：$AppDir" -ForegroundColor Red
  Write-Host "请确认已安装 Capy 桌面版，或用 -AppDir 指定 resources\renderer 目录。"
  exit 1
}

$scriptSource = Join-Path $PSScriptRoot "capy-zh-cn.js"
if (-not (Test-Path $scriptSource)) {
  Write-Host "找不到 capy-zh-cn.js，请确认它和 install.ps1 在同一目录。" -ForegroundColor Red
  exit 1
}

$shell = Join-Path $AppDir "_shell.html"
$backup = Join-Path $AppDir "_shell.html.capy-zh-original"
$assets = Join-Path $AppDir "assets"
$target = Join-Path $assets "capy-zh-cn.js"

if (-not (Test-Path $backup)) {
  Copy-Item -LiteralPath $shell -Destination $backup -Force
}

Copy-Item -LiteralPath $scriptSource -Destination $target -Force

$html = [System.IO.File]::ReadAllText($shell, [System.Text.Encoding]::UTF8)
$tag = '<script src="/assets/capy-zh-cn.js"></script>'
if ($html.Contains("capy-zh-cn.js")) {
  Write-Host "汉化脚本已注入，跳过修改 HTML。"
} else {
  if ($html.Contains("</body>")) {
    $html = $html.Replace("</body>", "$tag</body>")
  } else {
    $html = $html + $tag
  }
  $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
  [System.IO.File]::WriteAllText($shell, $html, $utf8NoBom)
  Write-Host "已注入汉化脚本。"
}

Write-Host ""
Write-Host "汉化已安装到：$AppDir" -ForegroundColor Green
Write-Host "请完全退出 Capy 桌面端（包括托盘图标）后重新打开。"
Write-Host "Capy 升级后需重新运行本脚本。"
