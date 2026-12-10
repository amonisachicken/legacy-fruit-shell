# 安装

## 一条命令

在带 XFCE 的 Debian / Ubuntu / Mint 桌面里，以普通用户运行：

```bash
curl -fsSL https://raw.githubusercontent.com/amonisachicken/legacy-fruit-shell/main/install.sh | sh
```

需要网络、`curl`、`sudo`；会提示输入一次 sudo 密码。安装器把仓库克隆到：

```text
~/.local/share/legacy-fruit-shell
```

## 支持范围

- Debian 12+、Ubuntu 24.04+、Linux Mint 22+；
- XFCE 4.18+；
- x86_64（Podium 可选；其他架构会跳过启动台）；
- 带图形会话的终端（`DISPLAY` 存在）。

## 可选参数

```bash
# 深色主题
curl -fsSL .../install.sh | sh -s -- --dark

# 不装 Dock、不装输入法、不自动应用
curl -fsSL .../install.sh | sh -s -- --no-dock --no-fcitx --no-apply

# 只下载/检查，不改系统
curl -fsSL .../install.sh | sh -s -- --dry-run
```

其他：`--no-apps --no-themes --no-wallpapers --no-panel-plugin`。

## 安装器做了什么

| 步骤 | 内容 |
|---|---|
| 1 | 检查 Debian 系 + XFCE |
| 2 | `apt` 安装 fcitx5、XFCE 组件、`libxfce4panel-2.0-dev` 等 |
| 3 | 下载 EasySur-XFCE（MIT）和 WhiteSur 图标（GPL-3.0），校验 SHA256 |
| 4 | 安装项目自带的自由壁纸 `legacy-day.jpg` |
| 5 | 编译/安装主题切换面板插件（plugin-29） |
| 6 | 安装 Plank Reloaded 官方预编译包、Fruit Plank 主题、Thunar 图标、Dock 项；Podium 可选 |
| 7 | 复制 fcitx5 配置，设置环境变量 |
| 8 | 应用 EasySur 浅/深色、WhiteSur 图标、XFCE 面板、Plank、壁纸 |

## 手动安装

```bash
git clone https://github.com/amonisachicken/legacy-fruit-shell.git
cd legacy-fruit-shell
./scripts/install.sh --dry-run
./scripts/install.sh
```

分步：

```bash
sudo ./scripts/install-apps.sh
sudo ./scripts/install-themes.sh
sudo ./scripts/install-wallpapers.sh
./scripts/install-panel-plugin.sh
./scripts/install-dock.sh
./scripts/install-fcitx5.sh
./scripts/apply-xfce.sh --mode light
```

## 安装后

注销并重新登录一次，让 `/etc/environment`、Plank Reloaded/Podium 自启动和 GTK 模块完全生效。

- 顶部面板左侧 Apple 图标：XFCE 原生应用菜单；
- 时钟右侧月亮/太阳：左键切换浅/深色，右键选择深色壁纸；
- `Super+Space`：Podium 启动台（如果安装了 Podium）；
- `Ctrl+Alt+T`：终端。

## 卸载

```bash
rm -rf ~/.local/share/legacy-fruit-shell
rm -rf ~/.config/legacy-fruit-shell ~/.config/fruit-shell
rm -rf ~/.local/share/plank/themes/Fruit-*
rm -f ~/.local/share/applications/thunar.desktop
rm -f ~/.local/share/applications/fruit-trash.desktop
rm -f ~/.local/share/applications/dev.podium.PodiumX11.desktop
```

系统主题/图标可用 `apt remove` 或手动删除 `/usr/share/themes/EasySur-*`、`/usr/share/icons/WhiteSur*`。

## 非自由内容

安装器不会下载 Apple 壁纸、Windows 字体、SF Pro，也不会使用没有许可证的第三方 Plank 主题。详见 [09-dependencies.md](09-dependencies.md)。
