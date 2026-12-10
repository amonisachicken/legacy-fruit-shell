# 输入法：复现本机 fcitx5

Fruit Shell 的 `configs/fcitx5/` 来自本机（Arch + fcitx5 5.1.x）的捕捉：

```
configs/fcitx5/
├── profile                     # 组/默认输入法（pinyin）
├── conf/
│   ├── pinyin.conf             # 云拼音开启，其余默认
│   ├── punctuation.conf
│   ├── chttrans.conf
│   ├── classicui.conf
│   └── notifications.conf
└── environment.conf            # GTK/QT/XMODIFIERS/SDL
```

## 安装了什么

- 包：`fcitx5`、`fcitx5-chinese-addons`、`fcitx5-config-qt`、
  `fcitx5-frontend-gtk3/gtk4/qt5/qt6`、`fcitx5-module-lua`、`im-config`；
- 配置：`~/.config/fcitx5/{profile,conf}`；
- 环境变量（`/etc/environment` + `~/.config/environment.d/90-fcitx5.conf`）：

```ini
GTK_IM_MODULE=fcitx
QT_IM_MODULE=fcitx
XMODIFIERS=@im=fcitx
SDL_IM_MODULE=fcitx
```

- `im-config -n fcitx5`（写 `~/.xinputrc`）；
- 自启动：`~/.config/autostart/org.fcitx.Fcitx5.desktop`（`fcitx5 -d --replace`）。

## 验证

```bash
fcitx5-remote -n       # pinyin
fcitx5-remote -o       # 激活
fcitx5-remote          # 2 = 已激活

fcitx5-configtool      # 图形化检查
```

在终端/编辑器里输入 `nihao`，应出现「1. 你好 2. 你 …」候选窗。
`Ctrl+Space` 切换中英；CapsLock 轻按默认也能切换（fcitx5 默认行为）。

## 和 macbook-revived 的差异

| 项 | macbook-revived（Arch/CachyOS） | Fruit Shell（Mint） |
|---|---|---|
| 包名 | `fcitx5-gtk`、`fcitx5-qt`、`fcitx5-pinyin-zhwiki` | `fcitx5-frontend-*`，zhwiki 未打包 |
| 环境变量 | `/etc/environment` + environment.d | 同左 |
| 默认输入法 | pinyin | 同左 |
| 用户词库 | 个人文件 | 本项目不附带 |

Ubuntu 的 fcitx5 是 5.1.7，配置格式兼容；`pinyin.conf` 里的 `CloudPinyinEnabled=True`
需要联网才有云候选。

## 常见问题

| 现象 | 处理 |
|---|---|
| 应用里不出候选窗 | 确认 `echo $GTK_IM_MODULE` 是 `fcitx`；注销重登；`fcitx5 -r -d` |
| `fcitx5-remote -n` 是 `keyboard-us` | 跑 `fcitx5-remote -o`；或在 `fcitx5-configtool` 里把 pinyin 设为默认 |
| 与 ibus 抢输入 | 卸载/禁用 ibus；`im-config -n fcitx5` |
| 云拼音无结果 | 需要网络；或在配置里关掉 |
| Qt 应用不跟随 | 确认 `fcitx5-frontend-qt5/6` 已装，`QT_IM_MODULE=fcitx` |
| 候选窗样式太旧 | 可选装 `fcitx5-material-color` 或换 `classicui.conf` 的 `Theme=` |

## 隐私

`user.dict` 是输入词频，`user.history` 是原始输入历史。项目不附带个人用户词库；安装时不会覆盖你已有的 fcitx5 词库。
