# Table

> Auto-generated from `src/AntdUI/Controls/Table/Table.cs` (AntdUI 2.5.2). Do not edit by hand; rerun scripts/Build-ControlIndex.ps1.
> Table 表格

| | |
|:---|:---|
| Kind | control (toolbox) |
| Base / implements | `IControl, IEventListener, IScrollBar` |
| Source | `src/AntdUI/Controls/Table/Table.cs` |
| Official doc | [Table.md](../official/Control/Table.md) |
| Described properties | 75 |

## Properties

| Property | Type | Description | Default |
|:---|:---|:---|:---|
| `Columns` | `ColumnCollection` | 表格列的配置 | `null` |
| `DataSource` | `object?` | 数据数组 | `null` |
| `Summary` | `object?` | 总结栏 | `null` |
| `Back` | `Color?` | 背景颜色 | `null` |
| `ForeColor` | `Color?` | 文字颜色 | `null` |
| `FixedHeader` | `bool` | 固定表头 | `true` |
| `VisibleHeader` | `bool` | 显示表头 | `true` |
| `EnableHeaderResizing` | `bool` | 手动调整列头宽度 | `false` |
| `ColumnDragSort` | `bool` | 列拖拽排序 | `false` |
| `LostFocusClearSelection` | `bool` | 焦点离开清空选中 | `false` |
| `MouseClickPenetration` | `bool` | 鼠标点击穿透 | `true` |
| `Bordered` | `bool` | 显示列边框 | `false` |
| `Radius` | `int` | 圆角 | `0` |
| `ScrollBarAvoidHeader` | `bool` | 滚动条从表头下方开始绘制 | `false` |
| `ClipboardCopy` | `bool` | 行/列复制 | `true` |
| `ClipboardCopyFocusedCell` | `bool` | 是否启用单元格复制 | `false` |
| `AutoSizeColumnsMode` | `ColumnsMode` | 列宽自动调整模式 | `ColumnsMode.Auto` |
| `VirtualMode` | `bool` | 虚拟模式 | `false` |
| `Gap` | `int?` | 间距 | `12` |
| `Gaps` | `Size` | 间距 | `typeof(Size), "12, 12"` |
| `GapCell` | `int?` | 单元格内间距 | `6` |
| `CellImpactHeight` | `bool?` | 单元格调整高度 | `null` |
| `GapTree` | `int` | 树间距 | `12` |
| `RowHeight` | `int?` | 行高 | `null` |
| `RowHeightHeader` | `int?` | 表头行高 | `null` |
| `CheckSize` | `int` | 复选框大小 | `16` |
| `SwitchSize` | `int` | 开关大小 | `16` |
| `TreeButtonSize` | `int` | 树开关按钮大小 | `16` |
| `DragHandleSize` | `int` | 拖拽手柄大小 | `24` |
| `DragHandleIconSize` | `int` | 拖拽手柄图标大小 | `14` |
| `SortOrderSize` | `int?` | 排序大小 | `null` |
| `CellFocusedStyle` | `TableCellFocusedStyle?` | 焦点列样式 | `null` |
| `CellFocusedBg` | `Color?` | 焦点列背景色 | `null` |
| `CellFocusedBorder` | `Color?` | 焦点列边框色 | `null` |
| `FocusedColumn` | `Column?` | 当前获得焦点的列 |  |
| `FocusedRow` | `object?` | 当前获得焦点的行 |  |
| `FocusedCell` | `CELL?` | 当前获得焦点的单元格 |  |
| `Empty` | `bool` | 是否显示空样式 | `true` |
| `EmptyText` | `string?` | 数据为空显示文字 | `null` |
| `EmptyImage` | `Image?` | 数据为空显示图片 | `null` |
| `EmptyHeader` | `bool` | 空是否显示表头 | `false` |
| `RowHoverBg` | `Color?` | 表格行悬浮背景色 | `null` |
| `RowSelectedBg` | `Color?` | 表格行选中背景色 | `null` |
| `RowSelectedFore` | `Color?` | 表格行选中字色 | `null` |
| `RowFlashAnimation` | `TableFlashFocus?` | 焦点行闪烁绘制类 | `null` |
| `BorderWidth` | `float` | 边框宽度 | `1F` |
| `BorderColor` | `Color?` | 表格边框颜色 | `null` |
| `BorderCellWidth` | `float` | 单元格边框宽度 | `1F` |
| `BorderHigh` | `~~bool?~~ *(obsolete)*` | 高精度边框 | `null` |
| `BorderRenderMode` | `TableBorderMode` | 边框渲染模式 | `TableBorderMode.None` |
| `ColumnFont` | `Font?` | 表头字体 | `null` |
| `ColumnBack` | `Color?` | 表头背景色 | `null` |
| `ColumnFore` | `Color?` | 表头文本色 | `null` |
| `SelectedIndex` | `int` | 选中行（1开始） | `-1` |
| `SelectedIndexs` | `int[]` | 选中多行 |  |
| `MultipleRows` | `bool` | 多选行 | `false` |
| `DisplayRowCount` | `int` | 当前视图的数据行数 |  |
| `SummaryCustomize` | `bool` | 是否启用内置汇总定制功能（可右键菜单自定义切换) | `false` |
| `DefaultExpand` | `bool` | 默认是否展开 | `false` |
| `HandShortcutKeys` | `bool` | 处理快捷键 | `true` |
| `ShowCheckBg` | `bool` | 显示复选背景 | `true` |
| `ShowTip` | `bool` | 省略文字提示 | `true` |
| `FilterRealTime` | `bool` | 筛选实时生效 | `false` |
| `FilterShowCheckBg` | `bool?` | 筛选显示复选背景 | `null` |
| `FilterSortOrder` | `bool?` | 筛选启用排序 | `null` |
| `TooltipConfig` | `TooltipConfig?` | 超出文字提示配置 | `null` |
| `EditMode` | `TEditMode` | 编辑模式 | `TEditMode.None` |
| `EditSelection` | `TEditSelection` | 编辑模式下的默认文本选择动作 | `TEditSelection.None` |
| `EditInputStyle` | `TEditInputStyle` | 编辑模式输入框样式 | `TEditInputStyle.Default` |
| `EditAutoHeight` | `bool` | 编辑模式自动高度 | `false` |
| `EditLostFocus` | `bool` | 失去焦点退出编辑模式 | `true` |
| `TreeArrowStyle` | `TableTreeStyle` | 树表格的箭头样式 | `TableTreeStyle.Button` |
| `AnimationTime` | `int` | 动画时长（ms） | `100` |
| `PauseLayout` | `bool` | 暂停布局 | `false` |
| `RowCount` | `int` | 行总数 |  |
