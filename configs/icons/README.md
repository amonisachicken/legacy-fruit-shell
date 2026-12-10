# fruit-thunar 图标

WhiteSur 的 Thunar 笑脸默认带一块白色圆角底板；在浅色/深色 Dock 上都会看到一圈白边。
这里生成一套**去掉白底、保留透明圆角、并保持 WhiteSur 原始笑脸尺寸**的 PNG
（48/64/128/256）。`configs/applications/thunar.desktop` 使用 `Icon=fruit-thunar`
并带 `StartupWMClass=Thunar`，让固定项和运行窗口共用同一张透明图标。

## 尺寸基准（Inkscape 1024 px 实测）

| 内容 | 1024 px bbox | 48 px 下 |
|---|---|---|
| WhiteSur 白色圆角底板 | 944 × 944 | 约 44 px |
| WhiteSur Thunar 笑脸（蓝/白面） | 896 × 896 | **42 px** |
| WhiteSur Firefox 图形 | 916 × 932 | 约 43–44 px |

**关键**：旧方法裁 `816×816`（204/256）落在 896 的笑脸内部，相当于把脸放大了
`896/816 ≈ 1.10` 倍，所以 Dock 里总比别的 WhiteSur 图标大一圈。现在按笑脸的**原始
bbox 896** 裁切，不再二次放大：48 px 下脸约 42 px。

另外，用 `CopyOpacity` 在圆角遮罩边缘会产生一圈黑边；改用 **`DstIn`** 并内缩 10 px，
让遮罩边缘落在笑脸的不透明内容里，四角黑边就裁掉了。

对比图：[icon-size-comparison.png](../../assets/screenshots/icon-size-comparison.png)。

## 生成

```bash
# 1. Inkscape 渲染原图
inkscape Thunar.svg --export-type=png --export-filename=thunar-1024.png \
  --export-width=1024 --export-background-opacity=0

# 2. 裁出笑脸 bbox（x=64,y=63,896x896）
magick thunar-1024.png -crop 896x896+64+63 +repage crop-896.png

# 3. 圆角遮罩：内缩 10px、半径 150；用 DstIn 保留笑脸 RGB，
#    并把黑边/透明边缘裁掉（CopyOpacity 在边缘会产生黑边）
magick -size 896x896 xc:none -fill white \
  -draw 'roundrectangle 10,10,885,885,150,150' mask-896.png
magick crop-896.png mask-896.png -compose DstIn -composite face-896.png

# 4. 42/48*256 = 224：48px 下脸保持 42px，居中放进 256 画布
magick face-896.png -resize 224x224 -gravity center -background none \
  -extent 256x256 fruit-thunar-256.png
for s in 128 64 48; do
  magick fruit-thunar-256.png -background none -resize ${s}x${s} fruit-thunar-${s}.png
done
```
