#!/usr/bin/env bash
# 公共函数。调用方负责 set -euo pipefail。

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
CACHE="$REPO_DIR/cache"
CONFIG="$REPO_DIR/configs"

log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[!]\033[0m %s\n' "$*"; }
ok()   { printf '\033[1;32m[+]\033[0m %s\n' "$*"; }
die()  { printf '\033[1;31m[x]\033[0m %s\n' "$*" >&2; exit 1; }

run() {
  if [ "${DRY_RUN:-0}" -eq 1 ]; then
    printf '    [dry-run] %s\n' "$*"
  else
    "$@"
  fi
}

need_file() {
  [ -f "$1" ] || die "缺少缓存文件：$1（见 cache/README.md）"
}

need_cmd() {
  command -v "$1" >/dev/null 2>&1 || die "缺少命令：$1"
}

require_x11() {
  [ -n "${DISPLAY:-}" ] || die "需要图形会话（DISPLAY 未设置）。请在 XFCE 桌面里运行，或先 export DISPLAY=:0。"
}

# 设置一个 xfconf 属性；属性不存在则创建。
xfset() { # channel property type value
  local channel="$1" prop="$2" type="$3" value="$4"
  if xfconf-query -c "$channel" -p "$prop" -s "$value" >/dev/null 2>&1; then
    return 0
  fi
  xfconf-query -c "$channel" -p "$prop" -n -t "$type" -s "$value"
}

# 重建一个数组属性。
xfset_arr() { # channel property type values...
  local channel="$1" prop="$2" type="$3"
  shift 3
  xfconf-query -c "$channel" -p "$prop" -r >/dev/null 2>&1 || true
  local first=1 value
  for value in "$@"; do
    if [ "$first" -eq 1 ]; then
      xfconf-query -c "$channel" -p "$prop" -n -t "$type" -s "$value"
      first=0
    else
      xfconf-query -c "$channel" -p "$prop" -a -t "$type" -s "$value"
    fi
  done
}

# 当前会话的登录用户；以 root 运行时取 SUDO_USER。
session_user() {
  if [ "$(id -u)" -eq 0 ]; then
    printf '%s' "${SUDO_USER:-}"
  else
    id -un
  fi
}

# 中文（默认）或英文时钟格式。设 FRUIT_SHELL_CLOCK=en 可切换英文。
clock_format() {
  if [ "${FRUIT_SHELL_CLOCK:-zh}" = "en" ]; then
    printf '%s' '%a %b %d  %H:%M'
  else
    printf '%s' '周%a %m月%d日 %H:%M'
  fi
}

# 屏幕宽度，用于在 11 寸/13 寸上缩小 Dock。
screen_width() {
  xrandr --current 2>/dev/null | awk '/\*/{print $1; exit}' | cut -dx -f1
}
