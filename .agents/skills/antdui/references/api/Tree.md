# Tree

> Auto-generated from `src/AntdUI/Controls/Tree.cs` (AntdUI 2.5.2). Do not edit by hand; rerun scripts/Build-ControlIndex.ps1.
> Tree 树形控件

| | |
|:---|:---|
| Kind | control (toolbox) |
| Base / implements | `IControl, IEventListener, IScrollBar` |
| Source | `src/AntdUI/Controls/Tree.cs` |
| Official doc | [Tree.md](../official/Control/Tree.md) |
| Described properties | 26 |

## Properties

| Property | Type | Description | Default |
|:---|:---|:---|:---|
| `BackHover` | `Color?` | 悬停背景颜色 | `null` |
| `BackActive` | `Color?` | 激活背景颜色 | `null` |
| `ForeColor` | `Color?` | 文字颜色 | `null` |
| `ForeActive` | `Color?` | 激活字体颜色 | `null` |
| `IconRatio` | `float` | 图标比例 | `1F` |
| `Radius` | `int` | 圆角 | `6` |
| `Gap` | `int` | 间距 | `8` |
| `GapIndent` | `int?` | 间距缩进 | `null` |
| `Round` | `bool` | 圆角样式 | `false` |
| `Checkable` | `bool` | 节点前添加 Checkbox 复选框 | `false` |
| `CheckStrictly` | `bool` | Checkable 状态下节点选择完全受控（父子节点选中状态不再关联） | `true` |
| `BlockNode` | `bool` | 节点占据一行 | `false` |
| `SubTitleRightAlign` | `bool` | 子标题靠右对齐 | `false` |
| `Multiple` | `bool` | 支持点选多个节点 | `false` |
| `Draggable` | `bool` | 节点可拖拽 | `false` |
| `DragHandleVisible` | `bool` | 拖拽手柄可见 | `true` |
| `DragHandleIconSize` | `int` | 拖拽手柄图标大小 | `14` |
| `DragAutoExpandDelay` | `int` | 拖拽悬停自动展开延时（毫秒，0=禁用） | `1000` |
| `Items` | `TreeItemCollection` | 集合 |  |
| `SelectItem` | `TreeItem?` | 选择项 | `null` |
| `PauseLayout` | `bool` | 暂停布局 | `false` |
| `ScrollBarRealY` | `int` | 滚动条真实宽度（仅虚拟模式） |  |
| `Empty` | `bool` | 是否显示空样式 | `true` |
| `EmptyText` | `string?` | 数据为空显示文字 | `null` |
| `EmptyImage` | `Image?` | 数据为空显示图片 | `null` |
| `VirtualMode` | `bool` | 虚拟模式 | `false` |
