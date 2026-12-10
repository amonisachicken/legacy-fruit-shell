#!/usr/bin/env bash
# 把 Fruit Shell 的 XFCE 外观/面板/窗口装饰/壁纸/快捷键应用到当前会话。
# 以桌面用户运行，不要 sudo。
set -euo pipefail
. "$(dirname "$0")/lib/common.sh"

MODE=light
RESTART_PANEL=1
WALLPAPER=""

# 深色壁纸是显式选项：默认关闭，深色模式下仍用浅色壁纸。
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/fruit-shell"
DARK_WALLPAPER_CONF="$CONFIG_DIR/dark-wallpaper.conf"
LIGHT_WALLPAPER="/usr/share/backgrounds/legacy-fruit-shell/legacy-day.jpg"
DARK_WALLPAPER_PATH="/usr/share/backgrounds/legacy-fruit-shell/legacy-night.jpg"
DARK_WALLPAPER_ENABLED=1
if [ -f "$DARK_WALLPAPER_CONF" ]; then
  # 在子 shell 里读取，避免配置里的 WALLPAPER 覆盖命令行 --wallpaper。
  DARK_WALLPAPER_ENABLED="$(. "$DARK_WALLPAPER_CONF"; printf '%s' "${ENABLED:-0}")"
  DARK_WALLPAPER_PATH="$(. "$DARK_WALLPAPER_CONF"; printf '%s' "${WALLPAPER:-$DARK_WALLPAPER_PATH}")"
fi
while [ $# -gt 0 ]; do
  case "$1" in
    --mode) MODE="${2:-light}"; shift ;;
    --light) MODE=light ;;
    --dark) MODE=dark ;;
    --wallpaper) WALLPAPER="${2:-}"; shift ;;
    --no-restart) RESTART_PANEL=0 ;;
    -h|--help) sed -n '2,10p' "$0"; exit 0 ;;
    *) die "未知参数：$1" ;;
  esac
  shift
done
case "$MODE" in light|dark) ;; *) die "--mode 只能是 light 或 dark" ;; esac

[ "$(id -u)" -ne 0 ] || die "请以桌面用户运行（不要 sudo）"
require_x11
# 从 SSH/脚本里启动 Plank 时它靠这两个变量判断会话类型。
export XDG_SESSION_TYPE="${XDG_SESSION_TYPE:-x11}"
export XDG_CURRENT_DESKTOP="${XDG_CURRENT_DESKTOP:-XFCE}"

if [ "$MODE" = dark ]; then
  THEME=EasySur-Dark
  ICONS=WhiteSur-dark
  PANEL_DARK=true
  PLANK_THEME="Fruit-Dark"
else
  THEME=EasySur-Light
  ICONS=WhiteSur-light
  PANEL_DARK=false
  PLANK_THEME="Fruit-Light"
fi

# 首次运行写入默认配置：深色壁纸关闭。
mkdir -p "$CONFIG_DIR"
if [ ! -f "$DARK_WALLPAPER_CONF" ]; then
  printf 'ENABLED=1\nWALLPAPER=%q\n' "$DARK_WALLPAPER_PATH" > "$DARK_WALLPAPER_CONF"
fi

if [ -z "$WALLPAPER" ]; then
  if [ "$MODE" = dark ] && [ "$DARK_WALLPAPER_ENABLED" = 1 ] && [ -n "$DARK_WALLPAPER_PATH" ] && [ -f "$DARK_WALLPAPER_PATH" ]; then
    WALLPAPER="$DARK_WALLPAPER_PATH"
  else
    WALLPAPER="$LIGHT_WALLPAPER"
    [ "$MODE" = dark ] && [ "$DARK_WALLPAPER_ENABLED" = 1 ] && warn "深色壁纸为空或不存在，回退到浅色壁纸"
  fi
fi

log "主题：$THEME / $ICONS"

# ---------------------------------------------------------------- 字体与 GTK
xfset xsettings /Net/ThemeName string "$THEME"
xfset xsettings /Net/IconThemeName string "$ICONS"
xfset xsettings /Gtk/FontName string 'Inter 10'
if fc-list 2>/dev/null | grep -qi 'Cascadia Code'; then
  MONO_FONT='Cascadia Code 10'
else
  MONO_FONT='Monospace 10'
fi
xfset xsettings /Gtk/MonospaceFontName string "$MONO_FONT"
xfset xsettings /Gtk/CursorThemeName string Adwaita
xfset xsettings /Xft/DPI int 96
xfset xsettings /Xft/Antialias int 1
xfset xsettings /Xft/Hinting int 1
xfset xsettings /Xft/HintStyle string hintslight
xfset xsettings /Xft/RGBA string rgb

# ---------------------------------------------------------------- 窗口管理器
xfset xfwm4 /general/theme string "$THEME"
xfset xfwm4 /general/title_font string 'Inter Bold 10'
xfset xfwm4 /general/button_layout string 'CHM|'
xfset xfwm4 /general/frame_opacity uint 100
xfset xfwm4 /general/inactive_opacity uint 100
xfset xfwm4 /general/use_compositing bool true
xfset xfwm4 /general/double_click_titlebar uint 1
xfset xfwm4 /general/button_spacing uint 6
xfset xfwm4 /general/snap_to_border bool true
xfset xfwm4 /general/snap_to_windows bool true
xfset xfwm4 /general/tile_on_move bool true
xfset xfwm4 /general/workspace_count int 4

# Plank 的窗口是全屏宽的 dock 窗口（用于 strut），XFWM4 的 dock 阴影会
# 在可见 Dock 上方形成一条横贯屏幕的半透明条带。关闭它；如果是首次从
# true 改过来，需要替换一次窗口管理器才会立即生效。
DOCK_SHADOW="$(xfconf-query -c xfwm4 -p /general/show_dock_shadow 2>/dev/null || true)"
xfset xfwm4 /general/show_dock_shadow bool false
if [ "$DOCK_SHADOW" = "true" ]; then
  xfwm4 --replace >/dev/null 2>&1 &
  sleep 2
fi

# ---------------------------------------------------------------- 面板
xfset xfce4-panel /panels/dark-mode bool "$PANEL_DARK"
xfset xfce4-panel /panels/panel-1/position string 'p=6;x=0;y=0'
xfset xfce4-panel /panels/panel-1/length uint 100
xfset xfce4-panel /panels/panel-1/position-locked bool true
xfset xfce4-panel /panels/panel-1/size uint 28
xfset xfce4-panel /panels/panel-1/icon-size uint 18
xfset xfce4-panel /panels/panel-1/background-style uint 0
xfset xfce4-panel /panels/panel-1/background-alpha uint 100
xfset xfce4-panel /panels/panel-1/enter-opacity uint 100
xfset xfce4-panel /panels/panel-1/leave-opacity uint 100

# 27 = 原生 XFCE 应用程序菜单（applicationsmenu），21 = 弹性分隔，
# 22 = 系统托盘，23 = 音量，24 = 电源，25 = 时钟，26 = 动作按钮。
PANEL_IDS=(27 1 21 22 23 24 25 29 26)
xfset xfce4-panel /plugins/plugin-1 string appmenu
xfset xfce4-panel /plugins/plugin-27 string applicationsmenu
xfset xfce4-panel /plugins/plugin-27/button-icon string start-here
xfset xfce4-panel /plugins/plugin-27/show-button-title bool false
xfset xfce4-panel /plugins/plugin-27/show-button-icon bool true
xfset xfce4-panel /plugins/plugin-27/show-handle bool false
xfset xfce4-panel /plugins/plugin-27/middle-click uint 1

xfset xfce4-panel /plugins/plugin-29 string fruit-theme-toggle

xfset xfce4-panel /plugins/plugin-21 string separator
xfset xfce4-panel /plugins/plugin-21/expand bool true
xfset xfce4-panel /plugins/plugin-21/style uint 0

xfset xfce4-panel /plugins/plugin-22 string systray
xfset xfce4-panel /plugins/plugin-22/icon-size int 18
xfset xfce4-panel /plugins/plugin-22/show-frame bool false

xfset xfce4-panel /plugins/plugin-23 string pulseaudio
xfset xfce4-panel /plugins/plugin-23/enable-keyboard-shortcuts bool true
xfset xfce4-panel /plugins/plugin-23/show-notifications bool false
xfset xfce4-panel /plugins/plugin-23/mixer-command string pavucontrol

xfset xfce4-panel /plugins/plugin-24 string power-manager-plugin
xfset xfce4-panel /plugins/plugin-24/show-panel-label uint 0

xfset xfce4-panel /plugins/plugin-25 string clock
xfset xfce4-panel /plugins/plugin-25/mode uint 2
xfset xfce4-panel /plugins/plugin-25/digital-layout uint 2
xfset xfce4-panel /plugins/plugin-25/digital-format string "$(clock_format)"
xfset xfce4-panel /plugins/plugin-25/digital-date-format string "$(clock_format | sed 's/ %H:%M$//')"
xfset xfce4-panel /plugins/plugin-25/digital-time-format string '%H:%M'
xfset xfce4-panel /plugins/plugin-25/digital-font string 'Inter 10'
xfset xfce4-panel /plugins/plugin-25/show-seconds bool false
xfset xfce4-panel /plugins/plugin-25/show-military bool false
xfset xfce4-panel /plugins/plugin-25/tooltip-format string '%A %Y-%m-%d'

xfset xfce4-panel /plugins/plugin-26 string actions
xfset xfce4-panel /plugins/plugin-26/show-label bool false

# ---------------------------------------------------------------- 快捷键
# 不要给 Super_L 设置 /commands/custom 绑定：Podium 需要 Super+Space 的
# XGrabKey；多一个 Super_L grab 会让启动台收不到按键。
# 左上角菜单用鼠标点 Apple 图标，或 xfce4-popup-applicationsmenu。
xfconf-query -c xfce4-keyboard-shortcuts -p /commands/custom/Super_L -r 2>/dev/null || true
xfset xfce4-keyboard-shortcuts /commands/default/Super_L string xfce4-popup-applicationsmenu
xfset xfce4-keyboard-shortcuts '/commands/custom/<Primary><Alt>t' string 'xfce4-terminal'
xfset xfce4-keyboard-shortcuts '/commands/custom/Print' string 'xfce4-screenshooter -f'
xfset xfce4-keyboard-shortcuts '/commands/custom/<Shift>Print' string 'xfce4-screenshooter -r'
xfset xfce4-keyboard-shortcuts '/commands/custom/<Super>l' string 'xflock4'

# ---------------------------------------------------------------- 会话
xfset xfce4-session /general/SaveOnExit bool false
xfset xfce4-session /general/AutoSave bool false


# ---------------------------------------------------------------- 终端
log "xfce4-terminal 配色"
run install -d "$HOME/.config/xfce4/terminal"
if [ -f "$CONFIG/xfce4/terminal/terminalrc" ]; then
  if [ -f "$HOME/.config/xfce4/terminal/terminalrc" ] && \
     ! cmp -s "$CONFIG/xfce4/terminal/terminalrc" "$HOME/.config/xfce4/terminal/terminalrc"; then
    cp -a "$HOME/.config/xfce4/terminal/terminalrc" \
      "$HOME/.config/xfce4/terminal/terminalrc.bak.$(date +%Y%m%d-%H%M%S)"
  fi
  run install -m644 "$CONFIG/xfce4/terminal/terminalrc" \
    "$HOME/.config/xfce4/terminal/terminalrc"
fi

# ---------------------------------------------------------------- 重载
# ---------------------------------------------------------------- Plank
# 让 Dock 的深/浅色跟随 EasySur，而不是固定在深色主题。
if command -v gsettings >/dev/null 2>&1; then
  # Fruit-Light / Fruit-Dark 是随项目分发的原创 Plank 主题（MIT）。
  for t in Fruit-Light Fruit-Dark; do
    install -Dm644 "$CONFIG/plank/themes/$t/dock.theme" \
      "$HOME/.local/share/plank/themes/$t/dock.theme"
  done
  S="net.launchpad.plank.dock.settings:/net/launchpad/plank/docks/dock1/"
  if gsettings list-keys "$S" >/dev/null 2>&1; then
    # Fruit Shell 默认关闭悬停放大，图标始终保持 48px。
    gsettings set "$S" zoom-enabled false
    current_theme="$(gsettings get "$S" theme 2>/dev/null | tr -d "'")"
    if [ "$current_theme" != "$PLANK_THEME" ]; then
      log "Plank 主题：$PLANK_THEME"
      gsettings set "$S" theme "$PLANK_THEME"
      # 重启一次 Plank，确保 Dock 背景和图标主题（WhiteSur-light/dark）都重载。
      if pgrep -x plank >/dev/null; then
        pkill -x plank 2>/dev/null || true
        sleep 1
      fi
    fi
    # 主题没变但 Plank 没在跑时（比如刚被别的脚本杀掉）也把它拉起来。
    if command -v plank >/dev/null 2>&1 && ! pgrep -x plank >/dev/null; then
      XDG_SESSION_TYPE=x11 XDG_CURRENT_DESKTOP=XFCE \
        nohup plank >"$HOME/.cache/fruit-shell-plank.log" 2>&1 &
      sleep 2
    fi
  fi
fi

if [ "$RESTART_PANEL" -eq 1 ]; then
  log "写入干净的面板 XML 并重启面板"
  PANEL_XML="$CONFIG/xfce4/xfconf/xfce-perchannel-xml/xfce4-panel.xml"
  [ -f "$PANEL_XML" ] || die "缺少 $PANEL_XML"
  tmp_xml="$(mktemp)"
  FMT="$(clock_format)"
  DATE_FMT="${FMT% %H:%M}"
  sed -E     -e "s|name=\"dark-mode\" type=\"bool\" value=\"false\"|name=\"dark-mode\" type=\"bool\" value=\"$PANEL_DARK\"|"     -e "s|(name=\"digital-format\" type=\"string\" value=\")[^\"]*|\1$FMT|"     -e "s|(name=\"digital-date-format\" type=\"string\" value=\")[^\"]*|\1$DATE_FMT|"     "$PANEL_XML" > "$tmp_xml"
  install -d "$HOME/.config/xfce4/xfconf/xfce-perchannel-xml"

  # 旧面板和旧 xfconfd 必须一起下线：只杀面板的话，新面板会从旧 xfconfd
  # 读到它自己刚刚重写过的“只剩一个插件”的数组。
  pkill -9 -x xfce4-panel 2>/dev/null || true
  pkill -9 -x xfconfd 2>/dev/null || true
  sleep 1
  install -m644 "$tmp_xml" "$HOME/.config/xfce4/xfconf/xfce-perchannel-xml/xfce4-panel.xml"
  rm -f "$tmp_xml"

  # 清掉旧会话快照，避免 xfce4-session 把旧插件列表带回来。
  if [ -d "$HOME/.cache/sessions" ]; then
    mkdir -p "$HOME/.cache/sessions.bak"
    find "$HOME/.cache/sessions" -mindepth 1 -maxdepth 1 -exec mv -t "$HOME/.cache/sessions.bak/" {} + 2>/dev/null || true
  fi

  # 会话管理器可能在 1 秒内重启面板；再杀一次，确保它读到新 XML。
  pkill -9 -x xfce4-panel 2>/dev/null || true
  sleep 1
  nohup xfce4-panel >"$HOME/.cache/fruit-shell-panel.log" 2>&1 &
  sleep 3
  if xfconf-query -c xfce4-panel -p /panels/panel-1/plugin-ids 2>/dev/null | grep -qx 27; then
    ok "面板插件已加载（应用程序菜单 / 托盘 / 时钟）"
  else
    warn "面板插件列表仍不完整；注销重登一次即可恢复（配置已写入）"
  fi
  # 面板/会话可能把 dark-mode 记成切换前的值；面板起来后再落一次，
  # 同时重发主题，让已经打开的 GTK 窗口跟着换色。
  xfset xfce4-panel /panels/dark-mode bool "$PANEL_DARK"
  xfset xsettings /Net/ThemeName string "$THEME"
  xfset xsettings /Net/IconThemeName string "$ICONS"
  # XFWM4 may have missed the theme change when the old xfconfd went away.
  # Set the opposite theme first, then the wanted one, to force a reload.
  if [ "$THEME" = "EasySur-Light" ]; then
    OTHER_THEME=EasySur-Dark
  else
    OTHER_THEME=EasySur-Light
  fi
  xfset xfwm4 /general/theme string "$OTHER_THEME"
  sleep 0.2
  xfset xfwm4 /general/theme string "$THEME"
  sleep 1
  xfdesktop --reload >/dev/null 2>&1 || true
  sleep 1
fi

# ---------------------------------------------------------------- 壁纸
if [ -f "$WALLPAPER" ]; then
  log "壁纸：$WALLPAPER"
  while IFS= read -r prop; do
    [ -n "$prop" ] || continue
    xfset xfce4-desktop "$prop" string "$WALLPAPER"
    xfset xfce4-desktop "${prop%/last-image}/image-style" uint 5
  done < <(xfconf-query -c xfce4-desktop -l 2>/dev/null | grep '/last-image$' || true)
else
  warn "壁纸不存在：$WALLPAPER（跳过；先运行 install-wallpapers.sh）"
fi


xfdesktop --reload >/dev/null 2>&1 || true

ok "桌面外观已应用（$MODE）"
