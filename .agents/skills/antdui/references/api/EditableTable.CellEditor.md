# EditableTable.CellEditor

> Auto-generated from `src/AntdUI/Controls/EditableTable.cs` (AntdUI 2.5.2). Do not edit by hand; rerun scripts/Build-ControlIndex.ps1.
> 列编辑器配置

| | |
|:---|:---|
| Nested in | `EditableTable` |
| Kind | other |
| Base / implements | - |
| Source | `src/AntdUI/Controls/EditableTable.cs` |
| Described properties | 14 |

## Properties

| Property | Type | Description | Default |
|:---|:---|:---|:---|
| `Type` | `TEditorType` | 编辑器类型 |  |
| `Required` | `bool` | 是否必填（保存时校验，失败拦截保存并标红单元格） |  |
| `RequiredMessage` | `string?` | 必填提示文案（默认 "{列名}不能为空"） |  |
| `MaxLength` | `int` | 最大文本长度（0 不限制） |  |
| `Min` | `decimal?` | 数值最小值 |  |
| `Max` | `decimal?` | 数值最大值 |  |
| `EditingRecord` | `object?` | 当前编辑中的行记录 |  |
| `IsRowEditing` | `bool` | 是否有行正在编辑 |  |
| `ErrorColumns` | `string[]` | 校验失败的列 Key 集合 |  |
| `BuiltinActions` | `bool` | 是否启用内置操作列 | `false` |
| `ShowEditButton` | `bool` | 内置操作列显示「编辑」按钮 | `true` |
| `ShowCopyButton` | `bool` | 内置操作列显示「复制」按钮 | `true` |
| `ShowDeleteButton` | `bool` | 内置操作列显示「删除」按钮 | `true` |
| `TEditorType` | `enum` | 单元格编辑器类型 |  |
