# DescriptionsItem

> Auto-generated from `src/AntdUI/Controls/Descriptions.cs` (AntdUI 2.5.2). Do not edit by hand; rerun scripts/Build-ControlIndex.ps1.
> Descriptions 描述列表项

| | |
|:---|:---|
| Kind | other |
| Base / implements | - |
| Source | `src/AntdUI/Controls/Descriptions.cs` |
| Described properties | 21 |

## Properties

| Property | Type | Description | Default |
|:---|:---|:---|:---|
| `ID` | `string?` | ID | `null` |
| `Name` | `string?` | 名称 | `null` |
| `Tag` | `object?` | 用户定义数据 | `null` |
| `Visible` | `bool` | 是否可见 | `true` |
| `Label` | `string?` | 标签 | `null` |
| `LocalizationLabel` | `string?` | 标签 | `null` |
| `LabelFore` | `Color?` | 标签文字颜色 | `null` |
| `Text` | `string?` | 文本 | `null` |
| `LocalizationText` | `string?` | 文本 | `null` |
| `Value` | `object?` | 原始值（优先于文本，配合格式化） | `null` |
| `Format` | `string?` | 文本格式化（标准格式字符串或含 {0} 的复合格式） | `null` |
| `ForeColor` | `Color?` | 内容文字颜色 | `null` |
| `State` | `TState` | 状态（徽标色彩） | `TState.Default` |
| `Fill` | `Color?` | 徽标颜色 | `null` |
| `ContentType` | `TDescriptionsContentType` | 内容类型（文本/徽标） | `TDescriptionsContentType.Text` |
| `EnabledTextCopy` | `bool?` | 启用文本复制按钮（鼠标悬停时在单元格右上角显示复制图标） | `null` |
| `Editable` | `bool?` | 启用编辑按钮（鼠标悬停时在单元格右上角显示编辑图标） | `null` |
| `IconSvgEdit` | `string?` | 编辑图标（SVG），设置后替换默认的 EditOutlined | `null` |
| `EnabledDragging` | `bool` | 启用该项的拖拽排序 | `true` |
| `Span` | `int` | 包含列的数量（小于等于0=铺满当前行剩余部分） | `1` |
| `Rect` | `Rectangle` | 单元格区域（最近一次布局结果） |  |
