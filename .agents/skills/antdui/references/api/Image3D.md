# Image3D

> Auto-generated from `src/AntdUI/Controls/Image3D.cs` (AntdUI 2.5.2). Do not edit by hand; rerun scripts/Build-ControlIndex.ps1.

| | |
|:---|:---|
| Kind | control (toolbox) |
| Base / implements | `IControl, ShadowConfig` |
| Source | `src/AntdUI/Controls/Image3D.cs` |
| Official doc | [Image3D.md](../official/Control/Image3D.md) |
| Described properties | 27 |

## Properties

| Property | Type | Description | Default |
|:---|:---|:---|:---|
| `Back` | `Color` | 背景颜色 | `typeof(Color), "Transparent"` |
| `Radius` | `int` | 圆角 | `0` |
| `Round` | `bool` | 圆角样式 | `false` |
| `Image` | `Image?` | 图片 | `null` |
| `ImageFit` | `TFit` | 图片布局 | `TFit.Cover` |
| `Vertical` | `bool` | 是否竖向 | `false` |
| `Speed` | `int` | 速度 | `10` |
| `Duration` | `int` | 速度 | `400` |
| `TextAlign` | `TAlignMini` | 文本对齐方向 | `TAlignMini.Bottom` |
| `ShowText` | `bool` | 显示文本 | `false` |
| `TextPadding` | `Padding` | 文本边距 | `typeof(Padding), "0, 0, 0, 0"` |
| `BorderWidth` | `float` | 边框宽度 | `0F` |
| `BorderColor` | `Color?` | 边框颜色 | `null` |
| `BorderStyle` | `DashStyle` | 边框样式 | `DashStyle.Solid` |
| `Shadow` | `int` | 阴影大小 | `0` |
| `ShadowColor` | `Color?` | 阴影颜色 | `null` |
| `ShadowOpacity` | `float` | 阴影透明度 | `0.3F` |
| `ShadowOffsetX` | `int` | 阴影偏移X | `0` |
| `ShadowOffsetY` | `int` | 阴影偏移Y | `0` |
| `EnableHover` | `bool` | 启用悬浮交互 | `false` |
| `HoverFore` | `Color?` | 悬浮前景 | `null` |
| `HoverBack` | `Color?` | 悬浮背景 | `null` |
| `HoverImage` | `Image?` | 悬浮图标 | `null` |
| `HoverImageSvg` | `string?` | 悬浮图标SVG | `null` |
| `HoverImageRatio` | `float` | 悬浮图标比例 | `.4F` |
| `Tilt` | `bool` | 启用3D倾斜（悬停时跟随鼠标） | `false` |
| `TiltMax` | `int` | 3D倾斜最大角度 | `15` |
