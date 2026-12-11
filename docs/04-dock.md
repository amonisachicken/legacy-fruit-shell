# Dock

## Plank Reloaded

- 包：`plank-reloaded` **官方预编译 `.deb`**，不编译源码，不再维护 Plank 补丁；
- 版本：0.11.179；Ubuntu/Mint 用 Ubuntu 包，Debian 用 Debian 包；
- 安装：`scripts/install-plank-reloaded.sh`，下载后校验 SHA256；
- 主题：项目原创的 `Fruit-Light` / `Fruit-Dark`（MIT）；
- 位置：底部居中，48 px，关闭悬停放大；
- 固定项按已安装应用生成：Thunar、Podium（可选）、Firefox、Thunderbird、终端、设置管理器、软件管理器、任务管理器、回收站；
- Thunar 使用带 `StartupWMClass=Thunar` 的用户级 desktop 文件和透明 `fruit-thunar` 图标，避免固定/运行状态不一致；
- 设置管理器使用同样的方法：`xfce-settings-manager.desktop` + `StartupWMClass=Xfce4-settings-manager` + WhiteSur 衍生的 `fruit-settings` 图标，避免 Plank 回退到旧图标。

Fruit 主题是**从零写的原创 Plank 主题**，不基于 `x64Bits/plank-themes`——那个仓库没有许可证，不能随发行版分发。

## Podium（可选）

- Podium X11 v0.1.0，Apache-2.0；
- 仅 x86_64 预编译包；安装器下载失败或非 x86_64 时跳过，Dock 仍可用；
- `Super+Space` 打开启动台。

## 悬停放大

默认关闭：

```bash
S="net.launchpad.plank.dock.settings:/net/launchpad/plank/docks/dock1/"
gsettings set "$S" zoom-enabled false
```

## Plank 上方的半透明横带

Plank 的窗口是全屏宽的 dock 窗口（用于 strut），XFWM4 的 `show_dock_shadow` 会沿它的上边缘绘制阴影。项目在 `apply-xfce.sh` 中关闭：

```bash
xfconf-query -c xfwm4 -p /general/show_dock_shadow -s false
```

首次从 `true` 改过来需要替换一次窗口管理器：`xfwm4 --replace &`。

## 运行指示器：不编译、不打补丁

不再给发行版 Plank 打源码补丁，也不需要 `apt-mark hold`。Plank Reloaded 的 Fruit 主题通过配置实现：

```ini
IndicatorStyle=2
IndicatorSize=1
IndicatorColor=64;;64;;64;;255

ActiveItemStyle=3
ActiveItemColor=0;;0;;0;;0
```

- `IndicatorStyle=2`：纯色实心圆点，不是径向亮点；
- `ActiveItemStyle=3` + 全透明 `ActiveItemColor`：关闭运行图标的 active glow；
- 浅色主题用深灰点，深色主题用浅灰点；
- 圆点位置使用 Plank Reloaded 的默认底部位置，不再修改源码。

`plank-reloaded` 包与发行版的 `plank` / `libplank1` / `libplank-common` 冲突，安装时会移除旧包；用户配置、dockitem 和主题路径保持 Plank 兼容。
