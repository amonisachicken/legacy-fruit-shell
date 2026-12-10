# 主题切换部件

顶部面板时钟右边有一个月亮/太阳图标（插件 ID 29，`fruit-theme-toggle`）。

![浅色模式下的主题部件](../assets/screenshots/desktop-light.png)

![深色模式：深海军蓝壁纸](../assets/screenshots/theme-widget-dark.png)

![右键菜单](../assets/screenshots/theme-widget-menu.png)

## 左键：切换浅色/深色

- 主题：`EasySur-Light` ↔ `EasySur-Dark`
- 图标：`WhiteSur-light` ↔ `WhiteSur-dark`
- 面板：浅色/深色
- Plank：`Fruit-Light` ↔ `Fruit-Dark`
- 壁纸：由下面的「深色壁纸」开关决定

主题切换走**快速路径**：不会重启顶部面板，AppMenu 和主题部件都保持不动。
只有检测到面板插件列表异常（主题部件不在 `plugin-ids` 里或类型不对）时，
才调用完整 `apply-xfce.sh` 重启一次面板修复。

## 右键：深色壁纸

菜单项：

- **启用深色壁纸**：默认开启，深色模式使用内置的深海军蓝壁纸；
  取消勾选后，深色模式回退到浅色壁纸（深蓝底日间亮光版）。
- **选择深色壁纸…**：打开系统文件选择器（zenity），选择任意图片；选择后自动启用。
- **打开外观设置…**：打开 XFCE 外观设置。

内置深色壁纸是项目原创的深海军蓝纹理，不涉及 Apple/non-free 素材。
如果勾选了「启用深色壁纸」但 `WALLPAPER` 为空或文件不存在，仍回退到日间亮光版浅色壁纸。

配置保存在：

```text
~/.config/fruit-shell/dark-wallpaper.conf
ENABLED=1
WALLPAPER=/usr/share/backgrounds/legacy-fruit-shell/legacy-night.jpg
```

命令行调试：

```bash
scripts/theme-ctl.sh status
scripts/theme-ctl.sh dark-wallpaper on|off
scripts/theme-ctl.sh set-wallpaper /path/to/image.jpg
scripts/theme-ctl.sh toggle
```

## 安装

`scripts/install-panel-plugin.sh` 会编译并安装：

- `/usr/lib/x86_64-linux-gnu/xfce4/panel/plugins/libfruit-theme-toggle.so`
- `/usr/share/xfce4/panel/plugins/fruit-theme-toggle.desktop`
- 把 `scripts/theme-ctl.sh` 的路径写入 `~/.config/fruit-shell/theme-ctl.path`

依赖：`build-essential pkg-config libxfce4panel-2.0-dev zenity`。
`apply-xfce.sh` 的 `PANEL_IDS` 已包含 29，并把插件放在时钟右边。

安装后如果面板里看不到部件：

```bash
dpkg -l libxfce4panel-2.0-dev
ls /usr/lib/x86_64-linux-gnu/xfce4/panel/plugins/libfruit-theme-toggle.so
xfconf-query -c xfce4-panel -p /plugins/plugin-29
```

重新编译：

```bash
./scripts/install-panel-plugin.sh
./scripts/apply-xfce.sh --mode light   # 或 dark
```

## 文件选择器

使用 `zenity --file-selection`（GTK 系统文件选择器）。打开前会临时隐藏 Plank：
Plank 的窗口是整条屏幕宽、置顶的，会盖住文件选择器底部的「取消/选择」按钮；
选完或取消后 Plank 自动重启。
