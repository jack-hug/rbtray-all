# ============================================================
#  RBTray 开机自启安装（换电脑 / 换目录后运行一次即可）
#
#  用法：双击上一级的 install-autostart.cmd（推荐，会弹一次 UAC）
#
#  说明：管理员那份实例需要"最高权限"标记，注册这种任务必须提权，
#        所以会弹一次 UAC。装好之后开机启动不会再弹。
#        如果当前不是管理员，本脚本会自动请求提权并重启自己。
# ============================================================

param([string]$BaseDir = '')

$ErrorActionPreference = 'Stop'

if ($BaseDir) {
    $dir = [System.IO.Path]::GetFullPath($BaseDir).TrimEnd('\')
} elseif ($PSScriptRoot) {
    $dir = Split-Path -Parent $PSScriptRoot
} else {
    $dir = (Get-Location).Path
}
$exe = Join-Path $dir 'RBTray.exe'
$me  = "$env:USERDOMAIN\$env:USERNAME"

if (-not (Test-Path $exe)) {
    Write-Host "找不到 $exe" -ForegroundColor Red
    exit 1
}

# ---- 自动提权（提权后要重新传一次 -BaseDir，否则工作目录会变成 system32）----
$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(
    [Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
    Write-Host '需要管理员权限，正在请求提权（请在弹出的 UAC 窗口点"是"）...' -ForegroundColor Yellow
    $argLine = '-NoProfile -ExecutionPolicy Bypass -File "' + $PSCommandPath + '" -BaseDir "' + $dir + '"'
    Start-Process -FilePath 'powershell.exe' -Verb RunAs -ArgumentList $argLine
    exit 0
}

$trigger  = New-ScheduledTaskTrigger -AtLogOn -User $me
$settings = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -ExecutionTimeLimit ([TimeSpan]::Zero)

$targets = @(
    @{ Name = 'RBTray Normal';   Arg = '--instance=normal'; Level = 'Limited' },
    @{ Name = 'RBTray Elevated'; Arg = '--instance=hi';     Level = 'Highest' }
)

foreach ($t in $targets) {
    $action    = New-ScheduledTaskAction -Execute $exe -Argument $t.Arg -WorkingDirectory $dir
    $principal = New-ScheduledTaskPrincipal -UserId $me -LogonType Interactive -RunLevel $t.Level
    Register-ScheduledTask -TaskName $t.Name -Action $action -Trigger $trigger `
        -Principal $principal -Settings $settings -Force | Out-Null
    Write-Host ("已注册任务: {0}  ({1})  -> {2} {3}" -f $t.Name, $t.Level, $exe, $t.Arg)
}

Write-Host ""
Write-Host "完成。下次登录会自动启动两份实例。" -ForegroundColor Green
Write-Host "想立刻测试：双击同目录下的 start-rbtray.cmd" -ForegroundColor Green
