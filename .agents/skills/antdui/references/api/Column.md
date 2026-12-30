# Column

> Auto-generated from `src/AntdUI/Controls/Table/Table.cs` (AntdUI 2.5.2). Do not edit by hand; rerun scripts/Build-ControlIndex.ps1.
> 表头

| | |
|:---|:---|
| Kind | other |
| Base / implements | - |
| Source | `src/AntdUI/Controls/Table/Table.cs` |
| Described properties | 34 |

## Properties

| Property | Type | Description | Default |
|:---|:---|:---|:---|
| `Key` | `string` | 绑定名称 |  |
| `Title` | `string` | 显示文字 |  |
| `LocalizationTitle` | `string?` | 显示文本 | `null` |
| `Visible` | `bool` | 是否显示 |  |
| `VisibleIndex` | `int` | 返回当前列的显示索引 |  |
| `Align` | `ColumnAlign` | 对齐方式 |  |
| `ColAlign` | `ColumnAlign?` | 表头对齐方式 |  |
| `Width` | `string?` | 列宽度 |  |
| `WidthPixel` | `int` | 宽度（像素） |  |
| `MaxWidth` | `string?` | 列最大宽度 |  |
| `MinWidth` | `string?` | 列最小宽度 |  |
| `ReadOnly` | `bool` | 只读 |  |
| `Ellipsis` | `bool` | 超过宽度将自动省略 |  |
| `LineBreak` | `bool` | 自动换行 |  |
| `ColBreak` | `bool` | 表头自动换行 |  |
| `Wrap` | `bool` | 单元格内子元素自动换行 |  |
| `WrapCount` | `int` | 每行子元素数量，>0 按数量换行，<=0 回退宽度贪心换行 |  |
| `WrapGapX` | `TableWrapGap` | 行内水平间距模式 |  |
| `WrapGapY` | `TableWrapGap` | 行间垂直间距模式 |  |
| `Fixed` | `bool` | 列是否固定 |  |
| `Editable` | `bool` | 列可编辑 |  |
| `SortOrder` | `bool` | 启用排序 |  |
| `SortMode` | `SortMode` | 排序模式 |  |
| `HasFilter` | `bool` | 存在筛选 |  |
| `Filter` | `FilterOption?` | 用户筛选选项 |  |
| `DisplayFormat` | `string?` | 格式化显示（如日期：D, yyyy-MM-dd, dd MMM yyyy..., 数字格式化：C, D5, P2, 0.###...） |  |
| `SummaryItem` | `SummaryItemOption?` | 汇总栏选项 |  |
| `DragSort` | `bool` | 列可拖拽 |  |
| `KeyTree` | `string?` | 树形列 |  |
| `Style` | `Table.CellStyleInfo?` | 列样式 |  |
| `ColStyle` | `Table.CellStyleInfo?` | 标题列样式 |  |
| `Tag` | `object?` | 用户定义数据 |  |
| `Render` | `Func<object?, object, int, object?>?` | 插槽 |  |
| `CellRange` | `class` | 单元格范围 |  |
