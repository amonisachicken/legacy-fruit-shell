# 桌面布局

## 顶部面板（28 px）

从左到右：

| 位置 | 插件 | 说明 |
|---|---|---|
| 1 | `applicationsmenu`（ID 27） | **XFCE 原生应用程序菜单**，按钮图标 `start-here`（WhiteSur 的苹果） |
| 2 | `appmenu`（ID 1） | **活动应用的全局菜单**（文件/编辑/视图…），由 `xfce4-appmenu-plugin` 提供 |
| 3 | `separator`（21，expand） | 把右侧状态推到右边 |
| 4 | `systray`（22） | 网络、蓝牙、fcitx5、通知等 |
| 5 | `pulseaudio`（23） | 音量，滚轮调音量 |
| 6 | `power-manager-plugin`（24） | 电池/电源 |
| 7 | `clock`（25） | `周%a %m月%d日 %H:%M`，如「周四 12月10日 01:49」 |
| 8 | `fruit-theme-toggle`（29） | 左键切换浅/深色；右键设置深色壁纸（默认关闭） |
| 9 | `actions`（26） | 锁定/注销/关机 |

### 为什么是原生菜单，不是 Whisker

本项目明确使用 XFCE 的 `applicationsmenu`：

- 经典两级菜单，点击分类展开子菜单，更接近「xfce 原来那个菜单」；
- 不依赖 `xfce4-whiskermenu-plugin` 的额外数据/图标逻辑；
- 老机器上更轻。

菜单由鼠标点击左上角 Apple 图标打开；`Super+Space` 留给 Podium。
不要给 `Super_L` 加 custom 绑定，否则会抢 Podium 的 `XGrabKey`。
想恢复 Whisker：`sudo apt install xfce4-whiskermenu-plugin`，把插件 27 换成 `whiskermenu` 即可。

### 全局菜单（AppMenu）

Apple 图标右边是**活动窗口的菜单栏**：焦点在 Thunar 时显示「文件 编辑 视图 转到 书签 帮助」，
焦点在桌面时显示桌面的「桌面 文件 文档 音乐 图片 视频」。应用的菜单栏会从窗口里消失，
统一出现在顶部面板，这是 macOS 风格的关键一块。

- XFCE 前端包是 **`xfce4-appmenu-plugin`**；`vala-panel-appmenu` 本身是 ValaPanel 的前端，
  两者共用 `vala-panel-appmenu-common` / `appmenu-registrar` / bamf 后端，但 XFCE 面板必须装前者；
- GTK3 应用通过 `appmenu-gtk3-module` 导出菜单。`vala-panel-appmenu-common` 会安装
  `/etc/profile.d/vala-panel-appmenu.sh`，把 `GTK_MODULES` 补上；新登录/新启动的应用才生效；
- `bamfdaemon` 负责跟踪活动窗口，`appmenu-registrar` 注册菜单，通常由 D-Bus 自动拉起；
- Qt 应用可选 `appmenu-qt5`，不装就只有 GTK 应用有全局菜单；
- 面板插件类型是 `appmenu`，放在 `applicationsmenu`（27）之后；本仓库用 plugin-1。

验证：

```bash
dpkg -l xfce4-appmenu-plugin appmenu-gtk3-module
pgrep -a bamfdaemon
# 焦点切到 Thunar，顶部面板应出现 文件/编辑/视图…
```

### 时钟语言

默认中文格式。英文：

```bash
FRUIT_SHELL_CLOCK=en ./scripts/apply-xfce.sh
# 或持久化：
xfconf-query -c xfce4-panel -p /plugins/plugin-25/digital-format -s '%a %b %d  %H:%M'
```

## 窗口装饰

- 主题：`EasySur-Light` / `EasySur-Dark`（GTK + XFWM4 同名）；
- 按钮布局：`CHM|`（左：关闭、最小化、最大化；无窗口菜单按钮）；
- 标题栏：macOS 10.10–10.14 的纵向灰色渐变；
- 不透明度：活动/非活动都 100（默认 90% 会透出桌面）；
- 双击标题栏最大化；贴边吸附；
- 合成器：开启（Plank 透明和 Podium 都需要）。

## Dock

见 [04-dock.md](04-dock.md)。默认 8 项：

```
文件  Podium  Firefox  Thunderbird  终端  软件管理器  活动监视器  回收站
```

## 快捷键

| 键 | 动作 |
|---|---|
| `Super+Space` | Podium 启动台（Podium 自己 `XGrabKey`） |
| `Super+E` | 文件管理器（Mint 默认） |
| `Super+R` | 应用查找（Mint 默认） |
| `Ctrl+Alt+T` | 终端 |
| `Print` | 全屏截图 |
| `Shift+Print` | 区域截图 |
| `Super+L` | 锁屏 |
| `Super+Tab` | 窗口切换 |
| `Ctrl+Alt+←/→` | 切换工作区 |

> 菜单只通过点击左上角图标打开；`Super` 没有绑定，避免和 Podium 抢 `Super+Space`。

## 触摸板（真机）

虚拟机没有触摸板；真机（`bcm5974`）建议：

```bash
# 自然滚动 + 轻点
xinput set-prop "bcm5974" "libinput Natural Scrolling Enabled" 1
xinput set-prop "bcm5974" "libinput Tapping Enabled" 1
```

持久化可以放进 `~/.config/autostart/fruit-touchpad.desktop`（`Exec=` 指向一个小脚本）。
详见 [06-models.md](06-models.md)。

## 小屏与高分屏

- 1280×800 / 1366×768：面板 28、Dock 48 合适；想更紧凑把
  `/panels/panel-1/size` 设 26、Plank `icon-size` 设 44。
- 1440×900 / 1680×1050：默认即可。
- 1920×1200（17 寸）：可以把 Dock 图标调到 56，面板 30。
- 2011 款都是 96 DPI 附近，不需要 HiDPI 缩放；EasySur 自带 hdpi/xhdpi 目录，
  外接 4K 时把主题换成 `EasySur-Light-hdpi`。

## 浅色 / 深色

```bash
./scripts/toggle-theme.sh
```

会同时切换：GTK/XFWM4 主题、图标主题、面板 dark-mode、壁纸（Legacy Day / 自定义深色壁纸）、Plank 主题（Fruit-Light/Fruit-Dark）。
只改一项也可以直接 `xfconf-query`。
