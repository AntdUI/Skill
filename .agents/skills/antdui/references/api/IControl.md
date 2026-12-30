# IControl

> Auto-generated from `src/AntdUI/Controls/IControl.cs` (AntdUI 2.5.2). Do not edit by hand; rerun scripts/Build-ControlIndex.ps1.

| | |
|:---|:---|
| Kind | other |
| Base / implements | `Control, BadgeConfig` |
| Source | `src/AntdUI/Controls/IControl.cs` |
| Described properties | 20 |

## Properties

| Property | Type | Description | Default |
|:---|:---|:---|:---|
| `Visible` | `bool` | 确定该控件是可见的还是隐藏的 | `true` |
| `Enabled` | `bool` | 指示是否已启用该控件 | `true` |
| `ColorScheme` | `TAMode` | 色彩模式 |  |
| `Badge` | `string?` | 徽标内容 | `null` |
| `BadgeSvg` | `string?` | 徽标SVG | `null` |
| `HasBadge` | `bool` | 是否包含徽标 |  |
| `BadgeAlign` | `TAlign` | 徽标方向 | `TAlign.TR` |
| `BadgeSize` | `float` | 徽标比例 | `.6F` |
| `BadgeMode` | `bool?` | 徽标模式（镂空） | `null` |
| `BadgeFore` | `Color?` | 徽标前景颜色 | `null` |
| `BadgeBack` | `Color?` | 徽标背景颜色 | `null` |
| `BadgeBorderColor` | `Color?` | 徽标边框颜色 | `null` |
| `BadgeBorderWidth` | `float?` | 徽标边框宽度 | `null` |
| `BadgeOffsetX` | `int` | 徽标偏移X | `1` |
| `BadgeOffsetY` | `int` | 徽标偏移Y | `1` |
| `DpiCustom` | `float?` | 自定义DPI | `null` |
| `SizeMode` | `TSizeMode` | 设置大小模式 | `TSizeMode.Default` |
| `ReadRectangle` | `Rectangle` | 真实区域 |  |
| `HandCursor` | `Cursor` | 悬停光标 | `typeof(Cursor), "Hand"` |
| `HandDragFolder` | `bool` | 拖拽文件夹处理 | `true` |
