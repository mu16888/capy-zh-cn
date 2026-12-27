# 移除 Capy 启动监听
$ErrorActionPreference = "SilentlyContinue"
$ns = "root/subscription"

foreach ($b in @(Get-WmiObject -Namespace $ns -Class __FilterToConsumerBinding)) {
  if ($b.Filter -like "*CapyZhStartFilter*") { $b.Delete() }
}
foreach ($f in @(Get-WmiObject -Namespace $ns -Class __EventFilter -Filter "Name='CapyZhStartFilter'")) { $f.Delete() }
foreach ($c in @(Get-WmiObject -Namespace $ns -Class CommandLineEventConsumer -Filter "Name='CapyZhStartConsumer'")) { $c.Delete() }

$wrapperPath = Join-Path ([System.IO.Path]::GetPathRoot($PSScriptRoot)) "CapyZhAutoRepair.ps1"
if (Test-Path $wrapperPath) { Remove-Item -LiteralPath $wrapperPath -Force }

Write-Host "Capy 启动监听已移除。"
