# Transfer

> Auto-generated from `src/AntdUI/Controls/Transfer.cs` (AntdUI 2.5.2). Do not edit by hand; rerun scripts/Build-ControlIndex.ps1.
> Transfer 穿梭框

| | |
|:---|:---|
| Kind | control (toolbox) |
| Base / implements | `IControl, IScrollBar` |
| Source | `src/AntdUI/Controls/Transfer.cs` |
| Official doc | [Transfer.md](../official/Control/Transfer.md) |
| Described properties | 27 |

## Properties

| Property | Type | Description | Default |
|:---|:---|:---|:---|
| `SourceTitle` | `string?` | 左侧列表标题 | `null` |
| `TargetTitle` | `string?` | 右侧列表标题 | `null` |
| `ShowSearch` | `bool` | 是否显示搜索框 | `false` |
| `SearchPlaceholderSource` | `string?` | 搜索的水印文本 源 | `null` |
| `SearchPlaceholderTarget` | `string?` | 搜索的水印文本 目标 | `null` |
| `LocalizationSearchPlaceholderSource` | `string?` | 搜索的水印文本 源 | `null` |
| `LocalizationSearchPlaceholderTarget` | `string?` | 搜索的水印文本 目标 | `null` |
| `ShowSelectAll` | `bool` | 是否显示全选勾选框 | `true` |
| `OneWay` | `bool` | 是否单向模式（只能从左到右） | `false` |
| `ChangeToBottom` | `bool` | 改变后到最下面 | `false` |
| `ItemHeight` | `int?` | 列表项高度 | `null` |
| `DragSort` | `bool` | 拖拽排序 | `false` |
| `CheckStrictly` | `bool` | Checkable 状态下节点选择完全受控（父子节点选中状态不再关联） | `true` |
| `VirtualMode` | `bool` | 虚拟模式 | `false` |
| `PanelRadius` | `int` | 列表框圆角 | `6` |
| `PanelBack` | `Color?` | 列表框背景颜色 | `null` |
| `BorderColor` | `Color?` | 列表框边框颜色 | `null` |
| `BackHover` | `Color?` | 悬停背景颜色 | `null` |
| `BackActive` | `Color?` | 激活背景颜色 | `null` |
| `ForeColor` | `Color?` | 文字颜色 | `null` |
| `ForeActive` | `Color?` | 激活文字颜色 | `null` |
| `ButtonForeColor` | `Color?` | 按钮文字颜色 | `null` |
| `ButtonBackColor` | `Color?` | 按钮背景颜色 | `null` |
| `ButtonBackHover` | `Color?` | 按钮悬停背景颜色 | `null` |
| `ButtonBackActive` | `Color?` | 按钮激活背景颜色 | `null` |
| `ButtonBackDisable` | `Color?` | 按钮禁用背景颜色 | `null` |
| `Items` | `TransferItemCollection` | 数据源 | `null` |
