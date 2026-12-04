# 彻底卸载微信输入法 (WeType) - Windows
# 用法: 右键此文件 -> 以管理员身份运行 PowerShell
# 会先把个人词库/设置备份到桌面 WeType-backup-日期, 再卸载并清残留
# 注意: 只删 WeType, 不会动同一 Tencent 目录下的微信等其他软件
#Requires -RunAsAdministrator

$ErrorActionPreference = 'Continue'
Write-Host '=== 开始卸载微信输入法 WeType ===' -ForegroundColor Cyan
Write-Host '如果当前正在用微信输入法, 请先按 Win+空格切换到微软拼音/英文, 再运行本脚本。' -ForegroundColor Yellow

# 1. 备份个人数据(词库/设置), 删完备份还在桌面, 确认不要了再手动删备份
$stamp = Get-Date -Format 'yyyyMMdd-HHmm'
$backupRoot = "$env:USERPROFILE\Desktop\WeType-backup-$stamp"
$dataPaths = @(
    "$env:APPDATA\WeType",
    "$env:LOCALAPPDATA\WeType",
    "$env:APPDATA\Tencent\WeType",
    "$env:LOCALAPPDATA\Tencent\WeType"
)
foreach ($p in $dataPaths) {
    if (Test-Path $p) {
        $dest = Join-Path $backupRoot (Split-Path $p -Leaf)
        # 同名时加父目录区分, 避免 Roaming/Local 互相覆盖
        if (Test-Path $dest) { $dest = Join-Path $backupRoot ((Split-Path (Split-Path $p -Parent) -Leaf) + '-' + (Split-Path $p -Leaf)) }
        New-Item -ItemType Directory -Force -Path (Split-Path $dest -Parent) | Out-Null
        Copy-Item -Recurse -Force $p $dest
        Write-Host "已备份: $p -> $dest"
    }
}
if (Test-Path $backupRoot) { Write-Host "备份位置: $backupRoot" -ForegroundColor Green }

# 2. 结束进程
Write-Host '正在结束 WeType 进程...'
Get-Process -Name 'WeType*' -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
Start-Sleep -Seconds 2

# 3. 正常卸载: 先 winget, 再注册表里的卸载命令, 再自带卸载器
Write-Host '正在尝试正常卸载...'
try { winget uninstall --id Tencent.WeType --silent --accept-source-agreements --accept-package-agreements 2>$null } catch {}
$uninstallKeys = @(
    'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*',
    'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*',
    'HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*'
)
foreach ($key in $uninstallKeys) {
    Get-ItemProperty $key -ErrorAction SilentlyContinue |
        Where-Object { $_.DisplayName -like '*微信输入法*' -or $_.DisplayName -like '*WeType*' } |
        ForEach-Object {
            Write-Host "找到卸载项: $($_.DisplayName), 卸载命令: $($_.UninstallString)"
            if ($_.UninstallString) {
                try { Start-Process cmd.exe -ArgumentList "/c `"$($_.UninstallString)`" /S /silent" -Wait -ErrorAction SilentlyContinue } catch {}
            }
        }
}
foreach ($p in @("$env:ProgramFiles\Tencent\WeType\uninstall.exe", "$env:ProgramFiles\Tencent\WeType\unins000.exe", "${env:ProgramFiles(x86)}\Tencent\WeType\uninstall.exe", "${env:ProgramFiles(x86)}\Tencent\WeType\unins000.exe")) {
    if (Test-Path $p) {
        Write-Host "运行自带卸载器: $p"
        try { Start-Process $p -ArgumentList '/SILENT' -Wait -ErrorAction SilentlyContinue } catch {}
    }
}
Start-Sleep -Seconds 3
Get-Process -Name 'WeType*' -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue

# 4. 删残留文件夹(只删 WeType 子目录, 不删 Tencent 父目录)
Write-Host '正在清理残留文件夹...'
$folders = @(
    "$env:ProgramFiles\Tencent\WeType",
    "${env:ProgramFiles(x86)}\Tencent\WeType",
    "$env:APPDATA\WeType",
    "$env:LOCALAPPDATA\WeType",
    "$env:APPDATA\Tencent\WeType",
    "$env:LOCALAPPDATA\Tencent\WeType",
    "$env:ProgramData\Tencent\WeType",
    "$env:ProgramData\WeType"
)
foreach ($p in $folders) {
    if (Test-Path $p) {
        Remove-Item -Recurse -Force $p -ErrorAction SilentlyContinue
        if (Test-Path $p) { Write-Host "删不掉(可能仍被占用, 重启后重试): $p" -ForegroundColor Yellow }
        else { Write-Host "已删除: $p" }
    }
}

# 5. 删注册表残留
Write-Host '正在清理注册表...'
$regKeys = @(
    'HKCU:\Software\Tencent\WeType',
    'HKLM:\SOFTWARE\Tencent\WeType',
    'HKLM:\SOFTWARE\WOW6432Node\Tencent\WeType'
)
foreach ($k in $regKeys) {
    if (Test-Path $k) {
        Remove-Item -Recurse -Force $k -ErrorAction SilentlyContinue
        Write-Host "已删除注册表: $k"
    }
}
# 开机启动项里带 WeType 的值也清掉
foreach ($runKey in @('HKCU:\Software\Microsoft\Windows\CurrentVersion\Run', 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run')) {
    if (Test-Path $runKey) {
        Get-ItemProperty $runKey -ErrorAction SilentlyContinue | Get-Member -MemberType NoteProperty |
            Where-Object { $_.Name -like '*WeType*' } |
            ForEach-Object { Remove-ItemProperty -Path $runKey -Name $_.Name -ErrorAction SilentlyContinue; Write-Host "已删除启动项: $($_.Name)" }
    }
}

# 6. 删计划任务
Get-ScheduledTask -ErrorAction SilentlyContinue |
    Where-Object { $_.TaskName -like '*WeType*' -or $_.TaskPath -like '*WeType*' } |
    ForEach-Object { Unregister-ScheduledTask -TaskName $_.TaskName -Confirm:$false -ErrorAction SilentlyContinue; Write-Host "已删除计划任务: $($_.TaskName)" }

Write-Host '=== 完成, 请重启电脑 ===' -ForegroundColor Green
Write-Host '重启后验证: 设置 > 时间和语言 > 语言和区域里没有微信输入法; Win+空格切换列表里没有它;'
Write-Host 'C:\Program Files\Tencent\ 下没有 WeType 文件夹; 桌面备份确认不要后可手动删除。'
$reboot = Read-Host '现在重启吗? (Y/N, 默认 N)'
if ($reboot -eq 'Y' -or $reboot -eq 'y') { Restart-Computer }
