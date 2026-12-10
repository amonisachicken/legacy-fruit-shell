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

项目自带一张原创渐变壁纸：

```text
/usr/share/backgrounds/legacy-fruit-shell/legacy-day.jpg
```

它由 `assets/wallpapers/legacy-day.jpg` 安装，许可证 MIT。
浅色模式、以及**未启用深色壁纸时的深色模式**都使用它。

深色壁纸默认关闭，且不内置任何默认深色壁纸：

- 右键时钟旁的主题部件 →「启用深色壁纸」；
- 「选择深色壁纸…」从 `~/Pictures` 选择自己的图片；
- 如果勾选启用但路径为空或文件不存在，仍回退到 `legacy-day.jpg`。

这样发行版可以完全不带 Apple 壁纸。
