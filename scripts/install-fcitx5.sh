#!/usr/bin/env bash
# 复现本机 fcitx5 配置：profile / conf / 用户词库 / 环境变量 / 自启动。
set -euo pipefail
. "$(dirname "$0")/lib/common.sh"

SRC="$CONFIG/fcitx5"
DRY_RUN=0
[ "${1:-}" = "--dry-run" ] && DRY_RUN=1

[ "$(id -u)" -ne 0 ] || die "请以桌面用户运行（不要 sudo）：配置写在 ~/.config 下"
require_x11
[ -f "$SRC/profile" ] || die "缺少 $SRC/profile"

log "备份并写入 fcitx5 配置"
if [ "$DRY_RUN" -eq 0 ] && [ -d "$HOME/.config/fcitx5" ]; then
  bak="$HOME/.config/fcitx5.bak.$(date +%Y%m%d-%H%M%S)"
  cp -a "$HOME/.config/fcitx5" "$bak"
  ok "旧配置备份到 $bak"
fi
run install -d "$HOME/.config/fcitx5/conf"
run install -m644 "$SRC/profile" "$HOME/.config/fcitx5/profile"
shopt -s nullglob
for f in "$SRC"/conf/*.conf; do
  run install -m644 "$f" "$HOME/.config/fcitx5/conf/$(basename "$f")"
done
shopt -u nullglob

if [ -f "$SRC/userdata/pinyin/user.dict" ]; then
  log "恢复拼音用户词库"
  run install -d "$HOME/.local/share/fcitx5/pinyin"
  run install -m644 "$SRC/userdata/pinyin/user.dict" \
    "$HOME/.local/share/fcitx5/pinyin/user.dict"
fi

log "写入输入法环境变量"
if [ "$DRY_RUN" -eq 0 ]; then
  if [ ! -f /etc/environment.fruit-shell.bak ]; then
    sudo cp -a /etc/environment /etc/environment.fruit-shell.bak 2>/dev/null || true
  fi
  for kv in GTK_IM_MODULE=fcitx QT_IM_MODULE=fcitx XMODIFIERS=@im=fcitx SDL_IM_MODULE=fcitx; do
    k=${kv%%=*}; v=${kv#*=}
    if grep -qE "^[[:space:]]*${k}=" /etc/environment; then
      sudo sed -i -E "s|^[[:space:]]*${k}=.*|${k}=${v}|" /etc/environment
    else
      echo "$kv" | sudo tee -a /etc/environment >/dev/null
    fi
  done
fi
run install -d "$HOME/.config/environment.d"
run install -m644 "$SRC/environment.conf" "$HOME/.config/environment.d/90-fcitx5.conf"

log "设置 im-config 默认输入法"
if command -v im-config >/dev/null 2>&1; then
  run im-config -n fcitx5 >/dev/null 2>&1 || warn "im-config -n fcitx5 失败（可忽略，环境变量已写入）"
fi

log "写入 fcitx5 登录自启动"
cat > "$HOME/.config/autostart/org.fcitx.Fcitx5.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=Fcitx 5
Comment=Start Input Method
Exec=fcitx5 -d --replace
Icon=fcitx
Terminal=false
Categories=System;
X-GNOME-Autostart-Phase=Applications
X-GNOME-Autostart-Notify=true
X-GNOME-AutoRestart=true
X-KDE-autostart-after=panel
EOF

if [ "$DRY_RUN" -eq 0 ]; then
  log "重启 fcitx5 并验证"
  pkill -x fcitx5 2>/dev/null || true
  sleep 1
  fcitx5 -d --replace >"$HOME/.cache/fruit-shell-fcitx5.log" 2>&1 || true
  sleep 3
  fcitx5-remote -o >/dev/null 2>&1 || true
  sleep 1
  name="$(fcitx5-remote -n 2>/dev/null || true)"
  if [ "$name" = "pinyin" ]; then
    ok "当前输入法：pinyin"
  elif pgrep -x fcitx5 >/dev/null; then
    ok "fcitx5 已启动；聚焦输入框后 fcitx5-remote -n 会显示 pinyin"
  else
    warn "fcitx5 没有运行；看 ~/.cache/fruit-shell-fcitx5.log 或运行 fcitx5 -d"
  fi
fi

ok "输入法配置完成"
