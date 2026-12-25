param(
  [string]$AppDir = ""
)

$ErrorActionPreference = "Stop"

if (-not $AppDir) {
  $AppDir = Join-Path $env:LOCALAPPDATA "Programs\Capy\resources\renderer"
}

$shell = Join-Path $AppDir "_shell.html"
$backup = Join-Path $AppDir "_shell.html.capy-zh-original"
$target = Join-Path $AppDir "assets\capy-zh-cn.js"

if (Test-Path $backup) {
  Copy-Item -LiteralPath $backup -Destination $shell -Force
  Remove-Item -LiteralPath $backup -Force
  Write-Host "已恢复原始界面文件。"
} elseif (Test-Path $shell) {
  $html = [System.IO.File]::ReadAllText($shell, [System.Text.Encoding]::UTF8)
  $html = $html.Replace('<script src="/assets/capy-zh-cn.js"></script>', "")
  $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
  [System.IO.File]::WriteAllText($shell, $html, $utf8NoBom)
  Write-Host "已移除注入脚本。"
}

if (Test-Path $target) {
  Remove-Item -LiteralPath $target -Force
  Write-Host "已删除汉化脚本文件。"
}

Write-Host ""
Write-Host "汉化已卸载。请完全退出 Capy 桌面端（包括托盘图标）后重新打开。" -ForegroundColor Green
