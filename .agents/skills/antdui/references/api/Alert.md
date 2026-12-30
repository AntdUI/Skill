# Alert

> Auto-generated from `src/AntdUI/Controls/Alert.cs` (AntdUI 2.5.2). Do not edit by hand; rerun scripts/Build-ControlIndex.ps1.
> Alert 警告提示

| | |
|:---|:---|
| Kind | control (toolbox) |
| Base / implements | `IControl, IEventListener, IAutoSizeControl` |
| Source | `src/AntdUI/Controls/Alert.cs` |
| Official doc | [Alert.md](../official/Control/Alert.md) |
| Described properties | 25 |

## Properties

| Property | Type | Description | Default |
|:---|:---|:---|:---|
| `Radius` | `int` | 圆角 | `6` |
| `BorderWidth` | `float` | 边框宽度 | `0F` |
| `Text` | `string?` | 文本 | `null` |
| `LocalizationText` | `string?` | 文本 | `null` |
| `TextAlign` | `ContentAlignment` | 文本位置 | `ContentAlignment.MiddleLeft` |
| `TextTitle` | `string?` | 标题 | `null` |
| `LocalizationTextTitle` | `string?` | 标题 | `null` |
| `TextColor` | `Color?` | 文本的自定义颜色 | `null` |
| `TextTitleColor` | `Color?` | 标题的自定义颜色 | `null` |
| `Icon` | `TType` | 样式 | `TType.None` |
| `IconSvg` | `string?` | 自定义图标SVG | `null` |
| `IconCustom` | `Image?` | 自定义图标 | `null` |
| `CloseIcon` | `bool` | 是否显示关闭图标 | `false` |
| `IconRatio` | `float?` | 图标比例 | `null` |
| `IconGap` | `float?` | 图标与文字间距比例 | `null` |
| `HasIcon` | `bool` | 是否包含自定义图标 |  |
| `Loop` | `bool` | 文本轮播 | `false` |
| `LoopOverflow` | `bool` | 溢出轮播 | `false` |
| `LoopInfinite` | `bool` | 轮播文本无尽 | `true` |
| `LoopPauseOnMouseEnter` | `bool` | 鼠标移入时暂停轮播 | `true` |
| `LoopSpeed` | `int` | 文本轮播速率 | `10` |
| `DisplayRectangle` | `Rectangle` | 显示区域（容器） |  |
| `AutoSize` | `bool` | 自动大小 | `false` |
| `AutoSizeMode` | `TAutoSize` | 自动大小模式 | `TAutoSize.None` |
| `PSize` | `Size` | 自动大小尺寸（Text / TextTitle + Icon + CloseIcon 一起参与计算） |  |
