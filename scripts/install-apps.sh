#!/usr/bin/env bash
# 安装 Legacy Fruit Shell 需要的软件包（Debian/Ubuntu/Mint）。
set -euo pipefail
. "$(dirname "$0")/lib/common.sh"

DRY_RUN=0
[ "${1:-}" = "--dry-run" ] && DRY_RUN=1
[ "$(id -u)" -eq 0 ] || die "请用 sudo 运行：$0"

PKGS=(
  plank libplank1 libgtk-4-1
  fcitx5 fcitx5-chinese-addons fcitx5-config-qt
  fcitx5-frontend-gtk3 fcitx5-frontend-gtk4
  fcitx5-module-lua im-config
  fonts-inter fonts-noto-cjk
  xfce4-pulseaudio-plugin xfce4-power-manager xfce4-notifyd
  xfce4-screenshooter xfce4-taskmanager xfce4-terminal
  pavucontrol
  dconf-cli xdotool wmctrl desktop-file-utils hicolor-icon-theme
  libgtk-3-bin rsync zenity
  build-essential pkg-config libxfce4panel-2.0-dev
  curl ca-certificates git
)
OPTIONAL=(
  xfce4-appmenu-plugin appmenu-gtk3-module
  fonts-cascadia-code
  fcitx5-frontend-qt5 fcitx5-frontend-qt6
)

log "apt-get update"
run apt-get update -o Acquire::Retries=3

log "安装核心软件包（${#PKGS[@]} 个）"
if [ "$DRY_RUN" -eq 1 ]; then
  printf '    [dry-run] apt-get install -y --no-install-recommends %s\n' "${PKGS[*]}"
else
  DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends "${PKGS[@]}"
fi

log "安装可选组件"
for p in "${OPTIONAL[@]}"; do
  if [ "$DRY_RUN" -eq 1 ]; then
    echo "    [dry-run] apt-get install -y $p"
  else
    DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends "$p" \
      || warn "可选包 $p 不可用，跳过"
  fi
done

ok "软件包就绪"
