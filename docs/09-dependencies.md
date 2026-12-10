# 依赖与许可证结构

## 分层

```text
┌─────────────────────────────────────────────┐
│ 本项目（MIT）                               │
│  - XFCE 配置/布局/脚本                      │
│  - 主题切换面板插件（C，MIT）               │
│  - Fruit-Light / Fruit-Dark（原创 Plank）   │
│  - legacy-{day,night}.jpg（默认）           │
│  - legacy-{rose,olive}-{day,night}.jpg（备用）│
│  - fruit-thunar 图标（WhiteSur 衍生，GPL）  │
└─────────────────────────────────────────────┘
            │ 安装时获取
            ▼
┌─────────────────────────────────────────────┐
│ 自由软件                                    │
│  - EasySur-XFCE v1.0.0        MIT           │
│  - WhiteSur-icon-theme        GPL-3.0       │
│  - Podium X11 v0.1.0          Apache-2.0    │
│  - Plank Reloaded（官方 release） GPL-3.0    │
│  - XFCE / fcitx5              GPL/LGPL via apt│
│  - Inter / Noto CJK           OFL via apt   │
└─────────────────────────────────────────────┘
```

## apt 包

核心：

```text
libgtk-4-1
fcitx5 fcitx5-chinese-addons fcitx5-config-qt
fcitx5-frontend-gtk3 fcitx5-frontend-gtk4 fcitx5-module-lua im-config
fonts-inter fonts-noto-cjk
xfce4-pulseaudio-plugin xfce4-power-manager xfce4-notifyd
xfce4-screenshooter xfce4-taskmanager xfce4-terminal pavucontrol
dconf-cli xdotool wmctrl desktop-file-utils hicolor-icon-theme
libgtk-3-bin rsync zenity build-essential pkg-config libxfce4panel-2.0-dev
curl ca-certificates git
```

可选：

```text
xfce4-appmenu-plugin appmenu-gtk3-module   # 全局菜单
fonts-cascadia-code                        # 终端字体
fcitx5-frontend-qt5 fcitx5-frontend-qt6    # Qt 应用输入法
```

## 上游资产

| 组件 | 版本 | 许可 | 校验 |
|---|---|---|---|
| EasySur-XFCE | v1.0.0 | MIT | SHA256 `9f2936…` |
| WhiteSur | tag 2026-09-10 | GPL-3.0 | SHA256 `406c9c…` |
| Podium X11 | v0.1.0（可选） | Apache-2.0 | SHA256 `cd345a…` |
| Plank Reloaded | 0.11.179 | GPL-3.0 | SHA256 `3285be…`（Ubuntu）/ `6437ab…`（Debian） |

安装器把下载文件放在 `/var/cache/legacy-fruit-shell`（主题）和 `~/.cache/legacy-fruit-shell`（Podium），校验失败会停止。

## 明确排除

| 内容 | 原因 |
|---|---|
| Apple Mojave / macOS 壁纸 | 版权归 Apple |
| Windows 字体 | 只允许授权设备使用 |
| SF Pro | 不可再分发 |
| `x64Bits/plank-themes` | 上游没有许可证 |
| 旧版 Plank 补丁二进制 | 改为使用 Plank Reloaded 官方预编译包，不再维护补丁 |
| 个人 fcitx5 用户词库 | 隐私，不属于发行内容 |

## 许可文件

- `LICENSE`：本项目 MIT；
- `LICENSES/GPL-3.0.txt`：WhiteSur 与 `fruit-thunar` 衍生图标；
- `THIRD_PARTY_LICENSES.md`：完整清单。
