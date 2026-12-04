#!/usr/bin/env bash
# Antigravity 快捷方式安装脚本
# 用法：把本文件放到 Antigravity 解压目录里（和 antigravity 二进制同目录），然后运行：
#   ./antigravity-shortcut-install.sh
# 也可以指定解压目录：
#   ./antigravity-shortcut-install.sh /opt/tools/Antigravity-x64
# 作用：创建 ~/.local/share/applications/antigravity.desktop，并从官网下载官方图标
#       到 ~/.local/share/icons/antigravity-icon__full-color.svg，写进 Icon= 行。
# 创建后在 Activities 里搜 Antigravity，右键 Add to Favorites 即可固定到启动栏。
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
INSTALL_DIR="${1:-$SCRIPT_DIR}"
BIN="$INSTALL_DIR/antigravity"

if [ ! -f "$BIN" ]; then
  echo "错误：在 $INSTALL_DIR 下找不到 antigravity 二进制" >&2
  echo "请把本脚本放到 Antigravity 解压目录里再运行，或把解压目录作为参数传入" >&2
  exit 1
fi

if [ ! -x "$BIN" ]; then
  chmod +x "$BIN"
fi

# 下载官方图标（全彩 SVG，来自 antigravity.google）
ICON_DIR="$HOME/.local/share/icons"
ICON_FILE="$ICON_DIR/antigravity-icon__full-color.svg"
ICON_URL="https://antigravity.google/assets/image/brand/antigravity-icon__full-color.svg"
ICON_LINE=""
mkdir -p "$ICON_DIR"
if curl -fsSL -o "$ICON_FILE" "$ICON_URL"; then
  if grep -q "<svg" "$ICON_FILE" 2>/dev/null; then
    ICON_LINE="Icon=$ICON_FILE"
    echo "图标已下载：$ICON_FILE"
  else
    echo "警告：下载的文件不是有效 SVG，已删除，快捷方式将没有图标" >&2
    rm -f "$ICON_FILE"
  fi
else
  echo "警告：图标下载失败，快捷方式将没有图标，请检查网络后重新运行本脚本" >&2
fi

DESKTOP_DIR="$HOME/.local/share/applications"
mkdir -p "$DESKTOP_DIR"
DESKTOP_FILE="$DESKTOP_DIR/antigravity.desktop"

cat > "$DESKTOP_FILE" <<EOF
[Desktop Entry]
Version=1.0
Type=Application
Name=Antigravity
Comment=Google Antigravity
$ICON_LINE
Exec=$BIN %U
Terminal=false
Categories=Development;IDE;
StartupWMClass=Antigravity
MimeType=x-scheme-handler/antigravity;
EOF

chmod +x "$DESKTOP_FILE"

if command -v update-desktop-database >/dev/null 2>&1; then
  update-desktop-database "$DESKTOP_DIR" || true
fi

if command -v xdg-mime >/dev/null 2>&1; then
  xdg-mime default antigravity.desktop x-scheme-handler/antigravity || true
fi

echo "已创建：$DESKTOP_FILE"
echo "启动方式：$BIN"
if [ -n "$ICON_LINE" ]; then
  echo "图标：$ICON_FILE"
fi
echo "下一步：在 Activities 里搜 Antigravity，右键 Add to Favorites 固定到启动栏。"
echo "注意：已固定在启动栏的旧快捷方式要先取消固定、再重新固定，图标才会刷新。"
