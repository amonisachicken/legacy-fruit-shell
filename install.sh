#!/bin/sh
# Legacy Fruit Shell — 一条命令安装入口。
#
#   curl -fsSL https://amonisachicken.github.io/legacy-fruit-shell/install.sh | sh
#
# 只支持带 XFCE 的 Debian/Ubuntu/Mint 系；以普通桌面用户运行。
set -eu

REPO="amonisachicken/legacy-fruit-shell"
BRANCH="main"
DEST="${XDG_DATA_HOME:-$HOME/.local/share}/legacy-fruit-shell"
ARCHIVE_URL="https://codeload.github.com/$REPO/tar.gz/refs/heads/$BRANCH"

say()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[!]\033[0m %s\n' "$*"; }
die()  { printf '\033[1;31m[x]\033[0m %s\n' "$*" >&2; exit 1; }

[ "$(id -u)" -ne 0 ] || die "请以普通桌面用户运行，不要直接用 root 跑 curl | sh"
[ -r /etc/os-release ] || die "缺少 /etc/os-release"
# shellcheck disable=SC1091
. /etc/os-release
case " ${ID:-} ${ID_LIKE:-} " in
  *debian*|*ubuntu*) ;;
  *) die "只支持 Debian/Ubuntu/Mint 系（当前：${ID:-unknown}）" ;;
esac
command -v xfconf-query >/dev/null 2>&1 || die "没有检测到 XFCE（缺少 xfconf-query）"
command -v sudo >/dev/null 2>&1 || die "需要 sudo"
command -v curl >/dev/null 2>&1 || die "需要 curl"
command -v tar >/dev/null 2>&1 || die "需要 tar"

say "下载 Legacy Fruit Shell"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
if ! curl -fsSL --retry 3 --connect-timeout 20 "$ARCHIVE_URL" | tar -xz -C "$tmp"; then
  die "下载失败：$ARCHIVE_URL"
fi
SRC="$tmp/legacy-fruit-shell-$BRANCH"
[ -d "$SRC" ] || SRC="$(find "$tmp" -maxdepth 1 -type d -name 'legacy-fruit-shell-*' | head -1)"
[ -n "${SRC:-}" ] && [ -d "$SRC" ] || die "压缩包结构异常"

rm -rf "$DEST"
install -d "$(dirname "$DEST")"
mv "$SRC" "$DEST"
trap - EXIT
rm -rf "$tmp"

exec bash "$DEST/scripts/install.sh" "$@"
