#!/usr/bin/env bash
# 编译并安装 Fruit 主题切换面板插件（XFCE4 panel plugin）。
set -euo pipefail
. "$(dirname "$0")/lib/common.sh"

DRY_RUN=0
[ "${1:-}" = "--dry-run" ] && DRY_RUN=1

[ "$(id -u)" -ne 0 ] || die "请以桌面用户运行（不要 sudo）；脚本内部会调用 sudo"
need_cmd gcc
need_cmd pkg-config
need_cmd zenity
pkg-config --exists libxfce4panel-2.0 || die "缺少 libxfce4panel-2.0-dev；先运行 install-apps.sh"
pkg-config --exists gtk+-3.0 || die "缺少 libgtk-3-dev"

SRC="$REPO_DIR/panel-plugin/src/fruit-theme-toggle.c"
DESKTOP="$REPO_DIR/panel-plugin/fruit-theme-toggle.desktop"
BUILD="$REPO_DIR/panel-plugin/build"
LIB="$BUILD/libfruit-theme-toggle.so"
[ -f "$SRC" ] || die "缺少 $SRC"
[ -f "$DESKTOP" ] || die "缺少 $DESKTOP"

log "编译面板插件"
mkdir -p "$BUILD"
if [ "$DRY_RUN" -eq 1 ]; then
  printf '    [dry-run] gcc ... -o %s\n' "$LIB"
else
  gcc -O2 -fPIC -shared -Wall -Wno-deprecated-declarations \
    -o "$LIB" "$SRC" \
    $(pkg-config --cflags --libs libxfce4panel-2.0)
fi

PLUGIN_DIR="$(pkg-config --variable=libdir libxfce4panel-2.0)/xfce4/panel/plugins"
DESKTOP_DIR=/usr/share/xfce4/panel/plugins
log "安装到 $PLUGIN_DIR"
if [ "$DRY_RUN" -eq 1 ]; then
  printf '    [dry-run] install %s -> %s/libfruit-theme-toggle.so\n' "$LIB" "$PLUGIN_DIR"
  printf '    [dry-run] install %s -> %s/fruit-theme-toggle.desktop\n' "$DESKTOP" "$DESKTOP_DIR"
else
  sudo install -Dm755 "$LIB" "$PLUGIN_DIR/libfruit-theme-toggle.so"
  sudo install -Dm644 "$DESKTOP" "$DESKTOP_DIR/fruit-theme-toggle.desktop"
fi

mkdir -p "$HOME/.config/fruit-shell"
printf '%s\n' "$REPO_DIR/scripts/theme-ctl.sh" > "$HOME/.config/fruit-shell/theme-ctl.path"

ok "面板插件已安装（plugin-29: fruit-theme-toggle）"
