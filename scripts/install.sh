#!/usr/bin/env bash
# Legacy Fruit Shell 安装入口（由仓库根目录的 install.sh 调用）。
#
#   ./scripts/install.sh                 # 浅色 + 全部组件
#   ./scripts/install.sh --dark          # 深色
#   ./scripts/install.sh --no-dock --no-fcitx
#   ./scripts/install.sh --dry-run
#
# 以桌面用户运行（不要 sudo）；脚本内部按需调用 sudo。
set -euo pipefail
. "$(dirname "$0")/lib/common.sh"

MODE=light
WITH_APPS=1 WITH_THEMES=1 WITH_WALLPAPERS=1
WITH_DOCK=1 WITH_FCITX=1 WITH_APPLY=1 WITH_PLUGIN=1
DRY_RUN=0
while [ $# -gt 0 ]; do
  case "$1" in
    --light) MODE=light ;;
    --dark) MODE=dark ;;
    --no-apps) WITH_APPS=0 ;;
    --no-themes) WITH_THEMES=0 ;;
    --no-wallpapers) WITH_WALLPAPERS=0 ;;
    --no-dock) WITH_DOCK=0 ;;
    --no-panel-plugin) WITH_PLUGIN=0 ;;
    --no-fcitx) WITH_FCITX=0 ;;
    --no-apply) WITH_APPLY=0 ;;
    --dry-run) DRY_RUN=1 ;;
    -h|--help) sed -n '2,10p' "$0"; exit 0 ;;
    *) die "未知参数：$1" ;;
  esac
  shift
done
export DRY_RUN

[ "$(id -u)" -ne 0 ] || die "请以桌面用户运行（不要 sudo）；脚本内部会调用 sudo"
if [ -z "${DISPLAY:-}" ]; then
  warn "当前 shell 没有 DISPLAY；将跳过 Dock / 输入法 / 外观应用"
  WITH_DOCK=0 WITH_FCITX=0 WITH_APPLY=0
fi

log "检查 sudo"
if ! sudo -n true 2>/dev/null; then
  if [ -t 0 ]; then sudo -v; else die "需要 sudo 权限，但当前没有终端；请在桌面终端里运行"; fi
fi

if [ "$WITH_APPS" -eq 1 ]; then
  args=(); [ "$DRY_RUN" -eq 1 ] && args+=(--dry-run)
  sudo "$REPO_DIR/scripts/install-apps.sh" "${args[@]}"
fi
if [ "$WITH_THEMES" -eq 1 ]; then
  args=(); [ "$DRY_RUN" -eq 1 ] && args+=(--dry-run)
  sudo "$REPO_DIR/scripts/install-themes.sh" "${args[@]}"
fi
if [ "$WITH_WALLPAPERS" -eq 1 ]; then
  args=(); [ "$DRY_RUN" -eq 1 ] && args+=(--dry-run)
  sudo "$REPO_DIR/scripts/install-wallpapers.sh" "${args[@]}"
fi
if [ "$WITH_PLUGIN" -eq 1 ]; then
  args=(); [ "$DRY_RUN" -eq 1 ] && args+=(--dry-run)
  "$REPO_DIR/scripts/install-panel-plugin.sh" "${args[@]}"
fi
if [ "$WITH_DOCK" -eq 1 ]; then
  args=(); [ "$DRY_RUN" -eq 1 ] && args+=(--dry-run)
  "$REPO_DIR/scripts/install-dock.sh" "${args[@]}"
fi
if [ "$WITH_FCITX" -eq 1 ]; then
  args=(); [ "$DRY_RUN" -eq 1 ] && args+=(--dry-run)
  "$REPO_DIR/scripts/install-fcitx5.sh" "${args[@]}"
fi
if [ "$WITH_APPLY" -eq 1 ]; then
  "$REPO_DIR/scripts/apply-xfce.sh" --mode "$MODE"
fi

log "验收"
printf '    主题：%s\n' "$(xfconf-query -c xsettings -p /Net/ThemeName 2>/dev/null || echo '未应用')"
printf '    图标：%s\n' "$(xfconf-query -c xsettings -p /Net/IconThemeName 2>/dev/null || echo '未应用')"
printf '    菜单：%s\n' "$(xfconf-query -c xfce4-panel -p /plugins/plugin-27 2>/dev/null || echo '未应用')"
printf '    主题部件：%s\n' "$(xfconf-query -c xfce4-panel -p /plugins/plugin-29 2>/dev/null || echo '未应用')"
if command -v fcitx5-remote >/dev/null 2>&1; then
  printf '    输入法：%s\n' "$(fcitx5-remote -n 2>/dev/null || echo '未运行')"
fi

ok "完成。注销并重新登录一次，可让 /etc/environment 与所有自启动项完全生效。"
