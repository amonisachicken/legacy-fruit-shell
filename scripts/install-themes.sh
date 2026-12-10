#!/usr/bin/env bash
# 安装 EasySur-XFCE（MIT）与 WhiteSur 图标（GPL-3.0）。
# 不再包含 x64Bits/plank-themes：上游没有许可证，不能随发行版分发。
set -euo pipefail
. "$(dirname "$0")/lib/common.sh"

CACHE_DIR=${LEGACY_FRUIT_CACHE:-/var/cache/legacy-fruit-shell}
EASY_URL="https://github.com/amonisachicken/easysur-xfce-theme/releases/download/v1.0.0/EasySur-XFCE-v1.0.0-themes.tar.xz"
EASY_SHA="9f293667d312a4bb9f190fc87497b956be63dda800cdd27946f12799643b4494"
WHITE_URL="https://codeload.github.com/vinceliuice/WhiteSur-icon-theme/tar.gz/refs/tags/2026-09-10"
WHITE_SHA="406c9cd59705583f1754b0eaca96cc48bafda042b88ef143f16d8ae1820ecd95"
EASY_ARCHIVE="$CACHE_DIR/EasySur-XFCE-v1.0.0-themes.tar.xz"
WHITE_ARCHIVE="$CACHE_DIR/WhiteSur-icon-theme-2026-09-10.tar.gz"
THEME_DEST=/usr/share/themes
ICON_DEST=/usr/share/icons

DRY_RUN=0
[ "${1:-}" = "--dry-run" ] && DRY_RUN=1

[ "$(id -u)" -eq 0 ] || die "请用 sudo 运行：$0"
need_cmd curl
need_cmd sha256sum

download() { # url dest sha
  local url="$1" dest="$2" sha="$3"
  if [ -f "$dest" ] && printf '%s  %s\n' "$sha" "$dest" | sha256sum -c --status; then
    return 0
  fi
  run install -d "$(dirname "$dest")"
  if [ "$DRY_RUN" -eq 1 ]; then
    printf '    [dry-run] curl %s -> %s\n' "$url" "$dest"
    return 0
  fi
  log "下载 $(basename "$dest")"
  curl -fsSL --retry 3 --connect-timeout 20 -o "$dest.part" "$url"
  printf '%s  %s\n' "$sha" "$dest.part" | sha256sum -c --status || die "校验失败：$url"
  mv "$dest.part" "$dest"
}

download "$EASY_URL" "$EASY_ARCHIVE" "$EASY_SHA"
download "$WHITE_URL" "$WHITE_ARCHIVE" "$WHITE_SHA"

log "EasySur-XFCE -> $THEME_DEST"
if [ "$DRY_RUN" -eq 1 ]; then
  printf '    [dry-run] tar -xJf %s -C %s\n' "$EASY_ARCHIVE" "$THEME_DEST"
else
  install -d "$THEME_DEST"
  tar -xJf "$EASY_ARCHIVE" -C "$THEME_DEST"
fi

log "WhiteSur 图标 -> $ICON_DEST"
if [ "$DRY_RUN" -eq 1 ]; then
  echo "    [dry-run] WhiteSur install.sh -d $ICON_DEST"
else
  tmp="$(mktemp -d)"
  trap 'rm -rf "$tmp"' EXIT
  tar -xzf "$WHITE_ARCHIVE" -C "$tmp"
  ( cd "$tmp"/WhiteSur-icon-theme-* && ./install.sh -d "$ICON_DEST" )
  rm -rf "$tmp"
  trap - EXIT
fi

# XFCE 设置管理器的图标名不在 WhiteSur 里，补一个别名。
log "补齐图标别名"
if [ "$DRY_RUN" -eq 0 ]; then
  for theme in "$ICON_DEST"/WhiteSur*; do
    [ -d "$theme/apps/scalable" ] || continue
    src="$theme/apps/scalable/preferences-system.svg"
    dst="$theme/apps/scalable/xfce4-settings-manager.svg"
    if [ -f "$src" ] && [ ! -e "$dst" ]; then
      ln -s preferences-system.svg "$dst"
    fi
    gtk-update-icon-cache -f -t "$theme" >/dev/null 2>&1 || true
  done
fi

if [ "$DRY_RUN" -eq 0 ]; then
  [ -f "$THEME_DEST/EasySur-Light/xfwm4/themerc" ] || die "EasySur-Light 安装失败"
  [ -f "$ICON_DEST/WhiteSur-light/index.theme" ] || die "WhiteSur-light 安装失败"
  ok "EasySur / WhiteSur 已安装"
else
  ok "dry-run 结束"
fi
