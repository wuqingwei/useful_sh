#!/usr/bin/env bash
# check-mp3-bitrate.sh — 查一批 MP3 的真实码率（不是文件名写的码率）
# 用法：把脚本和 MP3 放在同一目录，或传目录：
#   ./check-mp3-bitrate.sh [目录，默认当前目录]
# 依赖：ffprobe（ffmpeg 自带）。Ubuntu: sudo apt install ffmpeg；Windows 可用同目录的 .ps1 版。
set -u
DIR="${1:-.}"
if ! command -v ffprobe >/dev/null 2>&1; then
  echo "没找到 ffprobe，请先装 ffmpeg。"
  exit 1
fi
echo "目录：$DIR"
printf "%-8s %-10s %-8s %s\n" "码率" "采样率" "时长" "文件"
echo "------------------------------------------------------------"
low=0; mid=0; high=0; total=0
shopt -s nullglob
for f in "$DIR"/*.mp3 "$DIR"/*.MP3; do
  [ -e "$f" ] || continue
  total=$((total+1))
  info=$(ffprobe -v error -select_streams a:0 \
    -show_entries stream=bit_rate,sample_rate,codec_name \
    -show_entries format=duration \
    -of default=noprint_wrappers=1:nokey=1 "$f" 2>/dev/null)
  br=$(echo "$info" | sed -n '3p')   # ffprobe 顺序：codec_name / sample_rate / bit_rate / duration
  sr=$(echo "$info" | sed -n '2p')
  dur=$(echo "$info" | sed -n '4p')
  kbps="?"
  if [ -n "$br" ] && [ "$br" != "N/A" ]; then kbps=$((br/1000)); fi
  secs="?"
  if [ -n "$dur" ] && [ "$dur" != "N/A" ]; then secs=$(printf "%.0f" "$dur"); fi
  tag=""
  if [ "$kbps" != "?" ]; then
    if [ "$kbps" -lt 160 ]; then tag="  <-- 偏低，YouTube 源常见 128k"; low=$((low+1));
    elif [ "$kbps" -lt 256 ]; then tag="  <-- YouTube 天花板约 160k"; mid=$((mid+1));
    else tag="  <-- 高码率"; high=$((high+1)); fi
  fi
  printf "%-8s %-10s %-8s %s%s\n" "${kbps}k" "${sr}Hz" "${secs}s" "$(basename "$f")" "$tag"
done
echo "------------------------------------------------------------"
echo "共 $total 首：低于 160k 的 $low 首，160-255k 的 $mid 首，256k+ 的 $high 首"
echo "判断：YouTube 下载的 MP3 最高只有约 160k；标 320k 但实测 128k/160k 的，就是源头低码率再转出来的，音质不会更好。"
