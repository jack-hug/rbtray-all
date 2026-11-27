# 启动 RBTray 的两份实例（普通 + 管理员）
# 请双击上一级的 start-rbtray.cmd，不要直接运行本文件。
# 本文件在 scripts\ 子目录里，程序目录由 -BaseDir 传入（没传则取上一级）。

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

if (-not (Test-Path $exe)) {
    Write-Host "找不到 $exe" -ForegroundColor Red
    exit 1
}

function Get-MyInstances {
    # 注意：普通权限进程读不到"管理员实例"的 Path（返回 $null），
    # 所以这里按进程名统计，不能按路径过滤，否则会漏掉管理员那份。
    @(Get-Process RBTray)
}

$mine = Get-MyInstances
if ($mine.Count -ge 2) {
    Write-Host '两份实例已经在运行。' -ForegroundColor Yellow
    exit 0
}

$tasks = @('RBTray Normal', 'RBTray Elevated')
$useTasks = $false
foreach ($t in $tasks) {
    $task = Get-ScheduledTask -TaskName $t
    if ($task -and ($task.Actions | Where-Object { $_.Execute -eq $exe })) { $useTasks = $true }
}

if ($useTasks) {
    Write-Host '通过计划任务启动（管理员那份不会弹 UAC）...'
    foreach ($t in $tasks) {
        $task = Get-ScheduledTask -TaskName $t
        # 任务状态可能滞后于进程的实际状态，先清掉"假运行"再启动
        if ($task.State -eq 'Running') {
            Stop-ScheduledTask -TaskName $t
            Start-Sleep -Milliseconds 500
        }
        Start-ScheduledTask -TaskName $t
    }
} else {
    Write-Host '未找到指向本目录的计划任务，改为直接启动（管理员那份会弹一次 UAC）...' -ForegroundColor Yellow
    Start-Process -FilePath $exe -ArgumentList '--instance=normal' -WorkingDirectory $dir
    Start-Sleep -Milliseconds 600
    Start-Process -FilePath $exe -ArgumentList '--instance=hi' -WorkingDirectory $dir -Verb RunAs
}

# 最多等 6 秒，确认两份都起来了
for ($i = 0; $i -lt 12; $i++) {
    Start-Sleep -Milliseconds 500
    if ((Get-MyInstances).Count -ge 2) { break }
}

Write-Host ''
Write-Host '当前实例：'
Get-MyInstances | Select-Object Id, @{ n = 'MemoryMB'; e = { [math]::Round($_.WorkingSet64 / 1MB, 1) } } | Format-Table -AutoSize

$n = (Get-MyInstances).Count
if ($n -ge 2) {
    Write-Host '完成（普通 + 管理员两份）。' -ForegroundColor Green
} else {
    Write-Host "只有 $n 份在运行。若管理员那份没起来，请双击 install-autostart.cmd 重建任务。" -ForegroundColor Yellow
}
