# useful_sh

常用有用的小脚本合集。每个脚本独立可用，放在各自目录里，用法见下表和脚本头部的注释。

| 脚本 | 平台 | 用途 |
| --- | --- | --- |
| [antigravity/antigravity-shortcut-install.sh](antigravity/antigravity-shortcut-install.sh) | Linux | 给解压版 Google Antigravity 创建启动栏快捷方式，并下载官方图标 |
| [mp3/check-mp3-bitrate.sh](mp3/check-mp3-bitrate.sh) | Linux | 查一批 MP3 的真实码率（不是文件名写的码率） |
| [mp3/check-mp3-bitrate.ps1](mp3/check-mp3-bitrate.ps1) | Windows | 同上，Windows 版 |
| [windows/uninstall-wetype.ps1](windows/uninstall-wetype.ps1) | Windows | 彻底卸载微信输入法 WeType，先备份个人词库/设置再清理 |

## antigravity/antigravity-shortcut-install.sh

给没有安装包、只有解压目录的 Antigravity（Linux）创建桌面快捷方式。

```bash
# 把脚本放到 Antigravity 解压目录里（和 antigravity 二进制同目录），然后运行
chmod +x antigravity-shortcut-install.sh
./antigravity-shortcut-install.sh
# 也可以指定解压目录
./antigravity-shortcut-install.sh /opt/tools/Antigravity-x64
```

做了什么：

- 在 `~/.local/share/applications/antigravity.desktop` 创建快捷方式，`Exec` 指向解压目录里的 `antigravity`
- 从官网下载官方全彩 SVG 图标到 `~/.local/share/icons/antigravity-icon__full-color.svg`，写进 `Icon=` 行（下载失败时只警告，快捷方式照常创建，没有图标）
- 刷新桌面数据库，并把 `antigravity.desktop` 设为 `x-scheme-handler/antigravity` 的默认处理程序

创建后在 Activities 里搜 Antigravity，右键 Add to Favorites 即可固定到启动栏。已固定过的旧快捷方式要先取消固定、再重新固定，图标才会刷新。

## mp3/check-mp3-bitrate.sh / check-mp3-bitrate.ps1

查一批 MP3 的真实码率，判断是不是低码率源转出来的（比如标 320k 实测只有 128k/160k）。

依赖：`ffprobe`（ffmpeg 自带）。Linux：`sudo apt install ffmpeg`；Windows：去 ffmpeg 官网下载后把 `bin` 目录加进 PATH，或把 `ffprobe.exe` 放到脚本所在目录。

```bash
# Linux：把脚本和 MP3 放同一目录，或传目录
./check-mp3-bitrate.sh [目录，默认当前目录]
```

```powershell
# Windows：在放 MP3 的文件夹里右键 -> 在终端中打开，运行
.\check-mp3-bitrate.ps1
.\check-mp3-bitrate.ps1 -Dir "D:\Music"
```

判断标准：YouTube 下载的 MP3 最高只有约 160k；标 320k 但实测 128k/160k 的，就是源头低码率再转出来的，音质不会更好。

## windows/uninstall-wetype.ps1

彻底卸载微信输入法 WeType（Windows）。

```powershell
# 右键此文件 -> 以管理员身份运行 PowerShell
```

做了什么：

1. 先把个人词库/设置备份到桌面 `WeType-backup-日期`，删完备份还在，确认不要了再手动删
2. 结束 WeType 进程，依次用 winget、注册表卸载命令、自带卸载器卸载
3. 只删 WeType 的残留文件夹和注册表项，不删同一 Tencent 目录下的微信等其他软件
4. 清理开机启动项和计划任务里带 WeType 的项

完成后按提示重启电脑验证：设置 > 时间和语言 > 语言和区域里没有微信输入法，Win+空格切换列表里没有它，`C:\Program Files\Tencent\` 下没有 WeType 文件夹。

## 许可证

MIT，见 [LICENSE](LICENSE)。
