# Dock

## Plank

- 包：`plank` / `libplank1`（apt）；
- 主题：项目原创的 `Fruit-Light` / `Fruit-Dark`（MIT）；
- 位置：底部居中，48 px，关闭悬停放大；
- 固定项按已安装应用生成：Thunar、Podium（可选）、Firefox、Thunderbird、终端、软件管理器、任务管理器、回收站；
- Thunar 使用带 `StartupWMClass=Thunar` 的用户级 desktop 文件和透明 `fruit-thunar` 图标，避免固定/运行状态不一致。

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

## 不包含 Plank 补丁

本项目**不替换系统 Plank**，也没有预编译 `.deb`。因此系统 Plank 自己的运行指示器样式保留；Dock 的其他外观由 Fruit 主题和 GSettings 控制。
