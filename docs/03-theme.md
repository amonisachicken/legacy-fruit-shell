# 主题、图标、字体、壁纸

## 窗口 / GTK 主题

- `EasySur-Light` / `EasySur-Dark`：EasySur-XFCE（MIT）；
- 窗口按钮在左侧：关、最小化、最大化；
- 标题栏不透明度 100%，启用 XFWM4 合成器；
- 主题切换部件会同时切换 XFWM4 装饰。

## 图标

WhiteSur / WhiteSur-light / WhiteSur-dark（GPL-3.0）。
`fruit-thunar` 是由 WhiteSur 的 Thunar 笑脸衍生出的透明图标，按 GPL-3.0 分发，完整文本见 `LICENSES/GPL-3.0.txt`。

## 字体

| 用途 | 字体 | 来源 |
|---|---|---|
| UI | Inter 10 | apt `fonts-inter`（SIL OFL） |
| 中文回退 | Noto Sans CJK | apt `fonts-noto-cjk`（SIL OFL） |
| 终端 | Cascadia Code 10（可选） | apt `fonts-cascadia-code`（SIL OFL） |

**不附带 Windows 字体，也不附带 SF Pro。** 没有 Cascadia Code 时终端回退到 `Monospace 10`。

## 壁纸

项目自带六张**同一套斜纹纹理**的原创壁纸，由 Blender 中心垂直柔光渲染，带真实光影；纹理本身没有圆形图案：

```text
/usr/share/backgrounds/legacy-fruit-shell/legacy-day.jpg    # 深海军蓝底 · 日间亮光渲染
/usr/share/backgrounds/legacy-fruit-shell/legacy-night.jpg  # 深海军蓝
/usr/share/backgrounds/legacy-fruit-shell/legacy-rose-day.jpg
/usr/share/backgrounds/legacy-fruit-shell/legacy-rose-night.jpg
/usr/share/backgrounds/legacy-fruit-shell/legacy-olive-day.jpg
/usr/share/backgrounds/legacy-fruit-shell/legacy-olive-night.jpg
```

默认使用前两张；玫红/橄榄四张是**备用壁纸**，安装时一并附带，但不会被自动启用。可以在「设置 → 桌面」或主题部件的深色壁纸选择器里选用。

- 浅色模式使用 `legacy-day.jpg`（深蓝底、明亮中性光）；
- 新安装默认启用深色壁纸，并直接使用内置的 `legacy-night.jpg`；不提供单独的“使用默认夜间壁纸”菜单项；
- 右键时钟旁的主题部件可以关闭「启用深色壁纸」，关闭后深色模式回退到日间亮光版；
- 如果启用深色壁纸但 `WALLPAPER` 为空或文件不存在，也回退到日间亮光版。

六张图均为项目原创纹理 + Blender 自建场景渲染，许可证 MIT；不包含 Apple 壁纸。
