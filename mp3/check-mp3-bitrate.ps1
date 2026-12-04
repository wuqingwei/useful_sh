#Requires -Version 5.1
# check-mp3-bitrate.ps1 — 查一批 MP3 的真实码率（Windows 版）
# 用法：在放 MP3 的文件夹里右键 -> 在终端中打开，运行：
#   .\check-mp3-bitrate.ps1
#   .\check-mp3-bitrate.ps1 -Dir "D:\Music"
# 依赖：ffprobe.exe（ffmpeg 官网下载后把 bin 目录加进 PATH，或把 ffprobe.exe 放到本目录）。
param([string]$Dir = ".")
if (-not (Get-Command ffprobe -ErrorAction SilentlyContinue)) {
    Write-Host "没找到 ffprobe，请先装 ffmpeg（https://ffmpeg.org/download.html），或把 ffprobe.exe 放到这个文件夹。"
    exit 1
}
$files = Get-ChildItem -Path $Dir -Filter *.mp3 -File
Write-Host ("目录：{0}，共 {1} 首" -f (Resolve-Path $Dir), $files.Count)
$low = 0; $mid = 0; $high = 0
foreach ($f in $files) {
    $probe = ffprobe -v error -select_streams a:0 -show_entries stream=bit_rate,sample_rate -show_entries format=duration -of csv=p=0 "$($f.FullName)" 2>$null
    $parts = $probe -split ','
    $kbps = if ($parts[0] -and $parts[0] -ne 'N/A') { [int]([int]$parts[0] / 1000) } else { 0 }
    $sr = $parts[1]
    $secs = if ($parts[2]) { [int][double]$parts[2] } else { 0 }
    $tag = ""
    if ($kbps -lt 160) { $tag = "  <-- 偏低，YouTube 源常见 128k"; $low++ }
    elseif ($kbps -lt 256) { $tag = "  <-- YouTube 天花板约 160k"; $mid++ }
    else { $tag = "  <-- 高码率"; $high++ }
    Write-Host ("{0,6}k  {1,7}Hz  {2,5}s  {3}{4}" -f $kbps, $sr, $secs, $f.Name, $tag)
}
Write-Host "------------------------------------------------------------"
Write-Host ("共 {0} 首：低于 160k 的 {1} 首，160-255k 的 {2} 首，256k+ 的 {3} 首" -f $files.Count, $low, $mid, $high)
Write-Host "判断：YouTube 下载的 MP3 最高只有约 160k；标 320k 但实测 128k/160k 的，就是源头低码率再转出来的，音质不会更好。"
