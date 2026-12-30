# TreeItem

> Auto-generated from `src/AntdUI/Controls/Tree.cs` (AntdUI 2.5.2). Do not edit by hand; rerun scripts/Build-ControlIndex.ps1.

| | |
|:---|:---|
| Kind | other |
| Base / implements | `BadgeConfig` |
| Source | `src/AntdUI/Controls/Tree.cs` |
| Described properties | 39 |

## Properties

| Property | Type | Description | Default |
|:---|:---|:---|:---|
| `Index` | `int` | 序号 |  |
| `ID` | `string?` | ID | `null` |
| `Name` | `string?` | 名称 | `null` |
| `Icon` | `Image?` | 图标 | `null` |
| `IconSvg` | `string?` | 图标SVG | `null` |
| `Text` | `string?` | 文本 | `null` |
| `LocalizationText` | `string?` | 文本 | `null` |
| `SubTitle` | `string?` | 子标题 | `null` |
| `LocalizationSubTitle` | `string?` | 子标题 | `null` |
| `Visible` | `bool` | 是否显示 | `true` |
| `Loading` | `bool` | 加载状态 | `false` |
| `Tag` | `object?` | 用户定义数据 | `null` |
| `Sub` | `TreeItemCollection` | 子集合 |  |
| `Enabled` | `bool` | 禁掉响应 | `true` |
| `Expand` | `bool` | 展开 | `false` |
| `CanExpand` | `bool` | 是否可以展开 | `false` |
| `Badge` | `string?` | 徽标内容 | `null` |
| `BadgeSvg` | `string?` | 徽标SVG | `null` |
| `BadgeAlign` | `TAlign` | 徽标方向 | `TAlign.Right` |
| `BadgeSize` | `float` | 徽标比例 | `.6F` |
| `BadgeMode` | `bool?` | 徽标模式（镂空） | `null` |
| `BadgeFore` | `Color?` | 徽标前景颜色 | `null` |
| `BadgeBack` | `Color?` | 徽标背景颜色 | `null` |
| `BadgeBorderColor` | `Color?` | 徽标边框颜色 | `null` |
| `BadgeBorderWidth` | `float?` | 徽标边框宽度 | `null` |
| `BadgeOffsetX` | `int` | 徽标偏移X | `1` |
| `BadgeOffsetY` | `int` | 徽标偏移Y | `1` |
| `Checkable` | `bool` | 节点前添加 Checkbox 复选框 | `true` |
| `Checked` | `bool` | 选中状态 | `false` |
| `CheckState` | `CheckState` | 选中状态 | `CheckState.Unchecked` |
| `Fore` | `Color?` | 文本颜色 | `null` |
| `ForeSub` | `Color?` | 子文本颜色 | `null` |
| `Back` | `Color?` | 背景颜色 | `null` |
| `Select` | `bool` | 激活状态 | `false` |
| `Ox` | `int` | 按下起点坐标 |  |
| `Item` | `TreeItem` | 拖拽源节点 |  |
| `Hand` | `bool` | 是否已激活拖拽（Pending 与 Dragging 两态区分） |  |
| `Target` | `TreeItem?` | 当前目标节点（可空） |  |
| `Mode` | `TreeDropMode?` | 当前插入模式（可空） |  |
