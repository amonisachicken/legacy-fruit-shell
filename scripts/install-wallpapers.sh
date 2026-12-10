#!/usr/bin/env bash
# 安装项目自带的自由壁纸（MIT，渐变），不包含任何 Apple 壁纸。
set -euo pipefail
. "$(dirname "$0")/lib/common.sh"

DEST=/usr/share/backgrounds/legacy-fruit-shell
SRC="$REPO_DIR/assets/wallpapers/legacy-day.jpg"
DRY_RUN=0
[ "${1:-}" = "--dry-run" ] && DRY_RUN=1

[ "$(id -u)" -eq 0 ] || die "请用 sudo 运行：$0"
need_file "$SRC"

log "安装自由壁纸 -> $DEST/legacy-day.jpg"
run install -d "$DEST"
if [ "$DRY_RUN" -eq 0 ]; then
  install -m644 "$SRC" "$DEST/legacy-day.jpg"
fi
ok "壁纸安装完成"
