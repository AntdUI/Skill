# Select

> Auto-generated from `src/AntdUI/Controls/Select.cs` (AntdUI 2.5.2). Do not edit by hand; rerun scripts/Build-ControlIndex.ps1.
> Select 选择器

| | |
|:---|:---|
| Kind | other (toolbox) |
| Base / implements | `Input, SubLayeredForm` |
| Source | `src/AntdUI/Controls/Select.cs` |
| Official doc | [Select.md](../official/Control/Select.md) |
| Described properties | 24 |

## Properties

| Property | Type | Description | Default |
|:---|:---|:---|:---|
| `List` | `bool` | 是否列表样式 | `false` |
| `Placement` | `TAlignFrom` | 菜单弹出位置 | `TAlignFrom.BL` |
| `ListAutoWidth` | `bool` | 是否列表自动宽度 | `false` |
| `MaxCount` | `int` | 列表最多显示条数 | `4` |
| `DropDownRadius` | `int?` | 下拉圆角 | `null` |
| `DropDownArrow` | `bool` | 下拉箭头是否显示 | `false` |
| `DropDownPadding` | `Size` | 下拉边距 | `typeof(Size), "12, 5"` |
| `DropDownTextAlign` | `TAlign` | 下拉文本方向 | `TAlign.Left` |
| `EnterDropDown` | `bool` | 是否允许回车键触发下拉框 | `true` |
| `ArrowKeyDropDown` | `bool` | Whether the Down arrow opens the drop-down | `true` |
| `DropDownEmptyClose` | `bool` | 下拉为空关闭 | `false` |
| `ClickEnd` | `bool` | 点击到最里层（无节点才能点击） | `false` |
| `ClickSwitchDropdown` | `bool` | 点击切换下拉 | `true` |
| `CloseIcon` | `bool` | 是否显示关闭图标 | `false` |
| `Empty` | `bool` | 为空依旧下拉 | `false` |
| `AutoPrefixSvg` | `bool` | 自动设置下拉前缀 | `false` |
| `AutoText` | `bool` | 自动设置文本 | `true` |
| `WheelModifyEnabled` | `bool` | 鼠标滚轮修改值 | `true` |
| `Items` | `BaseCollection` | 集合 |  |
| `SelectedIndex` | `int` | 选中序号 | `-1` |
| `SelectedValue` | `object?` | 选中值 | `null` |
| `ShowIcon` | `bool` | 是否显示图标 | `true` |
| `Expand` | `bool` | 箭头是否展开(UI) | `false` |
| `ExpandDrop` | `bool` | 展开下拉菜单 | `false` |
