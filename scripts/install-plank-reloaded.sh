#!/usr/bin/env bash
# 安装 Plank Reloaded 官方预编译 .deb。
#
# 不编译源码、不替换发行版 Plank 源码包；只从上游 GitHub Release
# 下载对应架构/发行版的二进制包，校验 SHA256 后安装。
set -euo pipefail
. "$(dirname "$0")/lib/common.sh"

DRY_RUN=0
[ "${1:-}" = "--dry-run" ] && DRY_RUN=1
[ "$(id -u)" -ne 0 ] || die "请以桌面用户运行（脚本内部使用 sudo）：$0"

[ -r /etc/os-release ] || die "缺少 /etc/os-release"
# shellcheck disable=SC1091
. /etc/os-release

[ "$(uname -m)" = "x86_64" ] || die "Plank Reloaded 当前只提供 x86_64 预编译包"

# Ubuntu/Mint 与 Debian 的二进制包分开构建。
case "${ID:-}" in
  debian)
    FLAVOR=debian
    ;;
  ubuntu|linuxmint)
    if [ -n "${UBUNTU_CODENAME:-}" ]; then
      FLAVOR=ubuntu
    else
      FLAVOR=debian
    fi
    ;;
  *)
    case " ${ID_LIKE:-} " in
      *ubuntu*) FLAVOR=ubuntu ;;
      *debian*) FLAVOR=debian ;;
      *) die "不支持当前发行版：${ID:-unknown}（仅支持 Ubuntu/Mint/Debian）" ;;
    esac
    ;;
esac

VERSION="0.11.179"
if [ "$FLAVOR" = "debian" ]; then
  DEB_NAME="plank-reloaded-debian_${VERSION}-1_amd64.deb"
  DEB_SHA="6437ab65531292e0c266f09c868a04852af6c5156f3e4428f47ea62a5f6e577e"
else
  DEB_NAME="plank-reloaded_${VERSION}-1_amd64.deb"
  DEB_SHA="3285be2358053d0d7d7dcca5ca005588ad1dea6ea1cfb6b0b28bcb934a10fc8c"
fi
RELEASE_URL="https://github.com/zquestz/plank-reloaded/releases/download/${VERSION}/${DEB_NAME}"
CACHE="${XDG_CACHE_HOME:-$HOME/.cache}/legacy-fruit-shell/plank-reloaded"
DEB="$CACHE/$DEB_NAME"

if dpkg-query -W -f='${Status}' plank-reloaded 2>/dev/null | grep -q 'install ok installed'; then
  current="$(dpkg-query -W -f='${Version}' plank-reloaded 2>/dev/null || true)"
  if [ "$current" = "${VERSION}-1" ]; then
    ok "Plank Reloaded 已安装（$current）"
    exit 0
  fi
  log "Plank Reloaded 当前为 $current，更新到 ${VERSION}-1"
fi

need_cmd curl
need_cmd sudo
need_cmd dpkg-query
need_cmd sha256sum

if [ "$DRY_RUN" -eq 1 ]; then
  echo "    [dry-run] 下载并安装 $DEB_NAME"
  echo "    [dry-run] 移除旧的 plank/libplank1/libplank-common（如果存在）"
  echo "    [dry-run] 安装 plank-reloaded"
  exit 0
fi

log "下载 Plank Reloaded ${VERSION}（${FLAVOR} 预编译包）"
install -d "$CACHE"
if ! printf '%s  %s\n' "$DEB_SHA" "$DEB" | sha256sum -c --status 2>/dev/null; then
  if ! curl -fsSL --retry 3 --connect-timeout 20 -o "$DEB.part" "$RELEASE_URL"; then
    rm -f "$DEB.part"
    die "Plank Reloaded 下载失败：$RELEASE_URL"
  fi
  printf '%s  %s\n' "$DEB_SHA" "$DEB.part" | sha256sum -c --status || {
    rm -f "$DEB.part"
    die "Plank Reloaded 校验失败：$DEB_NAME"
  }
  mv "$DEB.part" "$DEB"
fi
ok "校验通过：$DEB_NAME"

sudo -n true 2>/dev/null || sudo -v
log "移除旧的系统 Plank（如果存在）"
sudo apt-get remove -y plank libplank1 libplank-common >/dev/null 2>&1 || true
# 旧包可能只留下 config-files，清掉避免 dpkg 状态里仍出现旧版 plank。
if dpkg-query -W -f='${Status}' plank 2>/dev/null | grep -q 'config-files'; then
  sudo dpkg --purge plank >/dev/null 2>&1 || true
fi

log "安装 Plank Reloaded"
sudo apt-get install -y "$DEB"

installed="$(dpkg-query -W -f='${Version}' plank-reloaded 2>/dev/null || true)"
[ -n "$installed" ] || die "Plank Reloaded 安装后未注册到 dpkg"
command -v plank >/dev/null 2>&1 || die "Plank Reloaded 安装后找不到 plank 命令"
ok "Plank Reloaded 已安装（$installed）"
