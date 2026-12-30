# Descriptions

> Auto-generated from `src/AntdUI/Controls/Descriptions.cs` (AntdUI 2.5.2). Do not edit by hand; rerun scripts/Build-ControlIndex.ps1.
> Descriptions 描述列表

| | |
|:---|:---|
| Kind | control (toolbox) |
| Base / implements | `IControl, IEventListener, IAutoSizeControl` |
| Source | `src/AntdUI/Controls/Descriptions.cs` |
| Official doc | [Descriptions.md](../official/Control/Descriptions.md) |
| Described properties | 50 |

## Properties

| Property | Type | Description | Default |
|:---|:---|:---|:---|
| `Back` | `Color?` | 背景颜色 | `null` |
| `BackExtend` | `string?` | 背景渐变色 | `null` |
| `ForeColor` | `Color?` | 内容文字颜色 | `null` |
| `LabelFore` | `Color?` | 标签文字颜色 | `null` |
| `LabelBack` | `Color?` | 标签背景颜色（带边框模式生效） | `null` |
| `Title` | `string?` | 标题 | `null` |
| `LocalizationTitle` | `string?` | 标题 | `null` |
| `TitleFore` | `Color?` | 标题文字颜色 | `null` |
| `TitleFontRatio` | `float` | 标题字体比例 | `1.15F` |
| `IconRatio` | `float` | 图标比例 | `.7F` |
| `IconGap` | `int` | 图标与文本间隔 | `4` |
| `TitleIcon` | `Image?` | 标题图标 | `null` |
| `TitleIconSvg` | `string?` | 标题图标SVG | `null` |
| `HasIcon` | `bool` | 是否包含图标 |  |
| `Items` | `DescriptionsItemCollection` | 集合 |  |
| `Column` | `int` | 一行的 DescriptionsItem 数量 | `3` |
| `ColumnWidth` | `TDescriptionsColumnWidth` | 列宽模式 | `TDescriptionsColumnWidth.Auto` |
| `MaxColumnRatio` | `float` | 单列最大占比（列宽模式为内容时生效） | `.6F` |
| `LabelWidth` | `int` | 标签宽度（0=自动宽度） | `0` |
| `LabelRatio` | `float` | 标签最大占比（自动宽度时生效） | `.65F` |
| `PauseLayout` | `bool` | 暂停布局 | `false` |
| `ItemLayout` | `TDescriptionsLayout` | 描述布局 | `TDescriptionsLayout.Horizontal` |
| `Bordered` | `bool` | 是否展示边框 | `false` |
| `Colon` | `bool` | 是否显示标签后面的冒号 | `true` |
| `TextWrap` | `bool` | 内容超出是否换行（否=显示省略号） | `true` |
| `LabelAlign` | `ContentAlignment` | 标签文本位置 | `ContentAlignment.MiddleLeft` |
| `TextAlign` | `ContentAlignment` | 内容文本位置 | `ContentAlignment.MiddleLeft` |
| `BadgeRatio` | `float` | 徽标点比例 | `.4F` |
| `BadgeGap` | `int` | 徽标与文本间距 | `6` |
| `Radius` | `int` | 圆角 | `6` |
| `BorderWidth` | `float` | 边框宽度 | `1F` |
| `BorderColor` | `Color?` | 边框颜色 | `null` |
| `BorderStyle` | `DashStyle` | 边框样式 | `DashStyle.Solid` |
| `EnabledDragging` | `bool?` | 启用项拖拽排序 | `null` |
| `EnabledResizing` | `bool?` | 启用运行时的行高/列宽调整 | `null` |
| `AutoSize` | `bool` | 自动大小 | `false` |
| `AutoSizeMode` | `TAutoSize` | 自动大小模式 | `TAutoSize.None` |
| `RectTitle` | `Rectangle` | 标题区域 |  |
| `RectTable` | `Rectangle` | 表格区域 |  |
| `ColumnWidths` | `int[]` | 列宽 |  |
| `Vertical` | `bool` | 是否垂直布局 |  |
| `Rows` | `List<DescriptionRow>` | 行集合 |  |
| `Item` | `DescriptionsItem` | 所属项 |  |
| `CellLabel` | `Rectangle` | 标签单元格（含内边距） |  |
| `CellContent` | `Rectangle` | 内容单元格（含内边距） |  |
| `RectLabel` | `Rectangle` | 标签文本区域 |  |
| `RectContent` | `Rectangle` | 内容文本区域 |  |
| `RectDot` | `Rectangle` | 徽标圆点区域 |  |
| `RectCopy` | `Rectangle` | 复制图标区域 |  |
| `RectEdit` | `Rectangle` | 编辑图标区域 |  |
