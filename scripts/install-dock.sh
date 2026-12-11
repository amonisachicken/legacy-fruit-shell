#!/usr/bin/env bash
# 安装 Plank Dock（Fruit 主题）+ 可选 Podium 启动台。
# 以桌面用户运行（不要 sudo）；系统主题由 install-themes.sh 负责。
set -euo pipefail
. "$(dirname "$0")/lib/common.sh"

DRY_RUN=0
[ "${1:-}" = "--dry-run" ] && DRY_RUN=1
[ "$(id -u)" -ne 0 ] || die "请以桌面用户运行（不要 sudo）：Dock 配置写在 ~/.config 下"
require_x11
export XDG_CURRENT_DESKTOP="${XDG_CURRENT_DESKTOP:-XFCE}"
export XDG_SESSION_TYPE=x11

PODIUM_URL="https://github.com/amonisachicken/podium-x11/releases/download/v0.1.0/podium-x11-x86_64-linux.tar.gz"
PODIUM_SHA="cd345a765a7b82c82ed773ca77691c062be27ecfb2ce8126318e1af064edcd3f"
PODIUM_CACHE="${XDG_CACHE_HOME:-$HOME/.cache}/legacy-fruit-shell"
PODIUM_TAR="$PODIUM_CACHE/podium-x11-x86_64-linux.tar.gz"
HAVE_PODIUM=0

install_podium() {
  [ "$(uname -m)" = "x86_64" ] || { warn "Podium 预编译包仅 x86_64，跳过启动台"; return 0; }
  command -v curl >/dev/null 2>&1 || { warn "缺少 curl，跳过 Podium"; return 0; }
  if [ "$DRY_RUN" -eq 1 ]; then
    echo "    [dry-run] 下载并安装 Podium"
    HAVE_PODIUM=1
    return 0
  fi
  install -d "$PODIUM_CACHE"
  if ! printf '%s  %s\n' "$PODIUM_SHA" "$PODIUM_TAR" | sha256sum -c --status 2>/dev/null; then
    log "下载 Podium X11（可选）"
    if ! curl -fsSL --retry 2 --connect-timeout 15 -o "$PODIUM_TAR.part" "$PODIUM_URL"; then
      warn "Podium 下载失败，跳过启动台（Dock 仍可用）"
      rm -f "$PODIUM_TAR.part"
      return 0
    fi
    printf '%s  %s\n' "$PODIUM_SHA" "$PODIUM_TAR.part" | sha256sum -c --status || {
      warn "Podium 校验失败，跳过启动台"
      rm -f "$PODIUM_TAR.part"
      return 0
    }
    mv "$PODIUM_TAR.part" "$PODIUM_TAR"
  fi

  log "安装 Podium X11（用户级）"
  tmp="$(mktemp -d)"
  trap 'rm -rf "$tmp"' EXIT
  tar -xzf "$PODIUM_TAR" -C "$tmp"
  install -Dm755 "$tmp/podium-x11" "$HOME/.local/bin/podium-x11"
  install -d "$HOME/.local/share/applications" "$HOME/.local/share/metainfo" \
    "$HOME/.local/share/icons/hicolor"
  cp -a "$tmp/hicolor/." "$HOME/.local/share/icons/hicolor/"
  install -m644 "$tmp/dev.podium.PodiumX11.desktop" \
    "$HOME/.local/share/applications/dev.podium.PodiumX11.desktop"
  install -m644 "$tmp/dev.podium.PodiumX11.metainfo.xml" \
    "$HOME/.local/share/metainfo/dev.podium.PodiumX11.metainfo.xml"
  sed -i "s|^Exec=podium-x11|Exec=$HOME/.local/bin/podium-x11|" \
    "$HOME/.local/share/applications/dev.podium.PodiumX11.desktop"
  rm -rf "$tmp"
  trap - EXIT
  gtk-update-icon-cache -f -t "$HOME/.local/share/icons/hicolor" >/dev/null 2>&1 || true
  update-desktop-database "$HOME/.local/share/applications" >/dev/null 2>&1 || true
  HAVE_PODIUM=1
}

install_podium

log "确认 Plank Reloaded"
if [ "$DRY_RUN" -eq 1 ]; then
  bash "$(dirname "$0")/install-plank-reloaded.sh" --dry-run
else
  bash "$(dirname "$0")/install-plank-reloaded.sh"
fi

log "安装 Fruit Plank 主题"
for t in Fruit-Light Fruit-Dark; do
  install -Dm644 "$CONFIG/plank/themes/$t/dock.theme" \
    "$HOME/.local/share/plank/themes/$t/dock.theme"
done

log "写入带 StartupWMClass 的 Thunar 启动器与图标"
for size in 48 64 128 256; do
  install -Dm644 "$CONFIG/icons/fruit-thunar-$size.png" \
    "$HOME/.local/share/icons/hicolor/${size}x${size}/apps/fruit-thunar.png"
  install -Dm644 "$CONFIG/icons/fruit-settings-$size.png" \
    "$HOME/.local/share/icons/hicolor/${size}x${size}/apps/fruit-settings.png"
  # 系统 desktop 的 Icon=org.xfce.settings.manager 也覆盖掉，避免运行窗口/旧缓存回退。
  install -Dm644 "$CONFIG/icons/fruit-settings-$size.png" \
    "$HOME/.local/share/icons/hicolor/${size}x${size}/apps/org.xfce.settings.manager.png"
done
rm -f "$HOME/.local/share/icons/hicolor/scalable/apps/fruit-thunar.svg" 2>/dev/null || true
gtk-update-icon-cache -f -t "$HOME/.local/share/icons/hicolor" >/dev/null 2>&1 || true
install -Dm644 "$CONFIG/applications/thunar.desktop" \
  "$HOME/.local/share/applications/thunar.desktop"
install -Dm644 "$CONFIG/applications/xfce-settings-manager.desktop" \
  "$HOME/.local/share/applications/xfce-settings-manager.desktop"

# WhiteSur's preferences/32/org.xfce.settings.manager.svg is a slider icon while
# apps/scalable is a gear. Override both theme paths with the gear so the dock,
# running window, app menu and settings window all use the same icon.
for theme in WhiteSur WhiteSur-light WhiteSur-dark; do
  install -Dm644 "$CONFIG/icons/org.xfce.settings.manager.svg" \
    "$HOME/.local/share/icons/$theme/preferences/32/org.xfce.settings.manager.svg"
  install -Dm644 "$CONFIG/icons/org.xfce.settings.manager.svg" \
    "$HOME/.local/share/icons/$theme/apps/scalable/org.xfce.settings.manager.svg"
done

log "写入回收站启动器"
cat > "$HOME/.local/share/applications/fruit-trash.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=Trash
Name[zh_CN]=回收站
Comment=Open the trash
Exec=thunar trash:///
Icon=user-trash
Terminal=false
Categories=Utility;FileManager;
EOF
update-desktop-database "$HOME/.local/share/applications" >/dev/null 2>&1 || true

log "写入 Plank dock 项与设置"
LAUNCHERS="$HOME/.config/plank/dock1/launchers"
run install -d "$LAUNCHERS"
run rm -f "$LAUNCHERS"/*.dockitem 2>/dev/null || true
DOCK_ITEMS=()
dock_item() { # filename target-desktop
  printf '[PlankDockItemPreferences]\nLauncher=file://%s\n' "$2" > "$LAUNCHERS/$1"
}
add_item() { # name target
  dock_item "$1.dockitem" "$2"
  DOCK_ITEMS+=("$1.dockitem")
}

add_item thunar "$HOME/.local/share/applications/thunar.desktop"
[ "$HAVE_PODIUM" -eq 1 ] && add_item podium-x11 "$HOME/.local/share/applications/dev.podium.PodiumX11.desktop"
for app in firefox thunderbird xfce4-terminal mintinstall xfce4-taskmanager; do
  if [ -f "/usr/share/applications/$app.desktop" ]; then
    add_item "$app" "/usr/share/applications/$app.desktop"
  fi
done
# Use a user-level desktop with a WhiteSur-derived icon and StartupWMClass so
# the pinned and running Settings Manager share one icon.
add_item xfce-settings-manager "$HOME/.local/share/applications/xfce-settings-manager.desktop"
add_item trash "$HOME/.local/share/applications/fruit-trash.desktop"

items=""
for i in "${DOCK_ITEMS[@]}"; do
  items+="${items:+,}'$i'"
done

S="net.launchpad.plank.dock.settings:/net/launchpad/plank/docks/dock1/"
gsettings set "$S" theme 'Fruit-Light'
gsettings set "$S" position 'bottom'
gsettings set "$S" alignment 'center'
gsettings set "$S" icon-size 48
gsettings set "$S" zoom-enabled false
gsettings set "$S" zoom-percent 150
gsettings set "$S" hide-mode 'none'
gsettings set "$S" pinned-only false
gsettings set "$S" current-workspace-only false
gsettings set "$S" lock-items false
gsettings set "$S" tooltips-enabled true
gsettings set "$S" dock-items "[$items]"

log "写入 Plank 登录自启动"
cat > "$HOME/.config/autostart/plank.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=Plank
Comment=macOS-like dock
Exec=plank
OnlyShowIn=XFCE;
X-GNOME-Autostart-Phase=Applications
X-GNOME-Autostart-Delay=2
EOF

if [ "$HAVE_PODIUM" -eq 1 ]; then
  log "写入 Podium 登录自启动"
  cat > "$HOME/.config/autostart/dev.podium.PodiumX11.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=Podium X11
Name[zh_CN]=Podium X11 启动台
Comment=Launchpad-style application launcher for X11
Exec=$HOME/.local/bin/podium-x11 service
Icon=dev.podium.PodiumX11
Terminal=false
NoDisplay=true
X-GNOME-Autostart-enabled=true
EOF
fi

if [ "$DRY_RUN" -eq 0 ]; then
  log "启动 Plank"
  pkill -9 -x plank 2>/dev/null || true
  sleep 1
  nohup plank >"$HOME/.cache/legacy-fruit-plank.log" 2>&1 &
  if [ "$HAVE_PODIUM" -eq 1 ]; then
    pkill -9 -x podium-x11 2>/dev/null || true
    nohup "$HOME/.local/bin/podium-x11" service >"$HOME/.cache/legacy-fruit-podium.log" 2>&1 &
  fi
  sleep 2
  printf '    Plank: '; pgrep -x plank >/dev/null && ok "running" || warn "未启动（看 ~/.cache/legacy-fruit-plank.log）"
  if [ "$HAVE_PODIUM" -eq 1 ]; then
    printf '    Podium: '; pgrep -x podium-x11 >/dev/null && ok "running" || warn "未启动（看 ~/.cache/legacy-fruit-podium.log）"
  fi
fi

ok "Dock 安装完成"
