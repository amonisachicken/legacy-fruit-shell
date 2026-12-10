#!/usr/bin/env bash
# 面板主题切换部件的后端：
#   theme-ctl.sh toggle                 左键：浅色/深色切换
#   theme-ctl.sh dark-wallpaper on|off  右键菜单：是否启用深色壁纸
#   theme-ctl.sh set-wallpaper PATH     右键菜单：选择深色壁纸
#   theme-ctl.sh status                 调试
set -euo pipefail
. "$(dirname "$0")/lib/common.sh"

CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/fruit-shell"
CONF="$CONFIG_DIR/dark-wallpaper.conf"
LIGHT="/usr/share/backgrounds/legacy-fruit-shell/legacy-day.jpg"
DARK="/usr/share/backgrounds/legacy-fruit-shell/legacy-night.jpg"

ENABLED=1
WALLPAPER="$DARK"
if [ -f "$CONF" ]; then
  . "$CONF"
fi

save() {
  mkdir -p "$CONFIG_DIR"
  printf 'ENABLED=%s\nWALLPAPER=%q\n' "$ENABLED" "$WALLPAPER" > "$CONF"
}

current_mode() {
  local theme
  theme="$(xfconf-query -c xsettings -p /Net/ThemeName 2>/dev/null || true)"
  case "$theme" in
    *Dark*) printf dark ;;
    *)      printf light ;;
  esac
}

apply_wallpaper() {
  local mode path prop
  mode="$(current_mode)"
  if [ "$mode" = dark ] && [ "$ENABLED" = 1 ] && [ -n "$WALLPAPER" ] && [ -f "$WALLPAPER" ]; then
    path="$WALLPAPER"
  else
    path="$LIGHT"
  fi
  [ -f "$path" ] || path="$LIGHT"
  while IFS= read -r prop; do
    xfconf-query -c xfce4-desktop -p "$prop" -s "$path" >/dev/null 2>&1 || true
    xfconf-query -c xfce4-desktop -p "${prop%/last-image}/image-style" -s 5 >/dev/null 2>&1 || true
  done < <(xfconf-query -c xfce4-desktop -l 2>/dev/null | grep '/last-image$' || true)
}

case "${1:-}" in
  toggle)
    exec "$REPO_DIR/scripts/toggle-theme.sh"
    ;;
  dark-wallpaper)
    case "${2:-}" in
      on|1|true)  ENABLED=1 ;;
      off|0|false) ENABLED=0 ;;
      *) die "用法：theme-ctl.sh dark-wallpaper on|off" ;;
    esac
    save
    apply_wallpaper
    ;;
  set-wallpaper)
    [ -n "${2:-}" ] || die "用法：theme-ctl.sh set-wallpaper PATH"
    [ -f "$2" ] || die "壁纸不存在：$2"
    WALLPAPER="$(readlink -f "$2")"
    ENABLED=1
    save
    apply_wallpaper
    ;;
  status)
    printf 'mode=%s\nenabled=%s\nwallpaper=%s\n' "$(current_mode)" "$ENABLED" "$WALLPAPER"
    ;;
  *)
    die "用法：theme-ctl.sh toggle|dark-wallpaper on|off|set-wallpaper PATH|status"
    ;;
esac
