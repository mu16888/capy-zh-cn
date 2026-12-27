# Capy 汉化自动恢复脚本：Capy 自动升级覆盖 renderer 后自动重新注入
$ErrorActionPreference = "SilentlyContinue"

$renderer = Join-Path $env:LOCALAPPDATA "Programs\Capy\resources\renderer"
$shell = Join-Path $renderer "_shell.html"
$assetDir = Join-Path $renderer "assets"
$asset = Join-Path $assetDir "capy-zh-cn.js"
$src = Join-Path $PSScriptRoot "capy-zh-cn.js"
$backup = Join-Path $renderer "_shell.html.capy-zh-original"

if (-not (Test-Path $shell) -or -not (Test-Path $src)) { exit }

$html = [System.IO.File]::ReadAllText($shell, [System.Text.Encoding]::UTF8)

if ($html.Contains("capy-zh-cn.js")) {
  if (-not (Test-Path $asset)) {
    if (-not (Test-Path $assetDir)) { New-Item -ItemType Directory -Path $assetDir -Force | Out-Null }
    Copy-Item -LiteralPath $src -Destination $asset -Force
  }
  exit
}

if (-not (Test-Path $assetDir)) { New-Item -ItemType Directory -Path $assetDir -Force | Out-Null }
Copy-Item -LiteralPath $src -Destination $asset -Force
if (-not (Test-Path $backup)) { Copy-Item -LiteralPath $shell -Destination $backup -Force }

$tag = '<script src="/assets/capy-zh-cn.js"></script>'
if ($html.Contains("</body>")) {
  $html = $html.Replace("</body>", "$tag</body>")
} else {
  $html = $html + $tag
}
[System.IO.File]::WriteAllText($shell, $html, (New-Object System.Text.UTF8Encoding($false)))
