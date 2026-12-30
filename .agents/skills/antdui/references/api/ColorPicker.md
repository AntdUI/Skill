# ColorPicker

> Auto-generated from `src/AntdUI/Controls/ColorPicker/ColorPicker.cs` (AntdUI 2.5.2). Do not edit by hand; rerun scripts/Build-ControlIndex.ps1.
> ColorPicker 颜色选择器

| | |
|:---|:---|
| Kind | control (toolbox) |
| Base / implements | `IControl, IAutoSizeControl, IColorPicker, SubLayeredForm` |
| Source | `src/AntdUI/Controls/ColorPicker/ColorPicker.cs` |
| Official doc | [ColorPicker.md](../official/Control/ColorPicker.md) |
| Described properties | 32 |

## Properties

| Property | Type | Description | Default |
|:---|:---|:---|:---|
| `OriginalBackColor` | `Color` | 原装背景颜色 | `typeof(Color), "Transparent"` |
| `ForeColor` | `Color?` | 文字颜色 | `null` |
| `BackColor` | `Color?` | 背景颜色 | `null` |
| `BorderWidth` | `float` | 边框宽度 | `1F` |
| `BorderColor` | `Color?` | 边框颜色 | `null` |
| `BorderHover` | `Color?` | 悬停边框颜色 | `null` |
| `BorderActive` | `Color?` | 激活边框颜色 | `null` |
| `WaveSize` | `int` | 波浪大小 | `4` |
| `Radius` | `int` | 圆角 | `6` |
| `Round` | `bool` | 圆角样式 | `false` |
| `Value` | `Color` | 颜色的值 | `typeof(Color), "Transparent"` |
| `ShowText` | `bool` | 显示Hex文字 | `false` |
| `ShowSymbol` | `bool` | 显示自定义符号(长度<4) | `false` |
| `Text` | `string` | 文本 | `""` |
| `DisabledAlpha` | `bool` | 禁用透明度 | `false` |
| `AllowClear` | `bool` | 支持清除 | `false` |
| `ShowClose` | `bool` | 显示关闭按钮 | `false` |
| `ShowReset` | `bool` | 显示还原按钮 | `false` |
| `Presets` | `Color[]?` | 预设的颜色 | `null` |
| `HasValue` | `bool` | 是否包含值 |  |
| `ValueClear` | `Color?` | 获取颜色值 |  |
| `Mode` | `TColorMode` | 颜色模式 | `TColorMode.Hex` |
| `Trigger` | `Trigger` | 触发下拉的行为 | `Trigger.Click` |
| `Placement` | `TAlignFrom` | 菜单弹出位置 | `TAlignFrom.BL` |
| `DropDownArrow` | `bool` | 下拉箭头是否显示 | `true` |
| `DropDownFontRatio` | `float` | 下拉字体比例 | `0.9F` |
| `JoinMode` | `TJoinMode` | 组合模式 | `TJoinMode.None` |
| `JoinLeft` | `~~bool~~ *(obsolete)*` | 连接左边 | `false` |
| `JoinRight` | `~~bool~~ *(obsolete)*` | 连接右边 | `false` |
| `HasFocus` | `bool` | 是否存在焦点 | `false` |
| `AutoSize` | `bool` | 自动大小 | `false` |
| `AutoSizeMode` | `TAutoSize` | 自动大小模式 | `TAutoSize.None` |
