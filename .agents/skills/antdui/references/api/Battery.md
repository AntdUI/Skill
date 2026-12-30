# Battery

> Auto-generated from `src/AntdUI/Controls/Battery.cs` (AntdUI 2.5.2). Do not edit by hand; rerun scripts/Build-ControlIndex.ps1.
> Battery 电量

| | |
|:---|:---|
| Kind | control (toolbox) |
| Base / implements | `IControl, IAutoSizeControl` |
| Source | `src/AntdUI/Controls/Battery.cs` |
| Official doc | [Battery.md](../official/Control/Battery.md) |
| Described properties | 15 |

## Properties

| Property | Type | Description | Default |
|:---|:---|:---|:---|
| `OriginalBackColor` | `Color` | 原装背景颜色 | `typeof(Color), "Transparent"` |
| `BackColor` | `Color?` | 背景颜色 | `null` |
| `ForeColor` | `Color?` | 文字颜色 | `null` |
| `Radius` | `int` | 圆角 | `4` |
| `DotSize` | `int` | 点大小 | `8` |
| `Value` | `int` | 进度条 | `0` |
| `ShowText` | `bool` | 显示 | `true` |
| `FillFully` | `Color` | 满电颜色 | `typeof(Color), "0, 210, 121"` |
| `FillWarn` | `Color` | 警告电量颜色 | `typeof(Color), "250, 173, 20"` |
| `FillDanger` | `Color` | 危险电量颜色 | `typeof(Color), "255, 77, 79"` |
| `ValueWarn` | `int` | 警告电量阈值 | `30` |
| `ValueDanger` | `int` | 危险电量阈值 | `20` |
| `AutoSize` | `bool` | 自动大小 | `false` |
| `AutoSizeMode` | `TAutoSize` | 自动大小模式 | `TAutoSize.None` |
| `PSize` | `Size` | 自动大小尺寸 |  |
