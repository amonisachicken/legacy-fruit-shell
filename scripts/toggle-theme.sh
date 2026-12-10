#!/usr/bin/env bash
# 在 EasySur 浅色/深色之间切换（图标、面板一起换；深色壁纸由配置决定）。
set -euo pipefail
. "$(dirname "$0")/lib/common.sh"

CURRENT="$(xfconf-query -c xsettings -p /Net/ThemeName 2>/dev/null || true)"
case "$CURRENT" in
  *Dark*) MODE=light ;;
  *)      MODE=dark ;;
esac
log "切换到 $MODE 模式"

# 主题切换不需要重建面板。只有主题部件/插件列表异常时，才走完整重启修复。
PANEL_HEALTHY=0
PANEL_IDS_VALUE="$(xfconf-query -c xfce4-panel -p /panels/panel-1/plugin-ids 2>/dev/null || true)"
PANEL_29_VALUE="$(xfconf-query -c xfce4-panel -p /plugins/plugin-29 2>/dev/null || true)"
if printf '%s\n' "$PANEL_IDS_VALUE" | grep -qx '29' && [ "$PANEL_29_VALUE" = "fruit-theme-toggle" ]; then
  PANEL_HEALTHY=1
fi

if [ "$PANEL_HEALTHY" -eq 1 ]; then
  log "面板插件列表正常，快速切换（不重启面板）"
  exec "$REPO_DIR/scripts/apply-xfce.sh" --mode "$MODE" --no-restart
else
  log "面板插件列表异常，完整重启修复"
  exec "$REPO_DIR/scripts/apply-xfce.sh" --mode "$MODE"
fi
