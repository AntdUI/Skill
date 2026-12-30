# SelectMultiple

> Auto-generated from `src/AntdUI/Controls/SelectMultiple/SelectMultiple.cs` (AntdUI 2.5.2). Do not edit by hand; rerun scripts/Build-ControlIndex.ps1.
> Select 多选器

| | |
|:---|:---|
| Kind | other (toolbox) |
| Base / implements | `Input, SubLayeredForm` |
| Source | `src/AntdUI/Controls/SelectMultiple/SelectMultiple.cs` |
| Described properties | 30 |

## Properties

| Property | Type | Description | Default |
|:---|:---|:---|:---|
| `List` | `bool` | 是否列表样式 | `false` |
| `CheckMode` | `bool` | 复选框模式 | `false` |
| `AutoHeight` | `bool` | 自动高度 | `false` |
| `CanDelete` | `bool` | 是否可以删除 | `true` |
| `TagBordered` | `bool` | 是否显示勾选项的边框 | `false` |
| `Placement` | `TAlignFrom` | 菜单弹出位置 | `TAlignFrom.BL` |
| `ListAutoWidth` | `bool` | 是否列表自动宽度 | `false` |
| `MaxCount` | `int` | 列表最多显示条数 | `4` |
| `MaxChoiceCount` | `int` | 最大选中数量 | `0` |
| `DropDownArrow` | `bool` | 下拉箭头是否显示 | `false` |
| `DropDownPadding` | `Size` | 下拉边距 | `typeof(Size), "12, 5"` |
| `DropDownTextAlign` | `TAlign` | 下拉文本方向 | `TAlign.Left` |
| `DropDownEmptyClose` | `bool` | 下拉为空关闭 | `false` |
| `Gap` | `int` | 间距 | `4` |
| `Empty` | `bool` | 为空依旧下拉 | `false` |
| `TagHeight` | `int?` | 标签高度 `0 自适应` | `null` |
| `TagRadius` | `int` | 标签圆角 `-1 半圆` | `4` |
| `TagPadding` | `int` | 标签内边距 | `8` |
| `TagBack` | `Color?` | 标签背景颜色 | `null` |
| `TagFore` | `Color?` | 标签文字颜色 | `null` |
| `TagBorderColor` | `Color?` | 标签边框颜色 | `null` |
| `TagCloseSvg` | `string?` | 标签关闭图标 | `null` |
| `MaxTagCount` | `int` | 标签最多显示数量 `0 不限制` | `0` |
| `MaxTagTextLength` | `int` | 标签文本最大长度 `0 不限制` | `0` |
| `TagPlaceholder` | `string` | 标签溢出占位 `{0} 隐藏数量` | `"+{0}"` |
| `Items` | `BaseCollection` | 集合 |  |
| `SelectedValue` | `object[]` | 选中值 |  |
| `ShowIcon` | `bool` | 是否显示图标 | `true` |
| `Expand` | `bool` | 箭头是否展开(UI) | `false` |
| `ExpandDrop` | `bool` | 展开下拉菜单 | `false` |
