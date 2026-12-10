# Legacy Fruit Shell

给 2011 年及更早的 MacBook（以及任意 XFCE / Debian 系机器）用的、macOS 风格但**完全自由**的 XFCE 桌面：
EasySur 窗口主题、WhiteSur 图标、Plank Reloaded Dock、AppMenu 全局菜单、主题切换部件。

**不含任何 Apple 壁纸、Windows 字体、SF Pro 或没有许可证的第三方主题。**

## 一条命令安装

在带 XFCE 的 Debian / Ubuntu / Mint 桌面上，以普通用户运行：

```bash
curl -fsSL https://amonisachicken.github.io/legacy-fruit-shell/install.sh | sh
```

安装器会：

1. 检查 Debian 系 + XFCE；
2. 克隆仓库到 `~/.local/share/legacy-fruit-shell`；
3. 用 apt 安装 fcitx5、XFCE 组件、面板插件编译依赖；Plank Reloaded 从官方 release 下载预编译包；
4. 从上游下载 EasySur-XFCE（MIT）和 WhiteSur 图标（GPL-3.0）；
5. 安装自带的深蓝底日间亮光/深海军蓝默认壁纸、玫红/橄榄备用壁纸、Fruit Plank 主题、Thunar 图标、主题切换面板插件；
6. 可选安装 Podium X11 启动台（Apache-2.0，仅 x86_64）；
7. 应用桌面布局。

需要输入一次 sudo 密码。安装完成后注销/重新登录一次，让 `/etc/environment` 和自启动项完全生效。

### 可选参数

```bash
# 深色主题
curl -fsSL https://amonisachicken.github.io/legacy-fruit-shell/install.sh | sh -s -- --dark

# 不要 Dock / 不要输入法 / 再自己应用
curl -fsSL https://amonisachicken.github.io/legacy-fruit-shell/install.sh | sh -s -- --no-dock --no-fcitx --no-apply
```

也支持 `--no-apps --no-themes --no-wallpapers --no-panel-plugin --dry-run`。

## 特性

| 组件 | 说明 |
|---|---|
| 顶部面板 | 28 px；Apple 风格的 XFCE 原生 applicationsmenu + 活动窗口全局菜单（AppMenu） |
| 主题切换 | 时钟右侧月亮/太阳部件：左键切换 EasySur 浅/深色（不重启面板）；右键启用/关闭或选择深色壁纸 |
| Dock | Plank Reloaded，Fruit-Light / Fruit-Dark 原创主题，48 px，关闭悬停放大；不编译二进制 |
| 启动台 | Podium X11，`Super+Space`（可选，仅 x86_64） |
| 窗口 | EasySur-Light / Dark，左侧红黄绿按钮 |
| 图标 | WhiteSur / WhiteSur-light / WhiteSur-dark（GPL-3.0） |
| 壁纸 | 默认：深蓝底日间亮光 `legacy-day.jpg` / 深海军蓝 `legacy-night.jpg`；另附带玫红、橄榄两套日/夜备用壁纸 |
| 字体 | Inter、Noto Sans CJK；Cascadia Code 可选 |
| 输入法 | fcitx5 + 拼音/云拼音；不附带个人用户词库 |
| 全局菜单 | `xfce4-appmenu-plugin`（GTK 应用） |

## 非自由内容策略

以下内容**不进入仓库，也不由安装器下载**：

- Apple 的 Mojave / macOS 壁纸（版权归 Apple）；
- Microsoft Windows 字体（只允许在授权设备上使用）；
- SF Pro（不可再分发）；
- `x64Bits/plank-themes`：上游**没有许可证**，不能随发行版分发；本项目改用自己写的 Fruit-Light / Fruit-Dark；
- 任何预编译的第三方二进制（Podium 由用户安装时从官方 release 下载，仅在 x86_64 上可选）。

详见 [THIRD_PARTY_LICENSES.md](THIRD_PARTY_LICENSES.md) 和 [docs/09-dependencies.md](docs/09-dependencies.md)。

## 依赖结构

```text
我们的代码（MIT）
├── XFCE 配置 / 布局 / 脚本
├── 面板主题切换插件（C）
├── Fruit Plank 主题（原创）
├── 自由壁纸（默认：深蓝底日间亮光 / 深海军蓝；备用：玫红、橄榄）
└── Thunar 图标（WhiteSur 衍生，GPL-3.0）

安装时获取（自由许可）
├── EasySur-XFCE v1.0.0          MIT
├── WhiteSur-icon-theme GPL-3.0
├── Podium X11 v0.1.0            Apache-2.0（可选）
└── Plank Reloaded / XFCE / fcitx5 GPL/LGPL（官方 release / apt）
```

## 目录

```text
install.sh                  # curl | sh 入口
scripts/                    # 安装、应用、主题切换
configs/                    # XFCE / Plank / Thunar / fcitx5 配置
panel-plugin/               # C 写的 XFCE 主题切换面板插件
assets/wallpapers/          # 自由壁纸
assets/screenshots/         # 自由壁纸下截的图
docs/                       # 安装、桌面、Dock、输入法、机型、排错、依赖
```

## 手动安装 / 开发

```bash
git clone https://github.com/amonisachicken/legacy-fruit-shell.git
cd legacy-fruit-shell
./scripts/install.sh --dry-run
./scripts/install.sh
```

单独步骤：

```bash
sudo ./scripts/install-apps.sh
sudo ./scripts/install-themes.sh
sudo ./scripts/install-wallpapers.sh
./scripts/install-panel-plugin.sh
./scripts/install-dock.sh
./scripts/install-fcitx5.sh
./scripts/apply-xfce.sh --mode light
```

## 已知限制

- 主要目标：Debian 12+ / Ubuntu 24.04+ / Linux Mint 22+，XFCE，x86_64；
- `fcitx5-frontend-qt6`、`xfce4-appmenu-plugin`、Cascadia Code 等是可选包，缺失时安装器会跳过；
- Podium 只有 x86_64 预编译包，其他架构会跳过启动台，Dock 仍可用；
- 老机器的 Broadcom Wi-Fi、AMD GPU、摄像头等硬件驱动不在本项目范围内。

## 许可

本项目脚本、配置、原创 Plank 主题、壁纸和面板插件：MIT。
WhiteSur 图标及 `fruit-thunar` 衍生图标：GPL-3.0。
上游组件的许可见 [THIRD_PARTY_LICENSES.md](THIRD_PARTY_LICENSES.md)。

![Light desktop](assets/screenshots/desktop-light.png)

![Applications menu + AppMenu](assets/screenshots/applications-menu.png)

![Dark mode with the free light wallpaper](assets/screenshots/theme-widget-dark.png)

![Theme widget menu](assets/screenshots/theme-widget-menu.png)
