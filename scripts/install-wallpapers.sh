#!/usr/bin/env bash
# 安装项目自带的自由壁纸（MIT，Blender 渲染），不包含任何 Apple 壁纸。
# 默认两张 + 玫红/橄榄两套备用，共六张。
set -euo pipefail
. "$(dirname "$0")/lib/common.sh"

DEST=/usr/share/backgrounds/legacy-fruit-shell
WALLPAPERS=(
  legacy-day.jpg
  legacy-night.jpg
  legacy-rose-day.jpg
  legacy-rose-night.jpg
  legacy-olive-day.jpg
  legacy-olive-night.jpg
)
DRY_RUN=0
[ "${1:-}" = "--dry-run" ] && DRY_RUN=1

[ "$(id -u)" -eq 0 ] || die "请用 sudo 运行：$0"
for f in "${WALLPAPERS[@]}"; do
  need_file "$REPO_DIR/assets/wallpapers/$f"
done

log "安装自由壁纸（默认 2 张 + 玫红/橄榄备用 4 张）-> $DEST"
run install -d "$DEST"
if [ "$DRY_RUN" -eq 0 ]; then
  for f in "${WALLPAPERS[@]}"; do
    install -m644 "$REPO_DIR/assets/wallpapers/$f" "$DEST/$f"
  done
fi
ok "壁纸安装完成"
