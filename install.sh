#!/bin/sh
# Legacy Fruit Shell — 一条命令安装入口。
#
#   curl -fsSL https://raw.githubusercontent.com/amonisachicken/legacy-fruit-shell/main/install.sh | sh
#
# 只支持带 XFCE 的 Debian/Ubuntu/Mint 系；以普通桌面用户运行。
set -eu

REPO="amonisachicken/legacy-fruit-shell"
BRANCH="main"
DEST="${XDG_DATA_HOME:-$HOME/.local/share}/legacy-fruit-shell"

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

if ! command -v git >/dev/null 2>&1; then
  say "安装 git"
  sudo apt-get update -o Acquire::Retries=3
  sudo DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends git ca-certificates
fi

if [ -d "$DEST/.git" ]; then
  say "更新 $DEST"
  git -C "$DEST" fetch --depth=1 origin "$BRANCH"
  git -C "$DEST" reset --hard "origin/$BRANCH"
else
  say "克隆到 $DEST"
  install -d "$(dirname "$DEST")"
  git clone --depth=1 --branch "$BRANCH" "https://github.com/$REPO.git" "$DEST"
fi

exec bash "$DEST/scripts/install.sh" "$@"
