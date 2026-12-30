# Switch

> Auto-generated from `src/AntdUI/Controls/Switch.cs` (AntdUI 2.5.2). Do not edit by hand; rerun scripts/Build-ControlIndex.ps1.
> Switch 开关

| | |
|:---|:---|
| Kind | control (toolbox) |
| Base / implements | `IControl, IEventListener, IAutoSizeControl` |
| Source | `src/AntdUI/Controls/Switch.cs` |
| Official doc | [Switch.md](../official/Control/Switch.md) |
| Described properties | 17 |

## Properties

| Property | Type | Description | Default |
|:---|:---|:---|:---|
| `ForeColor` | `Color?` | 文字颜色 | `null` |
| `Fill` | `Color?` | 颜色 | `null` |
| `FillHover` | `Color?` | 悬停颜色 | `null` |
| `Checked` | `bool` | 选中状态 | `false` |
| `AutoCheck` | `bool` | 点击时自动改变选中状态 | `true` |
| `WaveSize` | `int` | 波浪大小 | `4` |
| `Gap` | `int` | 间距 | `2` |
| `CheckedText` | `string?` | 选中时显示的文本 | `null` |
| `LocalizationCheckedText` | `string?` | 选中时显示的文本 | `null` |
| `UnCheckedText` | `string?` | 未选中时显示的文本 | `null` |
| `LocalizationUnCheckedText` | `string?` | 未选中时显示的文本 | `null` |
| `TextOffset` | `float` | 文本偏移量 | `0.86F` |
| `Loading` | `bool` | 加载中 | `false` |
| `AutoSize` | `bool` | 自动大小 | `false` |
| `AutoSizeMode` | `TAutoSize` | 自动大小模式 | `TAutoSize.None` |
| `PSize` | `Size` | 首选大小，取 CheckedText / UnCheckedText 中较长的文本，避免切换时宽度变化 |  |
| `HasFocus` | `bool` | 是否存在焦点 | `false` |
