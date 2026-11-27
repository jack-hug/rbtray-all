# 停止 RBTray 的两份实例（普通 + 管理员）
# 请双击上一级的 stop-rbtray.cmd，不要直接运行本文件。
# 管理员那份普通权限杀不掉进程，只能先通过计划任务接口停止它。

param([string]$BaseDir = '')

$ErrorActionPreference = 'SilentlyContinue'

if ($BaseDir) {
    $dir = [System.IO.Path]::GetFullPath($BaseDir).TrimEnd('\')
} elseif ($PSScriptRoot) {
    $dir = Split-Path -Parent $PSScriptRoot
} else {
    $dir = (Get-Location).Path
}
$exe = Join-Path $dir 'RBTray.exe'

foreach ($t in @('RBTray Normal', 'RBTray Elevated')) {
    if (Get-ScheduledTask -TaskName $t) { Stop-ScheduledTask -TaskName $t }
}
Start-Sleep -Milliseconds 700

# 注意：普通权限读不到管理员进程的 Path，所以这里按进程名处理。
Get-Process RBTray | Stop-Process -Force
Start-Sleep -Milliseconds 700

$left = @(Get-Process RBTray).Count
if ($left -eq 0) {
    Write-Host '已全部停止。' -ForegroundColor Green
} else {
    Write-Host "还剩 $left 个进程，可能不是用计划任务启动的，请用管理员权限关闭。" -ForegroundColor Yellow
}
