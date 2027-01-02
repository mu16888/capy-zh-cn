# 安装 WMI 事件订阅：当 Capy.exe 启动时自动运行 auto-reapply.ps1（需要管理员权限）
$ErrorActionPreference = "Stop"

$scriptPath = Join-Path $PSScriptRoot "auto-reapply.ps1"
$ns = "root/subscription"

# WMI 消费者命令行对中文路径支持不好，写一个纯 ASCII 路径的小包装脚本转发过去
# WMI 消费者运行在 SYSTEM 身份下，%LOCALAPPDATA% 指向 SYSTEM 的目录，所以显式传入当前用户的值
$wrapperPath = Join-Path ([System.IO.Path]::GetPathRoot($PSScriptRoot)) "CapyZhAutoRepair.ps1"
$wrapper = '$env:LOCALAPPDATA = "' + $env:LOCALAPPDATA + '"' + "`r`n" + '& "' + $scriptPath + '"'
[System.IO.File]::WriteAllText($wrapperPath, $wrapper, (New-Object System.Text.UTF8Encoding($true)))

# 清理已有的同名订阅
foreach ($b in @(Get-WmiObject -Namespace $ns -Class __FilterToConsumerBinding -ErrorAction SilentlyContinue)) {
  if ($b.Filter -like "*CapyZhStartFilter*") { $b.Delete() }
}
foreach ($f in @(Get-WmiObject -Namespace $ns -Class __EventFilter -Filter "Name='CapyZhStartFilter'" -ErrorAction SilentlyContinue)) { $f.Delete() }
foreach ($c in @(Get-WmiObject -Namespace $ns -Class CommandLineEventConsumer -Filter "Name='CapyZhStartConsumer'" -ErrorAction SilentlyContinue)) { $c.Delete() }

$query = "SELECT * FROM Win32_ProcessStartTrace WHERE ProcessName='Capy.exe'"

Set-WmiInstance -Namespace $ns -Class __EventFilter -Arguments @{
  Name = "CapyZhStartFilter"
  EventNamespace = "root/cimv2"
  QueryLanguage = "WQL"
  Query = $query
} | Out-Null

Set-WmiInstance -Namespace $ns -Class CommandLineEventConsumer -Arguments @{
  Name = "CapyZhStartConsumer"
  CommandLineTemplate = 'powershell.exe -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "' + $wrapperPath + '"'
} | Out-Null

$f = Get-WmiObject -Namespace $ns -Class __EventFilter -Filter "Name='CapyZhStartFilter'"
$c = Get-WmiObject -Namespace $ns -Class CommandLineEventConsumer -Filter "Name='CapyZhStartConsumer'"

$binding = ([wmiclass]"root/subscription:__FilterToConsumerBinding").CreateInstance()
$binding.Filter = $f.__PATH
$binding.Consumer = $c.__PATH
$binding.Put()

Write-Host "Capy 启动监听已安装：Capy.exe 启动时会自动检查并补回汉化。"
Write-Host "（WMI 调用包装脚本：$wrapperPath）"
