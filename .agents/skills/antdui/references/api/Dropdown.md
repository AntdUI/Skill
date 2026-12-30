# Dropdown

> Auto-generated from `src/AntdUI/Controls/Dropdown.cs` (AntdUI 2.5.2). Do not edit by hand; rerun scripts/Build-ControlIndex.ps1.
> Dropdown 下拉菜单

| | |
|:---|:---|
| Kind | other (toolbox) |
| Base / implements | `Button, SubLayeredForm` |
| Source | `src/AntdUI/Controls/Dropdown.cs` |
| Official doc | [Dropdown.md](../official/Control/Dropdown.md) |
| Described properties | 12 |

## Properties

| Property | Type | Description | Default |
|:---|:---|:---|:---|
| `ListAutoWidth` | `bool` | 列表自动宽度 | `true` |
| `Trigger` | `Trigger` | 触发下拉的行为 | `Trigger.Click` |
| `Placement` | `TAlignFrom` | 菜单弹出位置 | `TAlignFrom.BL` |
| `MaxCount` | `int` | 列表最多显示条数 | `4` |
| `DropDownRadius` | `int?` | 下拉圆角 | `null` |
| `DropDownArrow` | `bool` | 下拉箭头是否显示 | `false` |
| `DropDownPadding` | `Size` | 下拉边距 | `typeof(Size), "12, 5"` |
| `DropDownTextAlign` | `TAlign` | 下拉文本方向 | `TAlign.Left` |
| `ClickEnd` | `bool` | 点击到最里层（无节点才能点击） | `false` |
| `Empty` | `bool` | 为空依旧下拉 | `false` |
| `Items` | `BaseCollection` | 集合 |  |
| `SelectedValue` | `object?` | 选中值 | `null` |
