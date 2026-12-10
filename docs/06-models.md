# 2011 年及以前的 MacBook

## 机型表

| 系列 | 型号（DMI） | 年份 | 官方最高 macOS | Linux 备注 |
|---|---|---|---|---|
| MacBook | MacBook1,1 | 2006 | 10.6 Snow Leopard | **32-bit CPU**，只能 32-bit Linux |
| MacBook | MacBook2,1–4,1 | 2006–2007 | 10.7 Lion | 64-bit CPU + **32-bit EFI**，需 BIOS/CSM 或 32-bit EFI 引导 |
| MacBook | MacBook5,1 / 5,2 | 2008–2009 | 10.11 El Capitan | 64-bit EFI，最省心 |
| MacBook | MacBook6,1 / 7,1 | 2009–2010 | 10.13 High Sierra | 64-bit EFI |
| MacBook Air | MacBookAir1,1 | 2008 | 10.7 Lion | 64-bit CPU + 32-bit EFI；SSD 特殊 |
| MacBook Air | MacBookAir2,1 | 2009 | 10.11 El Capitan | 64-bit EFI |
| MacBook Air | MacBookAir3,1 / 3,2 | 2010 | 10.13 High Sierra | 64-bit EFI；11/13 寸 |
| MacBook Air | MacBookAir4,1 / 4,2 | 2011 | 10.13 High Sierra | 64-bit EFI；Intel HD 3000 |
| MacBook Pro | MacBookPro1,1–4,1 | 2006–2007 | 10.7 Lion | 32-bit EFI；部分 32-bit CPU |
| MacBook Pro | MacBookPro5,1–5,5 | 2008–2009 | 10.11 El Capitan | 64-bit EFI |
| MacBook Pro | MacBookPro6,1 / 6,2 | 2010 | 10.13 High Sierra | NVIDIA 330M/320M；双显卡 |
| MacBook Pro | MacBookPro7,1 | 2010 | 10.13 High Sierra | 13 寸，NVIDIA 320M |
| MacBook Pro | MacBookPro8,1 | 2011 | 10.13 High Sierra | 13 寸，Intel HD 3000，**最推荐** |
| MacBook Pro | MacBookPro8,2 / 8,3 | 2011 | 10.13 High Sierra | 15/17 寸，AMD Radeon HD 6750M/6770M |

> 「2011 及以前」里，**2011 款 13 寸 MBP8,1** 和 **2010 款 MBA3,x / MBP7,1** 是
> Fruit Shell 最舒服的目标：64-bit EFI、1280×800/1440×900、核显或入门独显、4 GB 内存足够。
> 2006–2007 的 32-bit EFI 机器不要直接拿 Linux Mint 22.3 的 ISO 去装。

## 屏幕

| 机型 | 分辨率 | 建议 |
|---|---|---|
| 11 寸 Air | 1366×768 | 面板 26、Dock 44 |
| 12 寸 MacBook | 1280×800 | 默认 28 / 48 |
| 13 寸 Air/Pro | 1280×800 或 1440×900 | 默认 |
| 15 寸 Pro | 1440×900 / 1680×1050 | 默认或 Dock 52 |
| 17 寸 Pro | 1920×1200 | Dock 56、面板 30 |

都是 96 DPI 左右；EasySur 自带 `-hdpi`/`-xhdpi`，外接 4K 时再用。

## 硬件坑

### 显卡

- **Intel GMA 950 / 3100**（2006–2008）：只支持 OpenGL 1.4/2.1，避免 GNOME Shell/KWin；
  XFCE + XFWM4 合成器没问题，但 Podium 的模糊会慢，可把 `settings.toml` 的
  `blur_radius` 调到 32。
- **NVIDIA 9400M / 320M**（2008–2010）：开源 `nouveau` 可用；闭源驱动已不支持。
- **Intel HD 3000**（2011 13 寸/Air）：`i915`，最稳。
- **AMD HD 6750M/6770M**（2011 15/17 寸）：`radeon` + `radeon.dpm=1`；双显卡切换在 Linux 下
  不完善，建议 BIOS/GRUB 固定用集显或独显。

### Wi-Fi

| 芯片 | 驱动 | 备注 |
|---|---|---|
| BCM4322（2009–2010） | `b43` + `firmware-b43-installer` | 2.4G 稳，5G 视地区 |
| BCM43224/43225（2011） | `brcmfmac` + `firmware-brcm80211` | 5G 可用 |
| BCM4360（2013+，不在本项目） | `broadcom-sta-dkms` | — |

### 音频

`Cirrus CS4206/CS4208`，`snd_hda_intel`。2011 款可能需要：

```
snd_hda_intel.model=mbp8
```

具体见 macbook-revived 的音频文档/脚本。

### 摄像头

2011 款的 FaceTime HD（BCM1570）需要 `facetimehd` DKMS；2008–2010 的 iSight 走 USB，
一般开箱即用。

### 键盘 / 触摸板

- `hid_apple`：`fnmode=2` 可让 F1–F12 直接发功能键（亮度/音量）；
- `applesmc` + `apple_bl`：亮度调节；
- 触摸板 `bcm5974`：自然滚动、轻点：

```bash
xinput set-prop "bcm5974" "libinput Natural Scrolling Enabled" 1
xinput set-prop "bcm5974" "libinput Tapping Enabled" 1
```

- 2011 款的 **CapsLock 轻按**可以映射成 `Ctrl+Space`（macbook-revived 用 keyd 的
  `macro(C-space)`），这样切输入法不用按组合键。

### 电池 / 风扇 / 休眠

- `tlp` 或 `power-profiles-daemon`；老机器用 `tlp` 更细；
- `mbpfan` 控制风扇曲线；
- 休眠：部分 2011 款用 `s2idle` 更稳（`mem_sleep_default=s2idle`），
  2010 及以前可试 `deep`；
- 睡眠前后卸载/恢复 Broadcom 驱动（macbook-revived 的 sleep hook 思路）。

### 32-bit EFI

2006–2007 的 Mac 有 64-bit CPU 但 32-bit EFI。可选：

1. **BIOS/CSM 引导**：Mint 的 ISO 用 UEFI 模式做 U 盘，进 Mac 的启动菜单选 “Windows”/BIOS；
2. **rEFInd** 的 32-bit EFI 版本 + 手动内核；
3. 直接装 **Debian i386 / Antix** 等仍支持 32-bit 的发行版，再套 Fruit Shell 的 XFCE 配置
   （Podium 只有 x86_64 二进制，需要自己编译或跳过启动台）。

## 推荐的最小组合

给 2011 13 寸（4 GB 内存、1280×800）：

```
Linux Mint 22.3 XFCE (X11)
+ Fruit Shell 默认浅色
+ TLP + mbpfan
+ fcitx5
```

不装 Picom（用 XFWM4 合成器）、不装全局菜单插件、不用 5K 壁纸。
