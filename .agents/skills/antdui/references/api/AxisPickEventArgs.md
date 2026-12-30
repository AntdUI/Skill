# AxisPickEventArgs

> Auto-generated from `src/AntdUI/Controls/AxisChart/AxisEventArgs.cs` (AntdUI 2.5.2). Do not edit by hand; rerun scripts/Build-ControlIndex.ps1.
> 点选到系列数据点的事件。

| | |
|:---|:---|
| Kind | other |
| Base / implements | `EventArgs` |
| Source | `src/AntdUI/Controls/AxisChart/AxisEventArgs.cs` |
| Described properties | 5 |

## Properties

| Property | Type | Description | Default |
|:---|:---|:---|:---|
| `X` | `double` | 点击位置换算出的 X。 |  |
| `Y` | `double` | 点击位置换算出的 Y。 |  |
| `Series` | `AxisSeries?` | 命中的系列，null 表示附近没有数据点。 |  |
| `PointIndex` | `int` | 命中的数据点下标，-1 表示没有命中。 |  |
| `HasPoint` | `bool` | 是否命中了数据点。 |  |
