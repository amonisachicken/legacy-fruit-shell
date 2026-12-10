# 常见问题

| 现象 | 处理 |
|---|---|
| 安装器报“没有检测到 XFCE” | 需要 XFCE 会话；在桌面终端里运行，或安装 `xfce4-session` 后重新登录 |
| 主题/图标没有变化 | 注销重登一次；或 `./scripts/apply-xfce.sh --mode light` |
| 顶部面板没有 AppMenu | 安装 `xfce4-appmenu-plugin appmenu-gtk3-module`；新启动的应用才会导出菜单 |
| 面板没有主题切换部件 | `./scripts/install-panel-plugin.sh`，再 `./scripts/apply-xfce.sh`；确认 `xfconf-query -c xfce4-panel -p /plugins/plugin-29` |
| 切回浅色后窗口边框仍是深色 | XFWM4 可能在面板重启时错过通知；`apply-xfce.sh` 会强制重载主题。仍异常时执行 `xfwm4 --replace &` |
| 主题切换后顶部面板重启 | 旧版本会重建面板；新版本正常插件列表下走 `--no-restart`，不再重启 |
| 深色模式没有深色壁纸 | 默认行为；右键部件勾选「启用深色壁纸」并选择图片 |
| 文件选择器按钮被 Dock 挡住 | 插件会临时隐藏 Plank；仍异常时先 `pkill plank`，选完再运行 `plank` |
| Plank 上方有半透明横带 | `show_dock_shadow`；见 [04-dock.md](04-dock.md) |
| Dock 图标缺失 | 安装对应应用的 `.desktop`；`install-dock.sh` 只添加已存在的应用 |
| Podium 不可用 | 仅 x86_64 预编译；可自行从上游编译，或跳过启动台 |
| fcitx5 不生效 | 注销重登；检查 `im-config -n fcitx5` 和 `~/.config/fcitx5` |
| 壁纸不显示 | 确认 `/usr/share/backgrounds/legacy-fruit-shell/legacy-day.jpg`；`xfdesktop --reload` |
